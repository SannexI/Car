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
  Future<GarageSummary> getGarageSummary({
    required String vehicleId,
    required String month,
  }) async {
    final token = await _getToken();

    final expensesSummary = await _getExpensesSummary(
      token: token,
      vehicleId: vehicleId,
      month: month,
    );

    final nextServiceEvent = await _getNextServiceEvent(
      token: token,
      vehicleId: vehicleId,
    );

    final monthlyExpenses = _toDouble(expensesSummary['totalAmount']);

    return GarageSummaryModel(
      vehicleId: vehicleId,
      monthlyExpenses: monthlyExpenses,
      monthlyExpensesLabel: _monthLabelFromKey(month),
      plannedServiceTitle:
          nextServiceEvent?.title ?? 'ТО не запланировано',
      plannedServiceSubtitle: nextServiceEvent == null
          ? 'Добавьте сервисное событие позже'
          : 'Запланировано на ${_formatDate(nextServiceEvent.date)}',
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
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.baseUrl}/vehicles');

    final response = await _client.post(
      uri,
      headers: _headers(token),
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

  Future<Map<String, dynamic>> _getExpensesSummary({
    required String token,
    required String vehicleId,
    required String month,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/expenses/summary').replace(
      queryParameters: {
        'vehicleId': vehicleId,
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

      throw Exception('Не удалось загрузить расходы гаража');
    }

    final summaryJson = data['summary'];

    if (summaryJson is! Map<String, dynamic>) {
      throw Exception('Backend вернул некорректную сводку расходов');
    }

    return summaryJson;
  }

  Future<_GarageServiceEvent?> _getNextServiceEvent({
    required String token,
    required String vehicleId,
  }) async {
    final now = DateTime.now();

    final dateFrom = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final dateTo = DateTime(
      now.year + 10,
      now.month,
      now.day,
    );

    final uri = Uri.parse('${ApiConfig.baseUrl}/calendar').replace(
      queryParameters: {
        'dateFrom': dateFrom.toUtc().toIso8601String(),
        'dateTo': dateTo.toUtc().toIso8601String(),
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

      throw Exception('Не удалось загрузить календарь ТО');
    }

    final eventsJson = data['events'];

    if (eventsJson is! List) {
      throw Exception('Backend вернул некорректный список событий календаря');
    }

    final serviceEvents = eventsJson
        .whereType<Map<String, dynamic>>()
        .map(_GarageServiceEvent.fromJson)
        .where((event) {
          if (!_isServiceEventType(event.type)) {
            return false;
          }

          if (event.vehicleId == null || event.vehicleId!.isEmpty) {
            return true;
          }

          return event.vehicleId == vehicleId;
        })
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (serviceEvents.isEmpty) {
      return null;
    }

    return serviceEvents.first;
  }

  Future<List<VehicleModel>> _getVehicles() async {
    final token = await _getToken();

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

    final vehicles = vehiclesJson
        .whereType<Map<String, dynamic>>()
        .map(VehicleModel.fromJson)
        .toList();

    if (vehicles.isEmpty) {
      return vehicles;
    }

    return vehicles;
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

  bool _isServiceEventType(String type) {
    final normalized = type.toLowerCase().trim();

    return normalized == 'service' ||
        normalized == 'custom_service' ||
        normalized == 'maintenance' ||
        normalized == 'service_event' ||
        normalized == 'то';
  }

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    }

    return 0;
  }

  /*
  DateTime _parseDate(dynamic value) {
    if (value is! String || value.isEmpty) {
      return DateTime.now();
    }

    return DateTime.parse(value).toLocal();
  }
  */
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day.$month.$year';
  }

  String _monthLabelFromKey(String monthKey) {
    final parts = monthKey.split('-');

    if (parts.length != 2) {
      return monthKey;
    }

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);

    if (year == null || month == null || month < 1 || month > 12) {
      return monthKey;
    }

    const months = [
      '',
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь',
    ];

    return '${months[month]} $year';
  }
}

class _GarageServiceEvent {
  final String id;
  final String title;
  final String type;
  final String? vehicleId;
  final DateTime date;

  const _GarageServiceEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.vehicleId,
    required this.date,
  });

  factory _GarageServiceEvent.fromJson(Map<String, dynamic> json) {
    final rawDate = json['eventDate'] ?? json['date'];

    return _GarageServiceEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Сервисное событие',
      type: json['type'] as String? ?? 'custom_service',
      vehicleId: json['vehicleId'] as String?,
      date: rawDate is String
          ? DateTime.parse(rawDate).toLocal()
          : DateTime.now(),
    );
  }
}