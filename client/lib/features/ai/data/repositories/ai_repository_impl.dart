import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/repository/ai_repository.dart';
import '../models/ai_message_model.dart';

class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl({
    http.Client? client,
    String? baseUrl,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _baseUrl = _normalizeBaseUrl(baseUrl ?? _defaultBaseUrl),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  static const String _defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  final http.Client _client;
  final String _baseUrl;
  final AuthTokenStorage _tokenStorage;

  @override
  Future<List<AiMessage>> getMessages() async {
    final response = await _client.get(
      _uri('/ai/messages'),
      headers: await _headers(),
    );

    final body = _decodeObject(response);
    final rawMessages = body['messages'];

    if (rawMessages is! List) {
      throw Exception('Backend не вернул список AI-сообщений');
    }

    return rawMessages
        .whereType<Map<String, dynamic>>()
        .map(AiMessageModel.fromJson)
        .toList();
  }

  @override
  Future<List<AiMessage>> sendMessage(String text) async {
    final response = await _client.post(
      _uri('/ai/messages'),
      headers: await _headers(),
      body: jsonEncode({
        'text': text.trim(),
      }),
    );

    final body = _decodeObject(response);
    final rawMessages = body['messages'];

    if (rawMessages is! List) {
      throw Exception('Backend не вернул список AI-сообщений');
    }

    return rawMessages
        .whereType<Map<String, dynamic>>()
        .map(AiMessageModel.fromJson)
        .toList();
  }

  Uri _uri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$_baseUrl$normalizedPath');
  }

  Future<Map<String, String>> _headers() async {
    final token = await _readToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<String?> _readToken() async {
    final dynamic storage = _tokenStorage;

    try {
      final dynamic result = await storage.getToken();

      if (result is String && result.trim().isNotEmpty) {
        return result.trim();
      }
    } catch (_) {}

    try {
      final dynamic result = await storage.readToken();

      if (result is String && result.trim().isNotEmpty) {
        return result.trim();
      }
    } catch (_) {}

    try {
      final dynamic result = await storage.getAccessToken();

      if (result is String && result.trim().isNotEmpty) {
        return result.trim();
      }
    } catch (_) {}

    throw Exception(
      'Не найден JWT token. Проверь AuthTokenStorage: нужен getToken/readToken/getAccessToken.',
    );
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw Exception('Backend вернул некорректный JSON');
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    if (_looksLikeHtml(response.body)) {
      throw Exception(
        'Backend вернул HTML вместо JSON. Проверь $_baseUrl/ai/messages и подключение aiRoutes.',
      );
    }

    String? backendMessage;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'] ?? decoded['error'];

        if (message is String && message.trim().isNotEmpty) {
          backendMessage = message.trim();
        }
      }
    } catch (_) {}

    if (backendMessage != null) {
      throw Exception(backendMessage);
    }

    throw Exception(
      'Ошибка AI: ${response.statusCode} ${response.reasonPhrase ?? ''}',
    );
  }

  bool _looksLikeHtml(String body) {
    final normalized = body.trimLeft().toLowerCase();

    return normalized.startsWith('<!doctype html') ||
        normalized.startsWith('<html');
  }

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim();

    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }

    return trimmed;
  }
}