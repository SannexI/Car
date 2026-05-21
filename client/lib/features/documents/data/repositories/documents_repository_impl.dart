import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/document_file_data.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/repository/documents_repository.dart';
import '../models/document_item_model.dart';

class DocumentsRepositoryImpl implements DocumentsRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  DocumentsRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<List<DocumentItem>> getDocuments({
    String? vehicleId,
    String? type,
  }) async {
    final token = await _getToken();

    final queryParameters = <String, String>{
      if (vehicleId != null && vehicleId.trim().isNotEmpty)
        'vehicleId': vehicleId.trim(),
      if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
    };

    final uri = Uri.parse('${ApiConfig.baseUrl}/documents').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await _client.get(
      uri,
      headers: _headers(token),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 200) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось загрузить документы');
    }

    final documentsJson = data['documents'];

    if (documentsJson is! List) {
      throw Exception('Backend вернул некорректный список документов');
    }

    return documentsJson
        .whereType<Map<String, dynamic>>()
        .map(DocumentItemModel.fromJson)
        .toList();
  }

  @override
  Future<DocumentItem> createDocument(DocumentItem document) async {
    final token = await _getToken();

    final model = DocumentItemModel(
      id: document.id,
      vehicleId: document.vehicleId,
      type: document.type,
      title: document.title,
      series: document.series,
      number: document.number,
      issuedBy: document.issuedBy,
      issuedAt: document.issuedAt,
      description: document.description,
      expiresAt: document.expiresAt,
      fileUrl: document.fileUrl,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/documents');

    final response = await _client.post(
      uri,
      headers: _headers(token),
      body: jsonEncode(model.toCreateJson()),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 201) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось добавить документ');
    }

    final documentJson = data['document'];

    if (documentJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректный документ');
    }

    return DocumentItemModel.fromJson(documentJson);
  }

  @override
  Future<DocumentItem> updateDocument(DocumentItem document) async {
    final token = await _getToken();

    final model = DocumentItemModel(
      id: document.id,
      vehicleId: document.vehicleId,
      type: document.type,
      title: document.title,
      series: document.series,
      number: document.number,
      issuedBy: document.issuedBy,
      issuedAt: document.issuedAt,
      description: document.description,
      expiresAt: document.expiresAt,
      fileUrl: document.fileUrl,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/documents/${document.id}');

    final response = await _client.patch(
      uri,
      headers: _headers(token),
      body: jsonEncode(model.toUpdateJson()),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 200) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось обновить документ');
    }

    final documentJson = data['document'];

    if (documentJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректный документ');
    }

    return DocumentItemModel.fromJson(documentJson);
  }

  @override
  Future<DocumentItem> uploadDocumentFile({
    required String documentId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/documents/$documentId/file',
    );

    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 200) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось загрузить файл документа');
    }

    final documentJson = data['document'];

    if (documentJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректный документ');
    }

    return DocumentItemModel.fromJson(documentJson);
  }

  @override
  Future<DocumentFileData> downloadDocumentFile(String documentId) async {
    final token = await _getToken();

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/documents/$documentId/file',
    );

    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      final data = _decodeResponseBody(response.body);
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось открыть файл документа');
    }

    return DocumentFileData(
      bytes: response.bodyBytes,
      fileName: _fileNameFromHeaders(response.headers) ?? 'document',
      contentType:
          response.headers['content-type'] ?? 'application/octet-stream',
    );
  }

  @override
  Future<void> deleteDocument(String documentId) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/documents/$documentId');

    final response = await _client.delete(
      uri,
      headers: _headers(token),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 200) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось удалить документ');
    }
  }

  Future<String> _getToken() async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Пользователь не авторизован');
    }

    return token;
  }

  Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponseBody(String body) {
    if (body.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (_) {
      if (body.trimLeft().startsWith('<!DOCTYPE')) {
        return {
          'message':
              'Backend вернул HTML вместо JSON. Проверь route /api/documents/:id/file',
        };
      }

      return {
        'message': body,
      };
    }
  }

  String? _fileNameFromHeaders(Map<String, String> headers) {
    final contentDisposition = headers['content-disposition'];

    if (contentDisposition == null || contentDisposition.isEmpty) {
      return null;
    }

    final fileNameStarMatch = RegExp(r"filename\*=UTF-8''([^;]+)").firstMatch(
      contentDisposition,
    );

    if (fileNameStarMatch != null) {
      return Uri.decodeComponent(fileNameStarMatch.group(1)!);
    }

    final fileNameMatch = RegExp(r'filename="?([^";]+)"?').firstMatch(
      contentDisposition,
    );

    if (fileNameMatch == null) {
      return null;
    }

    return Uri.decodeComponent(fileNameMatch.group(1)!);
  }
}