import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repository/notifications_reposiory.dart';
import '../models/app_notification_model.dart';

class NotificationsRepositoryImpl implements NotificationsReposiory {
  NotificationsRepositoryImpl({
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
  Future<List<AppNotification>> getNotifications({
    bool unreadOnly = false,
    int limit = 50,
  }) async {
    final queryParameters = <String, String>{
      'limit': limit.toString(),
    };

    if (unreadOnly) {
      queryParameters['unreadOnly'] = 'true';
    }

    final response = await _client.get(
      _uri('/notifications', queryParameters: queryParameters),
      headers: await _headers(),
    );

    final body = _decodeObject(response);
    final rawNotifications = body['notifications'];

    if (rawNotifications is! List) {
      throw Exception('Backend не вернул список уведомлений');
    }

    return rawNotifications
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationModel.fromJson)
        .toList();
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _client.get(
      _uri('/notifications/unread-count'),
      headers: await _headers(),
    );

    final body = _decodeObject(response);
    final unreadCount = body['unreadCount'];

    if (unreadCount is int) {
      return unreadCount;
    }

    if (unreadCount is num) {
      return unreadCount.toInt();
    }

    return 0;
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    final response = await _client.patch(
      _uri('/notifications/$notificationId/read'),
      headers: await _headers(),
    );

    _ensureSuccess(response);
  }

  @override
  Future<void> markAllNotificationsAsRead() async {
    final response = await _client.patch(
      _uri('/notifications/read-all'),
      headers: await _headers(),
    );

    _ensureSuccess(response);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    final response = await _client.delete(
      _uri('/notifications/$notificationId'),
      headers: await _headers(),
    );

    _ensureSuccess(response);
  }

  @override
  Future<void> registerPushDevice({
    required String platform,
    required String fcmToken,
    String? deviceName,
  }) async {
    final response = await _client.post(
      _uri('/push/devices'),
      headers: await _headers(),
      body: jsonEncode({
        'platform': platform.toUpperCase(),
        'fcmToken': fcmToken,
        'deviceName': deviceName,
      }),
    );

    _ensureSuccess(response);
  }

  Uri _uri(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$_baseUrl$normalizedPath').replace(
      queryParameters: queryParameters,
    );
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
        'Backend вернул HTML вместо JSON. Проверь $_baseUrl/notifications и подключение routes.',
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
      'Ошибка уведомлений: ${response.statusCode} ${response.reasonPhrase ?? ''}',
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