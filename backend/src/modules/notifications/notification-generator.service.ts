import { NotificationType } from '@prisma/client';

import { prisma } from '../../prisma';
import { notificationsService } from './notifications.service';

function formatDayKey(date: Date): string {
  return date.toISOString().slice(0, 10);
}

class NotificationGeneratorService {
  private async getNotificationSettings(userId: string) {
    return prisma.userSettings.findUnique({
      where: {
        userId,
      },
      select: {
        notificationsEnabled: true,
        serviceRemindersEnabled: true,
        diagnosticsAlertsEnabled: true,
        aiAssistantEnabled: true,
      },
    });
  }

  private async isNotificationsEnabled(userId: string): Promise<boolean> {
    const settings = await this.getNotificationSettings(userId);

    return settings?.notificationsEnabled !== false;
  }

  async notifyDocumentExpiring(params: {
    userId: string;
    documentId: string;
    documentTitle: string;
    expiresAt: Date;
    daysLeft: number;
  }) {
    const notificationsEnabled = await this.isNotificationsEnabled(
      params.userId,
    );

    if (!notificationsEnabled) {
      return null;
    }

    const dayKey = formatDayKey(params.expiresAt);
    const isExpired = params.daysLeft <= 0;

    return notificationsService.createInternalNotification({
      userId: params.userId,
      type: NotificationType.DOCUMENT,
      priority: isExpired || params.daysLeft <= 1 ? 'HIGH' : 'NORMAL',
      source: 'DOCUMENTS',
      title: isExpired ? 'Документ просрочен' : 'Истекает срок документа',
      message: isExpired
        ? `Документ «${params.documentTitle}» просрочен`
        : `Документ «${params.documentTitle}» истекает через ${params.daysLeft} дн.`,
      target: 'documents',
      targetId: params.documentId,
      eventKey: isExpired
        ? `DOCUMENT_EXPIRED:${params.documentId}:${dayKey}`
        : `DOCUMENT_EXPIRING:${params.documentId}:${dayKey}`,
      pushTitle: 'Новое уведомление',
      pushBody: 'Откройте приложение, чтобы посмотреть подробности',
    });
  }

  async notifyServiceReminder(params: {
    userId: string;
    calendarEventId: string;
    title: string;
    eventDate: Date;
    daysLeft: number;
  }) {
    const settings = await this.getNotificationSettings(params.userId);

    if (settings?.notificationsEnabled === false) {
      return null;
    }

    if (settings?.serviceRemindersEnabled === false) {
      return null;
    }

    const dayKey = formatDayKey(params.eventDate);

    return notificationsService.createInternalNotification({
      userId: params.userId,
      type: NotificationType.SERVICE,
      priority: params.daysLeft <= 1 ? 'HIGH' : 'NORMAL',
      source: 'CALENDAR',
      title: 'Напоминание о ТО',
      message:
        params.daysLeft <= 0
          ? `Событие «${params.title}» запланировано на сегодня`
          : `Событие «${params.title}» через ${params.daysLeft} дн.`,
      target: 'calendar',
      targetId: params.calendarEventId,
      eventKey: `SERVICE_REMINDER:${params.calendarEventId}:${dayKey}`,
      pushTitle: 'Напоминание по автомобилю',
      pushBody: 'Проверьте важное событие в приложении',
    });
  }

  async notifyDiagnosticCritical(params: {
    userId: string;
    diagnosticRecordId: string;
    title: string;
  }) {
    const settings = await this.getNotificationSettings(params.userId);

    if (settings?.notificationsEnabled === false) {
      return null;
    }

    if (settings?.diagnosticsAlertsEnabled === false) {
      return null;
    }

    return notificationsService.createInternalNotification({
      userId: params.userId,
      type: NotificationType.DIAGNOSTIC,
      priority: 'CRITICAL',
      source: 'DIAGNOSTICS',
      title: 'Критичная диагностика',
      message: `Обнаружена критичная запись диагностики: «${params.title}»`,
      target: 'diagnostics',
      targetId: params.diagnosticRecordId,
      eventKey: `DIAGNOSTIC_CRITICAL:${params.diagnosticRecordId}`,
      pushTitle: 'Новое важное уведомление',
      pushBody: 'Откройте приложение, чтобы посмотреть подробности',
    });
  }

  async notifyExpenseCreated(params: {
    userId: string;
    expenseId: string;
    title: string;
    amount: number | string;
  }) {
    const notificationsEnabled = await this.isNotificationsEnabled(
      params.userId,
    );

    if (!notificationsEnabled) {
      return null;
    }

    return notificationsService.createInternalNotification({
      userId: params.userId,
      type: NotificationType.EXPENSE,
      priority: 'LOW',
      source: 'EXPENSES',
      title: 'Добавлен расход',
      message: `Добавлен расход «${params.title}» на сумму ${params.amount} ₽`,
      target: 'expenses',
      targetId: params.expenseId,
      eventKey: `EXPENSE_CREATED:${params.expenseId}`,
      sendPush: false,
    });
  }

  async notifyAiMessage(params: {
    userId: string;
    messageId: string;
  }) {
    const settings = await this.getNotificationSettings(params.userId);

    if (settings?.notificationsEnabled === false) {
      return null;
    }

    if (settings?.aiAssistantEnabled === false) {
      return null;
    }

    return notificationsService.createInternalNotification({
      userId: params.userId,
      type: NotificationType.AI,
      priority: 'NORMAL',
      source: 'AI',
      title: 'Сообщение от AI-помощника',
      message: 'Виртуальный помощник подготовил новое сообщение',
      target: 'ai',
      targetId: params.messageId,
      eventKey: `AI_MESSAGE:${params.messageId}`,
      pushTitle: 'Новое сообщение',
      pushBody: 'Откройте приложение, чтобы посмотреть подробности',
    });
  }
}

export const notificationGeneratorService =
  new NotificationGeneratorService();