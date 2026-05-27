import 'package:flutter/material.dart';

import '../../../../core/units/app_unit_formatter.dart';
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
  static final Map<String, _ExpenseMonthCache> _monthCache = {};
  static DateTime? _cachedStartMonth;

  final GetExpensesStartMonthUseCase _getExpensesStartMonthUseCase;
  final GetExpensesUseCase _getExpensesUseCase;
  final GetExpenseSummaryUseCase _getExpenseSummaryUseCase;
  final CreateExpenseUseCase _createExpenseUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;
  final UpdateExpenseUseCase _updateExpenseUseCase;

  bool _isDisposed = false;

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
        _createExpenseUseCase = createExpenseUseCase ??
            CreateExpenseUseCase(ExpensesRepositoryImpl()),
        _deleteExpenseUseCase = deleteExpenseUseCase ??
            DeleteExpenseUseCase(ExpensesRepositoryImpl()),
        _updateExpenseUseCase = updateExpenseUseCase ??
            UpdateExpenseUseCase(ExpensesRepositoryImpl());

  bool isLoading = false;
  bool isRefreshing = false;
  bool isActionLoading = false;

  String? errorMessage;
  String? actionErrorMessage;

  bool showChart = true;
  String selectedCategory = 'all';

  List<ExpenseEntry> expenses = [];
  ExpenseSummary? summary;

  List<DateTime> _availableMonths = [];
  int _selectedMonthIndex = 0;

  Future<void> loadExpenses({
    bool forceRefresh = false,
  }) async {
    try {
      isLoading = expenses.isEmpty;
      errorMessage = null;
      _safeNotify();

      final startMonth = _cachedStartMonth ?? await _getExpensesStartMonthUseCase();
      _cachedStartMonth = startMonth;

      _rebuildAvailableMonthsFromStart(startMonth);

      await _loadFocusedMonth(
        forceRefresh: forceRefresh,
      );
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isLoading = false;
      _safeNotify();
    }
  }

  Future<void> refreshCurrentMonth() async {
    await _loadFocusedMonth(forceRefresh: true);
  }

  Future<bool> addExpense(ExpenseEntry entry) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      _safeNotify();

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

      final createdMonth = DateTime(
        createdExpense.date.year,
        createdExpense.date.month,
      );

      _ensureMonthExists(createdMonth);
      _selectMonth(createdMonth);

      await _loadFocusedMonth(forceRefresh: true);

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      _safeNotify();
    }
  }

  Future<bool> updateExpense(ExpenseEntry entry) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      _safeNotify();

      final updatedExpense = await _updateExpenseUseCase(entry);

      final updatedMonth = DateTime(
        updatedExpense.date.year,
        updatedExpense.date.month,
      );

      _ensureMonthExists(updatedMonth);
      _selectMonth(updatedMonth);

      await _loadFocusedMonth(forceRefresh: true);

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      _safeNotify();
    }
  }

  Future<bool> deleteExpense(ExpenseEntry entry) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      _safeNotify();

      await _deleteExpenseUseCase(entry.id);

      await _loadFocusedMonth(forceRefresh: true);

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      _safeNotify();
    }
  }

  void toggleChartMode(bool value) {
    if (showChart == value) {
      return;
    }

    showChart = value;
    _safeNotify();
  }

  void selectCategory(String category) {
    if (selectedCategory == category) {
      return;
    }

    selectedCategory = category;
    _safeNotify();
  }

  Future<void> previousMonth() async {
    if (_availableMonths.isEmpty) return;

    if (_selectedMonthIndex < _availableMonths.length - 1) {
      _selectedMonthIndex++;
      _safeNotify();

      await _loadFocusedMonth();
    }
  }

  Future<void> nextMonth() async {
    if (_availableMonths.isEmpty) return;

    if (_selectedMonthIndex > 0) {
      _selectedMonthIndex--;
      _safeNotify();

      await _loadFocusedMonth();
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
    return expenses;
  }

  List<ExpenseEntry> get filteredExpenses {
    if (selectedCategory == 'all') {
      return monthExpenses;
    }

    return monthExpenses.where((entry) {
      return entry.category == selectedCategory;
    }).toList();
  }

  double get monthTotalAmount {
    return monthExpenses.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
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

    return AppUnitFormatter.odometerKm(value);
  }

  String get periodDistanceLabel {
    final value = summary?.periodDistance;

    if (value == null) {
      return '—';
    }

    return AppUnitFormatter.distanceKm(value);
  }

  String get totalFuelLitersLabel {
    final value = summary?.totalFuelLiters ?? 0;

    if (value <= 0) {
      return '—';
    }

    return AppUnitFormatter.volumeLiters(value);
  }

  String get averageFuelConsumptionLabel {
    final value = summary?.averageFuelConsumptionPer100Km;

    if (value == null) {
      return '—';
    }

    return AppUnitFormatter.fuelConsumptionLitersPer100Km(value);
  }

  Future<void> _loadFocusedMonth({
    bool forceRefresh = false,
  }) async {
    final monthKey = _monthKey(focusedMonth);

    if (!forceRefresh && _monthCache.containsKey(monthKey)) {
      final cached = _monthCache[monthKey]!;

      expenses = cached.expenses;
      summary = cached.summary;

      _safeNotify();
      return;
    }

    try {
      isRefreshing = !isLoading;
      _safeNotify();

      final results = await Future.wait([
        _getExpensesUseCase(month: monthKey),
        _getExpenseSummaryUseCase(month: monthKey),
      ]);

      final loadedExpenses = results[0] as List<ExpenseEntry>;
      final loadedSummary = results[1] as ExpenseSummary;

      expenses = [...loadedExpenses]..sort((a, b) => b.date.compareTo(a.date));
      summary = loadedSummary;

      _monthCache[monthKey] = _ExpenseMonthCache(
        expenses: expenses,
        summary: loadedSummary,
      );
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isRefreshing = false;
      _safeNotify();
    }
  }

  void _rebuildAvailableMonthsFromStart(DateTime startMonth) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final normalizedStart = DateTime(startMonth.year, startMonth.month);

    final months = <DateTime>[];
    var cursor = currentMonth;

    while (!cursor.isBefore(normalizedStart)) {
      months.add(cursor);
      cursor = DateTime(cursor.year, cursor.month - 1);
    }

    if (months.isEmpty) {
      months.add(currentMonth);
    }

    _availableMonths = months;

    if (_selectedMonthIndex >= _availableMonths.length) {
      _selectedMonthIndex = 0;
    }
  }

  void _ensureMonthExists(DateTime month) {
    final normalized = DateTime(month.year, month.month);

    final exists = _availableMonths.any((item) {
      return _isSameMonth(item, normalized);
    });

    if (!exists) {
      _availableMonths.add(normalized);
      _availableMonths.sort((a, b) => b.compareTo(a));
    }
  }

  void _selectMonth(DateTime month) {
    final normalized = DateTime(month.year, month.month);

    final index = _availableMonths.indexWhere((item) {
      return _isSameMonth(item, normalized);
    });

    if (index >= 0) {
      _selectedMonthIndex = index;
    }
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  String _monthKey(DateTime month) {
    final monthValue = month.month.toString().padLeft(2, '0');

    return '${month.year}-$monthValue';
  }

  String _formatException(Object error) {
    if (error is UnimplementedError) {
      return 'Эта функция пока не подключена';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

class _ExpenseMonthCache {
  final List<ExpenseEntry> expenses;
  final ExpenseSummary summary;

  const _ExpenseMonthCache({
    required this.expenses,
    required this.summary,
  });
}