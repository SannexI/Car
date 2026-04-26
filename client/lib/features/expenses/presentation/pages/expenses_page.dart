import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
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
      MaterialPageRoute(builder: (_) => const AddExpensePage()),
    );

    if (result != null && result is ExpenseEntry) {
      _controller.addExpense(result);
    }
  }

  Map<String, List<ExpenseEntry>> _groupExpensesByDate(
    List<ExpenseEntry> expenses,
  ) {
    final Map<String, List<ExpenseEntry>> grouped = {};

    for (final expense in expenses) {
      final key = '${expense.date.day} ${_monthName(expense.date.month)}';

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }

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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          bottomNavigationBar: AppBottomBar(
            currentIndex: 2,
            onGarageTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const GaragePage()),
              );
            },
            onAiTap: () {},
            onExpensesTap: () {},
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _controller.errorMessage != null
                      ? Center(
                          child: Text(
                            _controller.errorMessage!,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Расходы',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: _openAddExpensePage,
                                  child: const Text('Добавить'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      _controller.toggleChartMode(true);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _controller.showChart
                                            ? const Color(0xFF2B6BFF)
                                            : const Color(0xFF1A1A1A),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'Расходы',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      _controller.toggleChartMode(false);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: !_controller.showChart
                                            ? const Color(0xFF2B6BFF)
                                            : const Color(0xFF1A1A1A),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'График бензина',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (_controller.summary != null)
                              _controller.showChart
                                  ? ExpenseChartCard(
                                      summary: _controller.summary!,
                                    )
                                  : const ExpenseGraphCard(),
                            const SizedBox(height: 16),
                            const ExpensePeriodFilter(),
                            const SizedBox(height: 16),
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  final groupedExpenses =
                                      _groupExpensesByDate(_controller.expenses);
                                  final dateKeys = groupedExpenses.keys.toList();

                                  return ListView.builder(
                                    itemCount: dateKeys.length,
                                    itemBuilder: (context, index) {
                                      final dateKey = dateKeys[index];
                                      final items = groupedExpenses[dateKey]!;

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 8,
                                              top: 6,
                                            ),
                                            child: Text(
                                              dateKey,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          ...items.map(
                                            (expense) =>
                                                ExpenseListItem(entry: expense),
                                          ),
                                          const SizedBox(height: 4),
                                        ],
                                      );
                                    },
                                  );
                                },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}