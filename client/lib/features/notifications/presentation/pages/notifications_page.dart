import 'package:flutter/material.dart';

import '../../../calendar/presentation/pages/calendar_page.dart';
import '../../../diagnostics/presentation/pages/diagnostics_page.dart';
import '../../../documents/presentation/pages/documents_page.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../domain/entities/app_notification.dart';
import '../state/notifications_controller.dart';
import '../widgets/notification_card.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationsController _controller = NotificationsController();

  @override
  void initState() {
    super.initState();
    _controller.loadNotifications();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0D0D0D),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF101010),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _buildHeader(),

                    Expanded(
                      child: _buildContent(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1C2230),
            Color(0xFF13294E),
          ],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),

          Expanded(
            child: Text(
              _controller.unreadCount > 0
                  ? 'Уведомления (${_controller.unreadCount})'
                  : 'Уведомления',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          TextButton(
            onPressed: _controller.notifications.isEmpty
                ? null
                : _controller.markAllAsRead,
            child: const Text(
              'Прочитано',
              style: TextStyle(
                color: Color(0xFF8EA2FF),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: Text(
          _controller.errorMessage!,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }

    if (_controller.notifications.isEmpty) {
      return const Center(
        child: Text(
          'Уведомлений пока нет',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: _controller.notifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final notification = _controller.notifications[index];

        return NotificationCard(
          notification: notification,
          onTap: () => _handleNotificationTap(notification),
        );
      },
    );
  }

  Future<void> _handleNotificationTap(AppNotification notification) async {
    await _controller.markAsRead(notification.id);

    if (!mounted) {
      return;
    }

    _openTarget(notification.target);
  }

  void _openTarget(String target) {
    switch (target) {
      case 'diagnostics':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DiagnosticsPage(),
          ),
        );
        break;

      case 'calendar':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CalendarPage(),
          ),
        );
        break;

      case 'expenses':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const ExpensesPage(),
          ),
        );
        break;

      case 'documents':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DocumentsPage(),
          ),
        );
        break;

      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Раздел пока не подключён'),
          ),
        );
    }
  }
}