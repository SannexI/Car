import '../repository/calendar_repository.dart';

class DeleteCalendarEventUseCase {
  final CalendarRepository repository;

  DeleteCalendarEventUseCase(this.repository);

  Future<void> call(String eventId) {
    return repository.deleteCalendarEvent(eventId);
  }
}