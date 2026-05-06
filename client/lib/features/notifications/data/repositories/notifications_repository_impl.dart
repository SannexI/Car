import '../../domain/entities/app_notification.dart';
import '../../domain/repository/notifications_reposiory.dart';
import '../mocks/notifications_mock.dart';

class NotificationsRepositoryImpl implements NotificationsReposiory {
  List<AppNotification> _notification = List<AppNotification>.from(
    NotificationsMockData.notifications,
  );

  @override
  Future<List<AppNotification>> getNotifications() async {
    await Future.delayed(Duration(milliseconds: 300));
    return _notification;
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    await Future.delayed(Duration(milliseconds: 120));

    _notification = _notification.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();
  }

  @override
  Future<void> markAllNotificationsAsRead() async {
    await Future.delayed(Duration(microseconds: 120));

    _notification = _notification.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();
  }
}