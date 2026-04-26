import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/repository/expenses_repository.dart';
import '../mocks/expense_mock_data.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  @override
  Future<List<ExpenseEntry>> getExpenses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockExpenses;
  }

  @override
  Future<ExpenseSummary> getExpenseSummary() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockExpenseSummary;
  }
}