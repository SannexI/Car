import { Request, RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getRequiredParam } from '../../shared/http/get-required-param';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { notificationsService } from './notifications.service';

import {
  parseGetNotificationsQuery,
} from './validator/notification.validators';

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

const getNotifications: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const query = parseGetNotificationsQuery(
      req.query as Record<string, unknown>,
    );

    const result = await notificationsService.getNotifications(
      user.id,
      query,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getUnreadCount: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await notificationsService.getUnreadCount(user.id);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const markNotificationAsRead: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const notificationId = getRequiredParam(req, 'id');

    const notification = await notificationsService.markNotificationAsRead(
      user.id,
      notificationId,
    );

    res.status(200).json({
      notification,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const markAllNotificationsAsRead: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await notificationsService.markAllNotificationsAsRead(
      user.id,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteNotification: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const notificationId = getRequiredParam(req, 'id');

    await notificationsService.deleteNotification(
      user.id,
      notificationId,
    );

    res.status(200).json({
      message: 'Уведомление удалено',
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const notificationsController = {
  getNotifications,
  getUnreadCount,
  markNotificationAsRead,
  markAllNotificationsAsRead,
  deleteNotification,
};