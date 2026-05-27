import 'package:flutter/material.dart';

import '../../domain/entities/app_notification.dart';

class NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = _accentColor(notification);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notification.isRead
                ? Colors.white.withOpacity(0.08)
                : color.withOpacity(0.45),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _typeIcon(notification.type),
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.description,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        _dateLabel(notification.date),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                      if (_priorityLabel(notification.priority) != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          _priorityLabel(notification.priority)!,
                          style: TextStyle(
                            color: color.withOpacity(0.9),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (onDelete != null)
              PopupMenuButton<String>(
                color: const Color(0xFF20242D),
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white38,
                ),
                onSelected: (value) {
                  if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Удалить',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              )
            else
              const Icon(
                Icons.chevron_right,
                color: Colors.white38,
              ),
          ],
        ),
      ),
    );
  }

  Color _accentColor(AppNotification notification) {
    if (notification.priority == 'CRITICAL') {
      return const Color(0xFFFF5252);
    }

    switch (notification.type) {
      case 'DIAGNOSTIC':
        return const Color(0xFFFF5252);
      case 'SERVICE':
        return const Color(0xFFFFC107);
      case 'EXPENSE':
        return const Color(0xFF20C997);
      case 'DOCUMENT':
        return const Color(0xFF8EA2FF);
      case 'AI':
        return const Color(0xFF9B7CFF);
      case 'SYSTEM':
      default:
        return const Color(0xFF8EA2FF);
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'DIAGNOSTIC':
        return Icons.car_repair;
      case 'SERVICE':
        return Icons.calendar_month;
      case 'EXPENSE':
        return Icons.bar_chart_rounded;
      case 'DOCUMENT':
        return Icons.description_outlined;
      case 'AI':
        return Icons.smart_toy_outlined;
      case 'SYSTEM':
      default:
        return Icons.notifications_none;
    }
  }

  String? _priorityLabel(String priority) {
    switch (priority) {
      case 'CRITICAL':
        return 'Критично';
      case 'HIGH':
        return 'Важно';
      default:
        return null;
    }
  }

  String _dateLabel(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}