import 'package:flutter/material.dart';

import '../../data/repositories/expenses_repository_impl.dart';
import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/usecases/create_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expense_summary_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';

class ExpensesController extends ChangeNotifier {
  final GetExpensesUseCase _getExpensesUseCase;
  final GetExpenseSummaryUseCase _getExpenseSummaryUseCase;
  final CreateExpenseUseCase _createExpenseUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;
  final UpdateExpenseUseCase _updateExpenseUseCase;

  ExpensesController({
    GetExpensesUseCase? getExpensesUseCase,
    GetExpenseSummaryUseCase? getExpenseSummaryUseCase,
    CreateExpenseUseCase? createExpenseUseCase,
    DeleteExpenseUseCase? deleteExpenseUseCase,
    UpdateExpenseUseCase? updateExpenseUseCase,
  })  : _getExpensesUseCase =
            getExpensesUseCase ?? GetExpensesUseCase(ExpensesRepositoryImpl()),
        _getExpenseSummaryUseCase = getExpenseSummaryUseCase ??
            GetExpenseSummaryUseCase(ExpensesRepositoryImpl()),
        _createExpenseUseCase =
            createExpenseUseCase ?? CreateExpenseUseCase(ExpensesRepositoryImpl()),
        _deleteExpenseUseCase =
            deleteExpenseUseCase ?? DeleteExpenseUseCase(ExpensesRepositoryImpl()),
        _updateExpenseUseCase =
            updateExpenseUseCase ?? UpdateExpenseUseCase(ExpensesRepositoryImpl());

  bool isLoading = false;
  bool isAdding = false;

  String? errorMessage;
  String? actionErrorMessage;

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
      errorMessage = _formatException(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addExpense(ExpenseEntry entry) async {
    try {
      isAdding = true;
      actionErrorMessage = null;
      notifyListeners();

      final createdExpense = await _createExpenseUseCase(
        category: entry.category,
        title: entry.title,
        amount: entry.amount,
        date: entry.date,
        description: entry.description,
        distanceKm: entry.distanceKm,
        liters: entry.liters,
        fuelType: entry.fuelType,
      );

      expenses = [createdExpense, ...expenses]
        ..sort((a, b) => b.date.compareTo(a.date));

      summary = await _getExpenseSummaryUseCase();

      _rebuildAvailableMonths(
        tryKeepMonth: DateTime(
          createdExpense.date.year,
          createdExpense.date.month,
        ),
      );

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isAdding = false;
      notifyListeners();
    }
  }

  Future<bool> updateExpense(ExpenseEntry entry) async {
    try {
      isAdding = true;
      actionErrorMessage = null;
      notifyListeners();

      final ExpenseEntry updatedExpense = await _updateExpenseUseCase(entry);

      final updatedExpenses = expenses.map((item) {
        if (item.id == updatedExpense.id) {
          return updatedExpense;
        }

        return item;
      }).toList();

      updatedExpenses.sort((a, b) => b.date.compareTo(a.date));

      expenses = updatedExpenses;
      summary = await _getExpenseSummaryUseCase();

      _rebuildAvailableMonths(
        tryKeepMonth: DateTime(
          updatedExpense.date.year,
          updatedExpense.date.month,
        ),
      );

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isAdding = false;
      notifyListeners();
    }
  }

  Future<bool> deleteExpense(ExpenseEntry entry) async {
    try {
      isAdding = true;
      actionErrorMessage = null;
      notifyListeners();

      await _deleteExpenseUseCase(entry.id);

      expenses = expenses.where((item) => item.id != entry.id).toList();
      summary = await _getExpenseSummaryUseCase();

      _rebuildAvailableMonths();

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isAdding = false;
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

  String get currentOdometerLabel {
    final value = summary?.currentOdometer;

    if (value == null) {
      return '—';
    }

    return '$value км';
  }

  String get periodDistanceLabel {
    final value = summary?.periodDistance;

    if (value == null) {
      return '—';
    }

    return '$value км';
  }

  String get totalFuelLitersLabel {
    final value = summary?.totalFuelLiters ?? 0;

    if (value <= 0) {
      return '—';
    }

    return '${value.toStringAsFixed(1)} л';
  }

  String get averageFuelConsumptionLabel {
    final value = summary?.averageFuelConsumptionPer100Km;

    if (value == null) {
      return '—';
    }

    return '${value.toStringAsFixed(1)} л/100 км';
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
      final index = _availableMonths.indexWhere(
        (item) => _isSameMonth(item, tryKeepMonth),
      );

      _selectedMonthIndex = index >= 0 ? index : 0;
    } else {
      _selectedMonthIndex = 0;
    }
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  String _formatException(Object error) {
    if (error is UnimplementedError) {
      return 'Эта функция пока не подключена';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}