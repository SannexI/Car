import { Prisma } from '@prisma/client';

import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import { notificationGeneratorService } from '../notifications/notification-generator.service';

import {
  CalendarEventDto,
  CalendarMetaDto,
  CreateCalendarEventDto,
  UpdateCalendarEventDto,
} from './dto/calendar.dto';

import {
  calendarEventSelect,
  toCalendarEventDto,
} from './mapper/calendar.mapper';

import {
  parseOptionalDate,
  parseRequiredDate,
  validateCalendarTitle,
  validateOptionalCalendarDescription,
  validateOptionalCalendarType,
  validateOptionalColorHex,
} from './validator/calendar.validators';

function getStringQueryParam(
  query: Record<string, unknown>,
  key: string,
): string | undefined {
  const value = query[key];

  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, `Query param "${key}" must be a string`);
  }

  return value;
}

function toMonthKey(date: Date): string {
  const year = date.getUTCFullYear().toString().padStart(4, '0');
  const month = (date.getUTCMonth() + 1).toString().padStart(2, '0');

  return `${year}-${month}`;
}

function getMonthRange(month: string): {
  gte: Date;
  lt: Date;
} {
  const match = /^(\d{4})-(\d{2})$/.exec(month);

  if (!match) {
    throw new AppError(400, 'Invalid month format. Use YYYY-MM');
  }

  const year = Number(match[1]);
  const monthNumber = Number(match[2]);

  if (monthNumber < 1 || monthNumber > 12) {
    throw new AppError(400, 'Invalid month format. Use YYYY-MM');
  }

  return {
    gte: new Date(Date.UTC(year, monthNumber - 1, 1)),
    lt: new Date(Date.UTC(year, monthNumber, 1)),
  };
}

function getCalendarDateRange(query: Record<string, unknown>): {
  gte?: Date;
  lt?: Date;
} {
  const month = getStringQueryParam(query, 'month');

  if (month) {
    return getMonthRange(month);
  }

  const dateFrom = parseOptionalDate(query.dateFrom, 'dateFrom');
  const dateTo = parseOptionalDate(query.dateTo, 'dateTo');

  return {
    ...(dateFrom ? { gte: dateFrom } : {}),
    ...(dateTo ? { lt: dateTo } : {}),
  };
}

function normalizeDescription(value: string | null | undefined): string | null {
  const description = value?.trim();

  if (!description) {
    return null;
  }

  return description;
}

function normalizeType(value: string | null | undefined): string {
  const type = value?.trim();

  if (!type) {
    return 'custom';
  }

  return type;
}

function normalizeColorHex(value: string | null | undefined): string {
  const colorHex = value?.trim();

  if (!colorHex) {
    return '#2B6BFF';
  }

  return colorHex;
}


const CALENDAR_REMINDER_DAYS_BEFORE = 14;
const DAY_MS = 24 * 60 * 60 * 1000;

function startOfDay(date: Date = new Date()): Date {
  const result = new Date(date);

  result.setHours(0, 0, 0, 0);

  return result;
}

function diffInDays(targetDate: Date, fromDate: Date = new Date()): number {
  const target = startOfDay(targetDate).getTime();
  const from = startOfDay(fromDate).getTime();

  return Math.ceil((target - from) / DAY_MS);
}

function notifyCalendarEventIfNeeded(params: {
  userId: string;
  eventId: string;
  title: string;
  eventDate: Date;
}): void {
  const daysLeft = diffInDays(params.eventDate);

  if (daysLeft < 0) {
    return;
  }

  if (daysLeft > CALENDAR_REMINDER_DAYS_BEFORE) {
    return;
  }

  void notificationGeneratorService
    .notifyServiceReminder({
      userId: params.userId,
      calendarEventId: params.eventId,
      title: params.title,
      eventDate: params.eventDate,
      daysLeft,
    })
    .catch((error) => {
      console.error('[notification:calendar:service-reminder]', error);
    });
}

async function ensureVehicleBelongsToUser(
  vehicleId: string,
  userId: string,
): Promise<void> {
  const vehicle = await prisma.vehicle.findFirst({
    where: {
      id: vehicleId,
      userId,
    },
    select: {
      id: true,
    },
  });

  if (!vehicle) {
    throw new AppError(404, 'Vehicle not found');
  }
}

class CalendarService {
  async getMeta(userId: string): Promise<CalendarMetaDto> {
    const user = await prisma.user.findUnique({
      where: {
        id: userId,
      },
      select: {
        createdAt: true,
      },
    });

    if (!user) {
      throw new AppError(404, 'User not found');
    }

    const maxDate = new Date();
    maxDate.setUTCFullYear(maxDate.getUTCFullYear() + 10);

    return {
      minMonth: toMonthKey(user.createdAt),
      maxMonth: toMonthKey(maxDate),
      userCreatedAt: user.createdAt.toISOString(),
    };
  }

