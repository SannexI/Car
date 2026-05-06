import 'package:flutter/material.dart';

import '../../data/repositories/documents_repository_impl.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/usecases/get_documents_usecase.dart';

class DocumentsController extends ChangeNotifier {
  final GetDocumentsUseCase _getDocumentsUseCase;

  DocumentsController({
    GetDocumentsUseCase? getDocumentsUseCase,
  }) : _getDocumentsUseCase =
            getDocumentsUseCase ?? GetDocumentsUseCase(DocumentsRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;
  List<DocumentItem> documents = [];

  Future<void> loadDocuments() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      documents = await _getDocumentsUseCase();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void addDocument({
    required String type,
    required String title,
    required String description,
    DateTime? expiresAt,
    String? fileUrl,
  }) {
    final document = DocumentItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      title: title,
      description: description,
      expiresAt: expiresAt,
      fileUrl: fileUrl,
    );

    documents = [document, ...documents];
    notifyListeners();
  }

  void updateDocument({
    required String id,
    required String type,
    required String title,
    required String description,
    DateTime? expiresAt,
    String? fileUrl,
  }) {
    documents = documents.map((document) {
      if (document.id != id) {
        return document;
      }

      return DocumentItem(
        id: document.id,
        type: type,
        title: title,
        description: description,
        expiresAt: expiresAt,
        fileUrl: fileUrl,
      );
    }).toList();

    notifyListeners();
  }

  void deleteDocument(String id) {
    documents = documents.where((document) => document.id != id).toList();
    notifyListeners();
  }
}