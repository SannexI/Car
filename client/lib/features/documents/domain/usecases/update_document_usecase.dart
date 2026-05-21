import '../entities/document_item.dart';
import '../repository/documents_repository.dart';

class UpdateDocumentUseCase {
  final DocumentsRepository repository;
  UpdateDocumentUseCase(this.repository);

  Future<DocumentItem> call (DocumentItem document) {
    return repository.updateDocument(document);
  }
}