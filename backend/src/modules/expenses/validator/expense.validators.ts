import { ExpenseCategory } from '@prisma/client';
import { AppError } from '../../../shared/errors/app-error';

const allowedCategories = new Set<string>(
  Object.values(ExpenseCategory),
);

export function validateExpenseCategory(
  value: unknown,
): asserts value is ExpenseCategory {
  if (typeof value !== 'string' || !allowedCategories.has(value)) {
    throw new AppError(400, 'Invalid expense category');
  }
}

export function parseExpenseCategory(
  value: unknown,
): ExpenseCategory | undefined {
  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, 'Invalid expense category');
  }

  const normalizedValue = value.trim().toUpperCase();

  validateExpenseCategory(normalizedValue);

  return normalizedValue as ExpenseCategory;
}

export function validateAmount(value: unknown): asserts value is number {
  if (typeof value !== 'number' || Number.isNaN(value) || value <= 0) {
    throw new AppError(400, 'Amount must be greater than 0');
  }
}

export function validateOptionalOdometer(value: unknown): void {
  if (value === undefined || value === null) return;

  if (
    typeof value !== 'number' ||
    Number.isNaN(value) ||
    !Number.isInteger(value) ||
    value <= 0
  ) {
    throw new AppError(400, 'Odometer must be a positive integer');
  }
}

export function validateOptionalDistanceKm(value: unknown): void {
  if (value === undefined || value === null) return;

  if (
    typeof value !== 'number' ||
    Number.isNaN(value) ||
    !Number.isInteger(value) ||
    value < 0
  ) {
    throw new AppError(400, 'Distance must be a non-negative integer');
  }
}

export function validateOptionalLiters(value: unknown): void {
  if (value === undefined || value === null) return;

  if (typeof value !== 'number' || Number.isNaN(value) || value <= 0) {
    throw new AppError(400, 'Liters must be greater than 0');
  }
}

export function validateDistanceAndOdometerConflict(params: {
  distanceKm?: unknown;
  odometer?: unknown;
}): void {
  const hasDistanceKm =
    params.distanceKm !== undefined && params.distanceKm !== null;

  const hasOdometer =
    params.odometer !== undefined && params.odometer !== null;

  if (hasDistanceKm && hasOdometer) {
    throw new AppError(400, 'Use either distanceKm or odometer, not both');
  }
}

export function parseOptionalDate(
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