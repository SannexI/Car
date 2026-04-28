import '../entities/document_item.dart';
import '../repository/documents_repository.dart';

class GetDocumentsUseCase {
  final DocumentsRepository repository;

  GetDocumentsUseCase(this.repository);

  Future<List<DocumentItem>> call() {
    return repository.getDocument();
  }
}