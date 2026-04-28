import '../repository/calendar_repository.dart';
import '../entities/calendar_event.dart';

class GetCalendarEventsUseCase {
  final CalendarRepository repository;

  GetCalendarEventsUseCase(this.repository);

  Future<List<CalendarEvent>> call() {
    return repository.getCalendarEvents();
  }
}