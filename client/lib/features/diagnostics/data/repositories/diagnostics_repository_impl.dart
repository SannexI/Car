import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/diagnostic_attachment.dart';
import '../../domain/entities/diagnostic_file_data.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../../domain/repository/diagnostics_repository.dart';
import '../models/diagnostic_attachment_model.dart';
import '../models/diagnostic_record_model.dart';

class DiagnosticsRepositoryImpl implements DiagnosticsRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  DiagnosticsRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<List<DiagnosticRecord>> getDiagnosticsHistory({
    String? vehicleId,
    String? severity,
    String? status,
  }) async {
    final token = await _getToken();

    final queryParameters = <String, String>{
      if (vehicleId != null && vehicleId.trim().isNotEmpty)
        'vehicleId': vehicleId.trim(),
      if (severity != null && severity.trim().isNotEmpty)
        'severity': _toApiSeverity(severity),
      if (status != null && status.trim().isNotEmpty)
        'status': _toApiStatus(status),
    };

    final uri = Uri.parse('${ApiConfig.baseUrl}/diagnostics').replace(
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

      throw Exception('Не удалось загрузить историю диагностики');
    }

    final recordsJson = data['records'];

    if (recordsJson is! List) {
      throw Exception('Backend вернул некорректный список диагностики');
    }

    return recordsJson
        .whereType<Map<String, dynamic>>()
        .map(DiagnosticRecordModel.fromJson)
        .toList();
  }

  @override
  Future<DiagnosticRecord> getDiagnosticRecordById(String recordId) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/diagnostics/$recordId');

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

      throw Exception('Не удалось загрузить диагностику');
    }

    final recordJson = data['record'];

    if (recordJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректную диагностику');
    }

    return DiagnosticRecordModel.fromJson(recordJson);
  }

  @override
  Future<DiagnosticRecord> createDiagnosticRecord(
    DiagnosticRecord record,
  ) async {
    final token = await _getToken();

    final model = DiagnosticRecordModel(
      id: record.id,
      vehicleId: record.vehicleId,
      title: record.title,
      description: record.description,
      recommendation: record.recommendation,
      date: record.date,
      mileage: record.mileage,
      severity: record.severity,
      status: record.status,
      errorCode: record.errorCode,
      attachments: record.attachments,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/diagnostics');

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

      throw Exception('Не удалось создать запись диагностики');
    }

    final recordJson = data['record'];

    if (recordJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректную диагностику');
    }

    return DiagnosticRecordModel.fromJson(recordJson);
  }

  @override
  Future<DiagnosticRecord> updateDiagnosticRecord(
    DiagnosticRecord record,
  ) async {
    final token = await _getToken();

    final model = DiagnosticRecordModel(
      id: record.id,
      vehicleId: record.vehicleId,
      title: record.title,
      description: record.description,
      recommendation: record.recommendation,
      date: record.date,
      mileage: record.mileage,
      severity: record.severity,
      status: record.status,
      errorCode: record.errorCode,
      attachments: record.attachments,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/diagnostics/${record.id}');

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

      throw Exception('Не удалось обновить запись диагностики');
    }

    final recordJson = data['record'];

    if (recordJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректную диагностику');
    }

    return DiagnosticRecordModel.fromJson(recordJson);
  }

  @override
  Future<void> deleteDiagnosticRecord(String recordId) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/diagnostics/$recordId');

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

      throw Exception('Не удалось удалить запись диагностики');
    }
  }

  @override
  Future<DiagnosticAttachment> uploadDiagnosticAttachment({
    required String recordId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/diagnostics/$recordId/attachments',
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

    if (response.statusCode != 201) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось загрузить вложение диагностики');
    }

    final attachmentJson = data['attachment'];

    if (attachmentJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректное вложение');
    }

    return DiagnosticAttachmentModel.fromJson(attachmentJson);
  }

  @override
  Future<DiagnosticFileData> downloadDiagnosticAttachment({
    required String recordId,
    required String attachmentId,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/diagnostics/$recordId/attachments/$attachmentId/file',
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

      throw Exception('Не удалось открыть вложение диагностики');
    }

    return DiagnosticFileData(
      bytes: response.bodyBytes,
      fileName: _fileNameFromHeaders(response.headers) ?? 'diagnostic_file',
      contentType:
          response.headers['content-type'] ?? 'application/octet-stream',
    );
  }

  @override
  Future<void> deleteDiagnosticAttachment({
    required String recordId,
    required String attachmentId,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/diagnostics/$recordId/attachments/$attachmentId',
    );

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

      throw Exception('Не удалось удалить вложение диагностики');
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
              'Backend вернул HTML вместо JSON. Проверь routes диагностики',
        };
      }

      return {
        'message': body,
      };
    }
  }

  String _toApiSeverity(String value) {
    switch (value.toLowerCase().trim()) {
      case 'critical':
        return 'CRITICAL';
      case 'info':
        return 'INFO';
      case 'warning':
      default:
        return 'WARNING';
    }
  }

  String _toApiStatus(String value) {
    switch (value.toLowerCase().trim()) {
      case 'resolved':
        return 'RESOLVED';
      case 'active':
      default:
        return 'ACTIVE';
    }
  }

  String? _fileNameFromHeaders(Map<String, String> headers) {
    final customFileName = headers['x-file-name'];

    if (customFileName != null && customFileName.trim().isNotEmpty) {
      return Uri.decodeComponent(customFileName);
    }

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