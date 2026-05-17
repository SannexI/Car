class ExpenseEntry {
  final String id;
  final String category;
  final String title;
  final double amount;
  final DateTime date;
  final String? description;

  final int? odometer; //Сделаю итоговым хранилищем
  final int? distanceKm; //Будет браться, как счётчик текущего 
  final double? liters;
  final String? fuelType;

  const ExpenseEntry ({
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
}