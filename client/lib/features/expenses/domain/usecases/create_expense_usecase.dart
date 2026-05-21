import '../entities/expense_entry.dart';
import '../repository/expenses_repository.dart';

class CreateExpenseUseCase {
  final ExpensesRepository repository;

  CreateExpenseUseCase(this.repository);

  Future<ExpenseEntry> call({
    required String category,
    required String title,
    required double amount,
    required DateTime date,
    String? description,
    int? odometer,
    int? distanceKm,
    double? liters,
    String? fuelType,
  }) {
    return repository.createExpense(
      category: category,
      title: title,
      amount: amount,
      date: date,
      description: description,
      odometer: odometer,
      distanceKm: distanceKm,
      liters: liters,
      fuelType: fuelType,
    );
  }
}