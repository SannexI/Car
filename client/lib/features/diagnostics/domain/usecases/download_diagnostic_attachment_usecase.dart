import '../entities/diagnostic_file_data.dart';
import '../repository/diagnostics_repository.dart';

class DownloadDiagnosticAttachmentUseCase {
  final DiagnosticsRepository repository;

  const DownloadDiagnosticAttachmentUseCase(this.repository);

  Future<DiagnosticFileData> call({
    required String recordId,
    required String attachmentId,
  }) {
    return repository.downloadDiagnosticAttachment(
      recordId: recordId,
      attachmentId: attachmentId,
    );
  }
}