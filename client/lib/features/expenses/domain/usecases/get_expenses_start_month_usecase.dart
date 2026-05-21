import '../repository/expenses_repository.dart';

class GetExpensesStartMonthUseCase {
  final ExpensesRepository repository;

  GetExpensesStartMonthUseCase(this.repository);

  Future<DateTime> call() {
    return repository.getExpensesStartMonth();
  }
}