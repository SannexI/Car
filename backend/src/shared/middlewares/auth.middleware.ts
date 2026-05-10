import { NextFunction, RequestHandler, Response } from 'express';
import jwt from 'jsonwebtoken';
import { AuthenticatedRequest, JwtPayload } from '../types/auth.types';

export const authMiddleware: RequestHandler = (
  req,
  res: Response,
  next: NextFunction
): void => {
  try {
    const authReq = req as AuthenticatedRequest;
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({
        message: 'Authorization token is required',
      });
      return;
    }

    const token = authHeader.split(' ')[1];
    const jwtSecret = process.env.JWT_SECRET;

    if (!jwtSecret) {
      res.status(500).json({
        message: 'JWT_SECRET is not configured',
      });
      return;
    }

    const decoded = jwt.verify(token, jwtSecret) as JwtPayload;

    authReq.user = {
      id: decoded.userId,
      email: decoded.email,
    };

    next();
  } catch (error) {
    res.status(401).json({
      message: 'Invalid or expired token',
    });
  }
};