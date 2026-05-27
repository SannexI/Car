import {
  DiagnosticSeverity,
  DiagnosticStatus,
  DocumentType,
  ExpenseCategory,
} from '@prisma/client';

import {
  AiCommand,
  CreateCalendarEventAiCommandPayload,
  CreateDiagnosticRecordAiCommandPayload,
  CreateDocumentAiCommandPayload,
  CreateExpenseAiCommandPayload,
} from './ai-command.types';

const MONTHS: Record<string, number> = {
  января: 0,
  январь: 0,
  янв: 0,

  февраля: 1,
  февраль: 1,
  фев: 1,

  марта: 2,
  март: 2,
  мар: 2,

  апреля: 3,
  апрель: 3,
  апр: 3,

  мая: 4,
  май: 4,

  июня: 5,
  июнь: 5,
  июн: 5,

  июля: 6,
  июль: 6,
  июл: 6,

  августа: 7,
  август: 7,
  авг: 7,

  сентября: 8,
  сентябрь: 8,
  сен: 8,
  сент: 8,

  октября: 9,
  октябрь: 9,
  окт: 9,

  ноября: 10,
  ноябрь: 10,
  ноя: 10,

  декабря: 11,
  декабрь: 11,
  дек: 11,
};

class AiCommandParserService {
  parse(text: string): AiCommand | null {
    const normalized = this.normalize(text);

    const documentCommand = this.parseCreateDocument(normalized, text);

    if (documentCommand) {
      return documentCommand;
    }

    const calendarCommand = this.parseCreateCalendarEvent(normalized, text);

    if (calendarCommand) {
      return calendarCommand;
    }

    const diagnosticCommand = this.parseCreateDiagnosticRecord(
      normalized,
      text,
    );

    if (diagnosticCommand) {
      return diagnosticCommand;
    }

    const expenseCommand = this.parseCreateExpense(normalized, text);

    if (expenseCommand) {
      return expenseCommand;
    }

    return null;
  }

  private parseCreateExpense(
    normalizedText: string,
    originalText: string,
  ): AiCommand | null {
    if (!this.looksLikeCreateExpenseCommand(normalizedText)) {
      return null;
    }

    const amount = this.extractAmount(normalizedText);

    if (amount === null) {
      return {
        type: 'CREATE_EXPENSE',
        payload: {
          title: 'Расход',
          category: ExpenseCategory.OTHER,
          amount: 0,
          parseError:
            'Не удалось определить сумму расхода. Напишите, например: «добавить расход заправка 92 на 1300».',
        },
      };
    }

    const category = this.detectExpenseCategory(normalizedText);
    const fuelType = this.extractFuelType(normalizedText);
    const liters = this.extractLiters(normalizedText);
    const distanceKm = this.extractDistanceKm(normalizedText);
    const odometer = this.extractOdometer(normalizedText);

    const title = this.buildExpenseTitle({
      normalizedText,
      category,
      fuelType,
    });

    const payload: CreateExpenseAiCommandPayload = {
      title,
      category,
      amount,
      currency: 'RUB',
      ...(fuelType ? { fuelType } : {}),
      ...(liters !== null ? { liters } : {}),
      ...(distanceKm !== null ? { distanceKm } : {}),
      ...(odometer !== null ? { odometer } : {}),
      note: `Создано через AI-команду: ${originalText.trim()}`,
    };

    return {
      type: 'CREATE_EXPENSE',
      payload,
    };
  }

  private parseCreateCalendarEvent(
    normalizedText: string,
    originalText: string,
  ): AiCommand | null {
    if (!this.looksLikeCreateCalendarCommand(normalizedText)) {
      return null;
    }

    const eventDate = this.extractDate(normalizedText, {
      allowYearOnly: false,
      yearOnlyAsEndOfYear: false,
    });

    if (!eventDate) {
      return {
        type: 'CREATE_CALENDAR_EVENT',
        payload: {
          title: 'Событие',
          eventDate: '',
          description: null,
          type: 'custom',
          colorHex: '#2B6BFF',
          parseError:
            'Не удалось определить дату события. Напишите, например: «запланируй ТО завтра» или «напомни проверить тормоза 20 июня».',
        },
      };
    }

    const title = this.buildCalendarTitle(normalizedText);
    const type = this.detectCalendarType(normalizedText);

    const payload: CreateCalendarEventAiCommandPayload = {
      title,
      eventDate: eventDate.toISOString(),
      description: `Создано через AI-команду: ${originalText.trim()}`,
      type,
      colorHex: this.getCalendarColor(type),
    };

    return {
      type: 'CREATE_CALENDAR_EVENT',
      payload,
    };
  }

