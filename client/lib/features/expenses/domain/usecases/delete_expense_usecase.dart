import '../repository/expenses_repository.dart';

class DeleteExpenseUseCase {
  final ExpensesRepository repository;
  DeleteExpenseUseCase(this.repository);

  Future<void> call(String expenseId) {
    return repository.deleteExpense(expenseId);
  }
}