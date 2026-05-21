import '../entities/garage_summary.dart';
import '../entities/vehicle.dart';

abstract class GarageRepository {
  Future<Vehicle> getPrimaryVehicle();

  Future<GarageSummary> getGarageSummary({
    required String vehicleId,
    required String month,
  });

  Future<Vehicle> createVehicle({
    required String brand,
    required String model,
    required int year,
    required String vin,
    required int currentOdometer,
    required String photoKey,
  });
}