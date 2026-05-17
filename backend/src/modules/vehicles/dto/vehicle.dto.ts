export type VehicleResponseDto = {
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
  
    createdAt: string;
    updatedAt: string;
  };
  
  export type VehiclesListResponseDto = {
    vehicles: VehicleResponseDto[];
  };
  
  export type VehicleSingleResponseDto = {
    vehicle: VehicleResponseDto;
  };
  
  export type CreateVehicleRequestDto = {
    brand: string;
    model: string;
    year: number;
  
    vin?: string | null;
    licensePlate?: string | null;
    fuelType?: string | null;
    currentOdometer?: number;
  
    photoKey?: string;
    photoUrl?: string | null;
  
    isPrimary?: boolean;
  };
  
  export type UpdateVehicleRequestDto = {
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
  
  export type DeleteVehicleResponseDto = {
    message: string;
  };
  
  export type VehiclePhotoOptionDto = {
    key: string;
    title: string;
  };
  
  export type VehiclePhotoOptionsResponseDto = {
    options: VehiclePhotoOptionDto[];
  };