  async getCalendarEvents(
    userId: string,
    query: Record<string, unknown>,
  ): Promise<CalendarEventDto[]> {
    const vehicleId = getStringQueryParam(query, 'vehicleId');
    const type = getStringQueryParam(query, 'type');
    const dateRange = getCalendarDateRange(query);

    if (vehicleId) {
      await ensureVehicleBelongsToUser(vehicleId, userId);
    }

    const where: Prisma.CalendarEventWhereInput = {
      userId,
      ...(vehicleId ? { vehicleId } : {}),
      ...(type ? { type } : {}),
      ...(dateRange.gte || dateRange.lt
        ? {
            eventDate: dateRange,
          }
        : {}),
    };

    const events = await prisma.calendarEvent.findMany({
      where,
      orderBy: {
        eventDate: 'asc',
      },
      select: calendarEventSelect,
    });

    return events.map(toCalendarEventDto);
  }

  async getCalendarEventById(
    userId: string,
    eventId: string,
  ): Promise<CalendarEventDto> {
    const event = await prisma.calendarEvent.findFirst({
      where: {
        id: eventId,
        userId,
      },
      select: calendarEventSelect,
    });

    if (!event) {
      throw new AppError(404, 'Calendar event not found');
    }

    return toCalendarEventDto(event);
  }

  async createCalendarEvent(
    userId: string,
    dto: CreateCalendarEventDto,
  ): Promise<CalendarEventDto> {
    validateCalendarTitle(dto.title);
    validateOptionalCalendarDescription(dto.description);
    validateOptionalCalendarType(dto.type);
    validateOptionalColorHex(dto.colorHex);

    if (dto.vehicleId) {
      await ensureVehicleBelongsToUser(dto.vehicleId, userId);
    }

    const eventDate = parseRequiredDate(dto.eventDate, 'eventDate');

    const event = await prisma.calendarEvent.create({
      data: {
        userId,
        vehicleId: dto.vehicleId || null,

        title: dto.title.trim(),
        description: normalizeDescription(dto.description),
        type: normalizeType(dto.type),
        colorHex: normalizeColorHex(dto.colorHex),

        eventDate,
      },
      select: calendarEventSelect,
    });

    const eventDto = toCalendarEventDto(event);
    notifyCalendarEventIfNeeded({
      userId,
      eventId: event.id,
      title: event.title,
      eventDate: event.eventDate,
    });

    return eventDto;
  }

  async updateCalendarEvent(
    userId: string,
    eventId: string,
    dto: UpdateCalendarEventDto,
  ): Promise<CalendarEventDto> {
    const existing = await prisma.calendarEvent.findFirst({
      where: {
        id: eventId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existing) {
      throw new AppError(404, 'Calendar event not found');
    }

    if (dto.title !== undefined) {
      validateCalendarTitle(dto.title);
    }

    if (dto.description !== undefined) {
      validateOptionalCalendarDescription(dto.description);
    }

    if (dto.type !== undefined) {
      validateOptionalCalendarType(dto.type);
    }

    if (dto.colorHex !== undefined) {
      validateOptionalColorHex(dto.colorHex);
    }

    if (dto.vehicleId !== undefined && dto.vehicleId !== null) {
      await ensureVehicleBelongsToUser(dto.vehicleId, userId);
    }

    const eventDate =
      dto.eventDate !== undefined
        ? parseRequiredDate(dto.eventDate, 'eventDate')
        : undefined;

    const event = await prisma.calendarEvent.update({
      where: {
        id: eventId,
      },
      data: {
        ...(dto.vehicleId !== undefined
          ? {
              vehicleId: dto.vehicleId,
            }
          : {}),

        ...(dto.title !== undefined
          ? {
              title: dto.title.trim(),
            }
          : {}),

        ...(dto.description !== undefined
          ? {
              description: normalizeDescription(dto.description),
            }
          : {}),

        ...(dto.type !== undefined
          ? {
              type: normalizeType(dto.type),
            }
          : {}),

        ...(dto.colorHex !== undefined
          ? {
              colorHex: normalizeColorHex(dto.colorHex),
            }
          : {}),

        ...(eventDate !== undefined
          ? {
              eventDate,
            }
          : {}),
      },
      select: calendarEventSelect,
    });

    const eventDto = toCalendarEventDto(event);

    notifyCalendarEventIfNeeded({
      userId,
      eventId: event.id,
      title: event.title,
      eventDate: event.eventDate,
    });

    return eventDto;
  }

  async deleteCalendarEvent(
    userId: string,
    eventId: string,
  ): Promise<{ success: boolean }> {
    const existing = await prisma.calendarEvent.findFirst({
      where: {
        id: eventId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existing) {
      throw new AppError(404, 'Calendar event not found');
    }

    await prisma.calendarEvent.delete({
      where: {
        id: eventId,
      },
    });

    return {
      success: true,
    };
  }
}

export const calendarService = new CalendarService();