import '../repository/calendar_repository.dart';

class GetCalendarStartMonthUseCase {
  final CalendarRepository repository;

  GetCalendarStartMonthUseCase(this.repository);

  Future<DateTime> call() {
    return repository.getCalendarStartMonth();
  }
}