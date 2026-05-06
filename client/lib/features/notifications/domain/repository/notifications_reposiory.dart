import '../entities/app_notification.dart';

abstract class NotificationsReposiory {
  Future<List<AppNotification>> getNotifications();

  Future<void> markNotificationAsRead(String notificationId);
  Future<void> markAllNotificationsAsRead();
}