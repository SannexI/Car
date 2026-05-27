import crypto from 'crypto';
import fs from 'fs/promises';
import path from 'path';

import { DocumentType, Prisma } from '@prisma/client';
import { notificationGeneratorService } from '../notifications/notification-generator.service';

import { prisma } from '../../prisma';
import {
  decryptBuffer,
  decryptNullableText,
  encryptBuffer,
  encryptNullableText,
  encryptText,
} from '../../shared/crypto/encryption';
import { AppError } from '../../shared/errors/app-error';

import {
  CreateDocumentDto,
  DeleteDocumentResponseDto,
  DocumentDto,
  UpdateDocumentDto,
} from './dto/document.dto';

import {
  documentSelect,
  toDocumentDto,
} from './mapper/document.mapper';

import {
  normalizeOptionalDocumentString,
  normalizeOptionalVehicleId,
  parseOptionalDate,
  parseOptionalDocumentType,
  parseOptionalQueryDate,
  parseRequiredDocumentType,
  validateDocumentTitle,
} from './validator/document.validators';

type DocumentUpdateData = {
  vehicleId?: string | null;

  type?: DocumentType;
  title?: string;

  series?: string | null;
  number?: string | null;
  issuedBy?: string | null;
  issuedAt?: Date | null;

  description?: string | null;
  expiresAt?: Date | null;
  fileUrl?: string | null;
};

const documentsUploadDir = path.resolve(
  process.cwd(),
  'uploads',
  'documents',
);

const DOCUMENT_NOTIFICATION_DAYS_BEFORE = 30;
const DOCUMENT_NOTIFICATION_DAYS_AFTER = 30;

const DAY_MS = 24 * 60 * 60 * 1000;

function startOfDay(date: Date = new Date()): Date {
  const result = new Date(date);

  result.setHours(0, 0, 0, 0);

  return result;
}

function diffInDays(targetDate: Date, fromDate: Date = new Date()): number {
  const target = startOfDay(targetDate).getTime();
  const from = startOfDay(fromDate).getTime();

  return Math.ceil((target - from) / DAY_MS);
}

function notifyDocumentExpirationIfNeeded(params: {
  userId: string;
  documentId: string;
  documentTitle: string;
  expiresAt: Date | null;
}): void {
  if (!params.expiresAt) {
    return;
  }

  const daysLeft = diffInDays(params.expiresAt);

  if (daysLeft > DOCUMENT_NOTIFICATION_DAYS_BEFORE) {
    return;
  }

  if (daysLeft < -DOCUMENT_NOTIFICATION_DAYS_AFTER) {
    return;
  }

  void notificationGeneratorService
    .notifyDocumentExpiring({
      userId: params.userId,
      documentId: params.documentId,
      documentTitle: params.documentTitle,
      expiresAt: params.expiresAt,
      daysLeft,
    })
    .catch((error) => {
      console.error('[notification:document:expiration]', error);
    });
}

function getStringQueryParam(
  query: Record<string, unknown>,
  key: string,
): string | undefined {
  const value = query[key];

  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, `Query param "${key}" must be a string`);
  }

  return value;
}

function isPathInside(parentPath: string, childPath: string): boolean {
  const relativePath = path.relative(parentPath, childPath);

  return (
    relativePath.length > 0 &&
    !relativePath.startsWith('..') &&
    !path.isAbsolute(relativePath)
  );
}

function getExtensionFromUpload(file: Express.Multer.File): string {
  const originalExtension = path.extname(file.originalname).toLowerCase();

  if (originalExtension) {
    return originalExtension;
  }

  switch (file.mimetype) {
    case 'application/pdf':
      return '.pdf';
    case 'image/jpeg':
      return '.jpg';
    case 'image/png':
      return '.png';
    case 'image/webp':
      return '.webp';
    default:
      return '.bin';
  }
}

function getMimeTypeFromFileName(fileName: string): string {
  const cleanFileName = fileName.endsWith('.enc')
    ? fileName.slice(0, -4)
    : fileName;

  const extension = path.extname(cleanFileName).toLowerCase();

  switch (extension) {
    case '.pdf':
      return 'application/pdf';
    case '.jpg':
    case '.jpeg':
      return 'image/jpeg';
    case '.png':
      return 'image/png';
    case '.webp':
      return 'image/webp';
    default:
      return 'application/octet-stream';
  }
}

function getDownloadFileName(fileName: string): string {
  if (fileName.endsWith('.enc')) {
    return fileName.slice(0, -4);
  }

  return fileName;
}

async function ensureUploadDirExists(): Promise<void> {
  await fs.mkdir(documentsUploadDir, {
    recursive: true,
  });
}

async function deletePhysicalDocumentFile(
  encryptedOrPlainFileUrl: string | null | undefined,
): Promise<void> {
  if (!encryptedOrPlainFileUrl) {
    return;
  }

  const fileUrl = decryptNullableText(encryptedOrPlainFileUrl);

  if (!fileUrl) {
    return;
  }

  const fileName = path.basename(fileUrl);

  const absolutePath = path.resolve(
    documentsUploadDir,
    fileName,
  );

  if (!isPathInside(documentsUploadDir, absolutePath)) {
    return;
  }

  try {
    await fs.unlink(absolutePath);
  } catch {
    // файл мог уже отсутствовать — это не критично
  }
}

