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
      vehicleId: map['vehicleId'] as String,
      monthlyExpenses: (map['monthlyExpenses'] as num).toDouble(),
      monthlyExpensesLabel: map['monthlyExpensesLabel'] as String,
      plannedServiceTitle: map['plannedServiceTitle'] as String,
      plannedServiceSubtitle: map['plannedServiceSubtitle'] as String,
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
}