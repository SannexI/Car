import 'package:client/features/calendar/presentation/pages/calendar_page.dart';
import 'package:client/features/diagnostics/presentation/pages/diagnostics_page.dart';
import 'package:flutter/material.dart';

import '../../../features/documents/presentation/pages/documents_page.dart';
import 'drawer_header.dart';
import 'drawer_items.dart';

class AppDrawer extends StatelessWidget {
  final VoidCallback? onDocumentsTap;
  final VoidCallback? onFuelTap;
  final VoidCallback? onCalendarTap;
  final VoidCallback? onDiagnosticsTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLogoutTap;

  const AppDrawer({
    super.key,
    this.onDocumentsTap,
    this.onFuelTap,
    this.onCalendarTap,
    this.onDiagnosticsTap,
    this.onSettingsTap,
    this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF111111),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const DrawerHeaderBlock(
                username: 'Alexander',
                email: 'example@mail.com',
                vehicleTitle: 'Ford Focus 2003',
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    DrawerItem(
                      icon: Icons.description_outlined,
                      title: 'Документы',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (_) => DocumentsPage()),
                        );
                      },
                    ),
                    DrawerItem(
                      icon: Icons.local_gas_station_outlined,
                      title: 'Заправки',
                      onTap: onFuelTap,
                    ),
                    DrawerItem(
                      icon: Icons.calendar_month_outlined,
                      title: 'Календарь ТО',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CalendarPage()),
                        );
                      },
                    ),
                    DrawerItem(
                      icon: Icons.history_edu_outlined,
                      title: 'История диагностики',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => DiagnosticsPage()),
                        );
                      },
                    ),
                    DrawerItem(
                      icon: Icons.settings_outlined,
                      title: 'Настройки',
                      onTap: onSettingsTap,
                    ),
                  ],
                ),
              ),
              DrawerItem(
                icon: Icons.logout_rounded,
                title: 'Выход',
                isDanger: true,
                onTap: onLogoutTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}