async function ensureVehicleBelongsToUser(
  vehicleId: string,
  userId: string,
): Promise<void> {
  const vehicle = await prisma.vehicle.findFirst({
    where: {
      id: vehicleId,
      userId,
    },
    select: {
      id: true,
    },
  });

  if (!vehicle) {
    throw new AppError(404, 'Vehicle not found');
  }
}

class DocumentsService {
  async getDocuments(
    userId: string,
    query: Record<string, unknown>,
  ): Promise<DocumentDto[]> {
    const vehicleId = getStringQueryParam(query, 'vehicleId');
    const type = parseOptionalDocumentType(query.type);

    const expiresFrom = parseOptionalQueryDate(
      query.expiresFrom,
      'expiresFrom',
    );

    const expiresTo = parseOptionalQueryDate(
      query.expiresTo,
      'expiresTo',
    );

    if (vehicleId) {
      await ensureVehicleBelongsToUser(vehicleId, userId);
    }

    const hasExpiresAtRange = expiresFrom || expiresTo;

    const expiresAtRange: Prisma.DateTimeNullableFilter = {
      ...(expiresFrom ? { gte: expiresFrom } : {}),
      ...(expiresTo ? { lt: expiresTo } : {}),
    };

    const where: Prisma.DocumentWhereInput = {
      userId,
      ...(vehicleId ? { vehicleId } : {}),
      ...(type ? { type } : {}),
      ...(hasExpiresAtRange
        ? {
            expiresAt: expiresAtRange,
          }
        : {}),
    };

    const documents = await prisma.document.findMany({
      where,
      orderBy: [
        {
          expiresAt: 'asc',
        },
        {
          createdAt: 'desc',
        },
      ],
      select: documentSelect,
    });

    return documents.map(toDocumentDto);
  }

  async getDocumentById(
    userId: string,
    documentId: string,
  ): Promise<DocumentDto> {
    const document = await prisma.document.findFirst({
      where: {
        id: documentId,
        userId,
      },
      select: documentSelect,
    });

    if (!document) {
      throw new AppError(404, 'Document not found');
    }

    return toDocumentDto(document);
  }

  async createDocument(
    userId: string,
    input: CreateDocumentDto,
  ): Promise<DocumentDto> {
    const type = parseRequiredDocumentType(input.type);
    const title = validateDocumentTitle(input.title);

    const series =
      normalizeOptionalDocumentString(input.series, 'Series', 80) ?? null;

    const number =
      normalizeOptionalDocumentString(input.number, 'Number', 80) ?? null;

    const issuedBy =
      normalizeOptionalDocumentString(input.issuedBy, 'Issued by', 180) ??
      null;

    const issuedAt = parseOptionalDate(input.issuedAt, 'issuedAt') ?? null;

    const description =
      normalizeOptionalDocumentString(
        input.description,
        'Description',
        500,
      ) ?? null;

    const fileUrl =
      normalizeOptionalDocumentString(
        input.fileUrl,
        'File URL',
        1000,
      ) ?? null;

    const expiresAt = parseOptionalDate(input.expiresAt, 'expiresAt') ?? null;
    const vehicleId = normalizeOptionalVehicleId(input.vehicleId) ?? null;

    if (vehicleId) {
      await ensureVehicleBelongsToUser(vehicleId, userId);
    }

    const document = await prisma.document.create({
      data: {
        userId,
        vehicleId,

        type,
        title: encryptText(title),

        series: encryptNullableText(series),
        number: encryptNullableText(number),
        issuedBy: encryptNullableText(issuedBy),
        issuedAt,

        description: encryptNullableText(description),
        expiresAt,
        fileUrl: encryptNullableText(fileUrl),
      },
      select: documentSelect,
    });

    const documentDto = toDocumentDto(document);

    notifyDocumentExpirationIfNeeded({
      userId,
      documentId: document.id,
      documentTitle: documentDto.title,
      expiresAt: document.expiresAt,
    });

    return documentDto;
  }

