class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String type;
  final String colorHex;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.date,
    required this.colorHex,
    
  });
}