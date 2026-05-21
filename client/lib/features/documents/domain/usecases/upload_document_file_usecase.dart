import 'dart:typed_data';

import '../entities/document_item.dart';
import '../repository/documents_repository.dart';

class UploadDocumentFileUseCase {
  final DocumentsRepository repository;
  UploadDocumentFileUseCase(this.repository);

  Future<DocumentItem> call({
    required String documentId,
    required String fileName,
    required Uint8List bytes,
  }) {
    return repository.uploadDocumentFile(
      documentId: documentId,
      fileName: fileName,
      bytes: bytes,
    );
  }
}

