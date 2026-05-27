import '../repository/diagnostics_repository.dart';

class DeleteDiagnosticAttachmentUseCase {
  final DiagnosticsRepository repository;

  const DeleteDiagnosticAttachmentUseCase(this.repository);

  Future<void> call({
    required String recordId,
    required String attachmentId,
  }) {
    return repository.deleteDiagnosticAttachment(
      recordId: recordId,
      attachmentId: attachmentId,
    );
  }
}