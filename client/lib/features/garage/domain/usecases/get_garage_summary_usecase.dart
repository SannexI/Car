import '../entities/garage_summary.dart';
import '../repository/garage_repository.dart';

class GetGarageSummaryUseCase {
  final GarageRepository repository;
  GetGarageSummaryUseCase(this.repository);
  

  Future<GarageSummary> call() {
    return repository.getGarageSummary();
  }
}