import 'package:flutter/material.dart';

import '../../data/repositories/calendar_repository_impl.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/usecases/get_calendar_event_usecase.dart';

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
  final GetCalendarEventsUseCase _getCalendarEventsUseCase;

  CalendarController({
    GetCalendarEventsUseCase? getCalendarEventsUseCase,
  }) : _getCalendarEventsUseCase =
            getCalendarEventsUseCase ?? GetCalendarEventsUseCase(CalendarRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;

  List<CalendarEvent> events = [];

  DateTime selectedDate = DateTime(2026, 3, 3);
  DateTime focusedMonth = DateTime(2026, 3, 1);

  CalendarFilter selectedFilter = CalendarFilter.all;

  Future<void> loadCalendar() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      events = await _getCalendarEventsUseCase();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectDate(DateTime date) {
    selectedDate = DateTime(date.year, date.month, date.day);
    focusedMonth = DateTime(date.year, date.month, 1);
    notifyListeners();
  }

  void selectFilter(CalendarFilter filter) {
    selectedFilter = filter;
    notifyListeners();
  }

  void previousMonth() {
    focusedMonth = DateTime(focusedMonth.year, focusedMonth.month - 1, 1);
    selectedDate = DateTime(focusedMonth.year, focusedMonth.month, 1);
    notifyListeners();
  }

  void nextMonth() {
    focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 1);
    selectedDate = DateTime(focusedMonth.year, focusedMonth.month, 1);
    notifyListeners();
  }

  void addCustomEvent({
    required String title,
    required String description,
    required DateTime date,
    required String colorHex,
  }) {
    final event = CalendarEvent(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      date: DateTime(date.year, date.month, date.day),
      type: 'custom',
      colorHex: colorHex,
    );

    events = [...events, event];

    selectedDate = event.date;
    focusedMonth = DateTime(event.date.year, event.date.month, 1);
    selectedFilter = CalendarFilter.custom;

    notifyListeners();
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

  bool _matchesSelectedFilter(CalendarEvent event) {
    final type = event.type.toLowerCase().trim();

    switch (selectedFilter) {
      case CalendarFilter.all:
        return true;

      case CalendarFilter.service:
        return type == 'service' ||
            type == 'maintenance' ||
            type == 'то' ||
            type == 'service_event';

      case CalendarFilter.documents:
        return type == 'document' ||
            type == 'documents' ||
            type == 'документ' ||
            type == 'docs';

      case CalendarFilter.custom:
        return type == 'custom' ||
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
  void updateCustomEvent({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String colorHex,
  }) {
    final index = events.indexWhere((event) => event.id == id);

    if (index == -1) {
      return;
    }

    final oldEvent = events[index];

    events[index] = CalendarEvent(
      id: oldEvent.id,
      title: title,
      description: description,
      date: DateTime(date.year, date.month, date.day),
      type: oldEvent.type,
      colorHex: colorHex,
    );

    selectedDate = DateTime(date.year, date.month, date.day);
    focusedMonth = DateTime(date.year, date.month, 1);

    notifyListeners();
  }

  void deleteCustomEvent(String id) {
    CalendarEvent? deletedEvent;

    for (final event in events) {
      if (event.id == id) {
        deletedEvent = event;
        break;
      }
    }

    events = events.where((event) => event.id != id).toList();

    if (deletedEvent != null) {
      selectedDate = DateTime(
        deletedEvent.date.year,
        deletedEvent.date.month,
        deletedEvent.date.day,
      );

      focusedMonth = DateTime(
        deletedEvent.date.year,
        deletedEvent.date.month,
        1,
      );
    }

    notifyListeners();
  }
}