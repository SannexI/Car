import '../../domain/entities/app_notification.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel ({
    required super.id,
    required super.title,
    required super.description,
    required super.type,
    required super.target,
    required super.date,
    required super.isRead,
  });

  factory AppNotificationModel.fromMap(Map<String, dynamic> map) {
    return AppNotificationModel(
      id: map['id'] as String, 
      title: map['title'] as String, 
      description: map['description'] as String, 
      type: map['type'] as String, 
      target: map['target'] as String, 
      date: DateTime.parse(map['date'] as String), 
      isRead: map['isRead'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id, 
      'title':title, 
      'description':description,
      'type':type,
      'target':target,
      'date':date.toIso8601String(),
      'isRead':isRead,
    };
  }
}