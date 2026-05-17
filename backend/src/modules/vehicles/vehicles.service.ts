import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import {
  CreateVehicleRequestDto,
  DeleteVehicleResponseDto,
  UpdateVehicleRequestDto,
  VehicleResponseDto,
  VehicleSingleResponseDto,
  VehiclesListResponseDto,
  VehiclePhotoOptionsResponseDto,
} from './dto/vehicle.dto';

import {
  VEHICLE_PHOTO_OPTIONS,
  getDefaultVehiclePhotoKey,
  isVehiclePhotoKey,
} from './vehicle-photo-options';

const vehicleSelect = {
  id: true,
  brand: true,
  model: true,
  year: true,
  vin: true,
  licensePlate: true,
  fuelType: true,
  currentOdometer: true,
  photoKey: true,
  photoUrl: true,
  isPrimary: true,
  createdAt: true,
  updatedAt: true,
} as const;

type VehicleFromDb = {
  id: string;
  brand: string;
  model: string;
  year: number;

  vin: string | null;
  licensePlate: string | null;
  fuelType: string | null;
  currentOdometer: number;

  photoKey: string;
  photoUrl: string | null;

  isPrimary: boolean;

  createdAt: Date;
  updatedAt: Date;
};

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

function isNonEmptyString(value: unknown): value is string {
  return typeof value === 'string' && value.trim().length > 0;
}

function toVehicleDto(vehicle: VehicleFromDb): VehicleResponseDto {
  return {
    id: vehicle.id,
    brand: vehicle.brand,
    model: vehicle.model,
    year: vehicle.year,

    vin: vehicle.vin,
    licensePlate: vehicle.licensePlate,
    fuelType: vehicle.fuelType,
    currentOdometer: vehicle.currentOdometer,

    photoKey: vehicle.photoKey,
    photoUrl: vehicle.photoUrl,

    isPrimary: vehicle.isPrimary,

    createdAt: vehicle.createdAt.toISOString(),
    updatedAt: vehicle.updatedAt.toISOString(),
  };
}

function validateYear(year: unknown): number {
  if (typeof year !== 'number' || !Number.isInteger(year)) {
    throw new AppError(400, 'Vehicle year must be an integer');
  }

  const maxYear = new Date().getFullYear() + 1;

  if (year < 1900 || year > maxYear) {
    throw new AppError(
      400,
      `Vehicle year must be between 1900 and ${maxYear}`
    );
  }

  return year;
}

function validateOdometer(value: unknown): number {
  if (value === undefined || value === null) {
    return 0;
  }

  if (typeof value !== 'number' || !Number.isInteger(value) || value < 0) {
    throw new AppError(400, 'Current odometer must be a positive integer');
  }

  return value;
}

function normalizeOptionalString(value: unknown): string | null | undefined {
  if (value === undefined) {
    return undefined;
  }

  if (value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, 'Invalid string value');
  }

  const trimmed = value.trim();

  return trimmed.length > 0 ? trimmed : null;
}

function normalizePhotoKey(value: unknown): string {
  if (value === undefined || value === null || value === '') {
    return getDefaultVehiclePhotoKey();
  }

  if (!isVehiclePhotoKey(value)) {
    throw new AppError(400, 'Invalid vehicle photo key');
  }

  return value;
}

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
    vehicleId: string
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
    input: CreateVehicleRequestDto
  ): Promise<VehicleSingleResponseDto> {
    if (!isNonEmptyString(input.brand) || !isNonEmptyString(input.model)) {
      throw new AppError(400, 'Brand and model are required');
    }

    const brand = input.brand.trim();
    const model = input.model.trim();
    const year = validateYear(input.year);
    const currentOdometer = validateOdometer(input.currentOdometer);

    const vin = normalizeOptionalString(input.vin);
    const licensePlate = normalizeOptionalString(input.licensePlate);
    const fuelType = normalizeOptionalString(input.fuelType);
    const photoUrl = normalizeOptionalString(input.photoUrl);
    const photoKey = normalizePhotoKey(input.photoKey);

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
        isPrimary: input.isPrimary ?? false,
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
    input: UpdateVehicleRequestDto
  ): Promise<VehicleSingleResponseDto> {
    const existingVehicle = await prisma.vehicle.findFirst({
      where: {
        id: vehicleId,
        userId,
      },
    });

    if (!existingVehicle) {
      throw new AppError(404, 'Vehicle not found');
    }

    const data: VehicleUpdateData = {};

    if (input.brand !== undefined) {
      if (!isNonEmptyString(input.brand)) {
        throw new AppError(400, 'Brand cannot be empty');
      }

      data.brand = input.brand.trim();
    }

    if (input.model !== undefined) {
      if (!isNonEmptyString(input.model)) {
        throw new AppError(400, 'Model cannot be empty');
      }

      data.model = input.model.trim();
    }

    if (input.year !== undefined) {
      data.year = validateYear(input.year);
    }

    if (input.currentOdometer !== undefined) {
      data.currentOdometer = validateOdometer(input.currentOdometer);
    }

    if (input.vin !== undefined) {
      data.vin = normalizeOptionalString(input.vin);
    }

    if (input.licensePlate !== undefined) {
      data.licensePlate = normalizeOptionalString(input.licensePlate);
    }

    if (input.fuelType !== undefined) {
      data.fuelType = normalizeOptionalString(input.fuelType);
    }

    if (input.photoUrl !== undefined) {
      data.photoUrl = normalizeOptionalString(input.photoUrl);
    }

    if (input.photoKey !== undefined) {
      data.photoKey = normalizePhotoKey(input.photoKey);
    }

    if (input.isPrimary !== undefined) {
      data.isPrimary = input.isPrimary;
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
    vehicleId: string
  ): Promise<DeleteVehicleResponseDto> {
    const existingVehicle = await prisma.vehicle.findFirst({
      where: {
        id: vehicleId,
        userId,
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