  async updateDocument(
    userId: string,
    documentId: string,
    input: UpdateDocumentDto,
  ): Promise<DocumentDto> {
    const existingDocument = await prisma.document.findFirst({
      where: {
        id: documentId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existingDocument) {
      throw new AppError(404, 'Document not found');
    }

    const data: DocumentUpdateData = {};

    if (input.vehicleId !== undefined) {
      const vehicleId = normalizeOptionalVehicleId(input.vehicleId);

      if (vehicleId) {
        await ensureVehicleBelongsToUser(vehicleId, userId);
      }

      data.vehicleId = vehicleId ?? null;
    }

    if (input.type !== undefined) {
      data.type = parseRequiredDocumentType(input.type);
    }

    if (input.title !== undefined) {
      data.title = encryptText(validateDocumentTitle(input.title));
    }

    if (input.series !== undefined) {
      const series =
        normalizeOptionalDocumentString(input.series, 'Series', 80) ?? null;

      data.series = encryptNullableText(series);
    }

    if (input.number !== undefined) {
      const number =
        normalizeOptionalDocumentString(input.number, 'Number', 80) ?? null;

      data.number = encryptNullableText(number);
    }

    if (input.issuedBy !== undefined) {
      const issuedBy =
        normalizeOptionalDocumentString(input.issuedBy, 'Issued by', 180) ??
        null;

      data.issuedBy = encryptNullableText(issuedBy);
    }

    if (input.issuedAt !== undefined) {
      data.issuedAt = parseOptionalDate(input.issuedAt, 'issuedAt') ?? null;
    }

    if (input.description !== undefined) {
      const description =
        normalizeOptionalDocumentString(
          input.description,
          'Description',
          500,
        ) ?? null;

      data.description = encryptNullableText(description);
    }

    if (input.expiresAt !== undefined) {
      data.expiresAt = parseOptionalDate(input.expiresAt, 'expiresAt') ?? null;
    }

    if (input.fileUrl !== undefined) {
      const fileUrl =
        normalizeOptionalDocumentString(
          input.fileUrl,
          'File URL',
          1000,
        ) ?? null;

      data.fileUrl = encryptNullableText(fileUrl);
    }

    if (Object.keys(data).length === 0) {
      throw new AppError(400, 'Nothing to update');
    }

    const document = await prisma.document.update({
      where: {
        id: documentId,
      },
      data,
      select: documentSelect,
    });

    const documentDto = toDocumentDto(document);
    
    notifyDocumentExpirationIfNeeded({
      userId,
      documentId: document.id,
      documentTitle: documentDto.title,
      expiresAt: document.expiresAt,
    });

    return documentDto;
  }

  async uploadDocumentFile(
    userId: string,
    documentId: string,
    file: Express.Multer.File,
  ): Promise<DocumentDto> {
    if (!file.buffer || file.buffer.length === 0) {
      throw new AppError(400, 'File is empty');
    }

    const existingDocument = await prisma.document.findFirst({
      where: {
        id: documentId,
        userId,
      },
      select: {
        id: true,
        fileUrl: true,
      },
    });

    if (!existingDocument) {
      throw new AppError(404, 'Document not found');
    }

    await ensureUploadDirExists();

    const extension = getExtensionFromUpload(file);
    const storedFileName = `${crypto.randomUUID()}${extension}.enc`;

    const absolutePath = path.resolve(
      documentsUploadDir,
      storedFileName,
    );

    if (!isPathInside(documentsUploadDir, absolutePath)) {
      throw new AppError(400, 'Invalid file path');
    }

    const encryptedBuffer = encryptBuffer(file.buffer);

    await fs.writeFile(absolutePath, encryptedBuffer);

    const fileUrl = `/uploads/documents/${storedFileName}`;

    const document = await prisma.document.update({
      where: {
        id: documentId,
      },
      data: {
        fileUrl: encryptText(fileUrl),
      },
      select: documentSelect,
    });

    await deletePhysicalDocumentFile(existingDocument.fileUrl);

    return toDocumentDto(document);
  }

  async getDocumentFile(
    userId: string,
    documentId: string,
  ): Promise<{
    bytes: Buffer;
    fileName: string;
    contentType: string;
  }> {
    const document = await prisma.document.findFirst({
      where: {
        id: documentId,
        userId,
      },
      select: {
        id: true,
        fileUrl: true,
      },
    });

    if (!document) {
      throw new AppError(404, 'Document not found');
    }

    if (!document.fileUrl) {
      throw new AppError(404, 'Document file not found');
    }

    const fileUrl = decryptNullableText(document.fileUrl);

    if (!fileUrl) {
      throw new AppError(404, 'Document file not found');
    }

    const fileName = path.basename(fileUrl);

    const absolutePath = path.resolve(
      documentsUploadDir,
      fileName,
    );

    if (!isPathInside(documentsUploadDir, absolutePath)) {
      throw new AppError(400, 'Invalid file path');
    }

    let storedBytes: Buffer;

    try {
      storedBytes = await fs.readFile(absolutePath);
    } catch {
      throw new AppError(404, 'File not found on server');
    }

    const decryptedBytes = decryptBuffer(storedBytes);
    const downloadFileName = getDownloadFileName(fileName);

    return {
      bytes: decryptedBytes,
      fileName: downloadFileName,
      contentType: getMimeTypeFromFileName(downloadFileName),
    };
  }

  async deleteDocument(
    userId: string,
    documentId: string,
  ): Promise<DeleteDocumentResponseDto> {
    const existingDocument = await prisma.document.findFirst({
      where: {
        id: documentId,
        userId,
      },
      select: {
        id: true,
        fileUrl: true,
      },
    });

    if (!existingDocument) {
      throw new AppError(404, 'Document not found');
    }

    await prisma.document.delete({
      where: {
        id: documentId,
      },
    });

    await deletePhysicalDocumentFile(existingDocument.fileUrl);

    return {
      success: true,
    };
  }
}

export const documentsService = new DocumentsService();