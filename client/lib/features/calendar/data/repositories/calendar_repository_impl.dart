import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/repository/calendar_repository.dart';
import '../models/calendar_event_model.dart';

class CalendarRepositoryImpl extends CalendarRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  CalendarRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<DateTime> getCalendarStartMonth() async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/calendar/meta');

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

      throw Exception('Не удалось загрузить период календаря');
    }

    final metaJson = data['meta'];

    if (metaJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректные данные календаря');
    }

    final minMonth = metaJson['minMonth'];

    if (minMonth is! String || minMonth.isEmpty) {
      throw Exception('Backend не вернул стартовый месяц календаря');
    }

    return _parseMonthKey(minMonth);
  }

  @override
  Future<List<CalendarEvent>> getCalendarEvents({
    required String month,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/calendar').replace(
      queryParameters: {
        'month': month,
      },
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

      throw Exception('Не удалось загрузить события календаря');
    }

    final eventsJson = data['events'];

    if (eventsJson is! List) {
      throw Exception('Backend вернул некорректный список событий');
    }

    return eventsJson
        .whereType<Map<String, dynamic>>()
        .map(CalendarEventModel.fromJson)
        .toList();
  }

  @override
  Future<CalendarEvent> createCalendarEvent(CalendarEvent event) async {
    final token = await _getToken();

    final model = CalendarEventModel(
      id: event.id,
      type: event.type,
      title: event.title,
      description: event.description,
      date: event.date,
      colorHex: event.colorHex,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/calendar');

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

      throw Exception('Не удалось добавить событие');
    }

    final eventJson = data['event'];

    if (eventJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректное событие');
    }

    return CalendarEventModel.fromJson(eventJson);
  }

  @override
  Future<CalendarEvent> updateCalendarEvent(CalendarEvent event) async {
    final token = await _getToken();

    final model = CalendarEventModel(
      id: event.id,
      type: event.type,
      title: event.title,
      description: event.description,
      date: event.date,
      colorHex: event.colorHex,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/calendar/${event.id}');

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

      throw Exception('Не удалось обновить событие');
    }

    final eventJson = data['event'];

    if (eventJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректное событие');
    }

    return CalendarEventModel.fromJson(eventJson);
  }

  @override
  Future<void> deleteCalendarEvent(String eventId) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/calendar/$eventId');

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

      throw Exception('Не удалось удалить событие');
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

    final decoded = jsonDecode(body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {};
  }

  DateTime _parseMonthKey(String value) {
    final parts = value.split('-');

    if (parts.length != 2) {
      throw Exception('Некорректный формат месяца');
    }

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);

    if (year == null || month == null || month < 1 || month > 12) {
      throw Exception('Некорректный формат месяца');
    }

    return DateTime(year, month);
  }
}