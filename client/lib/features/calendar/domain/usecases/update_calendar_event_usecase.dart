import '../entities/calendar_event.dart';
import '../repository/calendar_repository.dart';

class UpdateCalendarEventUseCase {
  final CalendarRepository repository;

  UpdateCalendarEventUseCase(this.repository);

  Future<CalendarEvent> call(CalendarEvent event) {
    return repository.updateCalendarEvent(event);
  }
}