import { Request } from 'express';
import { AppError } from '../errors/app-error';

export function getRequiredParam(req: Request, name: string): string {
  const value = req.params[name];

  if (typeof value !== 'string' || !value.trim()) {
    throw new AppError(400, `Route param "${name}" is required`);
  }

  return value;
}