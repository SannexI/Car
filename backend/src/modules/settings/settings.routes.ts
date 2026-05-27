import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { settingsController } from './settings.controller';

export const settingsRoutes = Router();

settingsRoutes.use(authMiddleware);

settingsRoutes.get('/', settingsController.getSettings);
settingsRoutes.patch('/', settingsController.updateSettings);