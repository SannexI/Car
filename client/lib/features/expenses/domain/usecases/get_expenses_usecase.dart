import '../entities/expense_entry.dart';
import '../repository/expenses_repository.dart';

class GetExpensesUseCase {
  final ExpensesRepository repository;

  GetExpensesUseCase(this.repository);

  Future<List<ExpenseEntry>> call({
    required String month,
  }) {
    return repository.getExpenses(
      month: month,
    );
  }
}