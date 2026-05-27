import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { diagnosticsController } from './diagnostics.controller';
import { handleDiagnosticAttachmentUpload } from './upload/diagnostic-attachment-upload';

export const diagnosticsRoutes = Router();

diagnosticsRoutes.use(authMiddleware);

diagnosticsRoutes.get('/', diagnosticsController.getRecords);
diagnosticsRoutes.post('/', diagnosticsController.createRecord);

diagnosticsRoutes.get(
  '/:id/attachments/:attachmentId/file',
  diagnosticsController.readAttachmentFile,
);

diagnosticsRoutes.post(
  '/:id/attachments',
  handleDiagnosticAttachmentUpload,
  diagnosticsController.uploadAttachment,
);

diagnosticsRoutes.delete(
  '/:id/attachments/:attachmentId',
  diagnosticsController.deleteAttachment,
);

diagnosticsRoutes.get('/:id', diagnosticsController.getRecordById);
diagnosticsRoutes.patch('/:id', diagnosticsController.updateRecord);
diagnosticsRoutes.delete('/:id', diagnosticsController.deleteRecord);