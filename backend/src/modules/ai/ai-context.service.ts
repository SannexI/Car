import {
    DiagnosticSeverity,
    DiagnosticStatus,
    DocumentType,
    ExpenseCategory,
  } from '@prisma/client';

  import {
    decryptNullableText,
    decryptText,
  } from '../../shared/crypto/encryption';
  
  import { prisma } from '../../prisma';
  import { aiVehicleContextService } from './ai-vehicle-context.service';
  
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
  
  function formatMonthLabel(date: Date = new Date()): string {
    return date.toLocaleDateString('ru-RU', {
      month: 'long',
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
  
  function toNumber(value: unknown): number {
    if (value === null || value === undefined) {
      return 0;
    }
  
    return Number(value);
  }
  
  class AiContextService {
    async buildMaintenanceAnswer(userId: string): Promise<string> {
      const today = startOfDay();
      const toDate = addDays(today, 30);
  
      const events = await prisma.calendarEvent.findMany({
        where: {
          userId,
          eventDate: {
            gte: today,
            lte: toDate,
          },
        },
        select: {
          id: true,
          title: true,
          description: true,
          type: true,
          eventDate: true,
          vehicle: {
            select: {
              brand: true,
              model: true,
              year: true,
            },
          },
        },
        orderBy: {
          eventDate: 'asc',
        },
        take: 7,
      });
  
      const serviceEvents = events.filter((event) => {
        const text = `${event.title} ${event.description ?? ''} ${event.type}`
          .toLowerCase()
          .replace(/ё/g, 'е')
  
        return (
          text.includes('то') ||
          text.includes('обслуж') ||
          text.includes('масло') ||
          text.includes('сервис') ||
          text.includes('ремонт') ||
          text.includes('провер')
        );
      });
  
      const targetEvents = serviceEvents.length > 0 ? serviceEvents : events;
  
      if (targetEvents.length === 0) {
        return [
          'По календарю ТО на ближайшие 30 дней событий не найдено.',
          '',
          'Рекомендую добавить плановое ТО в календарь: например, замену масла, проверку тормозов, шин и технических жидкостей.',
          '',
          'Можно написать мне команду:',
          '• запланируй ТО завтра',
        ].join('\n');
      }
  
      const lines = [
        'По календарю на ближайшие 30 дней нашёл такие события:',
        '',
      ];
  
      for (const event of targetEvents) {
        const daysLeft = diffInDays(event.eventDate, today);
        const vehicleLabel = event.vehicle
          ? ` — ${event.vehicle.brand} ${event.vehicle.model}`
          : '';
  
        lines.push(
          `• ${event.title}${vehicleLabel}: ${formatDate(event.eventDate)} ${
            daysLeft === 0
              ? '(сегодня)'
              : daysLeft === 1
                ? '(завтра)'
                : `(через ${daysLeft} дн.)`
          }`,
        );
  
        if (event.description) {
          lines.push(`  ${event.description}`);
        }
      }
  
      lines.push('');
      lines.push(
        'Если это плановое ТО, лучше заранее проверить масло, фильтры, тормозную жидкость, шины и наличие активных ошибок диагностики.',
      );
  
      return lines.join('\n');
    }

    async buildImportantNowAnswer(userId: string): Promise<string> {
      return aiVehicleContextService.buildImportantNowAnswer(userId);
    }
    
    async buildTripCheckAnswer(userId: string): Promise<string> {
      return aiVehicleContextService.buildTripCheckAnswer(userId);
    }
    
    async buildCanDriveAnswer(userId: string): Promise<string> {
      return aiVehicleContextService.buildCanDriveAnswer(userId);
    }
    
    async buildPriorityPlanAnswer(userId: string): Promise<string> {
      return aiVehicleContextService.buildPriorityPlanAnswer(userId);
    }

    private buildDocumentLabel(document: {
        title: string;
        type: DocumentType;
        series?: string | null;
        number?: string | null;
        vehicleLabel?: string | null;
      }): string {
        const parts = [document.title];
      
        if (document.vehicleLabel) {
          parts.push(document.vehicleLabel);
        }
      
        return parts.join(' — ');
      }
  
    async buildDiagnosticsAnswer(userId: string): Promise<string> {
      const activeRecords = await prisma.diagnosticRecord.findMany({
        where: {
          userId,
          status: DiagnosticStatus.ACTIVE,
        },
        select: {
          id: true,
          title: true,
          description: true,
          recommendation: true,
          errorCode: true,
          mileage: true,
          severity: true,
          date: true,
          vehicle: {
            select: {
              brand: true,
              model: true,
              year: true,
            },
          },
        },
        orderBy: [
          {
            severity: 'asc',
          },
          {
            date: 'desc',
          },
        ],
        take: 8,
      });
  
      if (activeRecords.length === 0) {
        const latestResolved = await prisma.diagnosticRecord.findFirst({
          where: {
            userId,
          },
          select: {
            title: true,
            errorCode: true,
            severity: true,
            status: true,
            date: true,
          },
          orderBy: {
            date: 'desc',
          },
        });
  
        if (!latestResolved) {
          return [
            'Активных диагностических записей не найдено.',
            '',
            'История диагностики пока пустая. Если появится ошибка двигателя или код OBD, добавьте запись в диагностику, и я смогу учитывать её в подсказках.',
          ].join('\n');
        }
  
        const title = safeDecryptText(
          latestResolved.title,
          'Диагностическая запись',
        );

        const errorCode = safeDecryptNullableText(latestResolved.errorCode);

        return [
          'Активных диагностических проблем сейчас не найдено.',
          '',
          'Последняя запись в истории:',
          `• ${title}${errorCode ? ` (${errorCode})` : ''}`,
          `• Статус: ${this.getDiagnosticStatusLabel(latestResolved.status)}`,
          `• Дата: ${formatDate(latestResolved.date)}`,
        ].join('\n');
      }
  
      const critical = activeRecords.filter(
        (record) => record.severity === DiagnosticSeverity.CRITICAL,
      );
  
      const warnings = activeRecords.filter(
        (record) => record.severity === DiagnosticSeverity.WARNING,
      );
  
      const lines = [
        'Проверил активную диагностику.',
        '',
        `Всего активных записей: ${activeRecords.length}`,
        `Критичных: ${critical.length}`,
        `Предупреждений: ${warnings.length}`,
        '',
      ];
  
      for (const record of activeRecords) {
        const title = safeDecryptText(record.title, 'Диагностическая запись');
        const recommendation = safeDecryptNullableText(record.recommendation);
        const errorCode = safeDecryptNullableText(record.errorCode);
        const vehicleLabel = record.vehicle
          ? ` — ${record.vehicle.brand} ${record.vehicle.model}`
          : '';
  
        lines.push(
          `• ${this.getDiagnosticSeverityLabel(record.severity)}: ${title}${
            errorCode ? ` (${errorCode})` : ''
          }${vehicleLabel}`,
        );
  
        lines.push(`  Пробег: ${record.mileage.toLocaleString('ru-RU')} км`);
  
        if (recommendation) {
          lines.push(`  Рекомендация: ${recommendation}`);
        }
      }
  
      if (critical.length > 0) {
        lines.push('');
        lines.push(
          'Есть критичные активные записи. Лучше не откладывать проверку: при проблемах с двигателем, тормозами, рулевым управлением или электрикой безопаснее обратиться к специалисту.',
        );
      }
  
      return lines.join('\n');
    }
  
    async buildExpensesAnswer(userId: string): Promise<string> {
      const now = new Date();
  
      const monthStart = startOfMonth(now);
      const nextMonthStart = startOfNextMonth(now);
      const prevMonthStart = startOfPreviousMonth(now);
  
      const [currentSummary, previousSummary, categoryGroups, fuelSummary] =
        await Promise.all([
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
                gte: prevMonthStart,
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
  
          prisma.expense.groupBy({
            by: ['category'],
            where: {
              userId,
              expenseDate: {
                gte: monthStart,
                lt: nextMonthStart,
              },
            },
            _sum: {
              amount: true,
            },
            _count: {
              id: true,
            },
            orderBy: {
              _sum: {
                amount: 'desc',
              },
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
              liters: true,
              distanceKm: true,
            },
            _count: {
              id: true,
            },
          }),
        ]);
  
      const totalAmount = toNumber(currentSummary._sum.amount);
      const previousAmount = toNumber(previousSummary._sum.amount);
      const currentCount = currentSummary._count.id;
      const periodDistance = currentSummary._sum.distanceKm ?? null;
  
      const monthLabel = formatMonthLabel(now);
  
      if (currentCount === 0) {
        return [
          `За ${monthLabel} расходов пока нет.`,
          '',
          'Можно добавить расход прямо через меня. Например:',
          '• добавить расход: заправка, 92 бензин на 1300',
          '• добавь расход мойка на 800',
          '• запиши сервис замена масла на 6000',
        ].join('\n');
      }
  
      const lines = [
        `Сводка расходов за ${monthLabel}:`,
        '',
        `• Всего расходов: ${currentCount}`,
        `• Общая сумма: ${formatMoney(totalAmount)}`,
      ];
  
      if (previousSummary._count.id > 0) {
        const delta = totalAmount - previousAmount;
        const sign = delta >= 0 ? '+' : '-';
  
        lines.push(
          `• По сравнению с прошлым месяцем: ${sign}${formatMoney(Math.abs(delta))}`,
        );
      }
  
      if (periodDistance !== null) {
        lines.push(`• Пробег по расходам за месяц: ${periodDistance} км`);
      }
  
      if (categoryGroups.length > 0) {
        lines.push('');
        lines.push('По категориям:');
  
        for (const group of categoryGroups.slice(0, 5)) {
          lines.push(
            `• ${this.getExpenseCategoryLabel(group.category)}: ${formatMoney(
              toNumber(group._sum.amount),
            )} (${group._count.id})`,
          );
        }
      }
  
      const fuelLiters = toNumber(fuelSummary._sum.liters);
      const fuelDistance = fuelSummary._sum.distanceKm ?? null;
  
      if (fuelSummary._count.id > 0) {
        lines.push('');
        lines.push('По топливу:');
        lines.push(`• Заправок: ${fuelSummary._count.id}`);
        lines.push(`• Сумма на топливо: ${formatMoney(toNumber(fuelSummary._sum.amount))}`);
  
        if (fuelLiters > 0) {
          lines.push(`• Объём топлива: ${fuelLiters.toFixed(1)} л`);
        }
  
        if (fuelLiters > 0 && fuelDistance && fuelDistance > 0) {
          const consumption = (fuelLiters / fuelDistance) * 100;
  
          lines.push(`• Средний расход: ${consumption.toFixed(1)} л/100 км`);
        }
      }
  
      lines.push('');
      lines.push(
        'Если хотите, можете написать: «добавить расход заправка 95 на 2500», и я сам добавлю запись в расходы.',
      );
  
      return lines.join('\n');
    }
  
    async buildDocumentsAnswer(userId: string): Promise<string> {
        const today = startOfDay();
        const soonDate = addDays(today, 30);
      
        const documents = await prisma.document.findMany({
          where: {
            userId,
          },
          select: {
            id: true,
            type: true,
            title: true,
            series: true,
            number: true,
            expiresAt: true,
            vehicle: {
              select: {
                brand: true,
                model: true,
                year: true,
              },
            },
          },
          orderBy: [
            {
              expiresAt: 'asc',
            },
            {
              createdAt: 'desc',
            },
          ],
          take: 50,
        });
      
        if (documents.length === 0) {
          return [
            'Документы автомобиля пока не добавлены.',
            '',
            'Рекомендую добавить хотя бы основные документы: СТС, ПТС, ОСАГО, водительское удостоверение. Тогда я смогу подсказывать, какие документы скоро истекают.',
          ].join('\n');
        }
      
        const normalizedDocuments = documents.map((document) => {
          const title = safeDecryptText(
            document.title,
            this.getDocumentTypeLabel(document.type),
          );
      
          const series = safeDecryptNullableText(document.series);
          const number = safeDecryptNullableText(document.number);
      
          const vehicleLabel = document.vehicle
            ? `${document.vehicle.brand} ${document.vehicle.model}`
            : null;
      
          return {
            ...document,
            title,
            series,
            number,
            vehicleLabel,
          };
        });
      
        const expired = normalizedDocuments.filter((document) => {
          return document.expiresAt && document.expiresAt < today;
        });
      
        const expiringSoon = normalizedDocuments.filter((document) => {
          return (
            document.expiresAt &&
            document.expiresAt >= today &&
            document.expiresAt <= soonDate
          );
        });
      
        const withoutDate = normalizedDocuments.filter((document) => {
          return !document.expiresAt;
        });
      
        const valid = normalizedDocuments.filter((document) => {
          return document.expiresAt && document.expiresAt > soonDate;
        });
      
        const lines = [
          'Проверил документы.',
          '',
          `Всего документов: ${normalizedDocuments.length}`,
          `Просрочены: ${expired.length}`,
          `Истекают в ближайшие 30 дней: ${expiringSoon.length}`,
          `Без срока действия: ${withoutDate.length}`,
          '',
        ];
      
        if (expired.length > 0) {
          lines.push('Просроченные документы:');
      
          for (const document of expired.slice(0, 5)) {
            lines.push(
              `• ${this.buildDocumentLabel(document)} — срок истёк ${formatDate(
                document.expiresAt!,
              )}`,
            );
          }
      
          lines.push('');
        }
      
        if (expiringSoon.length > 0) {
          lines.push('Скоро истекают:');
      
          for (const document of expiringSoon.slice(0, 5)) {
            const daysLeft = diffInDays(document.expiresAt!, today);
      
            lines.push(
              `• ${this.buildDocumentLabel(document)} — ${formatDate(
                document.expiresAt!,
              )} ${daysLeft === 0 ? '(сегодня)' : `(через ${daysLeft} дн.)`}`,
            );
          }
      
          lines.push('');
        }
      
        if (valid.length > 0) {
          lines.push('Актуальные документы:');
      
          for (const document of valid.slice(0, 6)) {
            lines.push(
              `• ${this.buildDocumentLabel(document)} — действует до ${formatDate(
                document.expiresAt!,
              )}`,
            );
          }
      
          lines.push('');
        }
      
        if (withoutDate.length > 0) {
          lines.push('Документы без срока действия:');
      
          for (const document of withoutDate.slice(0, 5)) {
            lines.push(
              `• ${this.buildDocumentLabel(document)} (${this.getDocumentTypeLabel(
                document.type,
              )})`,
            );
          }
      
          lines.push('');
        }
      
        if (expired.length > 0 || expiringSoon.length > 0) {
          lines.push(
            'Рекомендую в первую очередь обновить просроченные документы и проверить те, которые истекают в ближайшие 30 дней.',
          );
        } else {
          lines.push('Критичных сроков по документам сейчас не видно.');
        }
      
        return lines.join('\n');
      }
  
    async buildOdometerAnswer(userId: string): Promise<string> {
      const vehicle = await this.findMainVehicle(userId);
  
      if (!vehicle) {
        return [
          'Я не нашёл автомобиль в гараже.',
          '',
          'Сначала добавьте автомобиль, и тогда я смогу отслеживать пробег, расходы, диагностику и календарь ТО.',
        ].join('\n');
      }
  
      const now = new Date();
      const monthStart = startOfMonth(now);
      const nextMonthStart = startOfNextMonth(now);
  
      const [monthExpenseSummary, latestExpenseWithOdometer, latestDiagnostic] =
        await Promise.all([
          prisma.expense.aggregate({
            where: {
              userId,
              vehicleId: vehicle.id,
              expenseDate: {
                gte: monthStart,
                lt: nextMonthStart,
              },
            },
            _sum: {
              distanceKm: true,
            },
            _count: {
              id: true,
            },
          }),
  
          prisma.expense.findFirst({
            where: {
              userId,
              vehicleId: vehicle.id,
              odometer: {
                not: null,
              },
            },
            select: {
              title: true,
              odometer: true,
              expenseDate: true,
            },
            orderBy: {
              expenseDate: 'desc',
            },
          }),
  
          prisma.diagnosticRecord.findFirst({
            where: {
              userId,
              vehicleId: vehicle.id,
            },
            select: {
              title: true,
              mileage: true,
              date: true,
            },
            orderBy: {
              date: 'desc',
            },
          }),
        ]);
  
      const lines = [
        `По пробегу автомобиля ${vehicle.label}:`,
        '',
        `• Текущий пробег в гараже: ${vehicle.currentOdometer.toLocaleString('ru-RU')} км`,
      ];
  
      const periodDistance = monthExpenseSummary._sum.distanceKm ?? null;
  
      if (periodDistance !== null) {
        lines.push(`• Пробег по расходам за ${formatMonthLabel(now)}: ${periodDistance} км`);
      } else {
        lines.push(`• За ${formatMonthLabel(now)} пробег по расходам не указан`);
      }
  
      if (latestExpenseWithOdometer) {
        lines.push('');
        lines.push('Последняя отметка одометра в расходах:');
        lines.push(
          `• ${latestExpenseWithOdometer.title}: ${latestExpenseWithOdometer.odometer?.toLocaleString('ru-RU')} км от ${formatDate(
            latestExpenseWithOdometer.expenseDate,
          )}`,
        );
      }
  
      if (latestDiagnostic) {
        const diagnosticTitle = safeDecryptText(
          latestDiagnostic.title,
          'Диагностическая запись',
        );

        lines.push('');
        lines.push('Последняя диагностика по пробегу:');
        lines.push(
          `• ${diagnosticTitle}: ${latestDiagnostic.mileage.toLocaleString('ru-RU')} км от ${formatDate(
            latestDiagnostic.date,
          )}`,
        );
      }
  
      lines.push('');
      lines.push(
        'Чтобы пробег считался точнее, при расходах можно указывать пробег или расстояние с последнего события.',
      );
  
      return lines.join('\n');
    }
  
    async buildGeneralStatusAnswer(userId: string): Promise<string> {
      const today = startOfDay();
      const soonDate = addDays(today, 14);
  
      const [activeCriticalDiagnostics, expiringDocuments, upcomingEvents, unreadNotifications] =
        await Promise.all([
          prisma.diagnosticRecord.count({
            where: {
              userId,
              status: DiagnosticStatus.ACTIVE,
              severity: DiagnosticSeverity.CRITICAL,
            },
          }),
  
          prisma.document.count({
            where: {
              userId,
              expiresAt: {
                gte: today,
                lte: soonDate,
              },
            },
          }),
  
          prisma.calendarEvent.count({
            where: {
              userId,
              eventDate: {
                gte: today,
                lte: soonDate,
              },
            },
          }),
  
          prisma.notification.count({
            where: {
              userId,
              isRead: false,
            },
          }),
        ]);
  
      const lines = [
        'Краткая сводка по автомобилю:',
        '',
        `• Критичных активных диагностик: ${activeCriticalDiagnostics}`,
        `• Документов, истекающих в ближайшие 14 дней: ${expiringDocuments}`,
        `• Событий календаря на ближайшие 14 дней: ${upcomingEvents}`,
        `• Непрочитанных уведомлений: ${unreadNotifications}`,
        '',
      ];
  
      if (
        activeCriticalDiagnostics === 0 &&
        expiringDocuments === 0 &&
        upcomingEvents === 0 &&
        unreadNotifications === 0
      ) {
        lines.push('Сейчас критичных задач не видно.');
      } else {
        lines.push(
          'Рекомендую сначала проверить критичную диагностику, затем документы со сроками и ближайшие события календаря.',
        );
      }
  
      return lines.join('\n');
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
        label: [vehicle.brand, vehicle.model, vehicle.year].filter(Boolean).join(' '),
        currentOdometer: vehicle.currentOdometer,
      };
    }
  
    private getExpenseCategoryLabel(category: ExpenseCategory): string {
      switch (category) {
        case ExpenseCategory.FUEL:
          return 'Заправки';
        case ExpenseCategory.SERVICE:
          return 'Сервис';
        case ExpenseCategory.REPAIR:
          return 'Ремонт';
        case ExpenseCategory.INSURANCE:
          return 'Страховка';
        case ExpenseCategory.TAX:
          return 'Налог';
        case ExpenseCategory.PARKING:
          return 'Парковка';
        case ExpenseCategory.WASH:
          return 'Мойка';
        case ExpenseCategory.TUNING:
          return 'Запчасти / тюнинг';
        case ExpenseCategory.OTHER:
        default:
          return 'Прочее';
      }
    }
  
    private getDiagnosticSeverityLabel(severity: DiagnosticSeverity): string {
      switch (severity) {
        case DiagnosticSeverity.CRITICAL:
          return 'Критично';
        case DiagnosticSeverity.WARNING:
          return 'Предупреждение';
        case DiagnosticSeverity.INFO:
        default:
          return 'Информация';
      }
    }
  
    private getDiagnosticStatusLabel(status: DiagnosticStatus): string {
      switch (status) {
        case DiagnosticStatus.ACTIVE:
          return 'Активная';
        case DiagnosticStatus.RESOLVED:
          return 'Решена';
        default:
          return status;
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
          return 'Другое';
      }
    }
  }
  
  export const aiContextService = new AiContextService();