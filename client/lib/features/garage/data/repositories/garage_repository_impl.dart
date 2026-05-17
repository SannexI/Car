import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/storage/auth_token_storage.dart';
import '../../domain/entities/garage_summary.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repository/garage_repository.dart';
import '../models/garage_summary_model.dart';
import '../models/vehicle_model.dart';

class GarageRepositoryImpl implements GarageRepository {
  final http.Client _client;
  final AuthTokenStorage _tokenStorage;

  GarageRepositoryImpl({
    http.Client? client,
    AuthTokenStorage? tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? AuthTokenStorage();

  @override
  Future<Vehicle> getPrimaryVehicle() async {
    final vehicles = await _getVehicles();

    if (vehicles.isEmpty) {
      throw Exception('В гараже пока нет автомобилей');
    }

    return vehicles.first;
  }

  @override
  Future<GarageSummary> getGarageSummary() async {
    final vehicle = await getPrimaryVehicle();

    return GarageSummaryModel(
      vehicleId: vehicle.id,
      monthlyExpenses: 0,
      monthlyExpensesLabel: 'Нет данных',
      plannedServiceTitle: 'ТО не запланировано',
      plannedServiceSubtitle: 'Добавьте сервисное событие позже',
    );
  }

  @override
  Future<Vehicle> createVehicle({
    required String brand,
    required String model,
    required int year,
    required String vin,
    required int currentOdometer,
    required String photoKey,
  }) async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Пользователь не авторизован');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/vehicles');

    final response = await _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'brand': brand,
        'model': model,
        'year': year,
        'vin': vin.isEmpty ? null : vin,
        'currentOdometer': currentOdometer,
        'photoKey': photoKey,
        'isPrimary': true,
      }),
    );

    final data = _decodeResponseBody(response.body);

    if (response.statusCode != 201) {
      final message = data['message'];

      if (message is String && message.isNotEmpty) {
        throw Exception(message);
      }

      throw Exception('Не удалось добавить автомобиль');
    }

    final vehicleJson = data['vehicle'];

    if (vehicleJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректный автомобиль');
    }

    return VehicleModel.fromJson(vehicleJson);
  }

  Future<List<VehicleModel>> _getVehicles() async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Пользователь не авторизован');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/vehicles');

    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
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

    return vehiclesJson
        .whereType<Map<String, dynamic>>()
        .map(VehicleModel.fromJson)
        .toList();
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