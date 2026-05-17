class VehiclePhotoAssets {
  final String key;
  final String title;
  final String assetPath;

  const VehiclePhotoAssets({
    required this.key,
    required this.assetPath,
    required this.title,
  });
}

const vehiclePhotoAssets = [
  VehiclePhotoAssets(
    key: 'ford_focus_silver',
    title: 'Ford Focus серебристый',
    assetPath: 'assets/images/ford.png',
  ),
  VehiclePhotoAssets(
    key: 'ford_focus_blue',
    title: 'Ford Focus синий',
    assetPath: 'assets/images/toyota.png',
  ),
  VehiclePhotoAssets(
    key: 'bmw_dark',
    title: 'BMW тёмный',
    assetPath: 'assets/images/bmw.png',
  ),
];

String vehicleAssetPathByKey(String? key) {
  return vehiclePhotoAssets
      .firstWhere(
        (item) => item.key == key,
        orElse: () => vehiclePhotoAssets.first,
      )
      .assetPath;
}