import 'package:flutter/material.dart';

import '../../../../shared/events/app_refresh_bus.dart';
import '../../data/models/ai_message_model.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/repository/ai_repository.dart';
import '../../domain/usecases/get_ai_messages_usecase.dart';
import '../../domain/usecases/send_ai_message_usecase.dart';

class AiController extends ChangeNotifier {
  AiController({
    AiRepository? repository,
  }) {
    final aiRepository = repository ?? AiRepositoryImpl();

    _getAiMessagesUseCase = GetAiMessagesUseCase(aiRepository);
    _sendAiMessageUseCase = SendAiMessageUseCase(aiRepository);
  }

  late final GetAiMessagesUseCase _getAiMessagesUseCase;
  late final SendAiMessageUseCase _sendAiMessageUseCase;

  bool _isDisposed = false;

  bool isLoading = false;
  bool isSending = false;
  String? errorMessage;
  List<AiMessage> messages = [];

  Future<void> loadMessages() async {
    try {
      isLoading = true;
      errorMessage = null;
      _safeNotifyListeners();

      messages = await _getAiMessagesUseCase();
    } catch (e) {
      errorMessage = _normalizeError(e);
    } finally {
      isLoading = false;
      _safeNotifyListeners();
    }
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();

    if (trimmed.isEmpty || isSending) {
      return;
    }

    final temporaryUserMessage = AiMessageModel(
      id: 'local_user_${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      createdAt: DateTime.now(),
    );

    final previousMessages = List<AiMessage>.from(messages);

    try {
      isSending = true;
      errorMessage = null;

      messages = [
        ...messages,
        temporaryUserMessage,
      ];

      _safeNotifyListeners();

      messages = await _sendAiMessageUseCase(trimmed);

      _notifyRefreshIfNeeded(trimmed);
    } catch (e) {
      messages = previousMessages;
      errorMessage = _normalizeError(e);
    } finally {
      isSending = false;
      _safeNotifyListeners();
    }
  }

  Future<void> reload() {
    return loadMessages();
  }

  void _notifyRefreshIfNeeded(String text) {
    final normalized = _normalizeText(text);

    final assistantText = messages.isNotEmpty && !messages.last.isUser
        ? _normalizeText(messages.last.text)
        : '';

    final hasCreateVerb = normalized.contains('добав') ||
        normalized.contains('запиши') ||
        normalized.contains('создай') ||
        normalized.contains('занеси') ||
        normalized.contains('зафиксируй') ||
        normalized.contains('запланируй') ||
        normalized.contains('напомни');

    final hasExpenseWords = normalized.contains('расход') ||
        normalized.contains('заправ') ||
        normalized.contains('бенз') ||
        normalized.contains('топлив') ||
        normalized.contains('мойк') ||
        normalized.contains('сервис') ||
        normalized.contains('масло') ||
        normalized.contains('парков');

    final assistantCreatedExpense =
        assistantText.contains('добавил расход') ||
            assistantText.contains('я добавил расход');

    if ((hasCreateVerb && hasExpenseWords) || assistantCreatedExpense) {
      AppRefreshBus.notifyExpensesChanged();
    }

    final hasCalendarWords = normalized.contains('календар') ||
        normalized.contains('событ') ||
        normalized.contains('то ') ||
        normalized.contains('техобслуж') ||
        normalized.contains('напомни') ||
        normalized.contains('запланируй');

    final assistantCreatedCalendar =
        assistantText.contains('добавил событие') ||
            assistantText.contains('событие в календарь');

    if ((hasCreateVerb && hasCalendarWords) || assistantCreatedCalendar) {
      AppRefreshBus.notifyCalendarChanged();
    }

    final hasDocumentWords = normalized.contains('документ') ||
        normalized.contains('осаго') ||
        normalized.contains('каско') ||
        normalized.contains('страхов') ||
        normalized.contains('права') ||
        normalized.contains('птс') ||
        normalized.contains('стс');

    final assistantCreatedDocument =
        assistantText.contains('добавил документ') ||
            assistantText.contains('я добавил документ');

    if ((hasCreateVerb && hasDocumentWords) || assistantCreatedDocument) {
      AppRefreshBus.notifyDocumentsChanged();
    }

    final hasDiagnosticWords = normalized.contains('диагност') ||
        normalized.contains('ошиб') ||
        normalized.contains('check engine') ||
        normalized.contains('чек') ||
        normalized.contains('проблем') ||
        normalized.contains('двигател') ||
        normalized.contains('троит') ||
        RegExp(r'\bp\d{4}\b').hasMatch(normalized);

    final assistantCreatedDiagnostic =
        assistantText.contains('добавил запись диагностики') ||
            assistantText.contains('добавил диагностику');

    if ((hasCreateVerb && hasDiagnosticWords) || assistantCreatedDiagnostic) {
      AppRefreshBus.notifyDiagnosticsChanged();
    }
  }

  String _normalizeText(String value) {
    return value.toLowerCase().replaceAll('ё', 'е').trim();
  }

  String _normalizeError(Object error) {
    return error.toString().replaceFirst('Exception: ', '').trim();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}