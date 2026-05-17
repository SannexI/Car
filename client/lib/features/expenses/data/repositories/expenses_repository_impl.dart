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

  ExpensesRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<List<ExpenseEntry>> getExpenses() async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses');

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
  Future<ExpenseSummary> getExpenseSummary() async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/summary');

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

  Future<String> _getPrimaryVehicleId(String token) async {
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

    final decoded = jsonDecode(body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {};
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

      if (message is String && message.isNotEmpty){
        throw Exception(message);
      }
      throw Exception('Не удалось удалить расход');
    }
  }
  
  @override
  Future<ExpenseEntry> updateExpense(ExpenseEntry entry) async {
    final token = await _getToken();
    final model = ExpenseEntryModel(
      id: entry.id, 
      amount: entry.amount, 
      category: entry.category, 
      date: entry.date, 
      title: entry.title, 
      description: entry.description,
      distanceKm: entry.distanceKm,
      liters: entry.liters,
      fuelType: entry.fuelType,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/${entry.id}');
    final response = await _client.patch(
      uri,
      headers: _headers(token),
      body: jsonEncode(
        model.toUpdateJson(),
      ),
    );

    final data = _decodeResponseBody(response.body);

    if(response.statusCode !=200) {
      final message = data['message'];

      if(message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось обновить');
    }
    final expenseJson = data['expense'];
    if(expenseJson is! Map<String, dynamic>) {
      throw Exception('Что-то пошло не так, просим прощения!');
    }
    return ExpenseEntryModel.fromJson(expenseJson);
  }
}