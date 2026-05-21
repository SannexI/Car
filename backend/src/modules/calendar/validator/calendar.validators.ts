import { AppError } from "../../../shared/errors/app-error";

export function validateCalendarTitle(value: unknown) : asserts value is string {
    if (typeof value != 'string' || value.trim().length < 2) {
        throw new AppError(400, 'Заголовок должен содержать не менее 2 символов');
    }

    if (value.trim().length > 120) {
        throw new AppError(400, 'Заголовок слишком длинный');
    }
}

export function validateOptionalCalendarDescription(value : unknown) : void {
    if (value == undefined || value == null) return;

    if (typeof value !== 'string') {
        throw new AppError(400, 'Описание должно быть текстовым');
    }
    if (value.trim().length > 500) {
        throw new AppError(400, 'Описание слишком длинное');
    }
}

export function validateOptionalCalendarType (value : unknown) : void {
    if (value == undefined || value == null) return;

    if (typeof value !== 'string' || value.trim().length === 0) {
        throw new AppError(400, 'Тип ивента должен быть текстовым');
    }

    if (value.trim().length > 50) {
        throw new AppError(400, 'Тип ивента слишком длинный');
    }
}

export function validateOptionalColorHex(value: unknown): void {
    if (value === undefined || value === null || value === '') return;
  
    if (typeof value !== 'string') {
      throw new AppError(400, 'Color must be a string');
    }
  
    if (!/^#[0-9a-fA-F]{6}$/.test(value.trim())) {
      throw new AppError(400, 'Color must be a valid HEX value');
    }
}

export function parseRequiredDate(
    value: unknown,
    fieldName: string,
): Date {
    if (typeof value !== 'string' || value.trim().length === 0) {
        throw new AppError(400, `${fieldName} требуется`);
    }

    const date = new Date(value);

    if(Number.isNaN(date.getTime())) {
        throw new AppError(400, `${fieldName} должно быть правильного формата дата`)
    }

    return date;
}

export function parseOptionalDate(
    value: unknown, 
    fieldName : string,
) : Date | undefined {
    if(value === null || value === undefined || value === '') {
        return undefined;
    }

    if (typeof value !== 'string') {
        throw new AppError(400, `${fieldName} должно быть правильного формата дата`);
    }

    const date = new Date(value);

    if (Number.isNaN(date.getTime())) {
        throw new AppError(400, `${fieldName} должно быть правильного формата дата`);
    }
    return date;
}