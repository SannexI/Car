import { RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { pushNotificationsService } from './push-notifications.service';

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

const registerDevice: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const device = await pushNotificationsService.registerDevice(
      user.id,
      req.body,
    );

    res.status(200).json({
      device,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getDevices: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const devices = await pushNotificationsService.getUserDevices(user.id);

    res.status(200).json({
      devices,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deactivateCurrentDevice: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const fcmToken = req.body?.fcmToken;

    await pushNotificationsService.deactivateDevice(user.id, fcmToken);

    res.status(200).json({
      message: 'Устройство отключено от push-уведомлений',
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deactivateAllDevices: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);

    await pushNotificationsService.deactivateAllUserDevices(user.id);

    res.status(200).json({
      message: 'Все устройства отключены от push-уведомлений',
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const pushDevicesController = {
  registerDevice,
  getDevices,
  deactivateCurrentDevice,
  deactivateAllDevices,
};
