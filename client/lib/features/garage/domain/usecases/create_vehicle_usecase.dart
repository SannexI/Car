import '../entities/vehicle.dart';
import '../repository/garage_repository.dart';

class CreateVehicleUseCase {
  final GarageRepository repository;

  CreateVehicleUseCase(this.repository);

  Future<Vehicle> call({
    required String brand,
    required String model,
    required int year,
    required String vin,
    required int currentOdometer,
    required String photoKey,
  }) {
    return repository.createVehicle(
      brand: brand,
      model: model,
      year: year,
      vin: vin,
      currentOdometer: currentOdometer,
      photoKey: photoKey,
    );
  }
}