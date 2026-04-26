import '../../domain/entities/expense_entry.dart';

class ExpenseEntryModel extends ExpenseEntry {
  const ExpenseEntryModel ({
    required super.id,
    required super.amount,
    required super.category,
    required super.date,
    required super.title,
    super.description,
  });

  factory ExpenseEntryModel.fromMap(Map<String, dynamic> map) {
    return ExpenseEntryModel(
      id: map['id'] as String,
      amount:  (map['amount'] as num).toDouble(),
      category: map['category'] as String, 
      title: map['title'] as String,
      date: DateTime.parse(map['data'] as String),
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id, 
      'category': category,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
    };
  }
}