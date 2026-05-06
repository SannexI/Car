import '../repository/ai_repository.dart';
import '../entities/ai_message.dart';

class SendAiMessageUseCase {
  final AiRepository repository;
  const SendAiMessageUseCase(this.repository);
  Future<List<AiMessage>> call(String text) {
    return repository.sendMessage(text);
  }
}