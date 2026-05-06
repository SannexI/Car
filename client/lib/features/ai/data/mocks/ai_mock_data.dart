import '../models/ai_message_model.dart';

class AiMockData {
  static final List<AiMessageModel> messages = [
    AiMessageModel(
      id: '1',
      text:
          'Привет! Я автомобильный помощник. Могу помочь с ТО, диагностикой, расходами, документами и подготовкой к обслуживанию.',
      isUser: false,
      createdAt: DateTime(2026, 3, 26, 12, 0),
    ),
  ];
}