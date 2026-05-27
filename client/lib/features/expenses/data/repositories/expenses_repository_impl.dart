import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/repository/expenses_repository.dart';
import '../models/expense_entry_model.dart';
import '../models/expense_summary_model.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  String? _cachedPrimaryVehicleId;

  ExpensesRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<DateTime> getExpensesStartMonth() async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/meta');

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

      throw Exception('Не удалось загрузить период расходов');
    }

    final metaJson = data['meta'];

    if (metaJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректные данные периода');
    }

    final minMonth = metaJson['minMonth'];

    if (minMonth is! String || minMonth.isEmpty) {
      throw Exception('Backend не вернул стартовый месяц');
    }

    return _parseMonthKey(minMonth);
  }

  @override
  Future<List<ExpenseEntry>> getExpenses({
    required String month,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses').replace(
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

      throw Exception('Не удалось загрузить расходы');
    }

    final expensesJson = data['expenses'];

    if (expensesJson is! List) {
      throw Exception('Backend вернул некорректный список расходов');
    }

    return expensesJson
        .whereType<Map<String, dynamic>>()
        .map(ExpenseEntryModel.fromJson)
        .toList();
  }

  @override
  Future<ExpenseSummary> getExpenseSummary({
    required String month,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/summary').replace(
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

      throw Exception('Не удалось загрузить сводку расходов');
    }

    final summaryJson = data['summary'];

    if (summaryJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректную сводку расходов');
    }

    return ExpenseSummaryModel.fromJson(summaryJson);
  }

  @override
  Future<ExpenseEntry> createExpense({
    required String category,
    required String title,
    required double amount,
    required DateTime date,
    String? description,
    int? odometer,
    int? distanceKm,
    double? liters,
    String? fuelType,
  }) async {
    final token = await _getToken();
    final vehicleId = await _getPrimaryVehicleId(token);

    final model = ExpenseEntryModel(
      id: '',
      category: category,
      title: title,
      amount: amount,
      date: date,
      description: description,
      odometer: odometer,
      distanceKm: distanceKm,
      liters: liters,
      fuelType: fuelType,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses');

    final response = await _client.post(
      uri,
      headers: _headers(token),
      body: jsonEncode(
        model.toCreateJson(vehicleId: vehicleId),
      ),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 201) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось добавить расход');
    }

    final expenseJson = data['expense'];

    if (expenseJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректный расход');
    }

    return ExpenseEntryModel.fromJson(expenseJson);
  }

  @override
  Future<ExpenseEntry> updateExpense(ExpenseEntry entry) async {
    final token = await _getToken();
    final model = ExpenseEntryModel.fromEntity(entry);

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/${entry.id}');

    final response = await _client.patch(
      uri,
      headers: _headers(token),
      body: jsonEncode(
        model.toUpdateJson(),
      ),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 200) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось обновить расход');
    }

    final expenseJson = data['expense'];

    if (expenseJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректный расход');
    }

    return ExpenseEntryModel.fromJson(expenseJson);
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/$expenseId');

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

      throw Exception('Не удалось удалить расход');
    }
  }

  Future<String> _getPrimaryVehicleId(String token) async {
    if (_cachedPrimaryVehicleId != null &&
        _cachedPrimaryVehicleId!.trim().isNotEmpty) {
      return _cachedPrimaryVehicleId!;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/vehicles');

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

      throw Exception('Не удалось загрузить гараж');
    }

    final vehiclesJson = data['vehicles'];

    if (vehiclesJson is! List) {
      throw Exception('Backend вернул некорректный список автомобилей');
    }

    if (vehiclesJson.isEmpty) {
      throw Exception('Сначала добавьте автомобиль в гараж');
    }

    final vehicles = vehiclesJson.whereType<Map<String, dynamic>>().toList();

    if (vehicles.isEmpty) {
      throw Exception('Backend вернул некорректный список автомобилей');
    }

    final primaryVehicle = vehicles.firstWhere(
      (vehicle) => vehicle['isPrimary'] == true,
      orElse: () => vehicles.first,
    );

    final vehicleId = primaryVehicle['id'];

    if (vehicleId is! String || vehicleId.isEmpty) {
      throw Exception('Не удалось определить автомобиль для расхода');
    }

    _cachedPrimaryVehicleId = vehicleId;

    return vehicleId;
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
              'Backend вернул HTML вместо JSON. Проверь /api/expenses',
        };
      }

      return {
        'message': body,
      };
    }
  }

  DateTime _parseMonthKey(String value) {
    final parts = value.split('-');

    if (parts.length != 2) {
      throw Exception('Backend вернул некорректный месяц');
    }

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);

    if (year == null || month == null || month < 1 || month > 12) {
      throw Exception('Backend вернул некорректный месяц');
    }

    return DateTime(year, month);
  }
}