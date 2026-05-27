import {
    DiagnosticSeverity,
    DiagnosticStatus,
} from '@prisma/client';
  
import { AppError } from '../../../shared/errors/app-error';
  
const allowedSeverities = new Set<string>(
    Object.values(DiagnosticSeverity),
);
  
const allowedStatuses = new Set<string>(
    Object.values(DiagnosticStatus),
);
  
export function validateDiagnosticText(
    value: unknown,
    fieldName: string,
    maxLength = 500,
): string {
    if (typeof value !== 'string' || value.trim().length < 2) {
      throw new AppError(
        400,
        `${fieldName} must contain at least 2 characters`,
      );
    }
  
    const trimmed = value.trim();
  
    if (trimmed.length > maxLength) {
      throw new AppError(400, `${fieldName} is too long`);
    }
  
    return trimmed;
}
  
export function normalizeOptionalDiagnosticText(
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
  
export function validateDiagnosticMileage(value: unknown): number {
    if (typeof value !== 'number' || !Number.isInteger(value) || value < 0) {
      throw new AppError(
        400,
        'Mileage must be a non-negative integer',
      );
    }
  
    return value;
}
  
export function parseRequiredDiagnosticSeverity(
    value: unknown,
): DiagnosticSeverity {
    if (typeof value !== 'string' || value.trim().length === 0) {
      throw new AppError(400, 'Severity is required');
    }
  
    const normalized = value.trim().toUpperCase();
  
    if (!allowedSeverities.has(normalized)) {
      throw new AppError(400, 'Invalid diagnostic severity');
    }
  
    return normalized as DiagnosticSeverity;
}
  
export function parseOptionalDiagnosticSeverity(
    value: unknown,
): DiagnosticSeverity | undefined {
    if (value === undefined || value === null || value === '') {
      return undefined;
    }
  
    return parseRequiredDiagnosticSeverity(value);
}
  
export function parseRequiredDiagnosticStatus(
    value: unknown,
): DiagnosticStatus {
    if (typeof value !== 'string' || value.trim().length === 0) {
      throw new AppError(400, 'Status is required');
    }
  
    const normalized = value.trim().toUpperCase();
  
    if (!allowedStatuses.has(normalized)) {
      throw new AppError(400, 'Invalid diagnostic status');
    }
  
    return normalized as DiagnosticStatus;
}
  
export function parseOptionalDiagnosticStatus(
    value: unknown,
): DiagnosticStatus | undefined {
    if (value === undefined || value === null || value === '') {
      return undefined;
    }
  
    return parseRequiredDiagnosticStatus(value);
}
  
export function parseOptionalDiagnosticDate(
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