import '../entities/expense_summary.dart';
import '../repository/expenses_repository.dart';

class GetExpenseSummaryUseCase {
  final ExpensesRepository repository;

  GetExpenseSummaryUseCase(this.repository);

  Future<ExpenseSummary> call({
    required String month,
  }) {
    return repository.getExpenseSummary(
      month: month,
    );
  }
}