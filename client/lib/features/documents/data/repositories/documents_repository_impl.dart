import '../mocks/documents_mock_data.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/repository/documents_repository.dart';

class DocumentsRepositoryImpl implements DocumentsRepository {
  @override
  Future<List<DocumentItem>> getDocument() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return mockDocuments;
  }
}