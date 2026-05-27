import {
  DiagnosticSeverity,
  DiagnosticStatus,
  DocumentType,
  ExpenseCategory,
} from '@prisma/client';

import { prisma } from '../../prisma';
import { calendarService } from '../calendar/calendar.service';
import { diagnosticsService } from '../diagnostics/diagnostics.service';
import { documentsService } from '../documents/documents.service';
import { expensesService } from '../expenses/expenses.service';

import {
  AiCommand,
  CreateCalendarEventAiCommandPayload,
  CreateDiagnosticRecordAiCommandPayload,
  CreateDocumentAiCommandPayload,
  CreateExpenseAiCommandPayload,
} from './ai-command.types';

class AiActionsService {
  async executeCommand(params: {
    userId: string;
    command: AiCommand;
  }): Promise<string> {
    const { userId, command } = params;

    switch (command.type) {
      case 'CREATE_EXPENSE':
        return this.createExpenseFromAiCommand(userId, command.payload);

      case 'CREATE_CALENDAR_EVENT':
        return this.createCalendarEventFromAiCommand(
          userId,
          command.payload,
        );

      case 'CREATE_DOCUMENT':
        return this.createDocumentFromAiCommand(userId, command.payload);

      case 'CREATE_DIAGNOSTIC_RECORD':
        return this.createDiagnosticRecordFromAiCommand(
          userId,
          command.payload,
        );

      default:
        return 'Я понял команду, но пока не умею её выполнять.';
    }
  }

  private async createExpenseFromAiCommand(
    userId: string,
    payload: CreateExpenseAiCommandPayload,
  ): Promise<string> {
    if (payload.parseError || payload.amount <= 0) {
      return `Не смог добавить расход: ${
        payload.parseError ??
        'не удалось определить сумму. Напишите, например: «добавить расход заправка 92 на 1300».'
      }`;
    }

    const vehicle = await this.findMainVehicle(userId);

    if (!vehicle) {
      return 'Не смог добавить расход: у вас пока нет автомобиля в гараже. Сначала добавьте автомобиль.';
    }

    const expense = await expensesService.createExpense(userId, {
      vehicleId: vehicle.id,
      title: payload.title,
      category: payload.category,
      amount: payload.amount,
      currency: payload.currency ?? 'RUB',

      ...(payload.fuelType ? { fuelType: payload.fuelType } : {}),
      ...(payload.liters !== undefined ? { liters: payload.liters } : {}),
      ...(payload.distanceKm !== undefined
        ? { distanceKm: payload.distanceKm }
        : {}),
      ...(payload.odometer !== undefined ? { odometer: payload.odometer } : {}),

      expenseDate: new Date().toISOString(),
      note: payload.note,
    });

    return [
      'Готово. Я добавил расход:',
      '',
      `• Название: ${expense.title}`,
      `• Категория: ${this.getExpenseCategoryLabel(expense.category)}`,
      `• Сумма: ${expense.amount} ${this.getCurrencyLabel(expense.currency)}`,
      `• Автомобиль: ${vehicle.label}`,
      ...(expense.fuelType ? [`• Топливо: ${expense.fuelType}`] : []),
      ...(expense.liters !== null ? [`• Объём: ${expense.liters} л`] : []),
    ].join('\n');
  }

  private async createCalendarEventFromAiCommand(
    userId: string,
    payload: CreateCalendarEventAiCommandPayload,
  ): Promise<string> {
    if (payload.parseError || !payload.eventDate) {
      return `Не смог добавить событие: ${
        payload.parseError ??
        'не удалось определить дату. Напишите, например: «запланируй ТО завтра».'
      }`;
    }

    const vehicle = await this.findMainVehicle(userId);

    const event = await calendarService.createCalendarEvent(userId, {
      vehicleId: vehicle?.id ?? null,
      title: payload.title,
      description: payload.description,
      type: payload.type,
      colorHex: payload.colorHex,
      eventDate: payload.eventDate,
    });

    return [
      'Готово. Я добавил событие в календарь:',
      '',
      `• Название: ${event.title}`,
      `• Дата: ${this.formatDate(new Date(event.eventDate))}`,
      `• Тип: ${this.getCalendarTypeLabel(event.type ?? 'custom')}`,
      ...(vehicle ? [`• Автомобиль: ${vehicle.label}`] : []),
    ].join('\n');
  }

