import '../entities/document_item.dart';
import '../repository/documents_repository.dart';

class CreateDocumentUseCase {
  final DocumentsRepository repository;

  CreateDocumentUseCase(this.repository);

  Future<DocumentItem> call(DocumentItem document) {
    return repository.createDocument(document);
  }
}