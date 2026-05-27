import {
    DiagnosticSeverity,
    DiagnosticStatus,
    DocumentType,
    ExpenseCategory,
  } from '@prisma/client';
  
  import { prisma } from '../../prisma';
  import {
    decryptNullableText,
    decryptText,
  } from '../../shared/crypto/encryption';
  
  type AiPriorityLevel = 'CRITICAL' | 'HIGH' | 'MEDIUM' | 'LOW';
  
  type AiPriorityTarget =
    | 'garage'
    | 'diagnostics'
    | 'documents'
    | 'calendar'
    | 'expenses'
    | 'notifications';
  
  interface AiPriorityItem {
    level: AiPriorityLevel;
    title: string;
    description: string;
    target: AiPriorityTarget;
    targetId?: string;
  }
  
  interface AiVehicleContext {
    vehicle: {
      id: string;
      label: string;
      currentOdometer: number;
    } | null;
  
    activeDiagnostics: {
      id: string;
      title: string;
      errorCode: string | null;
      severity: DiagnosticSeverity;
      mileage: number;
      date: Date;
    }[];
  
    expiringDocuments: {
      id: string;
      title: string;
      type: DocumentType;
      expiresAt: Date;
      daysLeft: number;
    }[];
  
    upcomingEvents: {
      id: string;
      title: string;
      type: string;
      eventDate: Date;
      daysLeft: number;
    }[];
  
    expenses: {
      currentMonthTotal: number;
      previousMonthTotal: number;
      currentMonthCount: number;
      fuelTotal: number;
      serviceTotal: number;
      monthDistanceKm: number | null;
    };
  
    unreadNotificationsCount: number;
  
    priorityItems: AiPriorityItem[];
  }
  
  const DAY_MS = 24 * 60 * 60 * 1000;
  
  function startOfDay(date: Date = new Date()): Date {
    const result = new Date(date);
  
    result.setHours(0, 0, 0, 0);
  
    return result;
  }
  
  function startOfMonth(date: Date = new Date()): Date {
    return new Date(date.getFullYear(), date.getMonth(), 1);
  }
  
  function startOfNextMonth(date: Date = new Date()): Date {
    return new Date(date.getFullYear(), date.getMonth() + 1, 1);
  }
  
  function startOfPreviousMonth(date: Date = new Date()): Date {
    return new Date(date.getFullYear(), date.getMonth() - 1, 1);
  }
  
  function addDays(date: Date, days: number): Date {
    const result = new Date(date);
  
    result.setDate(result.getDate() + days);
  
    return result;
  }
  
  function diffInDays(targetDate: Date, fromDate: Date = new Date()): number {
    const target = startOfDay(targetDate).getTime();
    const from = startOfDay(fromDate).getTime();
  
    return Math.ceil((target - from) / DAY_MS);
  }
  
  function formatDate(date: Date): string {
    return date.toLocaleDateString('ru-RU', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
    });
  }
  
  function formatMoney(value: number, currency = 'RUB'): string {
    const rounded = Math.round(value);
  
    if (currency === 'RUB') {
      return `${rounded.toLocaleString('ru-RU')} ₽`;
    }
  
    return `${rounded.toLocaleString('ru-RU')} ${currency}`;
  }
  
  function toNumber(value: unknown): number {
    if (value === null || value === undefined) {
      return 0;
    }
  
    return Number(value);
  }
  
  function safeDecryptText(value: string, fallback = 'Без названия'): string {
    try {
      const decrypted = decryptText(value).trim();
  
      return decrypted.length > 0 ? decrypted : fallback;
    } catch {
      return fallback;
    }
  }
  
  function safeDecryptNullableText(
    value: string | null | undefined,
  ): string | null {
    try {
      return decryptNullableText(value);
    } catch {
      return null;
    }
  }
  
  class AiVehicleContextService {
    async getContext(userId: string): Promise<AiVehicleContext> {
      const today = startOfDay();
      const in30Days = addDays(today, 30);
  
      const monthStart = startOfMonth();
      const nextMonthStart = startOfNextMonth();
      const previousMonthStart = startOfPreviousMonth();
  
      const [
        vehicle,
        activeDiagnosticsRaw,
        expiringDocumentsRaw,
        upcomingEventsRaw,
        currentMonthExpenses,
        previousMonthExpenses,
        fuelExpenses,
        serviceExpenses,
        unreadNotificationsCount,
      ] = await Promise.all([
        this.findMainVehicle(userId),
  
        prisma.diagnosticRecord.findMany({
          where: {
            userId,
            status: DiagnosticStatus.ACTIVE,
          },
          select: {
            id: true,
            title: true,
            errorCode: true,
            severity: true,
            mileage: true,
            date: true,
          },
          orderBy: {
            date: 'desc',
          },
          take: 10,
        }),
  
        prisma.document.findMany({
          where: {
            userId,
            expiresAt: {
              lte: in30Days,
            },
          },
          select: {
            id: true,
            type: true,
            title: true,
            expiresAt: true,
          },
          orderBy: {
            expiresAt: 'asc',
          },
          take: 20,
        }),
  
        prisma.calendarEvent.findMany({
          where: {
            userId,
            eventDate: {
              gte: today,
              lte: in30Days,
            },
          },
          select: {
            id: true,
            title: true,
            type: true,
            eventDate: true,
          },
          orderBy: {
            eventDate: 'asc',
          },
          take: 20,
        }),
  
        prisma.expense.aggregate({
          where: {
            userId,
            expenseDate: {
              gte: monthStart,
              lt: nextMonthStart,
            },
          },
          _sum: {
            amount: true,
            distanceKm: true,
          },
          _count: {
            id: true,
          },
        }),
  
        prisma.expense.aggregate({
          where: {
            userId,
            expenseDate: {
              gte: previousMonthStart,
              lt: monthStart,
            },
          },
          _sum: {
            amount: true,
          },
          _count: {
            id: true,
          },
        }),
  
        prisma.expense.aggregate({
          where: {
            userId,
            category: ExpenseCategory.FUEL,
            expenseDate: {
              gte: monthStart,
              lt: nextMonthStart,
            },
          },
          _sum: {
            amount: true,
          },
        }),
  
        prisma.expense.aggregate({
          where: {
            userId,
            category: ExpenseCategory.SERVICE,
            expenseDate: {
              gte: monthStart,
              lt: nextMonthStart,
            },
          },
          _sum: {
            amount: true,
          },
        }),
  
        prisma.notification.count({
          where: {
            userId,
            isRead: false,
          },
        }),
      ]);
  
      const activeDiagnostics = activeDiagnosticsRaw.map((record) => {
        return {
          id: record.id,
          title: safeDecryptText(record.title, 'Диагностическая запись'),
          errorCode: safeDecryptNullableText(record.errorCode),
          severity: record.severity,
          mileage: record.mileage,
          date: record.date,
        };
      });
  
      const expiringDocuments = expiringDocumentsRaw
        .filter((document) => document.expiresAt !== null)
        .map((document) => {
          return {
            id: document.id,
            title: safeDecryptText(
              document.title,
              this.getDocumentTypeLabel(document.type),
            ),
            type: document.type,
            expiresAt: document.expiresAt!,
            daysLeft: diffInDays(document.expiresAt!, today),
          };
        });
  
      const upcomingEvents = upcomingEventsRaw.map((event) => {
        return {
          id: event.id,
          title: event.title,
          type: event.type,
          eventDate: event.eventDate,
          daysLeft: diffInDays(event.eventDate, today),
        };
      });
  
      const contextWithoutPriorities: Omit<AiVehicleContext, 'priorityItems'> = {
        vehicle,
        activeDiagnostics,
        expiringDocuments,
        upcomingEvents,
        expenses: {
          currentMonthTotal: toNumber(currentMonthExpenses._sum.amount),
          previousMonthTotal: toNumber(previousMonthExpenses._sum.amount),
          currentMonthCount: currentMonthExpenses._count.id,
          fuelTotal: toNumber(fuelExpenses._sum.amount),
          serviceTotal: toNumber(serviceExpenses._sum.amount),
          monthDistanceKm: currentMonthExpenses._sum.distanceKm ?? null,
        },
        unreadNotificationsCount,
      };
  
      return {
        ...contextWithoutPriorities,
        priorityItems: this.buildPriorityItems(contextWithoutPriorities),
      };
    }
  
    async buildImportantNowAnswer(userId: string): Promise<string> {
      const context = await this.getContext(userId);
  
      if (!context.vehicle) {
        return [
          'Сейчас я не нашёл автомобиль в гараже.',
          '',
          'Чтобы я мог анализировать состояние машины, сначала добавьте автомобиль. После этого я смогу учитывать пробег, диагностику, документы, расходы и календарь ТО.',
        ].join('\n');
      }
  
      const lines = [
        `Сводка по автомобилю ${context.vehicle.label}:`,
        '',
      ];
  
      if (context.priorityItems.length === 0) {
        lines.push('Сейчас критичных задач не видно.');
        lines.push('');
        lines.push(
          'Для профилактики рекомендую проверить ближайшее ТО, актуальность документов, давление в шинах и уровень технических жидкостей.',
        );
  
        return lines.join('\n');
      }
  
      lines.push('Что сейчас важно:');
      lines.push('');
  
      for (const item of context.priorityItems.slice(0, 8)) {
        lines.push(
          `• ${this.getPriorityLabel(item.level)}: ${item.title}`,
        );
        lines.push(`  ${item.description}`);
      }
  
      lines.push('');
      lines.push(
        'Рекомендация: начните с пунктов «Критично», затем проверьте документы и ближайшие события календаря.',
      );
  
      return lines.join('\n');
    }
  
    async buildTripCheckAnswer(userId: string): Promise<string> {
      const context = await this.getContext(userId);
  
      const lines = [
        'Перед поездкой рекомендую проверить:',
        '',
        '• уровень масла;',
        '• охлаждающую жидкость;',
        '• тормоза;',
        '• давление в шинах;',
        '• фары и поворотники;',
        '• документы;',
        '• активные ошибки диагностики.',
        '',
      ];
  
      if (!context.vehicle) {
        lines.push(
          'По вашим данным автомобиль пока не добавлен, поэтому персональную проверку сделать не могу.',
        );
  
        return lines.join('\n');
      }
  
      lines.push(`По данным автомобиля ${context.vehicle.label}:`);
  
      const criticalDiagnostics = context.activeDiagnostics.filter((record) => {
        return record.severity === DiagnosticSeverity.CRITICAL;
      });
  
      const expiredDocuments = context.expiringDocuments.filter((document) => {
        return document.daysLeft < 0;
      });
  
      const soonDocuments = context.expiringDocuments.filter((document) => {
        return document.daysLeft >= 0 && document.daysLeft <= 14;
      });
  
      const soonEvents = context.upcomingEvents.filter((event) => {
        return event.daysLeft >= 0 && event.daysLeft <= 7;
      });
  
      if (criticalDiagnostics.length === 0) {
        lines.push('• критичных активных диагностик не найдено;');
      } else {
        lines.push(
          `• есть критичная диагностика: ${criticalDiagnostics
            .map((record) => record.title)
            .join(', ')};`,
        );
      }
  
      if (expiredDocuments.length > 0) {
        lines.push(
          `• есть просроченные документы: ${expiredDocuments
            .map((document) => document.title)
            .join(', ')};`,
        );
      } else if (soonDocuments.length > 0) {
        lines.push(
          `• скоро истекают документы: ${soonDocuments
            .map((document) => document.title)
            .join(', ')};`,
        );
      } else {
        lines.push('• критичных сроков по документам на ближайшие 14 дней нет;');
      }
  
      if (soonEvents.length > 0) {
        lines.push(
          `• ближайшие события календаря: ${soonEvents
            .map((event) => `${event.title} — ${formatDate(event.eventDate)}`)
            .join('; ')};`,
        );
      } else {
        lines.push('• ближайших событий ТО на 7 дней не найдено;');
      }
  
      lines.push('');
      lines.push(
        criticalDiagnostics.length > 0 || expiredDocuments.length > 0
          ? 'Перед дальней поездкой лучше сначала устранить критичные пункты.'
          : 'Серьёзных ограничений по данным приложения не видно, но базовую проверку перед поездкой всё равно лучше сделать.',
      );
  
      return lines.join('\n');
    }
  
    async buildCanDriveAnswer(userId: string): Promise<string> {
      const context = await this.getContext(userId);
  
      if (!context.vehicle) {
        return [
          'Я не могу оценить возможность поездки, потому что автомобиль пока не добавлен в гараж.',
          '',
          'Добавьте автомобиль, диагностику и документы — тогда я смогу дать более полезную оценку.',
        ].join('\n');
      }
  
      const criticalDiagnostics = context.activeDiagnostics.filter((record) => {
        return record.severity === DiagnosticSeverity.CRITICAL;
      });
  
      const expiredDocuments = context.expiringDocuments.filter((document) => {
        return document.daysLeft < 0;
      });
  
      const lines = [
        `По автомобилю ${context.vehicle.label}:`,
        '',
      ];
  
      if (criticalDiagnostics.length === 0 && expiredDocuments.length === 0) {
        lines.push(
          'По данным приложения явных критичных ограничений для поездки не видно.',
        );
        lines.push('');
        lines.push(
          'Но я не могу гарантировать техническую безопасность автомобиля. Перед поездкой всё равно проверьте тормоза, шины, свет, жидкости и отсутствие новых ошибок.',
        );
  
        return lines.join('\n');
      }
  
      lines.push('Есть факторы риска:');
      lines.push('');
  
      for (const record of criticalDiagnostics) {
        lines.push(
          `• Критичная диагностика: ${record.title}${
            record.errorCode ? ` (${record.errorCode})` : ''
          }`,
        );
      }
  
      for (const document of expiredDocuments) {
        lines.push(
          `• Просроченный документ: ${document.title}, срок истёк ${formatDate(
            document.expiresAt,
          )}`,
        );
      }
  
      lines.push('');
      lines.push(
        'Рекомендация: перед поездкой лучше устранить эти пункты. Особенно если проблема связана с двигателем, тормозами, рулевым управлением или электрикой.',
      );
  
      return lines.join('\n');
    }
  
    async buildPriorityPlanAnswer(userId: string): Promise<string> {
      const context = await this.getContext(userId);
  
      if (!context.vehicle) {
        return [
          'Пока я не могу составить план действий: автомобиль не найден в гараже.',
          '',
          'Сначала добавьте автомобиль, затем документы, диагностику и события календаря.',
        ].join('\n');
      }
  
      if (context.priorityItems.length === 0) {
        return [
          `По автомобилю ${context.vehicle.label} сейчас нет критичных задач.`,
          '',
          'План действий:',
          '1. Проверить ближайшее плановое ТО.',
          '2. Обновить пробег при следующем расходе или диагностике.',
          '3. Следить за сроками документов.',
          '4. Периодически проверять диагностику.',
        ].join('\n');
      }
  
      const critical = context.priorityItems.filter((item) => {
        return item.level === 'CRITICAL';
      });
  
      const high = context.priorityItems.filter((item) => {
        return item.level === 'HIGH';
      });
  
      const medium = context.priorityItems.filter((item) => {
        return item.level === 'MEDIUM';
      });
  
      const lines = [
        `План действий по автомобилю ${context.vehicle.label}:`,
        '',
      ];
  
      let index = 1;
  
      for (const item of critical) {
        lines.push(`${index}. Срочно: ${item.title}`);
        lines.push(`   ${item.description}`);
        index++;
      }
  
      for (const item of high) {
        lines.push(`${index}. Важно: ${item.title}`);
        lines.push(`   ${item.description}`);
        index++;
      }
  
      for (const item of medium.slice(0, 4)) {
        lines.push(`${index}. Планово: ${item.title}`);
        lines.push(`   ${item.description}`);
        index++;
      }
  
      lines.push('');
      lines.push(
        'Я отсортировал пункты по риску: сначала безопасность и документы, потом календарь и расходы.',
      );
  
      return lines.join('\n');
    }
  
    private buildPriorityItems(
      context: Omit<AiVehicleContext, 'priorityItems'>,
    ): AiPriorityItem[] {
      const items: AiPriorityItem[] = [];
  
      if (!context.vehicle) {
        items.push({
          level: 'HIGH',
          title: 'Автомобиль не добавлен',
          description:
            'Без автомобиля я не могу связать расходы, документы, диагностику и календарь.',
          target: 'garage',
        });
  
        return items;
      }
  
      for (const record of context.activeDiagnostics) {
        if (record.severity === DiagnosticSeverity.CRITICAL) {
          items.push({
            level: 'CRITICAL',
            title: record.errorCode
              ? `Критичная диагностика ${record.errorCode}`
              : 'Критичная диагностика',
            description: record.title,
            target: 'diagnostics',
            targetId: record.id,
          });
        }
  
        if (record.severity === DiagnosticSeverity.WARNING) {
          items.push({
            level: 'HIGH',
            title: 'Активное предупреждение диагностики',
            description: record.title,
            target: 'diagnostics',
            targetId: record.id,
          });
        }
      }
  
      for (const document of context.expiringDocuments) {
        if (document.daysLeft < 0) {
          items.push({
            level: 'CRITICAL',
            title: `Документ просрочен: ${document.title}`,
            description: `Срок истёк ${formatDate(document.expiresAt)}.`,
            target: 'documents',
            targetId: document.id,
          });
        } else if (document.daysLeft <= 14) {
          items.push({
            level: 'HIGH',
            title: `Скоро истекает документ: ${document.title}`,
            description: `Осталось ${document.daysLeft} дн., срок ${formatDate(
              document.expiresAt,
            )}.`,
            target: 'documents',
            targetId: document.id,
          });
        } else {
          items.push({
            level: 'MEDIUM',
            title: `Документ истекает: ${document.title}`,
            description: `Срок ${formatDate(document.expiresAt)}.`,
            target: 'documents',
            targetId: document.id,
          });
        }
      }
  
      for (const event of context.upcomingEvents) {
        if (event.daysLeft <= 3) {
          items.push({
            level: 'HIGH',
            title: `Скоро событие: ${event.title}`,
            description:
              event.daysLeft === 0
                ? 'Событие запланировано на сегодня.'
                : `До события ${event.daysLeft} дн.`,
            target: 'calendar',
            targetId: event.id,
          });
        } else if (event.daysLeft <= 7) {
          items.push({
            level: 'MEDIUM',
            title: `Ближайшее событие: ${event.title}`,
            description: `Дата: ${formatDate(event.eventDate)}.`,
            target: 'calendar',
            targetId: event.id,
          });
        }
      }
  
      if (
        context.expenses.previousMonthTotal > 0 &&
        context.expenses.currentMonthTotal >
          context.expenses.previousMonthTotal * 1.3
      ) {
        items.push({
          level: 'MEDIUM',
          title: 'Расходы выше прошлого месяца',
          description: `Текущий месяц: ${formatMoney(
            context.expenses.currentMonthTotal,
          )}, прошлый: ${formatMoney(context.expenses.previousMonthTotal)}.`,
          target: 'expenses',
        });
      }
  
      if (context.unreadNotificationsCount > 0) {
        items.push({
          level: 'LOW',
          title: 'Есть непрочитанные уведомления',
          description: `Непрочитанных уведомлений: ${context.unreadNotificationsCount}.`,
          target: 'notifications',
        });
      }
  
      return this.sortPriorityItems(items);
    }
  
    private sortPriorityItems(items: AiPriorityItem[]): AiPriorityItem[] {
      const weight: Record<AiPriorityLevel, number> = {
        CRITICAL: 0,
        HIGH: 1,
        MEDIUM: 2,
        LOW: 3,
      };
  
      return [...items].sort((a, b) => {
        return weight[a.level] - weight[b.level];
      });
    }
  
    private async findMainVehicle(userId: string): Promise<{
      id: string;
      label: string;
      currentOdometer: number;
    } | null> {
      const primaryVehicle = await prisma.vehicle.findFirst({
        where: {
          userId,
          isPrimary: true,
        },
        select: {
          id: true,
          brand: true,
          model: true,
          year: true,
          currentOdometer: true,
        },
        orderBy: {
          createdAt: 'desc',
        },
      });
  
      const vehicle =
        primaryVehicle ??
        (await prisma.vehicle.findFirst({
          where: {
            userId,
          },
          select: {
            id: true,
            brand: true,
            model: true,
            year: true,
            currentOdometer: true,
          },
          orderBy: {
            createdAt: 'desc',
          },
        }));
  
      if (!vehicle) {
        return null;
      }
  
      return {
        id: vehicle.id,
        label: [vehicle.brand, vehicle.model, vehicle.year]
          .filter(Boolean)
          .join(' '),
        currentOdometer: vehicle.currentOdometer,
      };
    }
  
    private getPriorityLabel(level: AiPriorityLevel): string {
      switch (level) {
        case 'CRITICAL':
          return 'Критично';
        case 'HIGH':
          return 'Важно';
        case 'MEDIUM':
          return 'Планово';
        case 'LOW':
        default:
          return 'Информация';
      }
    }
  
    private getDocumentTypeLabel(type: DocumentType): string {
      switch (type) {
        case DocumentType.REGISTRATION_CERTIFICATE:
          return 'СТС';
        case DocumentType.VEHICLE_PASSPORT:
          return 'ПТС';
        case DocumentType.OSAGO:
          return 'ОСАГО';
        case DocumentType.CASCO:
          return 'КАСКО';
        case DocumentType.DRIVER_LICENSE:
          return 'Права';
        case DocumentType.POWER_OF_ATTORNEY:
          return 'Доверенность';
        case DocumentType.PURCHASE_CONTRACT:
          return 'Договор купли-продажи';
        case DocumentType.LEASE_AGREEMENT:
          return 'Договор аренды';
        case DocumentType.OTHER:
        default:
          return 'Документ';
      }
    }
  }
  
  export const aiVehicleContextService = new AiVehicleContextService();