import { RequestHandler, Response } from 'express';
import { authService } from './auth.service';
import { AppError } from '../../shared/errors/app-error';
import { AuthenticatedRequest } from '../../shared/types/auth.types';

import { RegisterRequestDto } from './dto/register.dto';

import {
  LoginRequestDto,
  UpdateMeRequestDto,
  ChangePasswordRequestDto,
  ForgotPasswordRequestDto,
  ResetPasswordRequestDto,
} from './dto/auth.dto';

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

const register: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.register(
      (req.body ?? {}) as RegisterRequestDto
    );

    res.status(201).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const login: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.login(
      (req.body ?? {}) as LoginRequestDto
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const me: RequestHandler = async (req, res): Promise<void> => {
  try {
    const authReq = req as AuthenticatedRequest;

    if (!authReq.user) {
      res.status(401).json({
        message: 'Unauthorized',
      });
      return;
    }

    const result = await authService.me(authReq.user.id);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateMe: RequestHandler = async (req, res): Promise<void> => {
  try {
    const authReq = req as AuthenticatedRequest;

    if (!authReq.user) {
      res.status(401).json({
        message: 'Unauthorized',
      });
      return;
    }

    const result = await authService.updateMe(
      authReq.user.id,
      (req.body ?? {}) as UpdateMeRequestDto
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const changePassword: RequestHandler = async (req, res): Promise<void> => {
  try {
    const authReq = req as AuthenticatedRequest;

    if (!authReq.user) {
      res.status(401).json({
        message: 'Unauthorized',
      });
      return;
    }

    const result = await authService.changePassword(
      authReq.user.id,
      (req.body ?? {}) as ChangePasswordRequestDto
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const forgotPassword: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.forgotPassword(
      (req.body ?? {}) as ForgotPasswordRequestDto
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const resetPassword: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.resetPassword(
      (req.body ?? {}) as ResetPasswordRequestDto
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const logout: RequestHandler = async (_req, res): Promise<void> => {
  try {
    const result = await authService.logout();

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const authController = {
  register,
  login,
  me,
  updateMe,
  changePassword,
  forgotPassword,
  resetPassword,
  logout,
};