import { RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { UpdateSettingsDto } from './dto/settings.dto';
import { settingsService } from './settings.service';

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

const getSettings: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const settings = await settingsService.getSettings(user.id);

    res.status(200).json({
      settings,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateSettings: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const dto = (req.body ?? {}) as UpdateSettingsDto;

    const settings = await settingsService.updateSettings(user.id, dto);

    res.status(200).json({
      settings,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const settingsController = {
  getSettings,
  updateSettings,
};