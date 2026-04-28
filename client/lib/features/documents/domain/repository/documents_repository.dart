import '../entities/document_item.dart';

abstract class DocumentsRepository {
  Future<List<DocumentItem>> getDocument();
}