import 'dart:typed_data';

import '../entities/diagnostic_attachment.dart';
import '../repository/diagnostics_repository.dart';

class UploadDiagnosticAttachmentUseCase {
  final DiagnosticsRepository repository;

  const UploadDiagnosticAttachmentUseCase(this.repository);

  Future<DiagnosticAttachment> call({
    required String recordId,
    required String fileName,
    required Uint8List bytes,
  }) {
    return repository.uploadDiagnosticAttachment(
      recordId: recordId,
      fileName: fileName,
      bytes: bytes,
    );
  }
}