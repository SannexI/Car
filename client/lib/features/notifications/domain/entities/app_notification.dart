class AppNotification {
  final String id;
  final String title;
  final String type;
  final String description;
  final String target;
  final DateTime date;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.target,
    required this.date,
    required this.isRead,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? type,
    String? description,
    String? target,
    DateTime? date,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id, 
      title: title ?? this.title, 
      type: type ?? this.type, 
      description: description ?? this.description, 
      target: target ?? this.target, 
      date: date ?? this.date, 
      isRead: isRead ?? this.isRead 
    );
  }
}