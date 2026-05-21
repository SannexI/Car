import { Prisma } from '@prisma/client';

import { VehicleResponseDto } from '../dto/vehicle.dto';

export const vehicleSelect = Prisma.validator<Prisma.VehicleSelect>()({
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
});

export type VehiclePayload = Prisma.VehicleGetPayload<{
  select: typeof vehicleSelect;
}>;

export function toVehicleDto(vehicle: VehiclePayload): VehicleResponseDto {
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