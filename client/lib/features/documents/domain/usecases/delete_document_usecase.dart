import '../repository/documents_repository.dart';

class DeleteDocumentUseCase {
  final DocumentsRepository repository;

  DeleteDocumentUseCase(this.repository);

  Future<void> call(String documentId) {
    return repository.deleteDocument(documentId);
  }
}