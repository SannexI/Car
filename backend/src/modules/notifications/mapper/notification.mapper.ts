import { Prisma } from '@prisma/client';

import {
  NotificationDto,
  PushDeviceDto,
} from '../dto/notification.dto';

export const notificationSelect = {
  id: true,
  type: true,
  priority: true,
  source: true,
  title: true,
  message: true,
  target: true,
  targetId: true,
  eventKey: true,
  isRead: true,
  readAt: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.NotificationSelect;

export type NotificationSelected = Prisma.NotificationGetPayload<{
  select: typeof notificationSelect;
}>;

export function toNotificationDto(
  notification: NotificationSelected,
): NotificationDto {
  return {
    id: notification.id,
    type: notification.type,
    priority: notification.priority,
    source: notification.source,
    title: notification.title,
    message: notification.message,
    target: notification.target,
    targetId: notification.targetId,
    eventKey: notification.eventKey,
    isRead: notification.isRead,
    readAt: notification.readAt ? notification.readAt.toISOString() : null,
    createdAt: notification.createdAt.toISOString(),
    updatedAt: notification.updatedAt.toISOString(),
  };
}

export const pushDeviceSelect = {
  id: true,
  platform: true,
  fcmToken: true,
  deviceName: true,
  isActive: true,
  lastUsedAt: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.PushDeviceSelect;

export type PushDeviceSelected = Prisma.PushDeviceGetPayload<{
  select: typeof pushDeviceSelect;
}>;

export function toPushDeviceDto(device: PushDeviceSelected): PushDeviceDto {
  return {
    id: device.id,
    platform: device.platform,
    fcmToken: device.fcmToken,
    deviceName: device.deviceName,
    isActive: device.isActive,
    lastUsedAt: device.lastUsedAt.toISOString(),
    createdAt: device.createdAt.toISOString(),
    updatedAt: device.updatedAt.toISOString(),
  };
}
