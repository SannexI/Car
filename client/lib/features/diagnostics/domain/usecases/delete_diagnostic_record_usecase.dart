import '../repository/diagnostics_repository.dart';

class DeleteDiagnosticRecordUseCase {
  final DiagnosticsRepository repository;

  const DeleteDiagnosticRecordUseCase(this.repository);

  Future<void> call(String recordId) {
    return repository.deleteDiagnosticRecord(recordId);
  }
}