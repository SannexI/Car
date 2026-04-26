import 'package:flutter/material.dart';

import '../../data/repositories/expenses_repository_impl.dart';
import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/usecases/get_expense_summary_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';

class ExpensesController extends ChangeNotifier {
  final GetExpensesUseCase _getExpensesUseCase;
  final GetExpenseSummaryUseCase _getExpenseSummaryUseCase;

  ExpensesController({
    GetExpensesUseCase? getExpensesUseCase,
    GetExpenseSummaryUseCase? getExpenseSummaryUseCase,
  })  : _getExpensesUseCase =
            getExpensesUseCase ?? GetExpensesUseCase(ExpensesRepositoryImpl()),
        _getExpenseSummaryUseCase = getExpenseSummaryUseCase ??
            GetExpenseSummaryUseCase(ExpensesRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;
  bool showChart = true;

  List<ExpenseEntry> expenses = [];
  ExpenseSummary? summary;

  Future<void> loadExpenses() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedExpenses = await _getExpensesUseCase();
      final loadedSummary = await _getExpenseSummaryUseCase();

      expenses = loadedExpenses;
      summary = loadedSummary;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleChartMode(bool value) {
    showChart = value;
    notifyListeners();
  }

  void addExpense(ExpenseEntry entry) {
    expenses = [entry, ...expenses];

    final currentSummary = summary;
    if (currentSummary != null) {
      summary = ExpenseSummary(
        totalAmount: currentSummary.totalAmount + entry.amount,
        periodLabel: currentSummary.periodLabel,
      );
    }

    notifyListeners();
  }
}