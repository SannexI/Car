import '../entities/diagnostic_record.dart';
import '../repository/diagnostics_repository.dart';

class GetDiagnosticsHistoryUseCase {
  final DiagnosticsRepository repository;

  const GetDiagnosticsHistoryUseCase(this.repository);

  Future<List<DiagnosticRecord>> call({
    String? vehicleId,
    String? severity,
    String? status,
  }) {
    return repository.getDiagnosticsHistory(
      vehicleId: vehicleId,
      severity: severity,
      status: status,
    );
  }
}