import '../repository/ai_repository.dart';
import '../entities/ai_message.dart';

class GetAiMessagesUseCase {
  final AiRepository repository;
  const GetAiMessagesUseCase(this.repository);
  Future<List<AiMessage>> call() {
    return repository.getMessages();
  }
}