import { RequestHandler, Response } from 'express';

import { authService } from './auth.service';
import { AppError } from '../../shared/errors/app-error';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { RegisterRequestDto } from './dto/register.dto';

import {
  LoginRequestDto,
  UpdateMeRequestDto,
  ChangePasswordRequestDto,
  ForgotPasswordRequestDto,
  ResetPasswordRequestDto,
} from './dto/auth.dto';

const ACCESS_TOKEN_COOKIE_NAME = 'accessToken';
const ACCESS_TOKEN_COOKIE_MAX_AGE = 7 * 24 * 60 * 60 * 1000;

function getAccessTokenCookieOptions() {
  return {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'lax' as const,
    path: '/',
    maxAge: ACCESS_TOKEN_COOKIE_MAX_AGE,
  };
}

function setAccessTokenCookie(res: Response, token: string): void {
  res.cookie(
    ACCESS_TOKEN_COOKIE_NAME,
    token,
    getAccessTokenCookieOptions(),
  );
}

function clearAccessTokenCookie(res: Response): void {
  res.clearCookie(ACCESS_TOKEN_COOKIE_NAME, {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    sameSite: 'lax',
    path: '/',
  });
}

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
      (req.body ?? {}) as RegisterRequestDto,
    );

    setAccessTokenCookie(res, result.token);

    res.status(201).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const login: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.login(
      (req.body ?? {}) as LoginRequestDto,
    );

    setAccessTokenCookie(res, result.token);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const me: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await authService.me(user.id);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateMe: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await authService.updateMe(
      user.id,
      (req.body ?? {}) as UpdateMeRequestDto,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const changePassword: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await authService.changePassword(
      user.id,
      (req.body ?? {}) as ChangePasswordRequestDto,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const forgotPassword: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.forgotPassword(
      (req.body ?? {}) as ForgotPasswordRequestDto,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const resetPassword: RequestHandler = async (req, res): Promise<void> => {
  try {
    const result = await authService.resetPassword(
      (req.body ?? {}) as ResetPasswordRequestDto,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const logout: RequestHandler = async (_req, res): Promise<void> => {
  try {
    const result = await authService.logout();

    clearAccessTokenCookie(res);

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