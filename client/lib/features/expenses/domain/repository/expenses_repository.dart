import '../entities/expense_entry.dart';
import '../entities/expense_summary.dart';

abstract class ExpensesRepository {
  Future<List<ExpenseEntry>> getExpenses();
  Future<ExpenseSummary> getExpenseSummary();
}