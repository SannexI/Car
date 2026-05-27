import {
  NotificationPriority,
  NotificationSource,
  NotificationType,
  PushDevicePlatform,
} from '@prisma/client';

export interface NotificationDto {
  id: string;
  type: NotificationType;
  priority: NotificationPriority;
  source: NotificationSource;
  title: string;
  message: string;
  target: string | null;
  targetId: string | null;
  eventKey: string | null;
  isRead: boolean;
  readAt: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface NotificationListDto {
  notifications: NotificationDto[];
  unreadCount: number;
}

export interface NotificationUnreadCountDto {
  unreadCount: number;
}

export interface CreateInternalNotificationDto {
  userId: string;
  type?: NotificationType;
  priority?: NotificationPriority;
  source?: NotificationSource;
  title: string;
  message: string;
  target?: string | null;
  targetId?: string | null;
  eventKey?: string | null;

  /**
   * В БД не сохраняется. Используется только в момент создания уведомления.
   */
  sendPush?: boolean;

  /**
   * В БД не сохраняется. Push должен быть безопасным, без VIN/номеров/сумм/кодов.
   */
  pushTitle?: string | null;
  pushBody?: string | null;
}

export interface GetNotificationsQueryDto {
  unreadOnly?: boolean;
  limit?: number;
}

export interface PushDeviceDto {
  id: string;
  platform: PushDevicePlatform;
  fcmToken: string;
  deviceName: string | null;
  isActive: boolean;
  lastUsedAt: string;
  createdAt: string;
  updatedAt: string;
}

export interface RegisterPushDeviceDto {
  platform: PushDevicePlatform;
  fcmToken: string;
  deviceName?: string | null;
}
