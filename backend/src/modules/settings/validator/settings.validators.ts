import {
    SettingsThemeMode,
    SettingsUnitSystem,
} from '@prisma/client';
  
import { AppError } from '../../../shared/errors/app-error';
  
const allowedThemeModes = new Set<string>(
    Object.values(SettingsThemeMode),
);
  
const allowedUnitSystems = new Set<string>(
    Object.values(SettingsUnitSystem),
);
  
export function parseOptionalThemeMode(
    value: unknown,
): SettingsThemeMode | undefined {
    if (value === undefined || value === null || value === '') {
      return undefined;
    }
  
    if (typeof value !== 'string') {
      throw new AppError(400, 'themeMode must be a string');
    }
  
    const normalized = value.trim().toUpperCase();
  
    if (!allowedThemeModes.has(normalized)) {
      throw new AppError(400, 'Invalid themeMode');
    }
  
    return normalized as SettingsThemeMode;
}
  
export function parseOptionalUnitSystem(
    value: unknown,
): SettingsUnitSystem | undefined {
    if (value === undefined || value === null || value === '') {
      return undefined;
    }
  
    if (typeof value !== 'string') {
      throw new AppError(400, 'unitSystem must be a string');
    }
  
    const normalized = value.trim().toUpperCase();
  
    if (!allowedUnitSystems.has(normalized)) {
      throw new AppError(400, 'Invalid unitSystem');
    }
  
    return normalized as SettingsUnitSystem;
}
  
export function parseOptionalBoolean(
    value: unknown,
    fieldName: string,
): boolean | undefined {
    if (value === undefined || value === null) {
      return undefined;
    }
  
    if (typeof value !== 'boolean') {
      throw new AppError(400, `${fieldName} must be a boolean`);
    }
  
    return value;
}
  
export function parseOptionalLanguage(value: unknown): string | undefined {
    if (value === undefined || value === null || value === '') {
      return undefined;
    }
  
    if (typeof value !== 'string') {
      throw new AppError(400, 'language must be a string');
    }
  
    const normalized = value.trim().toLowerCase();
  
    if (normalized.length < 2 || normalized.length > 10) {
      throw new AppError(400, 'Invalid language');
    }
  
    return normalized;
}