  private parseCreateDocument(
    normalizedText: string,
    originalText: string,
  ): AiCommand | null {
    if (!this.looksLikeCreateDocumentCommand(normalizedText)) {
      return null;
    }

    const type = this.detectDocumentType(normalizedText);
    const title = this.buildDocumentTitle(type, normalizedText);

    const expiresAt = this.extractDate(normalizedText, {
      allowYearOnly: true,
      yearOnlyAsEndOfYear: true,
    });

    if (!expiresAt) {
      return {
        type: 'CREATE_DOCUMENT',
        payload: {
          type,
          title,
          expiresAt: null,
          parseError:
            'Не удалось определить срок действия документа. Напишите, например: «добавь документ ОСАГО до 20 июня» или «добавь страховку до 15.07.2026».',
        },
      };
    }

    const payload: CreateDocumentAiCommandPayload = {
      type,
      title,
      expiresAt: expiresAt.toISOString(),
      description: `Создано через AI-команду: ${originalText.trim()}`,
    };

    return {
      type: 'CREATE_DOCUMENT',
      payload,
    };
  }

  private parseCreateDiagnosticRecord(
    normalizedText: string,
    originalText: string,
  ): AiCommand | null {
    if (!this.looksLikeCreateDiagnosticCommand(normalizedText)) {
      return null;
    }

    const errorCode = this.extractDiagnosticErrorCode(originalText);
    const severity = this.detectDiagnosticSeverity(normalizedText);
    const mileage = this.extractOdometer(normalizedText);

    const title = this.buildDiagnosticTitle({
      normalizedText,
      errorCode,
    });

    const description = this.buildDiagnosticDescription({
      normalizedText,
      originalText,
      errorCode,
    });

    const payload: CreateDiagnosticRecordAiCommandPayload = {
      title,
      description,
      errorCode,
      severity,
      status: DiagnosticStatus.ACTIVE,
      ...(mileage !== null ? { mileage } : {}),
      date: new Date().toISOString(),
      recommendation: this.buildDiagnosticRecommendation(severity),
    };

    return {
      type: 'CREATE_DIAGNOSTIC_RECORD',
      payload,
    };
  }

  private looksLikeCreateExpenseCommand(text: string): boolean {
    const hasExplicitExpense =
      text.includes('расход') ||
      text.includes('трат') ||
      text.includes('затрат');

    const hasCreateVerb = this.hasCreateVerb(text);

    const hasExpenseWord =
      text.includes('заправ') ||
      text.includes('бенз') ||
      text.includes('топлив') ||
      text.includes('мойк') ||
      text.includes('парков') ||
      text.includes('ремонт') ||
      text.includes('сервис') ||
      text.includes('то ') ||
      text.includes('налог') ||
      text.includes('запчаст') ||
      text.includes('масло') ||
      text.includes('фильтр');

    return hasCreateVerb && (hasExplicitExpense || hasExpenseWord);
  }

  private looksLikeCreateCalendarCommand(text: string): boolean {
    if (this.looksLikeCreateDocumentCommand(text)) {
      return false;
    }

    const hasCalendarVerb =
      text.includes('запланируй') ||
      text.includes('запланировать') ||
      text.includes('напомни') ||
      text.includes('напоминание') ||
      text.includes('добавь событие') ||
      text.includes('добавить событие') ||
      text.includes('создай событие');

    const hasCalendarWord =
      text.includes('календар') ||
      text.includes('событ') ||
      text.includes('то ') ||
      text.includes('техобслуж') ||
      text.includes('обслуж') ||
      text.includes('провер') ||
      text.includes('замен') ||
      text.includes('масло') ||
      text.includes('тормоз');

    return hasCalendarVerb && hasCalendarWord;
  }

  private looksLikeCreateDocumentCommand(text: string): boolean {
    const hasCreateVerb = this.hasCreateVerb(text);

    const hasDocumentWord =
      text.includes('документ') ||
      text.includes('осаго') ||
      text.includes('каско') ||
      text.includes('страхов') ||
      text.includes('права') ||
      text.includes('водительское') ||
      text.includes('стс') ||
      text.includes('птс');

    const hasExpirationWord =
      text.includes(' до ') ||
      text.includes('срок') ||
      text.includes('истека') ||
      text.includes('действует');

    return hasCreateVerb && hasDocumentWord && hasExpirationWord;
  }

