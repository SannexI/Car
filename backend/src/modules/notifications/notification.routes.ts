import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';

import { notificationsController } from './notifications.controller';

const router = Router();

router.get(
  '/',
  authMiddleware,
  notificationsController.getNotifications,
);

router.get(
  '/unread-count',
  authMiddleware,
  notificationsController.getUnreadCount,
);

router.patch(
  '/read-all',
  authMiddleware,
  notificationsController.markAllNotificationsAsRead,
);

router.patch(
  '/:id/read',
  authMiddleware,
  notificationsController.markNotificationAsRead,
);

router.delete(
  '/:id',
  authMiddleware,
  notificationsController.deleteNotification,
);

export const notificationsRoutes = router;
