import crypto from 'crypto';
import fs from 'fs/promises';
import path from 'path';

import {
  DiagnosticSeverity,
  DiagnosticStatus,
  Prisma,
} from '@prisma/client';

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
  CreateDiagnosticRecordDto,
  DeleteDiagnosticAttachmentResponseDto,
  DeleteDiagnosticRecordResponseDto,
  DiagnosticAttachmentDto,
  DiagnosticRecordDto,
  UpdateDiagnosticRecordDto,
} from './dto/diagnostic.dto';

import {
  diagnosticAttachmentSelect,
  diagnosticRecordSelect,
  toDiagnosticAttachmentDto,
  toDiagnosticRecordDto,
} from './mapper/diagnostic.mapper';

import {
  normalizeOptionalDiagnosticText,
  normalizeOptionalVehicleId,
  parseOptionalDiagnosticDate,
  parseOptionalDiagnosticSeverity,
  parseOptionalDiagnosticStatus,
  parseOptionalQueryDate,
  parseRequiredDiagnosticSeverity,
  parseRequiredDiagnosticStatus,
  validateDiagnosticMileage,
  validateDiagnosticText,
} from './validator/diagnostic.validators';

type DiagnosticUpdateData = {
  vehicleId?: string | null;

  title?: string;
  description?: string;
  recommendation?: string | null;
  errorCode?: string | null;

  mileage?: number;
  severity?: DiagnosticSeverity;
  status?: DiagnosticStatus;
  date?: Date;
};

const diagnosticsUploadDir = path.resolve(
  process.cwd(),
  'uploads',
  'diagnostics',
);


