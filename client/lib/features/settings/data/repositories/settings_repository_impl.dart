import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repository/settings_repository.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  SettingsRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<AppSettings> getSettings() async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/settings');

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

      throw Exception('Не удалось загрузить настройки');
    }

    final settingsJson = data['settings'];

    if (settingsJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректные настройки');
    }

    return AppSettingsModel.fromJson(settingsJson);
  }

  @override
  Future<AppSettings> updateSettings(AppSettings settings) async {
    final token = await _getToken();

    final model = AppSettingsModel.fromEntity(settings);

    final uri = Uri.parse('${ApiConfig.baseUrl}/settings');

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

      throw Exception('Не удалось обновить настройки');
    }

    final settingsJson = data['settings'];

    if (settingsJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректные настройки');
    }

    return AppSettingsModel.fromJson(settingsJson);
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
              'Backend вернул HTML вместо JSON. Проверь /api/settings',
        };
      }

      return {
        'message': body,
      };
    }
  }
}