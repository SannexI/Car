import {
  NotificationPriority,
  NotificationSource,
  NotificationType,
  PushDevicePlatform,
} from '@prisma/client';

import { AppError } from '../../../shared/errors/app-error';

import {
  CreateInternalNotificationDto,
  GetNotificationsQueryDto,
  RegisterPushDeviceDto,
} from '../dto/notification.dto';

const allowedTargets = new Set([
  'garage',
  'expenses',
  'calendar',
  'documents',
  'diagnostics',
  'settings',
  'ai',
  'system',
]);

const allowedTypes = new Set<NotificationType>(Object.values(NotificationType));
const allowedPriorities = new Set<NotificationPriority>(
  Object.values(NotificationPriority),
);
const allowedSources = new Set<NotificationSource>(
  Object.values(NotificationSource),
);
const allowedPlatforms = new Set<PushDevicePlatform>(
  Object.values(PushDevicePlatform),
);

export function getNotificationId(value: unknown): string {
  return normalizeRequiredString(
    value,
    'Некорректный идентификатор уведомления',
  );
}

export function parseGetNotificationsQuery(
  query: Record<string, unknown>,
): GetNotificationsQueryDto {
  return {
    unreadOnly: parseBoolean(query.unreadOnly),
    limit: parseLimit(query.limit),
  };
}

export function validateCreateInternalNotificationDto(
  dto: CreateInternalNotificationDto,
): CreateInternalNotificationDto {
  const userId = normalizeRequiredString(
    dto.userId,
    'Не указан пользователь для уведомления',
  );

  const title = normalizeRequiredString(
    dto.title,
    'Не указан заголовок уведомления',
  );

  const message = normalizeRequiredString(
    dto.message,
    'Не указан текст уведомления',
  );

  const type = dto.type ?? NotificationType.SYSTEM;
  const priority = dto.priority ?? NotificationPriority.NORMAL;
  const source = dto.source ?? NotificationSource.SYSTEM;
  const target = normalizeOptionalString(dto.target);
  const targetId = normalizeOptionalString(dto.targetId);
  const eventKey = normalizeOptionalString(dto.eventKey);

  if (!allowedTypes.has(type)) {
    throw new AppError(400, 'Некорректный тип уведомления');
  }

  if (!allowedPriorities.has(priority)) {
    throw new AppError(400, 'Некорректный приоритет уведомления');
  }

  if (!allowedSources.has(source)) {
    throw new AppError(400, 'Некорректный источник уведомления');
  }

  if (target && !allowedTargets.has(target)) {
    throw new AppError(400, 'Некорректная цель уведомления');
  }

  return {
    userId,
    type,
    priority,
    source,
    title: limitString(title, 120),
    message: limitString(message, 1000),
    target,
    targetId,
    eventKey,
    sendPush: dto.sendPush ?? true,
    pushTitle: normalizeOptionalString(dto.pushTitle),
    pushBody: normalizeOptionalString(dto.pushBody),
  };
}

export function validateRegisterPushDeviceDto(
  dto: RegisterPushDeviceDto,
): RegisterPushDeviceDto {
  const platform = dto.platform;
  const fcmToken = normalizeRequiredString(
    dto.fcmToken,
    'Не указан FCM token устройства',
  );
  const deviceName = normalizeOptionalString(dto.deviceName);

  if (!allowedPlatforms.has(platform)) {
    throw new AppError(400, 'Некорректная платформа устройства');
  }

  return {
    platform,
    fcmToken,
    deviceName: deviceName ? limitString(deviceName, 120) : null,
  };
}

export function getFcmToken(value: unknown): string {
  return normalizeRequiredString(value, 'Не указан FCM token устройства');
}

function normalizeRequiredString(value: unknown, message: string): string {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new AppError(400, message);
  }

  return value.trim();
}

function normalizeOptionalString(value: unknown): string | null {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    return null;
  }

  const normalized = value.trim();

  return normalized.length > 0 ? normalized : null;
}

function limitString(value: string, maxLength: number): string {
  return value.length > maxLength ? value.slice(0, maxLength) : value;
}

function parseBoolean(value: unknown): boolean | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }

  if (typeof value === 'boolean') {
    return value;
  }

  if (typeof value !== 'string') {
    return undefined;
  }

  const normalized = value.trim().toLowerCase();

  if (normalized === 'true' || normalized === '1') {
    return true;
  }

  if (normalized === 'false' || normalized === '0') {
    return false;
  }

  return undefined;
}

function parseLimit(value: unknown): number | undefined {
  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  const parsed = Number(value);

  if (!Number.isFinite(parsed)) {
    return undefined;
  }

  const rounded = Math.floor(parsed);

  if (rounded <= 0) {
    return undefined;
  }

  return Math.min(rounded, 100);
}
