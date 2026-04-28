import '../../domain/entities/calendar_event.dart';

class CalendarEventModel extends CalendarEvent {
  const CalendarEventModel({
    required super.id,
    required super.type,
    required super.title,
    required super.description,
    required super.date,
    required super.colorHex,
  });


  factory CalendarEventModel.fromMap(Map<String, dynamic> map) {
    return CalendarEventModel(
      id: map['id'] as String, 
      type: map['type'] as String, 
      title: map['title'] as String, 
      description: map['description'] as String, 
      date: DateTime.parse(map['date'] as String), 
      colorHex: map['colorHex'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':id,
      'type':type,
      'title':title,
      'description': description,
      'date': date.toIso8601String(),
      'colorHex': colorHex,
    };
  }
}