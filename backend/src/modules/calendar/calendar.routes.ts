import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { calendarController } from './calendar.controller';

export const calendarRoutes = Router();

calendarRoutes.use(authMiddleware);

calendarRoutes.get('/', calendarController.getCalendarEvents);
calendarRoutes.post('/', calendarController.createCalendarEvent);

calendarRoutes.get('/meta', calendarController.getMeta);

calendarRoutes.get('/:id', calendarController.getCalendarEventById);
calendarRoutes.patch('/:id', calendarController.updateCalendarEvent);
calendarRoutes.delete('/:id', calendarController.deleteCalendarEvent);