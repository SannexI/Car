import '../../domain/entities/app_notification.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.title,
    required super.description,
    required super.type,
    required super.priority,
    required super.source,
    required super.target,
    required super.date,
    required super.isRead,
    super.targetId,
    super.eventKey,
    super.readAt,
    super.updatedAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final createdAt = _parseDate(
      json['createdAt'] ?? json['date'],
      fallback: DateTime.now(),
    );

    return AppNotificationModel(
      id: _readString(json['id']),
      title: _readString(json['title'], fallback: 'Уведомление'),
      description: _readString(
        json['message'] ?? json['description'],
        fallback: '',
      ),
      type: _normalizeEnum(json['type'], fallback: 'SYSTEM'),
      priority: _normalizeEnum(json['priority'], fallback: 'NORMAL'),
      source: _normalizeEnum(json['source'], fallback: 'SYSTEM'),
      target: _readString(json['target'], fallback: 'system'),
      targetId: _readNullableString(json['targetId']),
      eventKey: _readNullableString(json['eventKey']),
      date: createdAt,
      readAt: _parseNullableDate(json['readAt']),
      updatedAt: _parseNullableDate(json['updatedAt']),
      isRead: json['isRead'] == true,
    );
  }

  factory AppNotificationModel.fromMap(Map<String, dynamic> map) {
    return AppNotificationModel.fromJson(map);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': description,
      'type': type,
      'priority': priority,
      'source': source,
      'target': target,
      'targetId': targetId,
      'eventKey': eventKey,
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'createdAt': date.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() => toJson();

  static String _readString(Object? value, {String fallback = ''}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return fallback;
  }

  static String? _readNullableString(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }

  static String _normalizeEnum(Object? value, {required String fallback}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim().toUpperCase();
    }

    return fallback;
  }

  static DateTime _parseDate(Object? value, {required DateTime fallback}) {
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim())?.toLocal() ?? fallback;
    }

    return fallback;
  }

  static DateTime? _parseNullableDate(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim())?.toLocal();
    }

    return null;
  }
}