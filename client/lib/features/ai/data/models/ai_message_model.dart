import '../../domain/entities/ai_message.dart';

class AiMessageModel extends AiMessage {
  const AiMessageModel({
    required super.id,
    required super.text,
    required super.isUser,
    required super.createdAt,
  });

  factory AiMessageModel.fromMap(Map<String, dynamic>map) {
    return AiMessageModel(
      id: map['id'] as String, 
      text: map['text'] as String, 
      isUser: map['isUser'] as bool, 
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text':text,
      'isUser':isUser,
      'createdAt': createdAt,
    };
  }

  factory AiMessageModel.fromEntity(AiMessage message) {
    return AiMessageModel(
      id: message.id, 
      text: message.text, 
      isUser: message.isUser, 
      createdAt: message.createdAt
    );
  }
}