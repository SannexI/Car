import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import {
  CreateVehicleRequestDto,
  DeleteVehicleResponseDto,
  UpdateVehicleRequestDto,
  VehiclePhotoOptionsResponseDto,
  VehicleSingleResponseDto,
  VehiclesListResponseDto,
} from './dto/vehicle.dto';

import {
  vehicleSelect,
  toVehicleDto,
} from './mapper/vehicle.mapper';

import {
  normalizeOptionalVehicleString,
  normalizeVehiclePhotoKey,
  validateOptionalVehicleBoolean,
  validateRequiredVehicleString,
  validateVehicleOdometer,
  validateVehicleYear,
} from './validator/vehicle.validators';

import { VEHICLE_PHOTO_OPTIONS } from './vehicle-photo-options';

type VehicleUpdateData = {
  brand?: string;
  model?: string;
  year?: number;

  vin?: string | null;
  licensePlate?: string | null;
  fuelType?: string | null;
  currentOdometer?: number;

  photoKey?: string;
  photoUrl?: string | null;

  isPrimary?: boolean;
};

export const vehiclesService = {
  getPhotoOptions(): VehiclePhotoOptionsResponseDto {
    return {
      options: VEHICLE_PHOTO_OPTIONS.map((option) => ({
        key: option.key,
        title: option.title,
      })),
    };
  },

  async getVehicles(userId: string): Promise<VehiclesListResponseDto> {
    const vehicles = await prisma.vehicle.findMany({
      where: {
        userId,
      },
      orderBy: {
        createdAt: 'desc',
      },
      select: vehicleSelect,
    });

    return {
      vehicles: vehicles.map(toVehicleDto),
    };
  },

  async getVehicleById(
    userId: string,
    vehicleId: string,
  ): Promise<VehicleSingleResponseDto> {
    const vehicle = await prisma.vehicle.findFirst({
      where: {
        id: vehicleId,
        userId,
      },
      select: vehicleSelect,
    });

    if (!vehicle) {
      throw new AppError(404, 'Vehicle not found');
    }

    return {
      vehicle: toVehicleDto(vehicle),
    };
  },

  async createVehicle(
    userId: string,
    input: CreateVehicleRequestDto,
  ): Promise<VehicleSingleResponseDto> {
    const brand = validateRequiredVehicleString(input.brand, 'Brand');
    const model = validateRequiredVehicleString(input.model, 'Model');
    const year = validateVehicleYear(input.year);
    const currentOdometer = validateVehicleOdometer(input.currentOdometer);

    const vin = normalizeOptionalVehicleString(input.vin, 'VIN');
    const licensePlate = normalizeOptionalVehicleString(
      input.licensePlate,
      'License plate',
    );
    const fuelType = normalizeOptionalVehicleString(
      input.fuelType,
      'Fuel type',
    );
    const photoUrl = normalizeOptionalVehicleString(
      input.photoUrl,
      'Photo URL',
    );
    const photoKey = normalizeVehiclePhotoKey(input.photoKey);

    const isPrimary =
      validateOptionalVehicleBoolean(input.isPrimary, 'isPrimary') ?? false;

    const vehicle = await prisma.vehicle.create({
      data: {
        userId,
        brand,
        model,
        year,
        currentOdometer,
        vin,
        licensePlate,
        fuelType,
        photoKey,
        photoUrl,
        isPrimary,
      },
      select: vehicleSelect,
    });

    return {
      vehicle: toVehicleDto(vehicle),
    };
  },

  async updateVehicle(
    userId: string,
    vehicleId: string,
    input: UpdateVehicleRequestDto,
  ): Promise<VehicleSingleResponseDto> {
    const existingVehicle = await prisma.vehicle.findFirst({
      where: {
        id: vehicleId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existingVehicle) {
      throw new AppError(404, 'Vehicle not found');
    }

    const data: VehicleUpdateData = {};

    if (input.brand !== undefined) {
      data.brand = validateRequiredVehicleString(input.brand, 'Brand');
    }

    if (input.model !== undefined) {
      data.model = validateRequiredVehicleString(input.model, 'Model');
    }

    if (input.year !== undefined) {
      data.year = validateVehicleYear(input.year);
    }

    if (input.currentOdometer !== undefined) {
      data.currentOdometer = validateVehicleOdometer(input.currentOdometer);
    }

    if (input.vin !== undefined) {
      data.vin = normalizeOptionalVehicleString(input.vin, 'VIN');
    }

    if (input.licensePlate !== undefined) {
      data.licensePlate = normalizeOptionalVehicleString(
        input.licensePlate,
        'License plate',
      );
    }

    if (input.fuelType !== undefined) {
      data.fuelType = normalizeOptionalVehicleString(
        input.fuelType,
        'Fuel type',
      );
    }

    if (input.photoUrl !== undefined) {
      data.photoUrl = normalizeOptionalVehicleString(
        input.photoUrl,
        'Photo URL',
      );
    }

    if (input.photoKey !== undefined) {
      data.photoKey = normalizeVehiclePhotoKey(input.photoKey);
    }

    if (input.isPrimary !== undefined) {
      data.isPrimary = validateOptionalVehicleBoolean(
        input.isPrimary,
        'isPrimary',
      );
    }

    if (Object.keys(data).length === 0) {
      throw new AppError(400, 'Nothing to update');
    }

    const vehicle = await prisma.vehicle.update({
      where: {
        id: vehicleId,
      },
      data,
      select: vehicleSelect,
    });

    return {
      vehicle: toVehicleDto(vehicle),
    };
  },

  async deleteVehicle(
    userId: string,
    vehicleId: string,
  ): Promise<DeleteVehicleResponseDto> {
    const existingVehicle = await prisma.vehicle.findFirst({
      where: {
        id: vehicleId,
        userId,
      },
      select: {
        id: true,
      },
    });

    if (!existingVehicle) {
      throw new AppError(404, 'Vehicle not found');
    }

    await prisma.vehicle.delete({
      where: {
        id: vehicleId,
      },
    });

    return {
      message: 'Vehicle deleted successfully',
    };
  },
};