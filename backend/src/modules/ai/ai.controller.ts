import { RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { aiService } from './ai.service';
import { validateSendAiMessageDto } from './validator/ai.validators';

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

const getMessages: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const result = await aiService.getMessages(user.id);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const sendMessage: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const dto = validateSendAiMessageDto(req.body);

    const result = await aiService.sendMessage(user.id, dto);

    res.status(201).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const clearMessages: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const result = await aiService.clearMessages(user.id);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const aiController = {
  getMessages,
  sendMessage,
  clearMessages,
};