import 'dart:typed_data';
import '../entities/document_file_data.dart';
import '../entities/document_item.dart';

abstract class DocumentsRepository {
  Future<List<DocumentItem>> getDocuments({
    String? vehicleId,
    String? type,
  });

  Future<DocumentItem> createDocument(DocumentItem document);

  Future<DocumentItem> updateDocument(DocumentItem document);

  Future<void> deleteDocument(String documentId);

  Future<DocumentItem> uploadDocumentFile({
    required String documentId,
    required String fileName,
    required Uint8List bytes,
  });

  Future<DocumentFileData> downloadDocumentFile(String documentId);
}

