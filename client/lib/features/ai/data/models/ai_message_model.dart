import '../../domain/entities/ai_message.dart';

class AiMessageModel extends AiMessage {
  const AiMessageModel({
    required super.id,
    required super.text,
    required super.isUser,
    required super.createdAt,
  });

  factory AiMessageModel.fromJson(Map<String, dynamic> json) {
    return AiMessageModel(
      id: _readString(json['id']),
      text: _readString(json['text'] ?? json['content']),
      isUser: _readIsUser(json),
      createdAt: _readDate(json['createdAt']),
    );
  }

  factory AiMessageModel.fromMap(Map<String, dynamic> map) {
    return AiMessageModel.fromJson(map);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() => toJson();

  factory AiMessageModel.fromEntity(AiMessage message) {
    return AiMessageModel(
      id: message.id,
      text: message.text,
      isUser: message.isUser,
      createdAt: message.createdAt,
    );
  }

  static String _readString(Object? value) {
    if (value is String) {
      return value;
    }

    return '';
  }

  static bool _readIsUser(Map<String, dynamic> json) {
    final isUser = json['isUser'];

    if (isUser is bool) {
      return isUser;
    }

    final role = json['role'];

    if (role is String) {
      return role.toUpperCase() == 'USER';
    }

    return false;
  }

  static DateTime _readDate(Object? value) {
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
    }

    return DateTime.now();
  }
}