  private looksLikeCreateDiagnosticCommand(text: string): boolean {
    const hasCreateVerb = this.hasCreateVerb(text);

    const hasDiagnosticWord =
      text.includes('диагност') ||
      text.includes('ошиб') ||
      text.includes('check engine') ||
      text.includes('чек engine') ||
      text.includes('чек') ||
      text.includes('проблем') ||
      text.includes('двигател') ||
      text.includes('троит') ||
      /\bp\d{4}\b/i.test(text);

    return hasCreateVerb && hasDiagnosticWord;
  }

  private hasCreateVerb(text: string): boolean {
    return (
      text.includes('добавь') ||
      text.includes('добавить') ||
      text.includes('запиши') ||
      text.includes('создай') ||
      text.includes('занеси') ||
      text.includes('зафиксируй')
    );
  }

  private detectExpenseCategory(text: string): ExpenseCategory {
    if (
      text.includes('заправ') ||
      text.includes('бенз') ||
      text.includes('топлив') ||
      text.includes('дт') ||
      text.includes('дизел')
    ) {
      return ExpenseCategory.FUEL;
    }

    if (text.includes('мойк')) {
      return ExpenseCategory.WASH;
    }

    if (text.includes('парков')) {
      return ExpenseCategory.PARKING;
    }

    if (text.includes('страхов') || text.includes('осаго')) {
      return ExpenseCategory.INSURANCE;
    }

    if (text.includes('налог')) {
      return ExpenseCategory.TAX;
    }

    if (text.includes('ремонт')) {
      return ExpenseCategory.REPAIR;
    }

    if (
      text.includes('сервис') ||
      text.includes('обслуж') ||
      text.includes('то ') ||
      text.includes('масло') ||
      text.includes('фильтр')
    ) {
      return ExpenseCategory.SERVICE;
    }

    if (
      text.includes('запчаст') ||
      text.includes('детал') ||
      text.includes('тюнинг')
    ) {
      return ExpenseCategory.TUNING;
    }

    return ExpenseCategory.OTHER;
  }

  private buildExpenseTitle(params: {
    normalizedText: string;
    category: ExpenseCategory;
    fuelType?: string;
  }): string {
    const { normalizedText, category, fuelType } = params;

    if (category === ExpenseCategory.FUEL) {
      return fuelType ? `Заправка ${fuelType}` : 'Заправка';
    }

    if (category === ExpenseCategory.WASH) {
      return 'Мойка';
    }

    if (category === ExpenseCategory.PARKING) {
      return 'Парковка';
    }

    if (category === ExpenseCategory.INSURANCE) {
      return 'Страховка';
    }

    if (category === ExpenseCategory.TAX) {
      return 'Налог';
    }

    if (category === ExpenseCategory.REPAIR) {
      return 'Ремонт';
    }

    if (category === ExpenseCategory.SERVICE) {
      if (normalizedText.includes('масло')) {
        return 'Замена масла';
      }

      if (normalizedText.includes('фильтр')) {
        return 'Замена фильтра';
      }

      return 'Сервис';
    }

    if (category === ExpenseCategory.TUNING) {
      return 'Запчасти';
    }

    return 'Расход';
  }

  private buildCalendarTitle(text: string): string {
    if (text.includes('то ') || text.includes('техобслуж')) {
      return 'Плановое ТО';
    }

    if (text.includes('масло')) {
      return 'Замена масла';
    }

    if (text.includes('тормоз')) {
      return 'Проверка тормозов';
    }

    if (text.includes('шин') || text.includes('резин')) {
      return 'Проверка шин';
    }

    if (text.includes('фильтр')) {
      return 'Замена фильтра';
    }

    return 'Событие по автомобилю';
  }

  private detectCalendarType(text: string): string {
    if (
      text.includes('то ') ||
      text.includes('техобслуж') ||
      text.includes('обслуж') ||
      text.includes('сервис')
    ) {
      return 'service';
    }

    if (text.includes('ремонт')) {
      return 'repair';
    }

    if (text.includes('провер')) {
      return 'check';
    }

    return 'custom';
  }

  private getCalendarColor(type: string): string {
    switch (type) {
      case 'service':
        return '#2B6BFF';
      case 'repair':
        return '#FF5252';
      case 'check':
        return '#FFC107';
      default:
        return '#2B6BFF';
    }
  }

