import '../entities/diagnostic_record.dart';
import '../repository/diagnostics_repository.dart';

class GetDiagnosticsHistoryUseCase {
  final DiagnosticsRepository repository;

  const GetDiagnosticsHistoryUseCase(this.repository);

  Future<List<DiagnosticRecord>> call () {
    return repository.getDiagnosticsHistory();
  }
}