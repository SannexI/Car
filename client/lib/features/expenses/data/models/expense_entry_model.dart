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
      id: json['id'] as String,
      amount: _toDouble(json['amount']),
      category: _expenseCategoryFromBackend(json['category'] as String?),
      title: json['title'] as String? ?? 'Расход',
      date: rawDate is String ? DateTime.parse(rawDate).toLocal() : DateTime.now(),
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

  Map<String, dynamic> toCreateJson({
    required String vehicleId,
  }) {
    return {
      'vehicleId': vehicleId,
      'title': title,
      'category': _expenseCategoryToBackend(category),
      'amount': amount,
      'currency': 'RUB',
      'expenseDate': date.toUtc().toIso8601String(),
      'note': description,
      'liters': liters,
      'fuelType': fuelType,
      'distanceKm':distanceKm,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'title': title,
      'category': _expenseCategoryToBackend(category),
      'amount': amount,
      'currency': 'RUB',
      'expenseDate': date.toUtc().toIso8601String(),
      'note': description,
      'distanceKm':distanceKm,
      'liters': liters,
      'fuelType': fuelType,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    return 0;
  }

  static double? _toDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.replaceAll(',', '.'));
    return null;
  }

  static int? _toIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _expenseCategoryToBackend(String category) {
    switch (category) {
      case 'fuel':
        return 'FUEL';
      case 'service':
        return 'SERVICE';
      case 'parts':
        return 'REPAIR';
      case 'other':
        return 'OTHER';
      default:
        return 'OTHER';
    }
  }

  static String _expenseCategoryFromBackend(String? category) {
    switch (category) {
      case 'FUEL':
        return 'fuel';
      case 'SERVICE':
        return 'service';
      case 'REPAIR':
        return 'parts';
      case 'OTHER':
        return 'other';
      case 'WASH':
        return 'other';
      case 'PARKING':
        return 'other';
      case 'INSURANCE':
        return 'other';
      case 'TAX':
        return 'other';
      case 'TUNING':
        return 'other';
      default:
        return 'other';
    }
  }
}