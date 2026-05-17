import '../entities/expense_entry.dart';
import '../repository/expenses_repository.dart';

class UpdateExpenseUseCase {
  final ExpensesRepository repository;

  UpdateExpenseUseCase(this.repository);

  Future<ExpenseEntry> call(ExpenseEntry entry) {
    return repository.updateExpense(entry);
  }
}