import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { documentsController } from './documents.controller';
import { handleDocumentFileUpload } from './upload/document-file-upload';

export const documentsRoutes = Router();

documentsRoutes.use(authMiddleware);

documentsRoutes.get('/', documentsController.getDocuments);
documentsRoutes.post('/', documentsController.createDocument);


documentsRoutes.get(
  '/:id/file',
  documentsController.readDocumentFile,
);

documentsRoutes.post(
  '/:id/file',
  handleDocumentFileUpload,
  documentsController.uploadDocumentFile,
);

documentsRoutes.get('/:id', documentsController.getDocumentById);
documentsRoutes.patch('/:id', documentsController.updateDocument);
documentsRoutes.delete('/:id', documentsController.deleteDocument);