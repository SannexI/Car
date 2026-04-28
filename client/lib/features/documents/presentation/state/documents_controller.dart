import 'package:flutter/material.dart';

import '../../data/repositories/documents_repository_impl.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/usecases/get_documents_usecase.dart';

class DocumentsController extends ChangeNotifier {
  final GetDocumentsUseCase _getDocumentsUseCase;

  DocumentsController({
    GetDocumentsUseCase? getDocumentsUseCase,
  }): _getDocumentsUseCase = getDocumentsUseCase ?? GetDocumentsUseCase(DocumentsRepositoryImpl());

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
      errorMessage = e.toString().replaceFirst('Exception', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}