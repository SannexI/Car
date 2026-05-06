import 'package:flutter/material.dart';

import '../state/settings_controller.dart';
import '../widgets/settings_action_tile.dart';
import '../widgets/settings_profile_card.dart';
import '../widgets/settings_section_title.dart';
import '../widgets/settings_switch_tile.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
  
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsController _controller = SettingsController();

  @override
  void initState() {
    super.initState();
    _controller.loadSettings();
  }

  @override
  void dispose(){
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
                    )
                  ],
                ),
              ),
            )
          ),
        );
      }
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end:  Alignment.bottomCenter,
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
          const Expanded(
            child: Text(
              'Настройки',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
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
    if(_controller.errorMessage !=null) {
      return Center(
        child: Text(
          _controller.errorMessage!,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }
    final settings = _controller.settings;
    if (settings == null) {
      return const Center(
        child: Text(
          'Настройки не найдены',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        SettingsProfileCard(
          settings: settings,
          onEditTap: () {
            _showStub('Редактирование профиля подключим позже');
          }, 
        ),
        const SizedBox(height: 14), 

        const SettingsSectionTitle(
          title: 'Уведомления',
        ),
        SettingsSwitchTile(
          icon: Icons.notifications_none,
          title: 'Уведомления',
          subtitle: 'Показывать напоминания и важные события',
          value: settings.notificationsEnabled,
          onChanged: _controller.updateNotificationsEnabled,
        ),
         SettingsSwitchTile(
          icon: Icons.calendar_month,
          title: 'Напоминания о ТО',
          subtitle: 'Предупреждать о плановом обслуживании автомобиля',
          value: settings.serviceRemindersEnabled,
          onChanged: _controller.updateServiceRemindersEnabled,
        ),

        SettingsSwitchTile(
          icon: Icons.car_repair,
          title: 'Ошибки диагностики',
          subtitle: 'Показывать критичные ошибки автомобиля',
          value: settings.diagnosticsAlertsEnabled,
          onChanged: _controller.updateDiagnosticsAlertsEnabled,
        ),
        const SizedBox(height: 14),

        const SettingsSectionTitle(
          title: 'Приложение',
        ),

        SettingsSwitchTile(
          icon: Icons.dark_mode_outlined,
          title: 'Тёмная тема',
          subtitle: 'Основной стиль приложения',
          value: settings.darkThemeEnabled,
          onChanged: _controller.updateDarkThemeEnabled,
        ),

        SettingsActionTile(
          icon: Icons.storage_outlined,
          title: 'Данные приложения',
          subtitle: 'Подготовка к локальной БД и backend',
          onTap: () {
            _showStub('Раздел данных подключим вместе с БД');
          },
        ),

        SettingsActionTile(
          icon: Icons.info_outline,
          title: 'О приложении',
          subtitle: 'Проект ТО • версия 0.1.0',
          onTap: () {
            _showStub('Версия 0.1.0');
          },
        ),

        SettingsActionTile(
          icon: Icons.logout_rounded, 
          title: 'Выйти из аккаунта',
          subtitle: 'Завершить текущую сессию', 
          isDanger: true,
          onTap: () {
            _showStub('Выход подключим после backend-авторизации');
          },
        ),
      ],
    );
  }
  
    void _showStub(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}