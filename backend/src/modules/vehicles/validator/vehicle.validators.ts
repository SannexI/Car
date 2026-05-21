import { AppError } from '../../../shared/errors/app-error';

import {
  getDefaultVehiclePhotoKey,
  isVehiclePhotoKey,
} from '../vehicle-photo-options';

export function validateRequiredVehicleString(
  value: unknown,
  fieldName: string,
): string {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new AppError(400, `${fieldName} is required`);
  }

  return value.trim();
}

export function normalizeOptionalVehicleString(
  value: unknown,
  fieldName: string,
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

  return trimmed.length > 0 ? trimmed : null;
}

export function validateVehicleYear(value: unknown): number {
  if (typeof value !== 'number' || !Number.isInteger(value)) {
    throw new AppError(400, 'Vehicle year must be an integer');
  }

  const maxYear = new Date().getFullYear() + 1;

  if (value < 1900 || value > maxYear) {
    throw new AppError(
      400,
      `Vehicle year must be between 1900 and ${maxYear}`,
    );
  }

  return value;
}

export function validateVehicleOdometer(value: unknown): number {
  if (value === undefined || value === null) {
    return 0;
  }

  if (typeof value !== 'number' || !Number.isInteger(value) || value < 0) {
    throw new AppError(400, 'Current odometer must be a non-negative integer');
  }

  return value;
}

export function normalizeVehiclePhotoKey(value: unknown): string {
  if (value === undefined || value === null || value === '') {
    return getDefaultVehiclePhotoKey();
  }

  if (!isVehiclePhotoKey(value)) {
    throw new AppError(400, 'Invalid vehicle photo key');
  }

  return value;
}

export function validateOptionalVehicleBoolean(
  value: unknown,
  fieldName: string,
): boolean | undefined {
  if (value === undefined) {
    return undefined;
  }

  if (typeof value !== 'boolean') {
    throw new AppError(400, `${fieldName} must be a boolean`);
  }

  return value;
}