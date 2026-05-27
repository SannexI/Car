import 'package:flutter/material.dart';

import '../../data/repositories/notifications_repository_impl.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repository/notifications_reposiory.dart';
import '../../domain/usecases/delete_notification_usecase.dart';
import '../../domain/usecases/get_notification_usecase.dart';
import '../../domain/usecases/get_notifications_unread_count_usecase.dart';
import '../../domain/usecases/mark_all_notifications_as_read_usecase.dart';
import '../../domain/usecases/mark_notification_as_read_usecase.dart';

class NotificationsController extends ChangeNotifier {
  NotificationsController({
    NotificationsReposiory? repository,
  }) {
    final notificationsRepository = repository ?? NotificationsRepositoryImpl();

    _getNotificationUseCase = GetNotificationUseCase(notificationsRepository);

    _getUnreadCountUseCase = GetNotificationsUnreadCountUseCase(
      notificationsRepository,
    );

    _markAllNotificationsAsReadUseCase = MarkAllNotificationsAsReadUseCase(
      notificationsRepository,
    );

    _markNotificationAsReadUseCase = MarkNotificationAsReadUseCase(
      notificationsRepository,
    );

    _deleteNotificationUseCase = DeleteNotificationUseCase(
      notificationsRepository,
    );
  }

  late final GetNotificationUseCase _getNotificationUseCase;
  late final GetNotificationsUnreadCountUseCase _getUnreadCountUseCase;
  late final MarkAllNotificationsAsReadUseCase _markAllNotificationsAsReadUseCase;
  late final MarkNotificationAsReadUseCase _markNotificationAsReadUseCase;
  late final DeleteNotificationUseCase _deleteNotificationUseCase;

  static List<AppNotification>? _cachedNotifications;
  static int? _cachedUnreadCount;

  bool _isDisposed = false;

  bool isLoading = false;
  bool isRefreshing = false;
  String? errorMessage;

  List<AppNotification> notifications = [];
  int unreadCount = 0;

  bool get hasUnread => unreadCount > 0;

  Future<void> loadNotifications({bool forceRefresh = false}) async {
    final hasCache = _cachedNotifications != null && !forceRefresh;

    if (hasCache) {
      notifications = List<AppNotification>.from(_cachedNotifications!);
      unreadCount = _cachedUnreadCount ?? _calculateUnreadCount(notifications);
      errorMessage = null;
      _safeNotifyListeners();
    }

    try {
      if (hasCache) {
        isRefreshing = true;
      } else {
        isLoading = true;
      }

      errorMessage = null;
      _safeNotifyListeners();

      final loadedNotifications = await _getNotificationUseCase(limit: 50);
      final loadedUnreadCount = await _getUnreadCountUseCase();

      notifications = loadedNotifications;
      unreadCount = loadedUnreadCount;

      _saveCache();
    } catch (e) {
      errorMessage = _normalizeError(e);
    } finally {
      isLoading = false;
      isRefreshing = false;
      _safeNotifyListeners();
    }
  }

  Future<void> refresh() {
    return loadNotifications(forceRefresh: true);
  }

  Future<void> markAllAsRead() async {
    if (notifications.isEmpty || unreadCount == 0) {
      return;
    }

    final previousNotifications = List<AppNotification>.from(notifications);
    final previousUnreadCount = unreadCount;

    notifications = notifications.map((notification) {
      return notification.copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
    }).toList();

    unreadCount = 0;
    _saveCache();
    _safeNotifyListeners();

    try {
      await _markAllNotificationsAsReadUseCase();
    } catch (e) {
      notifications = previousNotifications;
      unreadCount = previousUnreadCount;
      errorMessage = _normalizeError(e);
      _saveCache();
      _safeNotifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index = notifications.indexWhere(
      (notification) => notification.id == notificationId,
    );

    if (index == -1 || notifications[index].isRead) {
      return;
    }

    final previousNotifications = List<AppNotification>.from(notifications);
    final previousUnreadCount = unreadCount;

    notifications = notifications.map((notification) {
      if (notification.id != notificationId) {
        return notification;
      }

      return notification.copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
    }).toList();

    unreadCount = _calculateUnreadCount(notifications);
    _saveCache();
    _safeNotifyListeners();

    try {
      await _markNotificationAsReadUseCase(notificationId);
    } catch (e) {
      notifications = previousNotifications;
      unreadCount = previousUnreadCount;
      errorMessage = _normalizeError(e);
      _saveCache();
      _safeNotifyListeners();
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    final previousNotifications = List<AppNotification>.from(notifications);
    final previousUnreadCount = unreadCount;

    notifications = notifications.where((notification) {
      return notification.id != notificationId;
    }).toList();

    unreadCount = _calculateUnreadCount(notifications);
    _saveCache();
    _safeNotifyListeners();

    try {
      await _deleteNotificationUseCase(notificationId);
    } catch (e) {
      notifications = previousNotifications;
      unreadCount = previousUnreadCount;
      errorMessage = _normalizeError(e);
      _saveCache();
      _safeNotifyListeners();
    }
  }

  void _saveCache() {
    _cachedNotifications = List<AppNotification>.from(notifications);
    _cachedUnreadCount = unreadCount;
  }

  int _calculateUnreadCount(List<AppNotification> source) {
    return source.where((notification) => !notification.isRead).length;
  }

  String _normalizeError(Object error) {
    return error.toString().replaceFirst('Exception: ', '').trim();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}