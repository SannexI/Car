import '../../domain/entities/expense_entry.dart';

class ExpenseEntryModel extends ExpenseEntry {
  const ExpenseEntryModel({
    required super.id,
    required super.amount,
    required super.category,
    required super.date,
    required super.title,
    super.description,
    super.odometer,
    super.liters,
    super.fuelType,
    super.distanceKm,
  });

  factory ExpenseEntryModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['expenseDate'] ?? json['date'];
    final rawDescription = json['note'] ?? json['description'];

    return ExpenseEntryModel(
      id: json['id'] as String? ?? '',
      amount: _toDouble(json['amount']),
      category: _expenseCategoryFromBackend(json['category'] as String?),
      title: json['title'] as String? ?? 'Расход',
      date: rawDate is String
          ? DateTime.parse(rawDate).toLocal()
          : DateTime.now(),
      description: rawDescription as String?,
      odometer: _toIntOrNull(json['odometer']),
      liters: _toDoubleOrNull(json['liters']),
      fuelType: json['fuelType'] as String?,
      distanceKm: _toIntOrNull(json['distanceKm']),
    );
  }

  factory ExpenseEntryModel.fromMap(Map<String, dynamic> map) {
    return ExpenseEntryModel.fromJson(map);
  }

  factory ExpenseEntryModel.fromEntity(ExpenseEntry entry) {
    return ExpenseEntryModel(
      id: entry.id,
      amount: entry.amount,
      category: entry.category,
      date: entry.date,
      title: entry.title,
      description: entry.description,
      odometer: entry.odometer,
      liters: entry.liters,
      fuelType: entry.fuelType,
      distanceKm: entry.distanceKm,
    );
  }

  Map<String, dynamic> toCreateJson({
    required String vehicleId,
  }) {
    final json = <String, dynamic>{
      'vehicleId': vehicleId,
      'title': title,
      'category': _expenseCategoryToBackend(category),
      'amount': amount,
      'currency': 'RUB',
      'expenseDate': date.toUtc().toIso8601String(),
      'note': description,
    };

    if (distanceKm != null) {
      json['distanceKm'] = distanceKm;
    } else if (odometer != null) {
      json['odometer'] = odometer;
    }

    if (liters != null) {
      json['liters'] = liters;
    }

    if (fuelType != null && fuelType!.trim().isNotEmpty) {
      json['fuelType'] = fuelType;
    }

    return json;
  }

  Map<String, dynamic> toUpdateJson() {
    final json = <String, dynamic>{
      'title': title,
      'category': _expenseCategoryToBackend(category),
      'amount': amount,
      'currency': 'RUB',
      'expenseDate': date.toUtc().toIso8601String(),
      'note': description,
    };

    if (distanceKm != null) {
      json['distanceKm'] = distanceKm;
    } else if (odometer != null) {
      json['odometer'] = odometer;
    }

    if (liters != null) {
      json['liters'] = liters;
    }

    if (fuelType != null && fuelType!.trim().isNotEmpty) {
      json['fuelType'] = fuelType;
    }

    return json;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    }

    return 0;
  }

  static double? _toDoubleOrNull(dynamic value) {
    if (value == null) return null;

    if (value is num) return value.toDouble();

    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.'));
    }

    return null;
  }

  static int? _toIntOrNull(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is num) return value.toInt();

    if (value is String) {
      return int.tryParse(value);
    }

    return null;
  }

  static String _expenseCategoryFromBackend(String? value) {
    switch (value?.toUpperCase()) {
      case 'FUEL':
        return 'fuel';
      case 'SERVICE':
      case 'REPAIR':
        return 'service';
      case 'TUNING':
        return 'parts';
      case 'INSURANCE':
      case 'TAX':
      case 'PARKING':
      case 'WASH':
      case 'OTHER':
      default:
        return 'other';
    }
  }

  static String _expenseCategoryToBackend(String value) {
    switch (value) {
      case 'fuel':
        return 'FUEL';
      case 'service':
        return 'SERVICE';
      case 'parts':
        return 'TUNING';
      case 'other':
      default:
        return 'OTHER';
    }
  }
}