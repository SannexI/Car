import '../entities/app_notification.dart';
import '../repository/notifications_reposiory.dart';

class GetNotificationUseCase {
  final NotificationsReposiory reposiory;

  const GetNotificationUseCase(this.reposiory);

  Future<List<AppNotification>> call({
    bool unreadOnly = false,
    int limit = 50,
  }) {
    return reposiory.getNotifications(
      unreadOnly: unreadOnly,
      limit: limit,
    );
  }
}