import { Request, RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getRequiredParam } from '../../shared/http/get-required-param';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import {
  CreateDiagnosticRecordDto,
  UpdateDiagnosticRecordDto,
} from './dto/diagnostic.dto';

import { diagnosticsService } from './diagnostics.service';

interface RequestWithFile extends Request {
  file?: Express.Multer.File;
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

function sanitizeHeaderFileName(fileName: string): string {
  return fileName.replace(/["\r\n]/g, '_');
}

const getRecords: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const records = await diagnosticsService.getRecords(
      user.id,
      req.query as Record<string, unknown>,
    );

    res.status(200).json({
      records,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getRecordById: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const recordId = getRequiredParam(req, 'id');

    const record = await diagnosticsService.getRecordById(
      user.id,
      recordId,
    );

    res.status(200).json({
      record,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const createRecord: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const dto = (req.body ?? {}) as CreateDiagnosticRecordDto;

    const record = await diagnosticsService.createRecord(user.id, dto);

    res.status(201).json({
      record,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateRecord: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const recordId = getRequiredParam(req, 'id');
    const dto = (req.body ?? {}) as UpdateDiagnosticRecordDto;

    const record = await diagnosticsService.updateRecord(
      user.id,
      recordId,
      dto,
    );

    res.status(200).json({
      record,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteRecord: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const recordId = getRequiredParam(req, 'id');

    const result = await diagnosticsService.deleteRecord(
      user.id,
      recordId,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const uploadAttachment: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const recordId = getRequiredParam(req, 'id');

    const file = (req as RequestWithFile).file;

    if (!file) {
      throw new AppError(400, 'Требуется файл');
    }

    const attachment = await diagnosticsService.uploadAttachment(
      user.id,
      recordId,
      file,
    );

    res.status(201).json({
      attachment,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const readAttachmentFile: RequestHandler = async (
  req,
  res,
): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const recordId = getRequiredParam(req, 'id');
    const attachmentId = getRequiredParam(req, 'attachmentId');

    const file = await diagnosticsService.getAttachmentFile(
      user.id,
      recordId,
      attachmentId,
    );

    const safeFileName = sanitizeHeaderFileName(file.fileName);

    res.setHeader('Cache-Control', 'private, no-store');
    res.setHeader('Content-Type', file.contentType);
    res.setHeader('X-File-Name', encodeURIComponent(file.fileName));
    res.setHeader(
      'Content-Disposition',
      `inline; filename="${safeFileName}"; filename*=UTF-8''${encodeURIComponent(file.fileName)}`,
    );

    res.status(200).send(file.bytes);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteAttachment: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const recordId = getRequiredParam(req, 'id');
    const attachmentId = getRequiredParam(req, 'attachmentId');

    const result = await diagnosticsService.deleteAttachment(
      user.id,
      recordId,
      attachmentId,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const diagnosticsController = {
  getRecords,
  getRecordById,
  createRecord,
  updateRecord,
  deleteRecord,

  uploadAttachment,
  readAttachmentFile,
  deleteAttachment,
};