import 'package:flutter/material.dart';

import '../../domain/entities/diagnostic_record.dart';
import '../../domain/usecases/get_diagnostics_history_usecase.dart';
import '../../data/repositories/diagnostics_repository_impl.dart';



enum DiagnosticsFilter {
  all,
  active,
  critical,
  resolved,
}

extension DiagnosticsFilterInfo on DiagnosticsFilter {
  String get title  {
    switch(this) {
      case DiagnosticsFilter.all:
        return 'Все';
      case DiagnosticsFilter.active:
        return 'Активные';
      case DiagnosticsFilter.critical:
        return 'Критические';
      case DiagnosticsFilter.resolved:
        return 'Восстановленные';
    }
  }
}

class DiagnosticsController extends ChangeNotifier {

  final GetDiagnosticsHistoryUseCase _getDiagnosticsHistoryUseCase ;
  DiagnosticsController({
    GetDiagnosticsHistoryUseCase? getDiagnosticsHistoryUseCase,
  }) : _getDiagnosticsHistoryUseCase = getDiagnosticsHistoryUseCase ??
            GetDiagnosticsHistoryUseCase(DiagnosticsRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;

  List<DiagnosticRecord> records = [];
  DiagnosticsFilter selectedFilter  = DiagnosticsFilter.all;

  Future<void> loadDiagnostics() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
      records = await _getDiagnosticsHistoryUseCase();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectFilter(DiagnosticsFilter filter) {
    selectedFilter = filter;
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
          return record.status == 'critical';
        case DiagnosticsFilter.resolved:
          return record.status == 'resolved';
      }
    }).toList();
  }

  int get activeCount {
    return records.where((record) => record.status == 'active').length; //возвращается количество записей, здесь активных 
  }
    int get criticalCount {
    return records.where((record) => record.status == 'critical').length; //Здесь критических 
  }
    int get resolvedCount {
    return records.where((record) => record.status == 'resolved').length; //И здесь восстановленных 
  }
}