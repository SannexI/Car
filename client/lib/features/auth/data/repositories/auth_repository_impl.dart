import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repository/auth_repository.dart';
import '../http/auth_http_client.dart';
import '../models/auth_user_model.dart';
import '../storage/auth_token_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  AuthRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? createAuthHttpClient(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) {
    return _authRequest(
      path: '/auth/login',
      expectedStatusCodes: const [200, 201],
      body: {
        'email': email,
        'password': password,
      },
    );
  }

  @override
  Future<AuthUser> register({
    required String username,
    required String email,
    required String password,
  }) {
    return _authRequest(
      path: '/auth/register',
      expectedStatusCodes: const [201, 200],
      body: {
        'username': username,
        'email': email,
        'password': password,
      },
    );
  }

  @override
  Future<void> logout() async {
    final token = await _tokenStorage.getToken();

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/auth/logout');

      final response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 401) {
        final data = _decodeResponseBody(response.body);
        final message = data['message'];

        if (message is String && message.isNotEmpty) {
          throw Exception(message);
        }

        throw Exception('Не удалось выйти из аккаунта');
      }
    } finally {
      await _tokenStorage.clearToken();
    }
  }

  Future<AuthUser> _authRequest({
    required String path,
    required List<int> expectedStatusCodes,
    required Map<String, dynamic> body,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    final response = await _client.post(
      uri,
      headers: const {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    final data = _decodeResponseBody(response.body);

    if (!expectedStatusCodes.contains(response.statusCode)) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Ошибка авторизации');
    }

    final token = data['token'];
    final userJson = data['user'];

    if (token is! String || token.isEmpty) {
      throw Exception('Backend не вернул token');
    }

    if (userJson is! Map<String, dynamic>) {
      throw Exception('Backend не вернул user');
    }

    await _tokenStorage.saveToken(token);

    return AuthUserModel.fromJson(userJson);
  }

  Map<String, dynamic> _decodeResponseBody(String body) {
    if (body.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {};
  }
}