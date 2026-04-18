import '../entities/garage_summary.dart';
import '../entities/vehicle.dart';

abstract class GarageRepository {
  Future<Vehicle> getPrimaryVehicle();
  Future<GarageSummary> getGarageSummary();
}