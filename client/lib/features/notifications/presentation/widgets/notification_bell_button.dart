import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/notifications_repository_impl.dart';

class NotificationBellButton extends StatefulWidget {
  final VoidCallback? onTap;

  const NotificationBellButton({
    super.key,
    this.onTap,
  });

  @override
  State<NotificationBellButton> createState() => _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<NotificationBellButton> {
  final NotificationsRepositoryImpl _repository = NotificationsRepositoryImpl();

  Timer? _timer;

  bool _isDisposed = false;
  bool _isLoading = false;

  int _unreadCount = 0;

  bool get _hasUnread => _unreadCount > 0;

  @override
  void initState() {
    super.initState();

    _loadUnreadCount();

    _timer = Timer.periodic(
      const Duration(seconds: 45),
      (_) => _loadUnreadCount(),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadUnreadCount() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;

    try {
      final count = await _repository.getUnreadCount();

      if (_isDisposed || !mounted) {
        return;
      }

      setState(() {
        _unreadCount = count;
      });
    } catch (_) {
      if (_isDisposed || !mounted) {
        return;
      }

      setState(() {
        _unreadCount = 0;
      });
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _handleTap() async {
    widget.onTap?.call();

    await Future.delayed(const Duration(milliseconds: 500));

    if (_isDisposed || !mounted) {
      return;
    }

    await _loadUnreadCount();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _handleTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCard.withOpacity(0.92)
                    : colors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colors.onSurface.withOpacity(isDark ? 0.04 : 0.08),
                ),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                color: colors.onSurface,
                size: 24,
              ),
            ),
            if (_hasUnread)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colors.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkCard.withOpacity(0.92)
                          : colors.surface,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}