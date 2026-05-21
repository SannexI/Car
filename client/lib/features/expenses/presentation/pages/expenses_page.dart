import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../../shared/widgets/drawer/app_drawer.dart';
import '../../../calendar/data/repositories/calendar_repository_impl.dart';
import '../../../calendar/domain/entities/calendar_event.dart';
import '../../../calendar/domain/usecases/create_calendar_event_usecase.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../domain/entities/expense_entry.dart';
import '../state/expenses_controller.dart';
import '../widgets/expense_chart_card.dart';
import '../widgets/expense_graph_card.dart';
import '../widgets/expense_list_item.dart';
import '../widgets/expense_period_filter.dart';
import 'add_expense_page.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final ExpensesController _controller = ExpensesController();

  final CreateCalendarEventUseCase _createCalendarEventUseCase =
      CreateCalendarEventUseCase(CalendarRepositoryImpl());

  @override
  void initState() {
    super.initState();
    _controller.loadExpenses();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAddExpensePage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpensePage(),
      ),
    );

    if (result is! ExpenseEntry) return;

    final success = await _controller.addExpense(result);

    if (!mounted) return;

    _showSnackBar(
      success
          ? 'Расход добавлен'
          : _controller.actionErrorMessage ?? 'Не удалось добавить расход',
    );

    if (!success) return;

    await _maybeOfferServiceReminder(result);
  }

  Future<void> _openEditExpensePage(ExpenseEntry expense) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpensePage(
          initialEntry: expense,
        ),
      ),
    );

    if (result is! ExpenseEntry) return;

    final success = await _controller.updateExpense(result);

    if (!mounted) return;

    _showSnackBar(
      success
          ? 'Расход обновлён'
          : _controller.actionErrorMessage ?? 'Не удалось обновить расход',
    );
  }

  Future<void> _maybeOfferServiceReminder(ExpenseEntry expense) async {
    if (!_shouldOfferServiceReminder(expense)) return;

    final reminderDate = _addOneYear(expense.date);

    final shouldCreate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1C20),
          title: const Text(
            'Создать напоминание?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Добавить в календарь событие "${expense.title}" '
            'на ${_formatShortDate(reminderDate)}?',
            style: const TextStyle(
              color: Colors.white70,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Не сейчас'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Создать'),
            ),
          ],
        );
      },
    );

    if (shouldCreate != true) return;

    await _createServiceReminder(
      expense: expense,
      reminderDate: reminderDate,
    );
  }

  bool _shouldOfferServiceReminder(ExpenseEntry expense) {
    final category = expense.category.toLowerCase().trim();

    if (category != 'service' && category != 'parts') {
      return false;
    }

    final title = expense.title.toLowerCase().trim();

    if (title.contains('масл')) return true;
    if (title.contains('фильтр')) return true;
    if (title.contains('диагност')) return true;
    if (title.contains('шиномонтаж')) return true;
    if (title.contains('тормоз')) return true;
    if (title.contains('подвес')) return true;

    return category == 'service';
  }

  Future<void> _createServiceReminder({
    required ExpenseEntry expense,
    required DateTime reminderDate,
  }) async {
    try {
      final descriptionParts = <String>[
        'Автоматическое напоминание после расхода "${expense.title}".',
      ];

      if (expense.odometer != null) {
        descriptionParts.add('Пробег на момент ТО: ${expense.odometer} км.');
      }

      final note = expense.description?.trim();

      if (note != null && note.isNotEmpty) {
        descriptionParts.add('Заметка: $note');
      }

      final event = CalendarEvent(
        id: '',
        title: expense.title,
        description: descriptionParts.join('\n'),
        date: reminderDate,
        type: 'custom_service',
        colorHex: '#2B6BFF',
      );

      await _createCalendarEventUseCase(event);

      if (!mounted) return;

      _showSnackBar('Напоминание добавлено в календарь');
    } catch (e) {
      if (!mounted) return;

      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  DateTime _addOneYear(DateTime date) {
    final targetYear = date.year + 1;
    final lastDayOfTargetMonth = DateTime(
      targetYear,
      date.month + 1,
      0,
    ).day;

    final safeDay =
        date.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : date.day;

    return DateTime(
      targetYear,
      date.month,
      safeDay,
    );
  }

  void _openExpenseDetails(ExpenseEntry expense) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1C20),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.06),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          expense.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${expense.amount.toStringAsFixed(0)} ₽',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _detailRow('Категория', _categoryTitle(expense.category)),
                  _detailRow('Дата', _formatDate(expense.date)),
                  _detailRow('Описание', _expenseDescription(expense)),
                  if (expense.distanceKm != null)
                    _detailRow(
                      'Пробег с последней заправки',
                      '${expense.distanceKm} км',
                    ),
                  if (expense.odometer != null)
                    _detailRow(
                      'Пробег на момент ТО',
                      '${expense.odometer} км',
                    ),
                  if (expense.fuelType != null &&
                      expense.fuelType!.trim().isNotEmpty)
                    _detailRow('Тип топлива', expense.fuelType!),
                  if (expense.liters != null)
                    _detailRow(
                      'Литры',
                      '${_formatDouble(expense.liters!)} л',
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteExpense(ExpenseEntry expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1C20),
          title: const Text(
            'Удалить расход?',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            expense.title,
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Удалить',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final success = await _controller.deleteExpense(expense);

    if (!mounted) return;

    _showSnackBar(
      success
          ? 'Расход удалён'
          : _controller.actionErrorMessage ?? 'Не удалось удалить расход',
    );

    if (!success) {
      await _controller.loadExpenses();
    }
  }

  Map<String, List<ExpenseEntry>> _groupExpensesByDate(
    List<ExpenseEntry> expenses,
  ) {
    final grouped = <String, List<ExpenseEntry>>{};

    for (final expense in expenses) {
      final key = '${expense.date.day} ${_monthName(expense.date.month)}';

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(expense);
    }

    return grouped;
  }

  String _monthName(int month) {
    const months = [
      '',
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];

    return months[month];
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_monthName(date.month)} ${date.year}';
  }

  String _formatShortDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day.$month.$year';
  }

  String _categoryTitle(String category) {
    switch (category) {
      case 'fuel':
        return 'Заправка';
      case 'service':
        return 'Техобслуживание';
      case 'parts':
        return 'Запчасти';
      default:
        return 'Прочее';
    }
  }

  String _expenseDescription(ExpenseEntry expense) {
    final description = expense.description?.trim();

    if (description != null && description.isNotEmpty) {
      return description;
    }

    return 'Без описания';
  }

  String _formatDouble(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(1);
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0D0D0D),
          drawer: const AppDrawer(),
          body: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF101010),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: _buildContent(),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 8,
                  child: AppBottomBar(
                    currentIndex: 1,
                    onGarageTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GaragePage(),
                        ),
                      );
                    },
                    onAiTap: () {},
                    onExpensesTap: () {},
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: Text(
          _controller.errorMessage!,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }

    final groupedExpenses = _groupExpensesByDate(_controller.filteredExpenses);
    final dateKeys = groupedExpenses.keys.toList();

    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 118),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildModeSwitcher(),
                const SizedBox(height: 14),
                _controller.showChart
                    ? ExpenseChartCard(
                        totalAmount: _controller.monthTotalAmount,
                        periodLabel: _controller.focusedMonthLabel,
                        categoryTotals: _controller.categoryTotals,
                      )
                    : ExpenseGraphCard(
                        title: 'График бензина',
                        entries: _controller.monthExpenses
                            .where((e) => e.category == 'fuel')
                            .toList(),
                      ),
                const SizedBox(height: 14),
                ExpensePeriodFilter(
                  focusedMonthLabel: _controller.focusedMonthLabel,
                  canGoPrev: _controller.canGoToPreviousMonth,
                  canGoNext: _controller.canGoToNextMonth,
                  selectedCategory: _controller.selectedCategory,
                  onPrevTap: _controller.previousMonth,
                  onNextTap: _controller.nextMonth,
                  onCategorySelected: _controller.selectCategory,
                ),
                const SizedBox(height: 14),
                if (dateKeys.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171717),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'За выбранный период расходов нет',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                      ),
                    ),
                  )
                else
                  ...dateKeys.map((dateKey) {
                    final items = groupedExpenses[dateKey]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
                          child: Text(
                            dateKey,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        ...items.map(
                          (expense) => ExpenseListItem(
                            entry: expense,
                            onTap: () => _openExpenseDetails(expense),
                            onEditTap: () {
                              _openEditExpensePage(expense);
                            },
                            onDeleteTap: () {
                              _confirmDeleteExpense(expense);
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1C2230),
            Color(0xFF13294E),
          ],
        ),
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) {
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.menu,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Расходы',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _openAddExpensePage,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _modeButton(
              title: 'Расходы',
              isSelected: _controller.showChart,
              onTap: () => _controller.toggleChartMode(true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _modeButton(
              title: 'График бензина',
              isSelected: !_controller.showChart,
              onTap: () => _controller.toggleChartMode(false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2B33A8) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white60,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}