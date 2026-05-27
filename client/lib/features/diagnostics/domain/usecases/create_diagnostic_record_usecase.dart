import '../entities/diagnostic_record.dart';
import '../repository/diagnostics_repository.dart';

class CreateDiagnosticRecordUseCase {
  final DiagnosticsRepository repository;

  const CreateDiagnosticRecordUseCase(this.repository);

  Future<DiagnosticRecord> call(DiagnosticRecord record) {
    return repository.createDiagnosticRecord(record);
  }
}