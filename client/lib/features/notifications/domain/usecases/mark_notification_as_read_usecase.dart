import '../repository/notifications_reposiory.dart';

class MarkNotificationAsReadUseCase {
  final NotificationsReposiory reposiory;

  const MarkNotificationAsReadUseCase(this.reposiory);

  Future<void> call(String notificationId) {
    return reposiory.markNotificationAsRead(notificationId);
  }
}