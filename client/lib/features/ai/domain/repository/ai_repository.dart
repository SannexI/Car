import '../entities/ai_message.dart';

abstract class AiRepository {
  Future<List<AiMessage>> getMessages();
  Future<List<AiMessage>> sendMessage(String text);
}