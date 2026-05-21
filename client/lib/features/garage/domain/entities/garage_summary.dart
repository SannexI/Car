class GarageSummary {
  final String vehicleId;

  final double monthlyExpenses;
  final String monthlyExpensesLabel;

  final String plannedServiceTitle;
  final String plannedServiceSubtitle;

  const GarageSummary({
    required this.vehicleId,
    required this.monthlyExpenses,
    required this.monthlyExpensesLabel,
    required this.plannedServiceTitle,
    required this.plannedServiceSubtitle,
  });
}