  private async createDocumentFromAiCommand(
    userId: string,
    payload: CreateDocumentAiCommandPayload,
  ): Promise<string> {
    if (payload.parseError || !payload.expiresAt) {
      return `Не смог добавить документ: ${
        payload.parseError ??
        'не удалось определить срок действия. Напишите, например: «добавь ОСАГО до 20 июня».'
      }`;
    }

    const vehicle = await this.findMainVehicle(userId);

    const document = await documentsService.createDocument(userId, {
      vehicleId: vehicle?.id ?? null,
      type: payload.type,
      title: payload.title,
      expiresAt: payload.expiresAt,
      description: payload.description ?? null,
    });

    return [
      'Готово. Я добавил документ:',
      '',
      `• Название: ${document.title}`,
      `• Тип: ${this.getDocumentTypeLabel(document.type)}`,
      `• Действует до: ${
        document.expiresAt
          ? this.formatDate(new Date(document.expiresAt))
          : 'не указан'
      }`,
      ...(vehicle ? [`• Автомобиль: ${vehicle.label}`] : []),
      '',
      'Файл документа можно прикрепить позже на странице документов.',
    ].join('\n');
  }

  private async createDiagnosticRecordFromAiCommand(
    userId: string,
    payload: CreateDiagnosticRecordAiCommandPayload,
  ): Promise<string> {
    if (payload.parseError) {
      return `Не смог добавить диагностику: ${payload.parseError}`;
    }

    const vehicle = await this.findMainVehicle(userId);

    const mileage = payload.mileage ?? vehicle?.currentOdometer ?? 0;

    const record = await diagnosticsService.createRecord(userId, {
      vehicleId: vehicle?.id ?? null,
      title: payload.title,
      description: payload.description,
      recommendation: payload.recommendation ?? null,
      errorCode: payload.errorCode ?? null,
      mileage,
      severity: payload.severity,
      status: payload.status,
      date: payload.date ?? new Date().toISOString(),
    });

    return [
      'Готово. Я добавил запись диагностики:',
      '',
      `• Название: ${record.title}`,
      ...(record.errorCode ? [`• Код ошибки: ${record.errorCode}`] : []),
      `• Критичность: ${this.getDiagnosticSeverityLabel(record.severity)}`,
      `• Статус: ${this.getDiagnosticStatusLabel(record.status)}`,
      `• Пробег: ${record.mileage.toLocaleString('ru-RU')} км`,
      ...(vehicle ? [`• Автомобиль: ${vehicle.label}`] : []),
      '',
      record.severity === DiagnosticSeverity.CRITICAL
        ? 'Так как запись критичная, лучше не откладывать проверку автомобиля.'
        : 'Если симптом повторится, стоит провести дополнительную диагностику.',
    ].join('\n');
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

  private getExpenseCategoryLabel(category: ExpenseCategory): string {
    switch (category) {
      case ExpenseCategory.FUEL:
        return 'Заправка';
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

  private getCalendarTypeLabel(type: string): string {
    switch (type) {
      case 'service':
        return 'ТО / сервис';
      case 'repair':
        return 'Ремонт';
      case 'check':
        return 'Проверка';
      default:
        return 'Пользовательское событие';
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
        return 'Водительское удостоверение';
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

  private getDiagnosticSeverityLabel(severity: DiagnosticSeverity): string {
    switch (severity) {
      case DiagnosticSeverity.CRITICAL:
        return 'Критичная';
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

  private getCurrencyLabel(currency: string): string {
    if (currency === 'RUB') {
      return '₽';
    }

    return currency;
  }

  private formatDate(date: Date): string {
    return date.toLocaleDateString('ru-RU', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
    });
  }
}

export const aiActionsService = new AiActionsService();