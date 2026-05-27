import { Router } from 'express';

import { authMiddleware } from '../../shared/middlewares/auth.middleware';

import { pushDevicesController } from './push-devices.controller';

const router = Router();

router.post(
  '/',
  authMiddleware,
  pushDevicesController.registerDevice,
);

router.get(
  '/',
  authMiddleware,
  pushDevicesController.getDevices,
);

router.delete(
  '/current',
  authMiddleware,
  pushDevicesController.deactivateCurrentDevice,
);

router.patch(
  '/deactivate',
  authMiddleware,
  pushDevicesController.deactivateCurrentDevice,
);

router.patch(
  '/deactivate-all',
  authMiddleware,
  pushDevicesController.deactivateAllDevices,
);

export const pushDevicesRoutes = router;
