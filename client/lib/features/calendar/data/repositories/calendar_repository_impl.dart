import '../../domain/repository/calendar_repository.dart';
import '../../domain/entities/calendar_event.dart';
import '../mocks/calendar_mock_data.dart';

class CalendarRepositoryImpl extends CalendarRepository {
  @override
  Future<List<CalendarEvent>> getCalendarEvents() async {
    await Future.delayed(Duration(milliseconds: 300));
    return mockCalendarEvents;
  }
}