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
  String selectedCategory = 'all';

  List<ExpenseEntry> expenses = [];
  ExpenseSummary? summary;

  List<DateTime> _availableMonths = [];
  int _selectedMonthIndex = 0;

  Future<void> loadExpenses() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedExpenses = await _getExpensesUseCase();
      final loadedSummary = await _getExpenseSummaryUseCase();

      expenses = [...loadedExpenses]..sort((a, b) => b.date.compareTo(a.date));
      summary = loadedSummary;

      _rebuildAvailableMonths();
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

  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void previousMonth() {
    if (_availableMonths.isEmpty) return;
    if (_selectedMonthIndex < _availableMonths.length - 1) {
      _selectedMonthIndex++;
      notifyListeners();
    }
  }

  void nextMonth() {
    if (_availableMonths.isEmpty) return;
    if (_selectedMonthIndex > 0) {
      _selectedMonthIndex--;
      notifyListeners();
    }
  }

  void addExpense(ExpenseEntry entry) {
    expenses = [entry, ...expenses]..sort((a, b) => b.date.compareTo(a.date));

    final currentSummary = summary;
    if (currentSummary != null) {
      summary = ExpenseSummary(
        totalAmount: currentSummary.totalAmount + entry.amount,
        periodLabel: currentSummary.periodLabel,
      );
    }

    _rebuildAvailableMonths(tryKeepMonth: DateTime(entry.date.year, entry.date.month));
    notifyListeners();
  }

  DateTime get focusedMonth {
    if (_availableMonths.isEmpty) {
      final now = DateTime.now();
      return DateTime(now.year, now.month);
    }

    return _availableMonths[_selectedMonthIndex];
  }

  String get focusedMonthLabel {
    const months = [
      '',
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь',
    ];

    return '${months[focusedMonth.month]} ${focusedMonth.year}';
  }

  List<ExpenseEntry> get monthExpenses {
    return expenses.where((entry) {
      return entry.date.year == focusedMonth.year &&
          entry.date.month == focusedMonth.month;
    }).toList();
  }

  List<ExpenseEntry> get filteredExpenses {
    if (selectedCategory == 'all') {
      return monthExpenses;
    }

    return monthExpenses.where((entry) => entry.category == selectedCategory).toList();
  }

  double get monthTotalAmount {
    return monthExpenses.fold(0, (sum, item) => sum + item.amount);
  }

  Map<String, double> get categoryTotals {
    final result = <String, double>{
      'fuel': 0,
      'service': 0,
      'parts': 0,
      'other': 0,
    };

    for (final expense in monthExpenses) {
      if (result.containsKey(expense.category)) {
        result[expense.category] = result[expense.category]! + expense.amount;
      } else {
        result['other'] = result['other']! + expense.amount;
      }
    }

    return result;
  }

  bool get canGoToPreviousMonth {
    return _selectedMonthIndex < _availableMonths.length - 1;
  }

  bool get canGoToNextMonth {
    return _selectedMonthIndex > 0;
  }

  void _rebuildAvailableMonths({DateTime? tryKeepMonth}) {
    final normalized = <DateTime>[];

    for (final expense in expenses) {
      final month = DateTime(expense.date.year, expense.date.month);

      final exists = normalized.any((item) => _isSameMonth(item, month));
      if (!exists) {
        normalized.add(month);
      }
    }

    normalized.sort((a, b) => b.compareTo(a));

    if (normalized.isEmpty) {
      final now = DateTime.now();
      normalized.add(DateTime(now.year, now.month));
    }

    _availableMonths = normalized;

    if (tryKeepMonth != null) {
      final index = _availableMonths.indexWhere((item) => _isSameMonth(item, tryKeepMonth));
      _selectedMonthIndex = index >= 0 ? index : 0;
    } else {
      _selectedMonthIndex = 0;
    }
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }
}