import { DocumentType } from '@prisma/client';

import { AppError } from '../../../shared/errors/app-error';

const allowedDocumentTypes = new Set<string>(
  Object.values(DocumentType),
);

export function parseRequiredDocumentType(value: unknown): DocumentType {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new AppError(400, 'Document type is required');
  }

  const normalizedValue = value.trim().toUpperCase();

  if (!allowedDocumentTypes.has(normalizedValue)) {
    throw new AppError(400, 'Invalid document type');
  }

  return normalizedValue as DocumentType;
}

export function parseOptionalDocumentType(
  value: unknown,
): DocumentType | undefined {
  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  return parseRequiredDocumentType(value);
}

export function validateDocumentTitle(value: unknown): string {
  if (typeof value !== 'string' || value.trim().length < 2) {
    throw new AppError(400, 'Document title must contain at least 2 characters');
  }

  const title = value.trim();

  if (title.length > 120) {
    throw new AppError(400, 'Document title is too long');
  }

  return title;
}

export function normalizeOptionalDocumentString(
  value: unknown,
  fieldName: string,
  maxLength = 500,
): string | null | undefined {
  if (value === undefined) {
    return undefined;
  }

  if (value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, `${fieldName} must be a string`);
  }

  const trimmed = value.trim();

  if (trimmed.length === 0) {
    return null;
  }

  if (trimmed.length > maxLength) {
    throw new AppError(400, `${fieldName} is too long`);
  }

  return trimmed;
}

export function parseOptionalDate(
  value: unknown,
  fieldName: string,
): Date | null | undefined {
  if (value === undefined) {
    return undefined;
  }

  if (value === null || value === '') {
    return null;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, `${fieldName} must be a valid date string`);
  }

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    throw new AppError(400, `${fieldName} must be a valid date string`);
  }

  return date;
}

export function parseOptionalQueryDate(
  value: unknown,
  fieldName: string,
): Date | undefined {
  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, `${fieldName} must be a valid date string`);
  }

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    throw new AppError(400, `${fieldName} must be a valid date string`);
  }

  return date;
}

export function normalizeOptionalVehicleId(
  value: unknown,
): string | null | undefined {
  if (value === undefined) {
    return undefined;
  }

  if (value === null || value === '') {
    return null;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, 'vehicleId must be a string');
  }

  const trimmed = value.trim();

  return trimmed.length > 0 ? trimmed : null;
}