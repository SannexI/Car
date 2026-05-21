import '../entities/document_file_data.dart';
import '../repository/documents_repository.dart';

class DownloadDocumentFileUseCase {
  final DocumentsRepository repository;
  DownloadDocumentFileUseCase(this.repository);

  Future<DocumentFileData> call (String documentId) {
    return repository.downloadDocumentFile(documentId);
  }
}