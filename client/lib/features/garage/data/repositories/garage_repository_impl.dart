import '../../domain/entities/garage_summary.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repository/garage_repository.dart';
import '../mocks/garage_mock_data.dart';

class GarageRepositoryImpl implements GarageRepository{
  @override 
  Future<Vehicle> getPrimaryVehicle() async{
    await Future.delayed(const Duration(milliseconds: 700));
    return mockVehicle;
  }
  
  @override
  Future<GarageSummary> getGarageSummary() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockGarageSummary;
  }
}

