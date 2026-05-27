import '../entities/diagnostic_record.dart';
import '../repository/diagnostics_repository.dart';

class UpdateDiagnosticRecordUseCase {
  final DiagnosticsRepository repository;

  const UpdateDiagnosticRecordUseCase(this.repository);

  Future<DiagnosticRecord> call(DiagnosticRecord record) {
    return repository.updateDiagnosticRecord(record);
  }
}