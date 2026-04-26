class ExpenseEntry {
  final String id;
  final String category;
  final String title;
  final double amount;
  final DateTime date;
  final String? description;

  const ExpenseEntry ({
    required this.id, 
    required this.category, 
    required this.title, 
    required this.amount, 
    required this.date,
    this.description, 
  });
}