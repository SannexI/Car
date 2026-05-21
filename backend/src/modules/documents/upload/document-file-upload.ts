import path from 'path';
import multer from 'multer';
import { RequestHandler } from 'express';

import { AppError } from '../../../shared/errors/app-error';

const allowedMimeTypes = new Set([
  'application/pdf',
  'image/jpeg',
  'image/png',
  'image/webp',
  'application/octet-stream',
]);

const allowedExtensions = new Set([
  '.pdf',
  '.jpg',
  '.jpeg',
  '.png',
  '.webp',
]);

const documentFileUpload = multer({
  storage: multer.memoryStorage(),

  limits: {
    fileSize: 10 * 1024 * 1024,
  },

  fileFilter: (_req, file, callback) => {
    const extension = path.extname(file.originalname).toLowerCase();

    const isAllowedByMime = allowedMimeTypes.has(file.mimetype);
    const isAllowedByExtension = allowedExtensions.has(extension);

    if (!isAllowedByMime && !isAllowedByExtension) {
      callback(
        new AppError(400, 'Принимаются только PDF-файлы и изображения'),
      );
      return;
    }

    callback(null, true);
  },
});

export const handleDocumentFileUpload: RequestHandler = (req, res, next) => {
  documentFileUpload.single('file')(req, res, (error) => {
    if (!error) {
      next();
      return;
    }

    if (error instanceof AppError) {
      res.status(error.statusCode).json({
        message: error.message,
      });
      return;
    }

    if (error instanceof multer.MulterError) {
      if (error.code === 'LIMIT_FILE_SIZE') {
        res.status(400).json({
          message: 'Файл слишком большой. Максимум 10 МБ',
        });
        return;
      }

      res.status(400).json({
        message: error.message,
      });
      return;
    }

    console.error(error);

    res.status(400).json({
      message: 'Не удалось загрузить файл',
    });
  });
};



//Памятка для себя (делал впервые):

//Создаёт папку uploads/documents. Разрешает PDF, JPG, PNG, WEBP. Ограничивает размер файла до 10 МБ. Сохраняет файл с уникальным именем.
