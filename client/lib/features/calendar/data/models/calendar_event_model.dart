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

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['eventDate'] ?? json['date'];

    return CalendarEventModel(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'custom',
      title: json['title'] as String? ?? 'Событие',
      description: json['description'] as String? ?? '',
      date: _parseDateOnly(rawDate),
      colorHex: json['colorHex'] as String? ?? '#2B6BFF',
    );
  }

  factory CalendarEventModel.fromMap(Map<String, dynamic> map) {
    return CalendarEventModel.fromJson(map);
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'colorHex': colorHex,
      'eventDate': _dateOnlyToUtcIso(date),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'colorHex': colorHex,
      'eventDate': _dateOnlyToUtcIso(date),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'colorHex': colorHex,
    };
  }

  static DateTime _parseDateOnly(dynamic value) {
    if (value is! String || value.isEmpty) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }

    final parsed = DateTime.parse(value).toLocal();

    return DateTime(
      parsed.year,
      parsed.month,
      parsed.day,
    );
  }

  static String _dateOnlyToUtcIso(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      12,
    ).toIso8601String();
  }
}