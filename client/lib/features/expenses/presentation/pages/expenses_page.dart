import 'package:flutter/material.dart';
import 'dart:async';

import '../../../../shared/events/app_refresh_bus.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/units/app_unit_formatter.dart';
import '../../../../core/units/app_unit_system_controller.dart';
import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../../shared/widgets/drawer/app_drawer.dart';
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

  StreamSubscription<void>? _expensesChangedSubscription;
  late final Listenable _pageListenable;

  int _handledExpensesRevision = 0;

  bool _isDrawerButtonPressed = false;
  bool _isDrawerButtonHovered = false;

  @override
  void initState() {
    super.initState();

    _pageListenable = Listenable.merge([
      _controller,
      AppUnitSystemController.instance,
    ]);

    _controller.loadExpenses();

    _handledExpensesRevision = AppRefreshBus.expensesRevision;

    _expensesChangedSubscription =
        AppRefreshBus.expensesChangedStream.listen((_) {
      _handleExpensesChanged();
    });

    if (_handledExpensesRevision > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleExpensesChanged(force: true);
      });
    }
  }

  @override
  void dispose() {
    _expensesChangedSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleExpensesChanged({bool force = false}) async {
    if (!mounted) return;

    final revision = AppRefreshBus.expensesRevision;

    if (!force && revision == _handledExpensesRevision) {
      return;
    }

    _handledExpensesRevision = revision;

    await _controller.refreshCurrentMonth();
  }

  void _setDrawerButtonPressed(bool value) {
    if (_isDrawerButtonPressed == value) return;

    setState(() {
      _isDrawerButtonPressed = value;
    });
  }

  void _setDrawerButtonHovered(bool value) {
    if (_isDrawerButtonHovered == value) return;

    setState(() {
      _isDrawerButtonHovered = value;
    });
  }

  Future<void> _openAddExpensePage() async {
    final result = await Navigator.push<ExpenseEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpensePage(),
      ),
    );

    if (result == null) return;

    final success = await _controller.addExpense(result);

    if (!mounted) return;

    _showSnackBar(
      success
          ? 'Расход добавлен'
          : _controller.actionErrorMessage ?? 'Не удалось добавить расход',
    );
  }

  Future<void> _openEditExpensePage(ExpenseEntry expense) async {
    final result = await Navigator.push<ExpenseEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpensePage(
          initialEntry: expense,
        ),
      ),
    );

    if (result == null) return;

    final success = await _controller.updateExpense(result);

    if (!mounted) return;

    _showSnackBar(
      success
          ? 'Расход обновлён'
          : _controller.actionErrorMessage ?? 'Не удалось обновить расход',
    );
  }

  void _openExpenseDetails(ExpenseEntry expense) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return AnimatedBuilder(
          animation: AppUnitSystemController.instance,
          builder: (context, _) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            final isDark = theme.brightness == Brightness.dark;

            return Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.30 : 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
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
                            color: colors.onSurface.withOpacity(0.20),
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
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: colors.onSurface,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            AppUnitFormatter.amountRub(expense.amount),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurface,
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
                          'Добавлено пробега',
                          '+${AppUnitFormatter.distanceKm(expense.distanceKm!)}',
                        ),
                      if (expense.odometer != null)
                        _detailRow(
                          'Итоговый пробег',
                          AppUnitFormatter.odometerKm(expense.odometer!),
                        ),
                      if (expense.fuelType != null &&
                          expense.fuelType!.trim().isNotEmpty)
                        _detailRow(
                          'Тип топлива',
                          expense.fuelType!,
                        ),
                      if (expense.liters != null)
                        _detailRow(
                          'Объём топлива',
                          AppUnitFormatter.volumeLiters(expense.liters!),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteExpense(ExpenseEntry expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colors = theme.colorScheme;

        return AlertDialog(
          title: Text(
            'Удалить расход?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            expense.title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(0.70),
            ),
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
                style: TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w700,
                ),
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

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withOpacity(0.42),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontSize: 13,
                height: 1.3,
                fontWeight: FontWeight.w700,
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
      animation: _pageListenable,
      builder: (context, _) {
        final theme = Theme.of(context);

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          drawer: const AppDrawer(),
          body: SafeArea(
            child: Builder(
              builder: (scaffoldContext) {
                return Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _panelColor(context),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: _buildContent(scaffoldContext),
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
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext scaffoldContext) {
    if (_controller.isLoading && _controller.expenses.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.errorMessage != null && _controller.expenses.isEmpty) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;

      return Column(
        children: [
          _buildHeader(scaffoldContext),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: colors.error,
                      size: 46,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _controller.errorMessage!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _controller.refreshCurrentMonth,
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final groupedExpenses = _groupExpensesByDate(_controller.filteredExpenses);
    final dateKeys = groupedExpenses.keys.toList();

    return Column(
      children: [
        _buildHeader(scaffoldContext),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _controller.refreshCurrentMonth,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 118),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModeSwitcher(),
                  const SizedBox(height: 14),
                  if (_controller.showChart)
                    ExpenseChartCard(
                      totalAmount: _controller.monthTotalAmount,
                      periodLabel: _controller.focusedMonthLabel,
                      categoryTotals: _controller.categoryTotals,
                    )
                  else
                    ExpenseGraphCard(
                      title: 'График бензина',
                      entries: _controller.monthExpenses
                          .where((entry) => entry.category == 'fuel')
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
                  _buildSummaryChips(),
                  const SizedBox(height: 14),
                  if (_controller.isRefreshing)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  if (dateKeys.isEmpty)
                    _emptyState()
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
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.72),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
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
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext scaffoldContext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.headerStart,
            AppColors.headerEnd,
          ],
        ),
      ),
      child: Row(
        children: [
          _drawerButton(scaffoldContext),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Расходы',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _controller.isActionLoading ? null : _openAddExpensePage,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: _controller.isActionLoading
                  ? const Padding(
                      padding: EdgeInsets.all(11),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.add,
                      color: Colors.white,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerButton(BuildContext scaffoldContext) {
    final currentColor = _isDrawerButtonPressed
        ? const Color(0xFF344767)
        : _isDrawerButtonHovered
            ? const Color(0xFF2E3E5C)
            : const Color(0xFF26344E);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setDrawerButtonHovered(true),
      onExit: (_) {
        _setDrawerButtonHovered(false);
        _setDrawerButtonPressed(false);
      },
      child: GestureDetector(
        onTapDown: (_) => _setDrawerButtonPressed(true),
        onTapUp: (_) => _setDrawerButtonPressed(false),
        onTapCancel: () => _setDrawerButtonPressed(false),
        onTap: () {
          Scaffold.of(scaffoldContext).openDrawer();
        },
        child: AnimatedScale(
          scale: _isDrawerButtonPressed ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: currentColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                if (_isDrawerButtonHovered || _isDrawerButtonPressed)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: const Icon(
              Icons.menu_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeSwitcher() {
    return Row(
      children: [
        Expanded(
          child: _modeButton(
            title: 'Расходы',
            isSelected: _controller.showChart,
            onTap: () => _controller.toggleChartMode(true),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _modeButton(
            title: 'График бензина',
            isSelected: !_controller.showChart,
            onTap: () => _controller.toggleChartMode(false),
          ),
        ),
      ],
    );
  }

  Widget _modeButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final inactiveColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final activeColor = isDark ? AppColors.darkBlueButton : colors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : inactiveColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected
                ? activeColor
                : isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
            width: 1,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : colors.onSurface.withOpacity(0.58),
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _summaryChip(
          'Пробег',
          _controller.periodDistanceLabel,
          Icons.route_outlined,
        ),
        _summaryChip(
          'Топливо',
          _controller.totalFuelLitersLabel,
          Icons.local_gas_station_outlined,
        ),
        _summaryChip(
          'Средний расход',
          _controller.averageFuelConsumptionLabel,
          Icons.speed_outlined,
        ),
      ],
    );
  }

  Widget _summaryChip(String title, String value, IconData icon) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: colors.primary,
            size: 17,
          ),
          const SizedBox(width: 6),
          Text(
            '$title: $value',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface.withOpacity(0.76),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Text(
        'За выбранный период расходов нет',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurface.withOpacity(0.54),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _panelColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return isDark ? AppColors.darkPanel : AppColors.lightPanel;
  }
}