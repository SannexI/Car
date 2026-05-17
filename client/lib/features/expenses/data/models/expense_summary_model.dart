import '../../domain/entities/expense_summary.dart';

class ExpenseSummaryModel extends ExpenseSummary {
  const ExpenseSummaryModel({
    required super.totalAmount,
    required super.periodLabel,
    super.currentOdometer,
    super.periodDistance,
    super.totalFuelLiters,
    super.averageFuelConsumptionPer100Km,
  });

  factory ExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseSummaryModel(
      totalAmount: _toDouble(json['totalAmount']),
      periodLabel: json['periodLabel'] as String? ?? 'За выбранный период',
      currentOdometer: _toIntOrNull(json['currentOdometer']),
      periodDistance: _toIntOrNull(json['periodDistance']),
      totalFuelLiters: _toDouble(json['totalFuelLiters']),
      averageFuelConsumptionPer100Km:
          _toDoubleOrNull(json['averageFuelConsumptionPer100Km']),
    );
  }

  factory ExpenseSummaryModel.fromMap(Map<String, dynamic> map) {
    return ExpenseSummaryModel.fromJson(map);
  }

  Map<String, dynamic> toMap() {
    return {
      'totalAmount': totalAmount,
      'periodLabel': periodLabel,
      'currentOdometer': currentOdometer,
      'periodDistance': periodDistance,
      'totalFuelLiters': totalFuelLiters,
      'averageFuelConsumptionPer100Km': averageFuelConsumptionPer100Km,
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
}