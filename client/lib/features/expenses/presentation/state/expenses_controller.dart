import 'package:flutter/material.dart';

import '../../data/repositories/expenses_repository_impl.dart';
import '../../domain/entities/expense_entry.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/usecases/create_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expense_summary_usecase.dart';
import '../../domain/usecases/get_expenses_start_month_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';

class ExpensesController extends ChangeNotifier {
  final GetExpensesStartMonthUseCase _getExpensesStartMonthUseCase;
  final GetExpensesUseCase _getExpensesUseCase;
  final GetExpenseSummaryUseCase _getExpenseSummaryUseCase;
  final CreateExpenseUseCase _createExpenseUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;
  final UpdateExpenseUseCase _updateExpenseUseCase;

  ExpensesController({
    GetExpensesStartMonthUseCase? getExpensesStartMonthUseCase,
    GetExpensesUseCase? getExpensesUseCase,
    GetExpenseSummaryUseCase? getExpenseSummaryUseCase,
    CreateExpenseUseCase? createExpenseUseCase,
    DeleteExpenseUseCase? deleteExpenseUseCase,
    UpdateExpenseUseCase? updateExpenseUseCase,
  })  : _getExpensesStartMonthUseCase = getExpensesStartMonthUseCase ??
            GetExpensesStartMonthUseCase(ExpensesRepositoryImpl()),
        _getExpensesUseCase =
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

  final Map<String, List<ExpenseEntry>> _expensesCache = {};
  final Map<String, ExpenseSummary> _summaryCache = {};

  DateTime? _minMonth;

  DateTime _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  Future<void> loadExpenses({
    DateTime? month,
    bool forceRefresh = false,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _ensureMinMonthLoaded();

      final targetMonth = _clampMonth(month ?? _selectedMonth);
      final monthKey = _monthKey(targetMonth);

      _selectedMonth = targetMonth;

      if (!forceRefresh &&
          _expensesCache.containsKey(monthKey) &&
          _summaryCache.containsKey(monthKey)) {
        expenses = [..._expensesCache[monthKey]!]
          ..sort((a, b) => b.date.compareTo(a.date));
        summary = _summaryCache[monthKey];

        errorMessage = null;
        isLoading = false;

        notifyListeners();
        return;
      }

      final loadedExpenses = await _getExpensesUseCase(monthKey);
      final loadedSummary = await _getExpenseSummaryUseCase(monthKey);

      expenses = [...loadedExpenses]..sort((a, b) => b.date.compareTo(a.date));
      summary = loadedSummary;

      _expensesCache[monthKey] = [...expenses];
      _summaryCache[monthKey] = loadedSummary;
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
        odometer: entry.odometer,
        distanceKm: entry.distanceKm,
        liters: entry.liters,
        fuelType: entry.fuelType,
      );

      _clearExpensesCache();

      await loadExpenses(
        month: DateTime(
          createdExpense.date.year,
          createdExpense.date.month,
        ),
        forceRefresh: true,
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

      final updatedExpense = await _updateExpenseUseCase(entry);

      _clearExpensesCache();

      await loadExpenses(
        month: DateTime(
          updatedExpense.date.year,
          updatedExpense.date.month,
        ),
        forceRefresh: true,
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

      _clearExpensesCache();

      await loadExpenses(
        month: _selectedMonth,
        forceRefresh: true,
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

  void toggleChartMode(bool value) {
    showChart = value;
    notifyListeners();
  }

  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void previousMonth() {
    if (!canGoToPreviousMonth) return;

    final previousMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month - 1,
    );

    loadExpenses(month: previousMonth);
  }

  void nextMonth() {
    if (!canGoToNextMonth) return;

    final nextMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
    );

    loadExpenses(month: nextMonth);
  }

  DateTime get focusedMonth => _selectedMonth;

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
    return expenses;
  }

  List<ExpenseEntry> get filteredExpenses {
    if (selectedCategory == 'all') {
      return monthExpenses;
    }

    return monthExpenses
        .where((entry) => entry.category == selectedCategory)
        .toList();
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
    if (_minMonth == null) return false;

    return _selectedMonth.isAfter(_minMonth!);
  }

  bool get canGoToNextMonth {
    return _selectedMonth.isBefore(_currentMonth());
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

  String get selectedMonthKey => _monthKey(_selectedMonth);

  Future<void> _ensureMinMonthLoaded() async {
    if (_minMonth != null) return;

    final loadedMinMonth = await _getExpensesStartMonthUseCase();

    _minMonth = DateTime(
      loadedMinMonth.year,
      loadedMinMonth.month,
    );

    if (_selectedMonth.isBefore(_minMonth!)) {
      _selectedMonth = _minMonth!;
    }
  }

  DateTime _clampMonth(DateTime month) {
    final normalizedMonth = DateTime(month.year, month.month);
    final currentMonth = _currentMonth();

    if (_minMonth != null && normalizedMonth.isBefore(_minMonth!)) {
      return _minMonth!;
    }

    if (normalizedMonth.isAfter(currentMonth)) {
      return currentMonth;
    }

    return normalizedMonth;
  }

  DateTime _currentMonth() {
    final now = DateTime.now();

    return DateTime(now.year, now.month);
  }

  String _monthKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$year-$month';
  }

  void _clearExpensesCache() {
    _expensesCache.clear();
    _summaryCache.clear();
  }

  String _formatException(Object error) {
    if (error is UnimplementedError) {
      return 'Эта функция пока не подключена';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}