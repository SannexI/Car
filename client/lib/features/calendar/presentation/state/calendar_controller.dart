import 'package:flutter/material.dart';

import '../../data/repositories/calendar_repository_impl.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/usecases/create_calendar_event_usecase.dart';
import '../../domain/usecases/delete_calendar_event_usecase.dart';
import '../../domain/usecases/get_calendar_event_usecase.dart';
import '../../domain/usecases/get_calendar_start_month_usecase.dart';
import '../../domain/usecases/update_calendar_event_usecase.dart';

enum CalendarFilter {
  all,
  service,
  documents,
  custom,
}

extension CalendarFilterInfo on CalendarFilter {
  String get title {
    switch (this) {
      case CalendarFilter.all:
        return 'Все';
      case CalendarFilter.service:
        return 'ТО';
      case CalendarFilter.documents:
        return 'Документы';
      case CalendarFilter.custom:
        return 'Мои';
    }
  }
}

class CalendarController extends ChangeNotifier {
  final GetCalendarStartMonthUseCase _getCalendarStartMonthUseCase;
  final GetCalendarEventsUseCase _getCalendarEventsUseCase;
  final CreateCalendarEventUseCase _createCalendarEventUseCase;
  final UpdateCalendarEventUseCase _updateCalendarEventUseCase;
  final DeleteCalendarEventUseCase _deleteCalendarEventUseCase;

  CalendarController({
    GetCalendarStartMonthUseCase? getCalendarStartMonthUseCase,
    GetCalendarEventsUseCase? getCalendarEventsUseCase,
    CreateCalendarEventUseCase? createCalendarEventUseCase,
    UpdateCalendarEventUseCase? updateCalendarEventUseCase,
    DeleteCalendarEventUseCase? deleteCalendarEventUseCase,
  })  : _getCalendarStartMonthUseCase = getCalendarStartMonthUseCase ??
            GetCalendarStartMonthUseCase(CalendarRepositoryImpl()),
        _getCalendarEventsUseCase = getCalendarEventsUseCase ??
            GetCalendarEventsUseCase(CalendarRepositoryImpl()),
        _createCalendarEventUseCase = createCalendarEventUseCase ??
            CreateCalendarEventUseCase(CalendarRepositoryImpl()),
        _updateCalendarEventUseCase = updateCalendarEventUseCase ??
            UpdateCalendarEventUseCase(CalendarRepositoryImpl()),
        _deleteCalendarEventUseCase = deleteCalendarEventUseCase ??
            DeleteCalendarEventUseCase(CalendarRepositoryImpl());

  bool isInitialLoading = false;
  bool isMonthLoading = false;
  bool isActionLoading = false;

  bool get isLoading => isInitialLoading || isMonthLoading;

  String? errorMessage;
  String? actionErrorMessage;

  List<CalendarEvent> events = [];

  final Map<String, List<CalendarEvent>> _eventsCache = {};

  DateTime? _minMonth;

  DateTime selectedDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  DateTime focusedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  final DateTime _maxMonth = DateTime(
    DateTime.now().year + 10,
    DateTime.now().month,
    1,
  );

  CalendarFilter selectedFilter = CalendarFilter.all;

  Future<void> loadCalendar({
    DateTime? month,
    bool forceRefresh = false,
  }) async {
    final shouldUseInitialLoader = events.isEmpty && _eventsCache.isEmpty;

    try {
      if (shouldUseInitialLoader) {
        isInitialLoading = true;
      } else {
        isMonthLoading = true;
      }

      errorMessage = null;
      notifyListeners();

      await _ensureMinMonthLoaded();

      final targetMonth = _clampMonth(month ?? focusedMonth);
      final monthKey = _monthKey(targetMonth);

      focusedMonth = targetMonth;
      notifyListeners();

      if (!forceRefresh && _eventsCache.containsKey(monthKey)) {
        events = [..._eventsCache[monthKey]!]
          ..sort((a, b) => a.date.compareTo(b.date));

        errorMessage = null;
        return;
      }

      final loadedEvents = await _getCalendarEventsUseCase(monthKey);

      events = [...loadedEvents]..sort((a, b) => a.date.compareTo(b.date));

      _eventsCache[monthKey] = [...events];
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isInitialLoading = false;
      isMonthLoading = false;
      notifyListeners();
    }
  }

  void selectDate(DateTime date) {
    selectedDate = DateTime(date.year, date.month, date.day);

    final selectedMonth = DateTime(date.year, date.month, 1);

    if (!_isSameMonth(focusedMonth, selectedMonth)) {
      loadCalendar(month: selectedMonth);
      return;
    }

    focusedMonth = selectedMonth;
    notifyListeners();
  }

  void selectFilter(CalendarFilter filter) {
    selectedFilter = filter;
    notifyListeners();
  }

  void previousMonth() {
    if (!canGoToPreviousMonth) return;

    final previousMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month - 1,
      1,
    );

