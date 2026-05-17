import { RequestHandler, Response } from 'express';
import { AppError } from '../../shared/errors/app-error';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';
import { getRequiredParam } from '../../shared/http/get-required-param';
import { vehiclesService } from './vehicles.service';

import {
  CreateVehicleRequestDto,
  UpdateVehicleRequestDto,
} from './dto/vehicle.dto';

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

const getVehicles: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await vehiclesService.getVehicles(user.id);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getVehicleById: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const vehicleId = getRequiredParam(req, 'id');

    const result = await vehiclesService.getVehicleById(user.id, vehicleId);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const createVehicle: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const result = await vehiclesService.createVehicle(
      user.id,
      (req.body ?? {}) as CreateVehicleRequestDto,
    );

    res.status(201).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateVehicle: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const vehicleId = getRequiredParam(req, 'id');

    const result = await vehiclesService.updateVehicle(
      user.id,
      vehicleId,
      (req.body ?? {}) as UpdateVehicleRequestDto,
    );

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteVehicle: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const vehicleId = getRequiredParam(req, 'id');

    const result = await vehiclesService.deleteVehicle(user.id, vehicleId);

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getPhotoOptions: RequestHandler = async (_req, res): Promise<void> => {
  try {
    const result = await vehiclesService.getPhotoOptions();

    res.status(200).json(result);
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const vehiclesController = {
  getVehicles,
  getVehicleById,
  createVehicle,
  updateVehicle,
  deleteVehicle,
  getPhotoOptions,
};