class ExpenseEntry {
  final String id;
  final String category;
  final String title;
  final double amount;
  final DateTime date;
  final String? description;

  final int? odometer; /// Итоговый пробег автомобиля на момент расхода. Внутри приложения и backend храним в километрах.

  final int? distanceKm; /// Пройденное расстояние за период/между заправками. Внутри приложения и backend храним в километрах.

  final double? liters; /// Объём топлива. Внутри приложения и backend храним в литрах.

  final String? fuelType;

  const ExpenseEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.amount,
    required this.date,
    this.description,
    this.odometer,
    this.liters,
    this.fuelType,
    this.distanceKm,
  });

  ExpenseEntry copyWith({
    String? id,
    String? category,
    String? title,
    double? amount,
    DateTime? date,
    String? description,
    int? odometer,
    int? distanceKm,
    double? liters,
    String? fuelType,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      odometer: odometer ?? this.odometer,
      distanceKm: distanceKm ?? this.distanceKm,
      liters: liters ?? this.liters,
      fuelType: fuelType ?? this.fuelType,
    );
  }
}