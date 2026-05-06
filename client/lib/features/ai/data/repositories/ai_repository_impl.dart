import '../../domain/entities/ai_message.dart';
import '../../domain/repository/ai_repository.dart';
import '../mocks/ai_mock_data.dart';
import '../models/ai_message_model.dart';

class AiRepositoryImpl implements AiRepository {
  List<AiMessage> _messages = List<AiMessage>.from(
    AiMockData.messages,
  );

  @override
  Future<List<AiMessage>> getMessages() async {
    await Future.delayed(const Duration(milliseconds: 250));

    return _messages;
  }

  @override
  Future<List<AiMessage>> sendMessage(String text) async {
    final now = DateTime.now();

    final userMessage = AiMessageModel(
      id: 'user_${now.millisecondsSinceEpoch}',
      text: text,
      isUser: true,
      createdAt: now,
    );

    _messages = [
      ..._messages,
      userMessage,
    ];

    await Future.delayed(const Duration(milliseconds: 500));

    final assistantMessage = AiMessageModel(
      id: 'assistant_${DateTime.now().millisecondsSinceEpoch}',
      text: _buildMockAnswer(text),
      isUser: false,
      createdAt: DateTime.now(),
    );

    _messages = [
      ..._messages,
      assistantMessage,
    ];

    return _messages;
  }

  String _buildMockAnswer(String text) {
    final normalized = text.toLowerCase().trim();

    if (normalized.contains('то') ||
        normalized.contains('обслуж') ||
        normalized.contains('масло')) {
      return 'По текущим данным ближайшее ТО запланировано через 1000 км или 15 дней. Я бы проверил масло, фильтры, тормозную жидкость и состояние ремней. После подключения backend смогу учитывать реальную историю обслуживания.';
    }

    if (normalized.contains('диагност') ||
        normalized.contains('ошиб') ||
        normalized.contains('p0301') ||
        normalized.contains('р0301')) {
      return 'В диагностике есть критичная ошибка P0301 — пропуски зажигания в первом цилиндре. Обычно стоит проверить свечу, катушку, форсунку и компрессию. После backend смогу смотреть историю ошибок и частоту повторений.';
    }

    if (normalized.contains('расход') ||
        normalized.contains('бенз') ||
        normalized.contains('заправ')) {
      return 'По mock-данным расходы за март составляют около 13 600 ₽. Самая частая категория — заправки. Когда появится БД, я смогу строить аналитику по месяцам, категориям и среднему расходу.';
    }

    if (normalized.contains('документ') ||
        normalized.contains('осаго') ||
        normalized.contains('птс') ||
        normalized.contains('права')) {
      return 'Документы лучше хранить с датой окончания и прикреплённым файлом. Я смогу напоминать об ОСАГО, правах, диагностической карте и сервисных документах.';
    }

    if (normalized.contains('пробег') ||
        normalized.contains('машин') ||
        normalized.contains('авто')) {
      return 'Сейчас автомобиль хранится в mock-данных гаража. После backend можно будет сохранять несколько машин, историю пробега, документы, расходы и диагностику отдельно по каждому авто.';
    }

    return 'Пока я работаю в mock-режиме. После подключения backend и БД смогу отвечать на основе реальных данных: гаража, расходов, документов, календаря и диагностики.';
  }
  
}