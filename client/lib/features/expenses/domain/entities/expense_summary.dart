class ExpenseSummary {
  final double totalAmount;
  final String periodLabel;

  final int? currentOdometer;
  final int? periodDistance;

  final double totalFuelLiters;
  final double? averageFuelConsumptionPer100Km;

  const ExpenseSummary ({
    required this.totalAmount,
    required this.periodLabel,
    this.currentOdometer,
    this.periodDistance,
    this.totalFuelLiters = 0,
    this.averageFuelConsumptionPer100Km,
  });
}