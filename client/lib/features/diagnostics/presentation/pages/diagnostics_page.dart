import 'dart:async';

import 'package:client/shared/events/app_refresh_bus.dart';
import 'package:client/shared/widgets/drawer/app_drawer.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../state/diagnostics_controller.dart';
import '../widgets/diagnostic_record_card.dart';
import 'diagnostic_details_page.dart';
import 'diagnostic_form_page.dart';

class DiagnosticsPage extends StatefulWidget {
  const DiagnosticsPage({super.key});

  @override
  State<DiagnosticsPage> createState() => _DiagnosticsPageState();
}

class _DiagnosticsPageState extends State<DiagnosticsPage> {
  final DiagnosticsController _controller = DiagnosticsController();
  StreamSubscription<void>? _diagnosticsChangedSubscription;
  int _handledDiagnosticsRevision = 0;

  @override
  void initState() {
    super.initState();

    _handledDiagnosticsRevision = AppRefreshBus.diagnosticsRevision;
    _controller.loadDiagnostics();

    _diagnosticsChangedSubscription = 
    AppRefreshBus.diagnosticsChangedStream.listen((_) {
      _handleDiagnosticsChanged();
    });
  }

  @override
  void dispose() {
    _diagnosticsChangedSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _handleDiagnosticsChanged() {
    if (!mounted) {
      return;
    }
    if(_handledDiagnosticsRevision == AppRefreshBus.diagnosticsRevision) {
      return;
    }
    _handledDiagnosticsRevision = AppRefreshBus.diagnosticsRevision;
    _controller.loadDiagnostics();
  }

  Future<void> _openAddDiagnosticPage() async {
    final newRecord = await Navigator.push<DiagnosticRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => const DiagnosticFormPage(),
      ),
    );

    if (newRecord == null) return;

    final createdRecord = await _controller.addRecord(newRecord);

    if (!mounted) return;

    if (createdRecord == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось добавить диагностику',
      );
      return;
    }

    _showMessage('Запись диагностики добавлена');
  }

  Future<void> _openDetailsPage(DiagnosticRecord record) async {
    await Navigator.push<DiagnosticRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => DiagnosticDetailsPage(
          record: record,
          controller: _controller,
        ),
      ),
    );

    if (!mounted) return;

    await _controller.loadDiagnostics();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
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
          bottomNavigationBar: AppBottomBar(
            currentIndex: 0,
            onGarageTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const GaragePage()),
              );
            },
            onAiTap: () {},
            onExpensesTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ExpensesPage()),
              );
            },
          ),
          body: SafeArea(
            child: Builder(
              builder: (scaffoldContext) {
                return _buildBody(scaffoldContext);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext scaffoldContext) {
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

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            _buildHeader(scaffoldContext),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCards(),
                    const SizedBox(height: 14),
                    _buildFilters(),
                    const SizedBox(height: 14),
                    const Text(
                      'История диагностики',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _buildDiagnosticsList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext scaffoldContext) {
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
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Scaffold.of(scaffoldContext).openDrawer();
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
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Диагностика',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Контроль ошибок и состояния автомобиля',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _controller.isActionLoading ? null : _openAddDiagnosticPage,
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

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            title: 'Активные',
            value: '${_controller.activeCount}',
            color: const Color(0xFFFF5252),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            title: 'Критичные',
            value: '${_controller.criticalCount}',
            color: const Color(0xFFFFC107),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            title: 'Устранено',
            value: '${_controller.resolvedCount}',
            color: const Color(0xFF20C997),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: DiagnosticsFilter.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = DiagnosticsFilter.values[index];
          final isSelected = _controller.selectedFilter == filter;

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _controller.selectFilter(filter),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF2B6BFF)
                    : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF2B6BFF)
                      : Colors.white.withOpacity(0.08),
                ),
              ),
              child: Text(
                filter.title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDiagnosticsList() {
    final records = _controller.filteredRecords;

    if (records.isEmpty) {
      return const Center(
        child: Text(
          'Записей диагностики пока нет',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: records.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final record = records[index];

        return DiagnosticRecordCard(
          record: record,
          onTap: () => _openDetailsPage(record),
        );
      },
    );
  }
}