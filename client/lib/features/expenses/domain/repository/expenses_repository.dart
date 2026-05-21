import '../entities/expense_entry.dart';
import '../entities/expense_summary.dart';

abstract class ExpensesRepository {
  Future<DateTime> getExpensesStartMonth();

  Future<List<ExpenseEntry>> getExpenses({
    required String month,
  });
  
  Future<ExpenseSummary> getExpenseSummary({
    required String month,
  });

  Future<ExpenseEntry> createExpense({
    required String category,
    required String title,
    required double amount,
    required DateTime date,
    String? description,
    int? odometer,
    int? distanceKm,
    double? liters,
    String? fuelType,
  });

  Future<ExpenseEntry> updateExpense(ExpenseEntry entry);

  Future<void> deleteExpense(String expenseId);
}