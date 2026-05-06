import 'package:flutter/material.dart';

import '../../domain/entities/ai_message.dart';
import '../../domain/repository/ai_repository.dart';
import '../../domain/usecases/get_ai_messages_usecase.dart';
import '../../domain/usecases/send_ai_message_usecase.dart';
import '../../data/repositories/ai_repository_impl.dart';

class AiController extends ChangeNotifier {
  late final GetAiMessagesUseCase _getAiMessagesUseCase;
  late final SendAiMessageUseCase _sendAiMessageUseCase;

  AiController({
    AiRepository? repository,
  }) {
    final aiRepository = repository ?? AiRepositoryImpl();

    _getAiMessagesUseCase = GetAiMessagesUseCase(aiRepository);
    _sendAiMessageUseCase = SendAiMessageUseCase(aiRepository);
  }

  bool isLoading = false;
  bool isSending = false;
  String? errorMessage;
  List<AiMessage> messages = [];

  Future<void> loadMessages() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
      messages = await _getAiMessagesUseCase();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();

    if (trimmed.isEmpty || isSending) {
      return;
    }

    try {
      isSending = true;
      errorMessage = null;
      notifyListeners();

      messages = await _sendAiMessageUseCase(text);
    } catch(e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

}