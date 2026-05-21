import { Request, RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getRequiredParam } from '../../shared/http/get-required-param';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';

import { documentsService } from './documents.service';

import {
  CreateDocumentDto,
  UpdateDocumentDto,
} from './dto/document.dto';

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

const getDocuments: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const documents = await documentsService.getDocuments(
      user.id,
      req.query as Record<string, unknown>,
    );

    res.status(200).json({
      documents,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getDocumentById: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const documentId = getRequiredParam(req, 'id');

    const document = await documentsService.getDocumentById(
      user.id,
      documentId,
    );

    res.status(200).json({
      document,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const createDocument: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const dto = (req.body ?? {}) as CreateDocumentDto;

    const document = await documentsService.createDocument(user.id, dto);

    res.status(201).json({
      document,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateDocument: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const documentId = getRequiredParam(req, 'id');
    const dto = (req.body ?? {}) as UpdateDocumentDto;

    const document = await documentsService.updateDocument(
      user.id,
      documentId,
      dto,
    );

    res.status(200).json({
      document,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const uploadDocumentFile: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const documentId = getRequiredParam(req, 'id');

    const file = (req as RequestWithFile).file;

    if (!file) {
      throw new AppError(400, 'Требуется файл');
    }

    const document = await documentsService.uploadDocumentFile(
      user.id,
      documentId,
      file,
    );

    res.status(200).json({
      document,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const readDocumentFile: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const documentId = getRequiredParam(req, 'id');

    const file = await documentsService.getDocumentFile(
      user.id,
      documentId,
    );

    const safeFileName = sanitizeHeaderFileName(file.fileName);

    res.setHeader('Cache-Control', 'private, no-store');
    res.setHeader('Content-Type', file.contentType);
    res.setHeader(
      'Content-Disposition',
      `inline; filename="${safeFileName}"; filename*=UTF-8''${encodeURIComponent(file.fileName)}`,
    );

    res.status(200).send(file.bytes);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteDocument: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const documentId = getRequiredParam(req, 'id');

    const result = await documentsService.deleteDocument(
      user.id,
      documentId,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const documentsController = {
  getDocuments,
  getDocumentById,
  createDocument,
  updateDocument,
  uploadDocumentFile,
  readDocumentFile,
  deleteDocument,
};