function notifyCriticalDiagnosticIfNeeded(params: {
  userId: string;
  recordId: string;
  title: string;
  severity: DiagnosticSeverity;
  status: DiagnosticStatus;
}): void {
  if (params.severity !== DiagnosticSeverity.CRITICAL) {
    return;
  }

  if (params.status !== DiagnosticStatus.ACTIVE) {
    return;
  }

  void notificationGeneratorService
    .notifyDiagnosticCritical({
      userId: params.userId,
      diagnosticRecordId: params.recordId,
      title: params.title,
    })
    .catch((error) => {
      console.error('[notification:diagnostic:critical]', error);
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
  await fs.mkdir(diagnosticsUploadDir, {
    recursive: true,
  });
}

function resolveAttachmentMimeType(
  mimeType: string | null | undefined,
  fileName: string,
): string {
  if (!mimeType || mimeType === 'application/octet-stream') {
    return getMimeTypeFromFileName(fileName);
  }

  return mimeType;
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

async function deletePhysicalAttachmentFile(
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
    diagnosticsUploadDir,
    fileName,
  );

  if (!isPathInside(diagnosticsUploadDir, absolutePath)) {
    return;
  }

  try {
    await fs.unlink(absolutePath);
  } catch {
    // файл уже мог быть удалён — это не критично
  }
}



class DiagnosticsService {
  async getRecords(
    userId: string,
    query: Record<string, unknown>,
  ): Promise<DiagnosticRecordDto[]> {
    const vehicleId = getStringQueryParam(query, 'vehicleId');

    const severity = parseOptionalDiagnosticSeverity(query.severity);
    const status = parseOptionalDiagnosticStatus(query.status);

    const dateFrom = parseOptionalQueryDate(query.dateFrom, 'dateFrom');
    const dateTo = parseOptionalQueryDate(query.dateTo, 'dateTo');

    if (vehicleId) {
      await ensureVehicleBelongsToUser(vehicleId, userId);
    }

    const hasDateRange = dateFrom || dateTo;

    const dateRange: Prisma.DateTimeFilter = {
      ...(dateFrom ? { gte: dateFrom } : {}),
      ...(dateTo ? { lt: dateTo } : {}),
    };

    const where: Prisma.DiagnosticRecordWhereInput = {
      userId,
      ...(vehicleId ? { vehicleId } : {}),
      ...(severity ? { severity } : {}),
      ...(status ? { status } : {}),
      ...(hasDateRange ? { date: dateRange } : {}),
    };

    const records = await prisma.diagnosticRecord.findMany({
      where,
      orderBy: {
        date: 'desc',
      },
      select: diagnosticRecordSelect,
    });

    return records.map(toDiagnosticRecordDto);
  }

  async getRecordById(
    userId: string,
    recordId: string,
  ): Promise<DiagnosticRecordDto> {
    const record = await prisma.diagnosticRecord.findFirst({
      where: {
        id: recordId,
        userId,
      },
      select: diagnosticRecordSelect,
    });

    if (!record) {
      throw new AppError(404, 'Diagnostic record not found');
    }

    return toDiagnosticRecordDto(record);
  }

  async createRecord(
    userId: string,
    input: CreateDiagnosticRecordDto,
  ): Promise<DiagnosticRecordDto> {
    const vehicleId = normalizeOptionalVehicleId(input.vehicleId) ?? null;

    if (vehicleId) {
      await ensureVehicleBelongsToUser(vehicleId, userId);
    }

    const title = validateDiagnosticText(input.title, 'Title', 120);

    const description = validateDiagnosticText(
      input.description,
      'Description',
      1000,
    );

    const recommendation =
      normalizeOptionalDiagnosticText(
        input.recommendation,
        'Recommendation',
        1000,
      ) ?? null;

    const errorCode =
      normalizeOptionalDiagnosticText(input.errorCode, 'Error code', 80) ??
      null;

    const mileage = validateDiagnosticMileage(input.mileage);
    const severity = parseRequiredDiagnosticSeverity(input.severity);

    const status = input.status
      ? parseRequiredDiagnosticStatus(input.status)
      : DiagnosticStatus.ACTIVE;

    const date = parseOptionalDiagnosticDate(input.date, 'date') ?? new Date();

    const record = await prisma.diagnosticRecord.create({
      data: {
        userId,
        vehicleId,

        title: encryptText(title),
        description: encryptText(description),
        recommendation: encryptNullableText(recommendation),
        errorCode: encryptNullableText(errorCode),

        mileage,
        severity,
        status,
        date,
      },
      select: diagnosticRecordSelect,
    });

    const recordDto = toDiagnosticRecordDto(record);
    notifyCriticalDiagnosticIfNeeded({
      userId,
      recordId: record.id,
      title: recordDto.title,
      severity: record.severity,
      status: record.status,
    });

    return recordDto;
  }

  async updateRecord(
    userId: string,
    recordId: string,
    input: UpdateDiagnosticRecordDto,
  ): Promise<DiagnosticRecordDto> {
    const existingRecord = await prisma.diagnosticRecord.findFirst({
      where: {
        id: recordId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existingRecord) {
      throw new AppError(404, 'Diagnostic record not found');
    }

    const data: DiagnosticUpdateData = {};

    if (input.vehicleId !== undefined) {
      const vehicleId = normalizeOptionalVehicleId(input.vehicleId);

      if (vehicleId) {
        await ensureVehicleBelongsToUser(vehicleId, userId);
      }

      data.vehicleId = vehicleId ?? null;
    }

    if (input.title !== undefined) {
      data.title = encryptText(
        validateDiagnosticText(input.title, 'Title', 120),
      );
    }

    if (input.description !== undefined) {
      data.description = encryptText(
        validateDiagnosticText(input.description, 'Description', 1000),
      );
    }

    if (input.recommendation !== undefined) {
      const recommendation =
        normalizeOptionalDiagnosticText(
          input.recommendation,
          'Recommendation',
          1000,
        ) ?? null;

      data.recommendation = encryptNullableText(recommendation);
    }

    if (input.errorCode !== undefined) {
      const errorCode =
        normalizeOptionalDiagnosticText(input.errorCode, 'Error code', 80) ??
        null;

      data.errorCode = encryptNullableText(errorCode);
    }

    if (input.mileage !== undefined) {
      data.mileage = validateDiagnosticMileage(input.mileage);
    }

    if (input.severity !== undefined) {
      data.severity = parseRequiredDiagnosticSeverity(input.severity);
    }

    if (input.status !== undefined) {
      data.status = parseRequiredDiagnosticStatus(input.status);
    }

    if (input.date !== undefined) {
      data.date = parseOptionalDiagnosticDate(input.date, 'date') ?? new Date();
    }

    if (Object.keys(data).length === 0) {
      throw new AppError(400, 'Nothing to update');
    }

    const record = await prisma.diagnosticRecord.update({
      where: {
        id: recordId,
      },
      data,
      select: diagnosticRecordSelect,
    });

    const recordDto = toDiagnosticRecordDto(record);
    notifyCriticalDiagnosticIfNeeded({
      userId,
      recordId: record.id,
      title: recordDto.title,
      severity: record.severity,
      status: record.status,
    });

    return recordDto;
  }

  async deleteRecord(
    userId: string,
    recordId: string,
  ): Promise<DeleteDiagnosticRecordResponseDto> {
    const existingRecord = await prisma.diagnosticRecord.findFirst({
      where: {
        id: recordId,
        userId,
      },
      select: {
        id: true,
        attachments: {
          select: {
            fileUrl: true,
          },
        },
      },
    });

    if (!existingRecord) {
      throw new AppError(404, 'Diagnostic record not found');
    }

    await prisma.diagnosticRecord.delete({
      where: {
        id: recordId,
      },
    });

    await Promise.all(
      existingRecord.attachments.map((attachment) =>
        deletePhysicalAttachmentFile(attachment.fileUrl),
      ),
    );

    return {
      success: true,
    };
  }

  async uploadAttachment(
    userId: string,
    recordId: string,
    file: Express.Multer.File,
  ): Promise<DiagnosticAttachmentDto> {
    if (!file.buffer || file.buffer.length === 0) {
      throw new AppError(400, 'File is empty');
    }

    const existingRecord = await prisma.diagnosticRecord.findFirst({
      where: {
        id: recordId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existingRecord) {
      throw new AppError(404, 'Diagnostic record not found');
    }

    await ensureUploadDirExists();

    const extension = getExtensionFromUpload(file);
    const storedFileName = `${crypto.randomUUID()}${extension}.enc`;

    const absolutePath = path.resolve(
      diagnosticsUploadDir,
      storedFileName,
    );

    if (!isPathInside(diagnosticsUploadDir, absolutePath)) {
      throw new AppError(400, 'Invalid file path');
    }

    const encryptedBuffer = encryptBuffer(file.buffer);

    await fs.writeFile(absolutePath, encryptedBuffer);

    const fileUrl = `/uploads/diagnostics/${storedFileName}`;

    const attachment = await prisma.diagnosticAttachment.create({
      data: {
        recordId,
        title: encryptText(file.originalname),
        fileName: encryptText(file.originalname),
        fileUrl: encryptText(fileUrl),
        mimeType: file.mimetype,
        sizeBytes: file.size,
      },
      select: diagnosticAttachmentSelect,
    });

    return toDiagnosticAttachmentDto(attachment);
  }

  async getAttachmentFile(
    userId: string,
    recordId: string,
    attachmentId: string,
  ): Promise<{
    bytes: Buffer;
    fileName: string;
    contentType: string;
  }> {
    const attachment = await prisma.diagnosticAttachment.findFirst({
      where: {
        id: attachmentId,
        recordId,
        record: {
          userId,
        },
      },
      select: {
        id: true,
        fileName: true,
        fileUrl: true,
        mimeType: true,
      },
    });

    if (!attachment) {
      throw new AppError(404, 'Diagnostic attachment not found');
    }

    const fileUrl = decryptNullableText(attachment.fileUrl);

    if (!fileUrl) {
      throw new AppError(404, 'Diagnostic attachment file not found');
    }

    const fileNameFromUrl = path.basename(fileUrl);

    const absolutePath = path.resolve(
      diagnosticsUploadDir,
      fileNameFromUrl,
    );

    if (!isPathInside(diagnosticsUploadDir, absolutePath)) {
      throw new AppError(400, 'Invalid file path');
    }

    let storedBytes: Buffer;

    try {
      storedBytes = await fs.readFile(absolutePath);
    } catch {
      throw new AppError(404, 'File not found on server');
    }

    const decryptedBytes = decryptBuffer(storedBytes);

    const originalFileName =
      decryptNullableText(attachment.fileName) ??
      getDownloadFileName(fileNameFromUrl);

    return {
      bytes: decryptedBytes,
      fileName: originalFileName,
      contentType: resolveAttachmentMimeType(
          attachment.mimeType,
          originalFileName,
        ),
    };
  }

  async deleteAttachment(
    userId: string,
    recordId: string,
    attachmentId: string,
  ): Promise<DeleteDiagnosticAttachmentResponseDto> {
    const attachment = await prisma.diagnosticAttachment.findFirst({
      where: {
        id: attachmentId,
        recordId,
        record: {
          userId,
        },
      },
      select: {
        id: true,
        fileUrl: true,
      },
    });

    if (!attachment) {
      throw new AppError(404, 'Diagnostic attachment not found');
    }

    await prisma.diagnosticAttachment.delete({
      where: {
        id: attachmentId,
      },
    });

    await deletePhysicalAttachmentFile(attachment.fileUrl);

    return {
      success: true,
    };
  }
}

export const diagnosticsService = new DiagnosticsService();