  private detectDocumentType(text: string): DocumentType {
    if (text.includes('осаго') || text.includes('страхов')) {
      return DocumentType.OSAGO;
    }

    if (text.includes('каско')) {
      return DocumentType.CASCO;
    }

    if (text.includes('права') || text.includes('водительское')) {
      return DocumentType.DRIVER_LICENSE;
    }

    if (text.includes('птс')) {
      return DocumentType.VEHICLE_PASSPORT;
    }

    if (text.includes('стс')) {
      return DocumentType.REGISTRATION_CERTIFICATE;
    }

    return DocumentType.OTHER;
  }

  private buildDocumentTitle(type: DocumentType, text: string): string {
    switch (type) {
      case DocumentType.OSAGO:
        return 'ОСАГО';
      case DocumentType.CASCO:
        return 'КАСКО';
      case DocumentType.DRIVER_LICENSE:
        return 'Водительское удостоверение';
      case DocumentType.VEHICLE_PASSPORT:
        return 'ПТС';
      case DocumentType.REGISTRATION_CERTIFICATE:
        return 'СТС';
      default:
        if (text.includes('документ')) {
          return 'Документ';
        }

        return 'Документ автомобиля';
    }
  }

  private extractDiagnosticErrorCode(text: string): string | null {
    const normalized = text.replace(/[Рр]/g, 'P');
    const match = /\bP\d{4}\b/i.exec(normalized);

    return match ? match[0].toUpperCase() : null;
  }

  private detectDiagnosticSeverity(text: string): DiagnosticSeverity {
    if (
      text.includes('критич') ||
      text.includes('опасн') ||
      text.includes('срочно') ||
      text.includes('серьез') ||
      text.includes('серьёз')
    ) {
      return DiagnosticSeverity.CRITICAL;
    }

    if (
      text.includes('предупреж') ||
      text.includes('важн') ||
      text.includes('желт')
    ) {
      return DiagnosticSeverity.WARNING;
    }

    return DiagnosticSeverity.WARNING;
  }

  private buildDiagnosticTitle(params: {
    normalizedText: string;
    errorCode: string | null;
  }): string {
    const { normalizedText, errorCode } = params;

    if (errorCode) {
      return `Ошибка ${errorCode}`;
    }

    if (normalizedText.includes('check engine') || normalizedText.includes('чек')) {
      return 'Check Engine';
    }

    if (normalizedText.includes('троит')) {
      return 'Троит двигатель';
    }

    if (normalizedText.includes('двигател')) {
      return 'Проблема с двигателем';
    }

    return 'Диагностическая запись';
  }

  private buildDiagnosticDescription(params: {
    normalizedText: string;
    originalText: string;
    errorCode: string | null;
  }): string {
    const { normalizedText, originalText, errorCode } = params;

    if (errorCode && normalizedText.includes('пропуск')) {
      return `Зафиксирована ошибка ${errorCode}: возможные пропуски зажигания. Исходная команда: ${originalText.trim()}`;
    }

    return `Создано через AI-команду: ${originalText.trim()}`;
  }

  private buildDiagnosticRecommendation(
    severity: DiagnosticSeverity,
  ): string {
    if (severity === DiagnosticSeverity.CRITICAL) {
      return 'Рекомендуется не откладывать диагностику и обратиться к специалисту.';
    }

    return 'Рекомендуется наблюдать за симптомами и проверить автомобиль при повторении проблемы.';
  }

  private extractAmount(text: string): number | null {
    const amountAfterNa =
      /(?:на|сумма|стоимость|цена)\s+(\d+(?:[.,]\d+)?)/i.exec(text);

    if (amountAfterNa) {
      return this.toNumber(amountAfterNa[1]);
    }

    const amountWithRub =
      /(\d+(?:[.,]\d+)?)\s*(?:₽|р|руб|рублей|рубля)/i.exec(text);

    if (amountWithRub) {
      return this.toNumber(amountWithRub[1]);
    }

    const numbers = [...text.matchAll(/\d+(?:[.,]\d+)?/g)]
      .map((match) => this.toNumber(match[0]))
      .filter((value): value is number => value !== null);

    const candidates = numbers.filter((value) => value >= 100);

    if (candidates.length > 0) {
      return candidates[candidates.length - 1];
    }

    return null;
  }

  private extractFuelType(text: string): string | undefined {
    const fuelMatch = /\b(92|95|98|100)\b/.exec(text);

    if (fuelMatch) {
      return fuelMatch[1];
    }

    if (text.includes('дт') || text.includes('дизел')) {
      return 'ДТ';
    }

    if (text.includes('газ')) {
      return 'Газ';
    }

    return undefined;
  }

