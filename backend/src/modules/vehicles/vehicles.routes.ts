import { Router } from 'express';
import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { vehiclesController } from './vehicles.controller';

export const vehiclesRoutes = Router();

vehiclesRoutes.use(authMiddleware);

vehiclesRoutes.get('/photo-options', vehiclesController.getPhotoOptions);

vehiclesRoutes.get('/', vehiclesController.getVehicles);
vehiclesRoutes.post('/', vehiclesController.createVehicle);

vehiclesRoutes.get('/:id', vehiclesController.getVehicleById);
vehiclesRoutes.patch('/:id', vehiclesController.updateVehicle);
vehiclesRoutes.delete('/:id', vehiclesController.deleteVehicle);
