import { Prisma } from '@prisma/client';

import { decryptNullableText, decryptText } from '../../../shared/crypto/encryption';
import { DocumentDto } from '../dto/document.dto';

export const documentSelect = Prisma.validator<Prisma.DocumentSelect>()({
  id: true,
  vehicleId: true,

  type: true,
  title: true,

  series: true,
  number: true,
  issuedBy: true,
  issuedAt: true,

  description: true,
  expiresAt: true,
  fileUrl: true,

  createdAt: true,
  updatedAt: true,
});

export type DocumentPayload = Prisma.DocumentGetPayload<{
  select: typeof documentSelect;
}>;

export function toDocumentDto(document: DocumentPayload): DocumentDto {
  return {
    id: document.id,
    vehicleId: document.vehicleId,

    type: document.type,
    title: decryptText(document.title),

    series: decryptNullableText(document.series),
    number: decryptNullableText(document.number),
    issuedBy: decryptNullableText(document.issuedBy),
    issuedAt: document.issuedAt?.toISOString() ?? null,

    description: decryptNullableText(document.description),
    expiresAt: document.expiresAt?.toISOString() ?? null,
    fileUrl: decryptNullableText(document.fileUrl),

    createdAt: document.createdAt.toISOString(),
    updatedAt: document.updatedAt.toISOString(),
  };
}