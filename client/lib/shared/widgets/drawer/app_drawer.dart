import 'package:flutter/material.dart';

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
                      onTap: onDocumentsTap,
                    ),
                    DrawerItem(
                      icon: Icons.local_gas_station_outlined,
                      title: 'Заправки',
                      onTap: onFuelTap,
                    ),
                    DrawerItem(
                      icon: Icons.calendar_month_outlined,
                      title: 'Календарь ТО',
                      onTap: onCalendarTap,
                    ),
                    DrawerItem(
                      icon: Icons.history_edu_outlined,
                      title: 'История диагностики',
                      onTap: onDiagnosticsTap,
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