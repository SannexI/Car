import { NextFunction, Request, RequestHandler, Response } from 'express';
import jwt from 'jsonwebtoken';
import { AppError } from '../errors/app-error';
import {
  AuthJwtPayload,
  AuthUser,
  RequestWithAuthUser,
} from '../types/auth.types';

function extractBearerToken(req: Request): string {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    throw new AppError(401, 'Authorization token is required');
  }

  const token = authHeader.split(' ')[1];

  if (!token) {
    throw new AppError(401, 'Authorization token is required');
  }

  return token;
}

function isAuthJwtPayload(payload: unknown): payload is AuthJwtPayload {
  if (typeof payload !== 'object' || payload === null) {
    return false;
  }

  const candidate = payload as Partial<AuthJwtPayload>;

  return (
    typeof candidate.userId === 'string' &&
    typeof candidate.email === 'string'
  );
}

function verifyToken(token: string): AuthJwtPayload {
  const jwtSecret = process.env.JWT_SECRET;

  if (!jwtSecret) {
    throw new AppError(500, 'JWT_SECRET is not configured');
  }

  const decoded = jwt.verify(token, jwtSecret);

  if (!isAuthJwtPayload(decoded)) {
    throw new AppError(401, 'Invalid token payload');
  }

  return decoded;
}

function setAuthUser(req: Request, user: AuthUser): void {
  const authReq = req as RequestWithAuthUser;
  authReq.user = user;
}

export function getAuthUser(req: Request): AuthUser {
  const authReq = req as RequestWithAuthUser;

  if (!authReq.user) {
    throw new AppError(401, 'Authentication required');
  }

  return authReq.user;
}

export const authMiddleware: RequestHandler = (
  req,
  res: Response,
  next: NextFunction
): void => {
  try {
    const token = extractBearerToken(req);
    const payload = verifyToken(token);

    setAuthUser(req, {
      id: payload.userId,
      email: payload.email,
    });

    next();
  } catch (error) {
    if (error instanceof AppError) {
      res.status(error.statusCode).json({
        message: error.message,
      });
      return;
    }

    res.status(401).json({
      message: 'Invalid or expired token',
    });
  }
};