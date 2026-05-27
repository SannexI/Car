import '../entities/app_notification.dart';

abstract class NotificationsReposiory {
  Future<List<AppNotification>> getNotifications({
    bool unreadOnly = false,
    int limit = 50,
  });

  Future<int> getUnreadCount();

  Future<void> markNotificationAsRead(String notificationId);

  Future<void> markAllNotificationsAsRead();

  Future<void> deleteNotification(String notificationId);

  Future<void> registerPushDevice({
    required String platform,
    required String fcmToken,
    String? deviceName,
  });
}