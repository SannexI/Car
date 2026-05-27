import 'dart:async';

class AppRefreshBus {
  AppRefreshBus._();

  static final StreamController<void> _expensesChangedController =
      StreamController<void>.broadcast();

  static final StreamController<void> _calendarChangedController =
      StreamController<void>.broadcast();

  static final StreamController<void> _documentsChangedController =
      StreamController<void>.broadcast();

  static final StreamController<void> _diagnosticsChangedController =
      StreamController<void>.broadcast();

  static int _expensesRevision = 0;
  static int _calendarRevision = 0;
  static int _documentsRevision = 0;
  static int _diagnosticsRevision = 0;

  static Stream<void> get expensesChangedStream {
    return _expensesChangedController.stream;
  }

  static Stream<void> get calendarChangedStream {
    return _calendarChangedController.stream;
  }

  static Stream<void> get documentsChangedStream {
    return _documentsChangedController.stream;
  }

  static Stream<void> get diagnosticsChangedStream {
    return _diagnosticsChangedController.stream;
  }

  static int get expensesRevision => _expensesRevision;
  static int get calendarRevision => _calendarRevision;
  static int get documentsRevision => _documentsRevision;
  static int get diagnosticsRevision => _diagnosticsRevision;

  static void notifyExpensesChanged() {
    _expensesRevision++;

    if (!_expensesChangedController.isClosed) {
      _expensesChangedController.add(null);
    }
  }

  static void notifyCalendarChanged() {
    _calendarRevision++;

    if (!_calendarChangedController.isClosed) {
      _calendarChangedController.add(null);
    }
  }

  static void notifyDocumentsChanged() {
    _documentsRevision++;

    if (!_documentsChangedController.isClosed) {
      _documentsChangedController.add(null);
    }
  }

  static void notifyDiagnosticsChanged() {
    _diagnosticsRevision++;

    if (!_diagnosticsChangedController.isClosed) {
      _diagnosticsChangedController.add(null);
    }
  }
}