  private extractLiters(text: string): number | null {
    const match = /(\d+(?:[.,]\d+)?)\s*(?:л|литр|литра|литров)\b/i.exec(text);

    if (!match) {
      return null;
    }

    return this.toNumber(match[1]);
  }

  private extractDistanceKm(text: string): number | null {
    const match = /(\d+)\s*(?:км|километр|километра|километров)\b/i.exec(text);

    if (!match) {
      return null;
    }

    const value = Number(match[1]);

    return Number.isInteger(value) && value >= 0 ? value : null;
  }

  private extractOdometer(text: string): number | null {
    const match =
      /(?:пробег|одометр)\s*(?:=|:)?\s*(\d+)\s*(?:км)?/i.exec(text);

    if (!match) {
      return null;
    }

    const value = Number(match[1]);

    return Number.isInteger(value) && value >= 0 ? value : null;
  }

  private extractDate(
    text: string,
    options: {
      allowYearOnly: boolean;
      yearOnlyAsEndOfYear: boolean;
    },
  ): Date | null {
    const today = new Date();

    if (text.includes('сегодня')) {
      return this.startOfDay(today);
    }

    if (text.includes('завтра')) {
      const date = this.startOfDay(today);

      date.setDate(date.getDate() + 1);

      return date;
    }

    const afterDaysMatch = /через\s+(\d+)\s+(?:день|дня|дней)/i.exec(text);

    if (afterDaysMatch) {
      const date = this.startOfDay(today);

      date.setDate(date.getDate() + Number(afterDaysMatch[1]));

      return date;
    }

    const numericDateMatch =
      /\b(\d{1,2})[./-](\d{1,2})(?:[./-](\d{2,4}))?\b/.exec(text);

    if (numericDateMatch) {
      const day = Number(numericDateMatch[1]);
      const month = Number(numericDateMatch[2]) - 1;
      const year = numericDateMatch[3]
        ? this.normalizeYear(Number(numericDateMatch[3]))
        : today.getFullYear();

      return this.createSafeDate({ day, month, year, allowNextYear: true });
    }

    const textDateMatch =
      /\b(\d{1,2})\s+(января|январь|янв|февраля|февраль|фев|марта|март|мар|апреля|апрель|апр|мая|май|июня|июнь|июн|июля|июль|июл|августа|август|авг|сентября|сентябрь|сен|сент|октября|октябрь|окт|ноября|ноябрь|ноя|декабря|декабрь|дек)(?:\s+(\d{4}))?/i.exec(
        text,
      );

    if (textDateMatch) {
      const day = Number(textDateMatch[1]);
      const month = MONTHS[textDateMatch[2]];
      const year = textDateMatch[3]
        ? Number(textDateMatch[3])
        : today.getFullYear();

      return this.createSafeDate({ day, month, year, allowNextYear: true });
    }

    if (options.allowYearOnly) {
      const yearOnlyMatch = /\b(20\d{2})\b/.exec(text);

      if (yearOnlyMatch) {
        const year = Number(yearOnlyMatch[1]);

        if (options.yearOnlyAsEndOfYear) {
          return new Date(year, 11, 31);
        }

        return new Date(year, 0, 1);
      }
    }

    return null;
  }

  private createSafeDate(params: {
    day: number;
    month: number;
    year: number;
    allowNextYear: boolean;
  }): Date | null {
    const { day, month, year, allowNextYear } = params;

    if (month < 0 || month > 11 || day < 1 || day > 31) {
      return null;
    }

    let date = new Date(year, month, day);

    if (
      date.getFullYear() !== year ||
      date.getMonth() !== month ||
      date.getDate() !== day
    ) {
      return null;
    }

    if (allowNextYear && date < this.startOfDay(new Date())) {
      date = new Date(year + 1, month, day);
    }

    return this.startOfDay(date);
  }

  private normalizeYear(year: number): number {
    if (year < 100) {
      return 2000 + year;
    }

    return year;
  }

  private startOfDay(date: Date): Date {
    const result = new Date(date);

    result.setHours(0, 0, 0, 0);

    return result;
  }

  private toNumber(value: string): number | null {
    const normalized = value.replace(',', '.');
    const result = Number(normalized);

    if (Number.isNaN(result) || result <= 0) {
      return null;
    }

    return result;
  }

  private normalize(text: string): string {
    return text
      .toLowerCase()
      .replace(/ё/g, 'е')
      .replace(/\s+/g, ' ')
      .trim();
  }
}

export const aiCommandParserService = new AiCommandParserService();