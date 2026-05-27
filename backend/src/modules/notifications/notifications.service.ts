import { Prisma } from '@prisma/client';

import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import {
  CreateInternalNotificationDto,
  GetNotificationsQueryDto,
  NotificationDto,
  NotificationListDto,
  NotificationUnreadCountDto,
} from './dto/notification.dto';

import {
  notificationSelect,
  toNotificationDto,
} from './mapper/notification.mapper';

import { pushNotificationsService } from './push-notifications.service';

import {
  validateCreateInternalNotificationDto,
} from './validator/notification.validators';

class NotificationsService {
  async getNotifications(
    userId: string,
    query: GetNotificationsQueryDto,
  ): Promise<NotificationListDto> {
    const where: Prisma.NotificationWhereInput = {
      userId,
    };

    if (query.unreadOnly === true) {
      where.isRead = false;
    }

    const [notifications, unreadCount] = await Promise.all([
      prisma.notification.findMany({
        where,
        select: notificationSelect,
        orderBy: {
          createdAt: 'desc',
        },
        take: query.limit ?? 50,
      }),
      prisma.notification.count({
        where: {
          userId,
          isRead: false,
        },
      }),
    ]);

    return {
      notifications: notifications.map(toNotificationDto),
      unreadCount,
    };
  }

  async getUnreadCount(userId: string): Promise<NotificationUnreadCountDto> {
    const unreadCount = await prisma.notification.count({
      where: {
        userId,
        isRead: false,
      },
    });

    return {
      unreadCount,
    };
  }

  async markNotificationAsRead(
    userId: string,
    notificationId: string,
  ): Promise<NotificationDto> {
    const notification = await prisma.notification.findFirst({
      where: {
        id: notificationId,
        userId,
      },
      select: notificationSelect,
    });

    if (!notification) {
      throw new AppError(404, 'Уведомление не найдено');
    }

    if (notification.isRead) {
      return toNotificationDto(notification);
    }

    const updatedNotification = await prisma.notification.update({
      where: {
        id: notification.id,
      },
      data: {
        isRead: true,
        readAt: new Date(),
      },
      select: notificationSelect,
    });

    return toNotificationDto(updatedNotification);
  }

  async markAllNotificationsAsRead(
    userId: string,
  ): Promise<NotificationUnreadCountDto> {
    await prisma.notification.updateMany({
      where: {
        userId,
        isRead: false,
      },
      data: {
        isRead: true,
        readAt: new Date(),
      },
    });

    return {
      unreadCount: 0,
    };
  }

  async deleteNotification(
    userId: string,
    notificationId: string,
  ): Promise<void> {
    const notification = await prisma.notification.findFirst({
      where: {
        id: notificationId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!notification) {
      throw new AppError(404, 'Уведомление не найдено');
    }

    await prisma.notification.delete({
      where: {
        id: notification.id,
      },
    });
  }

  async createInternalNotification(
    dto: CreateInternalNotificationDto,
  ): Promise<NotificationDto> {
    const validatedDto = validateCreateInternalNotificationDto(dto);
  
    if (validatedDto.eventKey) {
      const existingNotification = await prisma.notification.findFirst({
        where: {
          userId: validatedDto.userId,
          eventKey: validatedDto.eventKey,
        },
        select: notificationSelect,
      });
  
      if (existingNotification) {
        return toNotificationDto(existingNotification);
      }
    }
  
    try {
      const notification = await prisma.notification.create({
        data: {
          userId: validatedDto.userId,
          type: validatedDto.type,
          priority: validatedDto.priority,
          source: validatedDto.source,
          title: validatedDto.title,
          message: validatedDto.message,
          target: validatedDto.target,
          targetId: validatedDto.targetId,
          eventKey: validatedDto.eventKey,
        },
        select: notificationSelect,
      });
  
      if (validatedDto.sendPush !== false) {
        void pushNotificationsService
          .sendSafePushToUser({
            userId: validatedDto.userId,
            title: validatedDto.pushTitle,
            body: validatedDto.pushBody,
            target: validatedDto.target,
            targetId: validatedDto.targetId,
          })
          .catch((error) => {
            console.error('[push:error]', error);
          });
      }
  
      return toNotificationDto(notification);
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002' &&
        validatedDto.eventKey
      ) {
        const existingNotification = await prisma.notification.findFirst({
          where: {
            userId: validatedDto.userId,
            eventKey: validatedDto.eventKey,
          },
          select: notificationSelect,
        });
  
        if (existingNotification) {
          return toNotificationDto(existingNotification);
        }
      }
  
      throw error;
    }
  }

  private async findExistingByEventKey(
    userId: string,
    eventKey: string | null | undefined,
  ): Promise<NotificationDto | null> {
    if (!eventKey) {
      return null;
    }

    const notification = await prisma.notification.findFirst({
      where: {
        userId,
        eventKey,
      },
      select: notificationSelect,
    });

    return notification ? toNotificationDto(notification) : null;
  }
}

function isUniqueConstraintError(error: unknown): boolean {
  return (
    error instanceof Prisma.PrismaClientKnownRequestError &&
    error.code === 'P2002'
  );
}

export const notificationsService = new NotificationsService();
