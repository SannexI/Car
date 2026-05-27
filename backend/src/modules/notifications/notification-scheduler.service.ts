import cron, { ScheduledTask } from 'node-cron';
import {
  DiagnosticSeverity,
  DiagnosticStatus,
} from '@prisma/client';

import { prisma } from '../../prisma';
import { notificationGeneratorService } from './notification-generator.service';

const DAY_MS = 24 * 60 * 60 * 1000;

function startOfDay(date: Date = new Date()): Date {
  const result = new Date(date);

  result.setHours(0, 0, 0, 0);

  return result;
}

function addDays(date: Date, days: number): Date {
  const result = new Date(date);

  result.setDate(result.getDate() + days);

  return result;
}

function diffInDays(targetDate: Date, fromDate: Date): number {
  const target = startOfDay(targetDate).getTime();
  const from = startOfDay(fromDate).getTime();

  return Math.ceil((target - from) / DAY_MS);
}

class NotificationSchedulerService {
  private task: ScheduledTask | null = null;
  private isRunning = false;

  start(): void {
    if (process.env.NOTIFICATION_SCHEDULER_ENABLED === 'false') {
      console.log('[notification-scheduler] disabled');

      return;
    }

    if (this.task) {
      return;
    }

    this.task = cron.schedule('0 3 * * *', () => {
      void this.runDailyChecks();
    });

    console.log('[notification-scheduler] started: every day at 03:00');

    if (process.env.NOTIFICATION_SCHEDULER_RUN_ON_START !== 'false') {
      setTimeout(() => {
        void this.runDailyChecks();
      }, 1500);
    }
  }

  stop(): void {
    if (!this.task) {
      return;
    }

    this.task.stop();
    this.task = null;

    console.log('[notification-scheduler] stopped');
  }

  async runDailyChecks(): Promise<void> {
    if (this.isRunning) {
      console.log('[notification-scheduler] skipped: already running');

      return;
    }

    this.isRunning = true;

    try {
      console.log('[notification-scheduler] daily checks started');

      const result = {
        documents: await this.checkExpiringDocuments(),
        calendarEvents: await this.checkUpcomingCalendarEvents(),
        diagnostics: await this.checkCriticalDiagnostics(),
      };

      console.log('[notification-scheduler] daily checks finished', result);
    } catch (error) {
      console.error('[notification-scheduler] daily checks failed', error);
    } finally {
      this.isRunning = false;
    }
  }

  private async checkExpiringDocuments(): Promise<number> {
    const today = startOfDay();
    const fromDate = addDays(today, -30);
    const toDate = addDays(today, 30);

    const documents = await prisma.document.findMany({
      where: {
        expiresAt: {
          gte: fromDate,
          lte: toDate,
        },
      },
      select: {
        id: true,
        userId: true,
        title: true,
        expiresAt: true,
        user: {
          select: {
            userSettings: {
              select: {
                notificationsEnabled: true,
              },
            },
          },
        },
      },
      orderBy: {
        expiresAt: 'asc',
      },
      take: 500,
    });

    let createdCount = 0;

    for (const document of documents) {
      if (!document.expiresAt) {
        continue;
      }

      if (document.user.userSettings?.notificationsEnabled === false) {
        continue;
      }

      const daysLeft = diffInDays(document.expiresAt, today);

      await notificationGeneratorService.notifyDocumentExpiring({
        userId: document.userId,
        documentId: document.id,
        documentTitle: document.title,
        expiresAt: document.expiresAt,
        daysLeft,
      });

      createdCount += 1;
    }

    return createdCount;
  }

  private async checkUpcomingCalendarEvents(): Promise<number> {
    const today = startOfDay();
    const toDate = addDays(today, 14);

    const events = await prisma.calendarEvent.findMany({
      where: {
        eventDate: {
          gte: today,
          lte: toDate,
        },
      },
      select: {
        id: true,
        userId: true,
        title: true,
        eventDate: true,
        user: {
          select: {
            userSettings: {
              select: {
                notificationsEnabled: true,
                serviceRemindersEnabled: true,
              },
            },
          },
        },
      },
      orderBy: {
        eventDate: 'asc',
      },
      take: 500,
    });

    let createdCount = 0;

    for (const event of events) {
      const settings = event.user.userSettings;

      if (settings?.notificationsEnabled === false) {
        continue;
      }

      if (settings?.serviceRemindersEnabled === false) {
        continue;
      }

      const daysLeft = diffInDays(event.eventDate, today);

      await notificationGeneratorService.notifyServiceReminder({
        userId: event.userId,
        calendarEventId: event.id,
        title: event.title,
        eventDate: event.eventDate,
        daysLeft,
      });

      createdCount += 1;
    }

    return createdCount;
  }

  private async checkCriticalDiagnostics(): Promise<number> {
    const records = await prisma.diagnosticRecord.findMany({
      where: {
        severity: DiagnosticSeverity.CRITICAL,
        status: DiagnosticStatus.ACTIVE,
      },
      select: {
        id: true,
        userId: true,
        title: true,
        user: {
          select: {
            userSettings: {
              select: {
                notificationsEnabled: true,
                diagnosticsAlertsEnabled: true,
              },
            },
          },
        },
      },
      orderBy: {
        date: 'desc',
      },
      take: 500,
    });

    let createdCount = 0;

    for (const record of records) {
      const settings = record.user.userSettings;

      if (settings?.notificationsEnabled === false) {
        continue;
      }

      if (settings?.diagnosticsAlertsEnabled === false) {
        continue;
      }

      await notificationGeneratorService.notifyDiagnosticCritical({
        userId: record.userId,
        diagnosticRecordId: record.id,
        title: record.title,
      });

      createdCount += 1;
    }

    return createdCount;
  }
}

export const notificationSchedulerService =
  new NotificationSchedulerService();