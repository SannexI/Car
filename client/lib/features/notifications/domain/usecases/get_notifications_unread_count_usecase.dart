import '../repository/notifications_reposiory.dart';

class GetNotificationsUnreadCountUseCase {
  final NotificationsReposiory reposiory;

  const GetNotificationsUnreadCountUseCase(this.reposiory);

  Future<int> call() {
    return reposiory.getUnreadCount();
  }
}