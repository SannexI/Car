import '../models/app_notification_model.dart';

class NotificationsMockData {
  static final List<AppNotificationModel> notifications = [
    AppNotificationModel(
      id: '1',
      title: 'Критичная ошибка диагностики',
      description: 'Обнаружены пропуски зажигания. Проверьте диагностику.',
      type: 'critical',
      target: 'diagnostics',
      date: DateTime(2026, 3, 26),
      isRead: false,
    ),
    AppNotificationModel(
      id: '2',
      title: 'Скоро плановое ТО',
      description: 'До обслуживания осталось 1000 км или 15 дней.',
      type: 'service',
      target: 'calendar',
      date: DateTime(2026, 3, 25),
      isRead: false,
    ),
    AppNotificationModel(
      id: '3',
      title: 'Расходы за месяц обновлены',
      description: 'За март 2026 расходы составили 13 600 ₽.',
      type: 'expenses',
      target: 'expenses',
      date: DateTime(2026, 3, 24),
      isRead: true,
    ),
    AppNotificationModel(
      id: '4',
      title: 'Проверьте документы',
      description: 'Срок действия одного из документов скоро закончится.',
      type: 'documents',
      target: 'documents',
      date: DateTime(2026, 3, 22),
      isRead: true,
    ),
  ];
}