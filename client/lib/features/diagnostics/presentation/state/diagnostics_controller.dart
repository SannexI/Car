import 'package:flutter/material.dart';

import '../../data/repositories/diagnostics_repository_impl.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../../domain/usecases/get_diagnostics_history_usecase.dart';

enum DiagnosticsFilter {
  all,
  active,
  critical,
  resolved,
}

extension DiagnosticsFilterInfo on DiagnosticsFilter {
  String get title {
    switch (this) {
      case DiagnosticsFilter.all:
        return 'Все';
      case DiagnosticsFilter.active:
        return 'Активные';
      case DiagnosticsFilter.critical:
        return 'Критичные';
      case DiagnosticsFilter.resolved:
        return 'Устранённые';
    }
  }
}

class DiagnosticsController extends ChangeNotifier {
  final GetDiagnosticsHistoryUseCase _getDiagnosticsHistoryUseCase;

  DiagnosticsController({
    GetDiagnosticsHistoryUseCase? getDiagnosticsHistoryUseCase,
  }) : _getDiagnosticsHistoryUseCase = getDiagnosticsHistoryUseCase ??
            GetDiagnosticsHistoryUseCase(DiagnosticsRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;

  List<DiagnosticRecord> records = [];
  DiagnosticsFilter selectedFilter = DiagnosticsFilter.all;

  Future<void> loadDiagnostics() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      records = await _getDiagnosticsHistoryUseCase();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectFilter(DiagnosticsFilter filter) {
    selectedFilter = filter;
    notifyListeners();
  }

  void addRecord(DiagnosticRecord record) {
    records = [
      record,
      ...records,
    ];

    notifyListeners();
  }

  void updateRecord(DiagnosticRecord updatedRecord) {
    records = records.map((record) {
      if (record.id == updatedRecord.id) {
        return updatedRecord;
      }

      return record;
    }).toList();

    notifyListeners();
  }

  List<DiagnosticRecord> get filteredRecords {
    return records.where((record) {
      switch (selectedFilter) {
        case DiagnosticsFilter.all:
          return true;

        case DiagnosticsFilter.active:
          return record.status == 'active';

        case DiagnosticsFilter.critical:
          return record.severity == 'critical';

        case DiagnosticsFilter.resolved:
          return record.status == 'resolved';
      }
    }).toList();
  }

  int get activeCount {
    return records.where((record) => record.status == 'active').length;
  }

  int get criticalCount {
    return records.where((record) => record.severity == 'critical').length;
  }

  int get resolvedCount {
    return records.where((record) => record.status == 'resolved').length;
  }
}