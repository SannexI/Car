import '../repository/notifications_reposiory.dart';

class DeleteNotificationUseCase {
  final NotificationsReposiory reposiory;

  const DeleteNotificationUseCase(this.reposiory);

  Future<void> call(String notificationId) {
    return reposiory.deleteNotification(notificationId);
  }
}