    selectedDate = DateTime(previousMonth.year, previousMonth.month, 1);
    loadCalendar(month: previousMonth);
  }

  void nextMonth() {
    if (!canGoToNextMonth) return;

    final nextMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      1,
    );

    selectedDate = DateTime(nextMonth.year, nextMonth.month, 1);
    loadCalendar(month: nextMonth);
  }

  Future<bool> addCustomEvent({
    required String title,
    required String description,
    required DateTime date,
    required String colorHex,
    String type = 'custom',
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final event = CalendarEvent(
        id: '',
        title: title,
        description: description,
        date: DateTime(date.year, date.month, date.day),
        type: type,
        colorHex: colorHex,
      );

      final createdEvent = await _createCalendarEventUseCase(event);

      _clearEventsCache();

      selectedDate = createdEvent.date;
      focusedMonth = DateTime(
        createdEvent.date.year,
        createdEvent.date.month,
        1,
      );

      if (createdEvent.type == 'custom_service') {
        selectedFilter = CalendarFilter.service;
      } else if (createdEvent.type == 'custom_document') {
        selectedFilter = CalendarFilter.documents;
      } else {
        selectedFilter = CalendarFilter.custom;
      }

      await loadCalendar(
        month: focusedMonth,
        forceRefresh: true,
      );

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCustomEvent({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String colorHex,
    required String type,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final event = CalendarEvent(
        id: id,
        title: title,
        description: description,
        date: DateTime(date.year, date.month, date.day),
        type: type,
        colorHex: colorHex,
      );

      final updatedEvent = await _updateCalendarEventUseCase(event);

      _clearEventsCache();

      selectedDate = updatedEvent.date;
      focusedMonth = DateTime(
        updatedEvent.date.year,
        updatedEvent.date.month,
        1,
      );

      await loadCalendar(
        month: focusedMonth,
        forceRefresh: true,
      );

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCustomEvent(String id) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final deletedEvent = events.cast<CalendarEvent?>().firstWhere(
            (event) => event?.id == id,
            orElse: () => null,
          );

      await _deleteCalendarEventUseCase(id);

      _clearEventsCache();

      if (deletedEvent != null) {
        selectedDate = deletedEvent.date;
        focusedMonth = DateTime(
          deletedEvent.date.year,
          deletedEvent.date.month,
          1,
        );
      }

      await loadCalendar(
        month: focusedMonth,
        forceRefresh: true,
      );

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  List<CalendarEvent> get filteredEvents {
    return events.where((event) {
      return _matchesSelectedFilter(event);
    }).toList();
  }

  List<CalendarEvent> get eventsForSelectedDay {
    return filteredEvents.where((event) {
      return _isSameDay(event.date, selectedDate);
    }).toList();
  }

  bool hasEventOnDay(DateTime date) {
    return filteredEvents.any((event) {
      return _isSameDay(event.date, date);
    });
  }

  List<Color> markerColorsOnDay(DateTime date) {
    return filteredEvents
        .where((event) => _isSameDay(event.date, date))
        .map((event) => _parseColor(event.colorHex))
        .toList();
  }

  String get focusedMonthLabel {
    return '${_monthName(focusedMonth.month)} ${focusedMonth.year}';
  }

  bool get canGoToPreviousMonth {
    if (_minMonth == null) return false;

    return focusedMonth.isAfter(_minMonth!);
  }

  bool get canGoToNextMonth {
    return focusedMonth.isBefore(_maxMonth);
  }

  DateTime get firstAllowedDate {
    return _minMonth ?? DateTime(2020, 1, 1);
  }

  DateTime get lastAllowedDate {
    return DateTime(
      _maxMonth.year,
      _maxMonth.month + 1,
      0,
    );
  }

  Future<void> _ensureMinMonthLoaded() async {
    if (_minMonth != null) return;

    final loadedMinMonth = await _getCalendarStartMonthUseCase();

    _minMonth = DateTime(
      loadedMinMonth.year,
      loadedMinMonth.month,
      1,
    );

    if (focusedMonth.isBefore(_minMonth!)) {
      focusedMonth = _minMonth!;
      selectedDate = DateTime(
        _minMonth!.year,
        _minMonth!.month,
        1,
      );
    }
  }

  DateTime _clampMonth(DateTime month) {
    final normalizedMonth = DateTime(month.year, month.month, 1);

    if (_minMonth != null && normalizedMonth.isBefore(_minMonth!)) {
      return _minMonth!;
    }

    if (normalizedMonth.isAfter(_maxMonth)) {
      return _maxMonth;
    }

    return normalizedMonth;
  }

  String _monthKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$year-$month';
  }

  bool _matchesSelectedFilter(CalendarEvent event) {
    final type = event.type.toLowerCase().trim();

    switch (selectedFilter) {
      case CalendarFilter.all:
        return true;

      case CalendarFilter.service:
        return type == 'service' ||
            type == 'custom_service' ||
            type == 'maintenance' ||
            type == 'то' ||
            type == 'service_event';

      case CalendarFilter.documents:
        return type == 'document' ||
            type == 'custom_document' ||
            type == 'documents' ||
            type == 'документ' ||
            type == 'docs';

      case CalendarFilter.custom:
        return type == 'custom' ||
            type == 'custom_label' ||
            type == 'label' ||
            type == 'my' ||
            type == 'personal';
    }
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  bool _isSameMonth(DateTime first, DateTime second) {
    return first.year == second.year && first.month == second.month;
  }

  Color _parseColor(String hex) {
    try {
      var value = hex.trim().replaceAll('#', '');

      if (value.startsWith('0x')) {
        value = value.substring(2);
      }

      if (value.length == 6) {
        value = 'FF$value';
      }

      return Color(int.parse(value, radix: 16));
    } catch (_) {
      return const Color(0xFF4A4DFF);
    }
  }

  String _monthName(int month) {
    const months = [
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

    return months[month - 1];
  }

  void _clearEventsCache() {
    _eventsCache.clear();
  }

  String _formatException(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}