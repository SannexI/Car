export const VEHICLE_PHOTO_OPTIONS = [
  {
    key: 'ford_focus_silver',
    title: 'Ford Focus серебристый',
  },
  {
    key: 'ford_focus_blue',
    title: 'Ford Focus синий',
  },
  {
    key: 'bmw_dark',
    title: 'BMW тёмный',
  },
] as const;

export type VehiclePhotoKey = (typeof VEHICLE_PHOTO_OPTIONS)[number]['key'];

export function isVehiclePhotoKey(value: unknown): value is VehiclePhotoKey {
  return (
    typeof value === 'string' &&
    VEHICLE_PHOTO_OPTIONS.some((option) => option.key === value)
  );
}

export function getDefaultVehiclePhotoKey(): VehiclePhotoKey {
  return 'ford_focus_silver';
}