import '../../domain/entities/garage_summary.dart';

class GarageSummaryModel extends GarageSummary {
  const GarageSummaryModel({
    required super.vehicleId,
    required super.monthlyExpenses,
    required super.monthlyExpensesLabel,
    required super.plannedServiceTitle,
    required super.plannedServiceSubtitle,
  });

  factory GarageSummaryModel.fromMap(Map<String, dynamic> map) {
    return GarageSummaryModel(
      vehicleId: map['vehicleId'] as String? ?? '',
      monthlyExpenses: _toDouble(map['monthlyExpenses']),
      monthlyExpensesLabel: map['monthlyExpensesLabel'] as String? ?? 'Нет данных',
      plannedServiceTitle:
          map['plannedServiceTitle'] as String? ?? 'ТО не запланировано',
      plannedServiceSubtitle: map['plannedServiceSubtitle'] as String? ??
          'Добавьте сервисное событие позже',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'monthlyExpenses': monthlyExpenses,
      'monthlyExpensesLabel': monthlyExpensesLabel,
      'plannedServiceTitle': plannedServiceTitle,
      'plannedServiceSubtitle': plannedServiceSubtitle,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    }

    return 0;
  }
}