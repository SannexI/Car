import '../entities/calendar_event.dart';
import '../repository/calendar_repository.dart';

class CreateCalendarEventUseCase {
  final CalendarRepository repository;

  CreateCalendarEventUseCase(this.repository);

  Future<CalendarEvent> call(CalendarEvent event) {
    return repository.createCalendarEvent(event);
  }
}