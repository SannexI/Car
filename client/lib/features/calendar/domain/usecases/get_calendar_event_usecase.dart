import '../repository/calendar_repository.dart';
import '../entities/calendar_event.dart';

class GetCalendarEventsUseCase {
  final CalendarRepository repository;

  GetCalendarEventsUseCase(this.repository);

  Future<List<CalendarEvent>> call(String month) {
    return repository.getCalendarEvents(month: month);
  }
}