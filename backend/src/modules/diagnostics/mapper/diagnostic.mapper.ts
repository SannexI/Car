import { Prisma } from '@prisma/client';

import {
  decryptNullableText,
  decryptText,
} from '../../../shared/crypto/encryption';

import {
  DiagnosticAttachmentDto,
  DiagnosticRecordDto,
} from '../dto/diagnostic.dto';

export const diagnosticAttachmentSelect =
  Prisma.validator<Prisma.DiagnosticAttachmentSelect>()({
    id: true,
    title: true,
    fileName: true,
    fileUrl: true,
    mimeType: true,
    sizeBytes: true,
    createdAt: true,
  });

export const diagnosticRecordSelect =
  Prisma.validator<Prisma.DiagnosticRecordSelect>()({
    id: true,
    vehicleId: true,

    title: true,
    description: true,
    recommendation: true,
    errorCode: true,

    mileage: true,
    severity: true,
    status: true,
    date: true,

    createdAt: true,
    updatedAt: true,

    attachments: {
      orderBy: {
        createdAt: 'desc',
      },
      select: diagnosticAttachmentSelect,
    },
  });

export type DiagnosticAttachmentPayload =
  Prisma.DiagnosticAttachmentGetPayload<{
    select: typeof diagnosticAttachmentSelect;
  }>;

export type DiagnosticRecordPayload = Prisma.DiagnosticRecordGetPayload<{
  select: typeof diagnosticRecordSelect;
}>;

export function toDiagnosticAttachmentDto(
  attachment: DiagnosticAttachmentPayload,
): DiagnosticAttachmentDto {
  return {
    id: attachment.id,
    title: decryptText(attachment.title),
    fileName: decryptText(attachment.fileName),
    fileUrl: decryptText(attachment.fileUrl),
    mimeType: attachment.mimeType,
    sizeBytes: attachment.sizeBytes,
    createdAt: attachment.createdAt.toISOString(),
  };
}

export function toDiagnosticRecordDto(
  record: DiagnosticRecordPayload,
): DiagnosticRecordDto {
  return {
    id: record.id,
    vehicleId: record.vehicleId,

    title: decryptText(record.title),
    description: decryptText(record.description),
    recommendation: decryptNullableText(record.recommendation),
    errorCode: decryptNullableText(record.errorCode),

    mileage: record.mileage,
    severity: record.severity,
    status: record.status,
    date: record.date.toISOString(),

    attachments: record.attachments.map(toDiagnosticAttachmentDto),

    createdAt: record.createdAt.toISOString(),
    updatedAt: record.updatedAt.toISOString(),
  };
}