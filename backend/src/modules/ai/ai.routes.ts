import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { aiController } from './ai.controller';

export const aiRoutes = Router();

aiRoutes.use(authMiddleware);

aiRoutes.get('/messages', aiController.getMessages);
aiRoutes.post('/messages', aiController.sendMessage);
aiRoutes.delete('/messages', aiController.clearMessages);