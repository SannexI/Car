import '../entities/vehicle.dart';
import '../repository/garage_repository.dart';

class GetPrimaryVehicleUseCase {
  final GarageRepository repository;
  GetPrimaryVehicleUseCase(this.repository);
  

  Future<Vehicle> call() {
    return repository.getPrimaryVehicle();
  }
}