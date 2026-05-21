import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/repositories/documents_repository_impl.dart';
import '../../domain/entities/document_file_data.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/usecases/create_document_usecase.dart';
import '../../domain/usecases/delete_document_usecase.dart';
import '../../domain/usecases/download_document_file_usecase.dart';
import '../../domain/usecases/get_documents_usecase.dart';
import '../../domain/usecases/update_document_usecase.dart';
import '../../domain/usecases/upload_document_file_usecase.dart';

class DocumentsController extends ChangeNotifier {
  final GetDocumentsUseCase _getDocumentsUseCase;
  final CreateDocumentUseCase _createDocumentUseCase;
  final UpdateDocumentUseCase _updateDocumentUseCase;
  final DeleteDocumentUseCase _deleteDocumentUseCase;
  final UploadDocumentFileUseCase _uploadDocumentFileUseCase;
  final DownloadDocumentFileUseCase _downloadDocumentFileUseCase;

  DocumentsController({
    GetDocumentsUseCase? getDocumentsUseCase,
    CreateDocumentUseCase? createDocumentUseCase,
    UpdateDocumentUseCase? updateDocumentUseCase,
    DeleteDocumentUseCase? deleteDocumentUseCase,
    UploadDocumentFileUseCase? uploadDocumentFileUseCase,
    DownloadDocumentFileUseCase? downloadDocumentFileUseCase,
  })  : _getDocumentsUseCase =
            getDocumentsUseCase ?? GetDocumentsUseCase(DocumentsRepositoryImpl()),
        _createDocumentUseCase = createDocumentUseCase ??
            CreateDocumentUseCase(DocumentsRepositoryImpl()),
        _updateDocumentUseCase = updateDocumentUseCase ??
            UpdateDocumentUseCase(DocumentsRepositoryImpl()),
        _deleteDocumentUseCase = deleteDocumentUseCase ??
            DeleteDocumentUseCase(DocumentsRepositoryImpl()),
        _uploadDocumentFileUseCase = uploadDocumentFileUseCase ??
            UploadDocumentFileUseCase(DocumentsRepositoryImpl()),
        _downloadDocumentFileUseCase = downloadDocumentFileUseCase ??
            DownloadDocumentFileUseCase(DocumentsRepositoryImpl());

  bool isLoading = false;
  bool isActionLoading = false;

  String? errorMessage;
  String? actionErrorMessage;

  List<DocumentItem> documents = [];

  Future<void> loadDocuments() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedDocuments = await _getDocumentsUseCase();

      documents = [...loadedDocuments]..sort(_compareDocuments);
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<DocumentItem?> addDocument({
    required String type,
    required String title,
    String? series,
    String? number,
    String? issuedBy,
    DateTime? issuedAt,
    required String description,
    DateTime? expiresAt,
    String? fileUrl,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final createdDocument = await _createDocumentUseCase(
        DocumentItem(
          id: '',
          type: type,
          title: title,
          series: series,
          number: number,
          issuedBy: issuedBy,
          issuedAt: issuedAt,
          description: description,
          expiresAt: expiresAt,
          fileUrl: fileUrl,
        ),
      );

      documents = [createdDocument, ...documents]..sort(_compareDocuments);

      return createdDocument;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<DocumentItem?> updateDocument({
    required String id,
    String? vehicleId,
    required String type,
    required String title,
    String? series,
    String? number,
    String? issuedBy,
    DateTime? issuedAt,
    required String description,
    DateTime? expiresAt,
    String? fileUrl,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final updatedDocument = await _updateDocumentUseCase(
        DocumentItem(
          id: id,
          vehicleId: vehicleId,
          type: type,
          title: title,
          series: series,
          number: number,
          issuedBy: issuedBy,
          issuedAt: issuedAt,
          description: description,
          expiresAt: expiresAt,
          fileUrl: fileUrl,
        ),
      );

      documents = documents.map((document) {
        if (document.id != id) {
          return document;
        }

        return updatedDocument;
      }).toList()
        ..sort(_compareDocuments);

      return updatedDocument;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<DocumentItem?> uploadDocumentFile({
    required String documentId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final updatedDocument = await _uploadDocumentFileUseCase(
        documentId: documentId,
        fileName: fileName,
        bytes: bytes,
      );

      documents = documents.map((document) {
        if (document.id != documentId) {
          return document;
        }

        return updatedDocument;
      }).toList()
        ..sort(_compareDocuments);

      return updatedDocument;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<DocumentFileData?> downloadDocumentFile(String documentId) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      return await _downloadDocumentFileUseCase(documentId);
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteDocument(String id) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      await _deleteDocumentUseCase(id);

      documents = documents.where((document) => document.id != id).toList();

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  int _compareDocuments(DocumentItem a, DocumentItem b) {
    final aDate = a.expiresAt;
    final bDate = b.expiresAt;

    if (aDate == null && bDate == null) {
      return a.title.compareTo(b.title);
    }

    if (aDate == null) return 1;
    if (bDate == null) return -1;

    return aDate.compareTo(bDate);
  }

  String _formatException(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}