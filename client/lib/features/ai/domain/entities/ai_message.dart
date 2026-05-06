class AiMessage {
  final String id;
  final String text;
  final bool  isUser;
  final DateTime createdAt;

  const AiMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.createdAt,
  });

  AiMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? createdAt,
  }) {
    return AiMessage(
      id: id ?? this.id, 
      text: text ?? this.text, 
      isUser: isUser ?? this.isUser, 
      createdAt: createdAt ?? this.createdAt, 
    );
  }
}