import '../repository/notifications_reposiory.dart';

class MarkAllNotificationsAsReadUseCase {
  final NotificationsReposiory reposiory;

  const MarkAllNotificationsAsReadUseCase(this.reposiory);

  Future<void> call() {
    return reposiory.markAllNotificationsAsRead();
  }
}