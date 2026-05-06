import 'package:flutter/material.dart';

import '../../data/repositories/notifications_repository_impl.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/get_notification_usecase.dart';
import '../../domain/repository/notifications_reposiory.dart';
import '../../domain/usecases/mark_all_notifications_as_read_usecase.dart';
import '../../domain/usecases/mark_notification_as_read_usecase.dart';

class NotificationsController extends ChangeNotifier {
  late final GetNotificationUseCase _getNotificationUseCase;
  late final MarkAllNotificationsAsReadUseCase _markAllNotificationsAsReadUseCase;
  late final MarkNotificationAsReadUseCase _markNotificationAsReadUseCase;

  NotificationsController ({
    NotificationsReposiory? repository,
  }) {
    final NotificationsReposiory = repository ?? NotificationsRepositoryImpl();

    _getNotificationUseCase = GetNotificationUseCase(NotificationsReposiory);
    _markAllNotificationsAsReadUseCase = MarkAllNotificationsAsReadUseCase(NotificationsReposiory);
    _markNotificationAsReadUseCase = MarkNotificationAsReadUseCase(NotificationsReposiory);
  }
  
  bool isLoading = false;
  String? errorMessage;

  List<AppNotification> notifications = [];

  Future<void> loadNotifications() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      notifications = await _getNotificationUseCase();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception:', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    await _markAllNotificationsAsReadUseCase();
    notifications = notifications.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();

    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    await _markNotificationAsReadUseCase(notificationId);
    notifications = notifications.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();

    notifyListeners();
  }
  int get unreadCount {
    return notifications.where((notification) => !notification.isRead).length;
  }

}