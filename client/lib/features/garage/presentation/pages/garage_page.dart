import 'package:flutter/material.dart';

import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../../shared/widgets/drawer/app_drawer.dart';
import '../state/garage_controller.dart';
import '../widgets/garage_header.dart';
import '../widgets/garage_summary_card.dart';
import '../widgets/odometer_block.dart';
import '../widgets/vehicle_card.dart';

class GaragePage extends StatefulWidget {
  const GaragePage({super.key});

  @override
  State<GaragePage> createState() => _GaragePageState();
}

class _GaragePageState extends State<GaragePage> {
  final GarageController _controller = GarageController();

  @override
  void initState() {
    super.initState();
    _controller.loadGarage();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatCurrency(double value) {
    return '${value.toStringAsFixed(0)} ₽';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          drawer: AppDrawer(
            onDocumentsTap: () {},
            onFuelTap: () {},
            onCalendarTap: () {},
            onDiagnosticsTap: () {},
            onSettingsTap: () {},
            onLogoutTap: () {
              Navigator.pop(context);
            },
          ),
          bottomNavigationBar: AppBottomBar(
            currentIndex: 0,
            onGarageTap: () {},
            onAiTap: () {},
            onExpensesTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => ExpensesPage()),
              );
            },
          ),
          body: SafeArea(
            child: Builder(
              builder: (scaffoldContext) {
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

                if (_controller.vehicle == null || _controller.summary == null) {
                  return const Center(
                    child: Text('Нет данных для отображения'),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GarageHeader(
                          onMenuTap: () {
                            Scaffold.of(scaffoldContext).openDrawer();
                          },
                        ),
                        const SizedBox(height: 24),
                        VehicleCard(vehicle: _controller.vehicle!),
                        const SizedBox(height: 16),
                        OdometerBlock(
                          currentOdometer: _controller.vehicle!.currentOdometer,
                        ),
                        const SizedBox(height: 16),
                        GarageSummaryCard(
                          title: 'Запланированное ТО',
                          value: _controller.summary!.plannedServiceTitle,
                          subtitle: _controller.summary!.plannedServiceSubtitle,
                          icon: Icons.build_circle_outlined,
                        ),
                        const SizedBox(height: 16),
                        GarageSummaryCard(
                          title: 'Расходы',
                          value: _formatCurrency(
                            _controller.summary!.monthlyExpenses,
                          ),
                          subtitle: _controller.summary!.monthlyExpensesLabel,
                          icon: Icons.bar_chart_rounded,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}