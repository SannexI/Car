import '../entities/calendar_event.dart';

abstract class CalendarRepository {
  Future<DateTime> getCalendarStartMonth();

  Future<List<CalendarEvent>> getCalendarEvents({
    required String month,
  });

  Future<CalendarEvent> createCalendarEvent(CalendarEvent event);

  Future<CalendarEvent> updateCalendarEvent(CalendarEvent event);

  Future<void> deleteCalendarEvent(String eventId);
}