import { RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getRequiredParam } from '../../shared/http/get-required-param';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { calendarService } from './calendar.service';
import {
  CreateCalendarEventDto,
  UpdateCalendarEventDto,
} from './dto/calendar.dto';

function handleControllerError(error: unknown, res: Response): void {
  if (error instanceof AppError) {
    res.status(error.statusCode).json({
      message: error.message,
    });
    return;
  }

  console.error(error);

  res.status(500).json({
    message: 'Internal server error',
  });
}

const getCalendarEvents: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const events = await calendarService.getCalendarEvents(
      user.id,
      req.query as Record<string, unknown>,
    );

    res.status(200).json({
      events,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getMeta: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const meta = await calendarService.getMeta(user.id);

    res.status(200).json({
      meta,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getCalendarEventById: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const eventId = getRequiredParam(req, 'id');

    const event = await calendarService.getCalendarEventById(
      user.id,
      eventId,
    );

    res.status(200).json({
      event,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const createCalendarEvent: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const dto = (req.body ?? {}) as CreateCalendarEventDto;

    const event = await calendarService.createCalendarEvent(user.id, dto);

    res.status(201).json({
      event,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateCalendarEvent: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const eventId = getRequiredParam(req, 'id');
    const dto = (req.body ?? {}) as UpdateCalendarEventDto;

    const event = await calendarService.updateCalendarEvent(
      user.id,
      eventId,
      dto,
    );

    res.status(200).json({
      event,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteCalendarEvent: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const eventId = getRequiredParam(req, 'id');

    await calendarService.deleteCalendarEvent(user.id, eventId);

    res.status(200).json({
      success: true,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const calendarController = {
  getCalendarEvents,
  getMeta,
  getCalendarEventById,
  createCalendarEvent,
  updateCalendarEvent,
  deleteCalendarEvent,
};