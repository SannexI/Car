import '../entities/garage_summary.dart';
import '../repository/garage_repository.dart';

class GetGarageSummaryUseCase {
  final GarageRepository repository;

  GetGarageSummaryUseCase(this.repository);

  Future<GarageSummary> call({
    required String vehicleId,
    required String month,
  }) {
    return repository.getGarageSummary(
      vehicleId: vehicleId,
      month: month,
    );
  }
}