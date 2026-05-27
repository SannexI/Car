class AppNotification {
  final String id;
  final String title;
  final String type;
  final String priority;
  final String source;
  final String description;
  final String target;
  final String? targetId;
  final String? eventKey;
  final DateTime date;
  final DateTime? readAt;
  final DateTime? updatedAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.type,
    required this.priority,
    required this.source,
    required this.description,
    required this.target,
    required this.date,
    required this.isRead,
    this.targetId,
    this.eventKey,
    this.readAt,
    this.updatedAt,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? type,
    String? priority,
    String? source,
    String? description,
    String? target,
    String? targetId,
    String? eventKey,
    DateTime? date,
    DateTime? readAt,
    DateTime? updatedAt,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      description: description ?? this.description,
      target: target ?? this.target,
      targetId: targetId ?? this.targetId,
      eventKey: eventKey ?? this.eventKey,
      date: date ?? this.date,
      readAt: readAt ?? this.readAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isRead: isRead ?? this.isRead,
    );
  }
}