import '../entities/app_notification.dart';
import '../repository/notifications_reposiory.dart';

class GetNotificationUseCase {
    final NotificationsReposiory reposiory;

    const GetNotificationUseCase(this.reposiory);

    Future<List<AppNotification>> call() {
        return reposiory.getNotifications();
    }
}