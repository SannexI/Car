import 'package:flutter/material.dart';

import '../../../features/auth/presentation/pages/auth_welcome_page.dart';
import '../../../features/auth/presentation/state/auth_controller.dart';
import '../../../features/calendar/presentation/pages/calendar_page.dart';
import '../../../features/diagnostics/presentation/pages/diagnostics_page.dart';
import '../../../features/documents/presentation/pages/documents_page.dart';
import '../../../features/settings/presentation/pages/settings_page.dart';
import 'drawer_header.dart';
import 'drawer_items.dart';

class AppDrawer extends StatelessWidget {
  final VoidCallback? onCalendarTap;
  final VoidCallback? onDocumentsTap;
  final VoidCallback? onDiagnosticsTap;
  final VoidCallback? onMapTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLogoutTap;

  const AppDrawer({
    super.key,
    this.onCalendarTap,
    this.onDocumentsTap,
    this.onDiagnosticsTap,
    this.onMapTap,
    this.onSettingsTap,
    this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 18, 8),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0E0E0E),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                AppDrawerHeader(
                  userName: 'User_Name',
                  email: 'example@gmail.com',
                  carLabel: 'Ford Focus 2003',
                  onCloseTap: () {
                    Navigator.of(context).pop();
                  },
                  onProfileTap: () {
                    _openPage(context, const SettingsPage());
                  },
                ),
                Expanded(
                  child: Column(
                    children: [
                      DrawerMenuItem(
                        icon: Icons.calendar_month_outlined,
                        title: 'Календарь',
                        onTap: () {
                          if (onCalendarTap != null) {
                            Navigator.of(context).pop();
                            onCalendarTap!.call();
                            return;
                          }

                          _openPage(context, const CalendarPage());
                        },
                      ),
                      DrawerMenuItem(
                        icon: Icons.description_outlined,
                        title: 'Документы',
                        onTap: () {
                          if (onDocumentsTap != null) {
                            Navigator.of(context).pop();
                            onDocumentsTap!.call();
                            return;
                          }

                          _openPage(context, const DocumentsPage());
                        },
                      ),
                      DrawerMenuItem(
                        icon: Icons.manage_search_outlined,
                        title: 'История диагностики',
                        onTap: () {
                          if (onDiagnosticsTap != null) {
                            Navigator.of(context).pop();
                            onDiagnosticsTap!.call();
                            return;
                          }

                          _openPage(context, const DiagnosticsPage());
                        },
                      ),
                      DrawerMenuItem(
                        icon: Icons.near_me_outlined,
                        title: 'Навигация',
                        onTap: () {
                          if (onMapTap != null) {
                            Navigator.of(context).pop();
                            onMapTap!.call();
                            return;
                          }

                          _showStub(context, 'Карта пока заглушка');
                        },
                      ),
                      DrawerMenuItem(
                        icon: Icons.settings_outlined,
                        title: 'Настройки',
                        onTap: () {
                          if (onSettingsTap != null) {
                            Navigator.of(context).pop();
                            onSettingsTap!.call();
                            return;
                          }

                          _openPage(context, const SettingsPage());
                        },
                      ),
                      const Spacer(),
                      DrawerMenuItem(
                        icon: Icons.logout_rounded,
                        title: 'Выход',
                        isDanger: true,
                        isLast: true,
                        onTap: () => _handleLogout(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1C20),
          title: const Text(
            'Выйти из аккаунта?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'После выхода потребуется снова войти в приложение.',
            style: TextStyle(
              color: Colors.white70,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Выйти',
                style: TextStyle(
                  color: Color(0xFFFF6A63),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) {
      return;
    }

    if (onLogoutTap != null) {
      Navigator.of(context).pop();
      onLogoutTap!.call();
      return;
    }

    final authController = AuthController();
    final success = await authController.logout();

    if (!context.mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authController.errorMessage ?? 'Не удалось выйти из аккаунта',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop();

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AuthWelcomePage(),
      ),
      (_) => false,
    );
  }

  void _openPage(BuildContext context, Widget page) {
    final navigator = Navigator.of(context);

    navigator.pop();

    navigator.push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _showStub(BuildContext context, String message) {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    navigator.pop();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}