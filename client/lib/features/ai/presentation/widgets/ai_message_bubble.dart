import 'package:flutter/material.dart';
import '../../domain/entities/ai_message.dart';

class AiMessageBubble extends StatelessWidget {
  final AiMessage message;

  const AiMessageBubble ({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 560
        ),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF2B6BFF) : const Color(0xFF1A1C20),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ?  4 : 16),
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.06),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}