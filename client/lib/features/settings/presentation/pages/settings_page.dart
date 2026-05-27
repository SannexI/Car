import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/pages/auth_welcome_page.dart';
import '../../../auth/presentation/state/auth_controller.dart';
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
  final AuthController _authController = AuthController();

  late final Listenable _pageListenable;

  @override
  void initState() {
    super.initState();

    _pageListenable = Listenable.merge([
      _controller,
      _authController,
    ]);

    _controller.loadSettings();
  }

  @override
  void dispose() {
    _controller.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _showThemeModeSheet(String currentThemeMode) async {
    final selectedThemeMode = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _sheetColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colors = theme.colorScheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Тема приложения',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                _themeModeTile(
                  context: sheetContext,
                  title: 'Как в системе',
                  subtitle: 'Приложение будет повторять тему устройства',
                  value: 'system',
                  currentValue: currentThemeMode,
                ),
                _themeModeTile(
                  context: sheetContext,
                  title: 'Светлая',
                  subtitle: 'Светлый интерфейс приложения',
                  value: 'light',
                  currentValue: currentThemeMode,
                ),
                _themeModeTile(
                  context: sheetContext,
                  title: 'Тёмная',
                  subtitle: 'Текущий тёмный стиль приложения',
                  value: 'dark',
                  currentValue: currentThemeMode,
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedThemeMode == null || selectedThemeMode == currentThemeMode) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 120));

    if (!mounted) {
      return;
    }

    unawaited(
      _controller.updateThemeMode(selectedThemeMode).then((_) {
        if (!mounted) {
          return;
        }

        if (_controller.actionErrorMessage != null) {
          _showMessage(_controller.actionErrorMessage!);
          return;
        }

        _showMessage('Тема сохранена');
      }),
    );
  }

  Widget _themeModeTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String value,
    required String currentValue,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = value == currentValue;

    final tileColor = isDark ? AppColors.darkSurface : AppColors.lightCard;
    final borderColor = isSelected
        ? colors.primary
        : isDark
            ? AppColors.darkBorder
            : AppColors.lightBorder;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.pop(context, value);
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? colors.primary
                  : colors.onSurface.withOpacity(0.54),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface.withOpacity(0.54),
                      fontSize: 12,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colors = theme.colorScheme;

        return AlertDialog(
          title: Text(
            'Выйти из аккаунта?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'После выхода потребуется снова войти в приложение.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(0.70),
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
                  color: AppColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    final success = await _authController.logout();

    if (!mounted) return;

    if (!success) {
      _showMessage(
        _authController.errorMessage ?? 'Не удалось выйти из аккаунта',
      );
      return;
    }

    SettingsController.clearCache();

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AuthWelcomePage(),
      ),
      (_) => false,
    );
  }

  String _themeModeLabel(String value) {
    switch (value) {
      case 'system':
        return 'Как в системе';
      case 'light':
        return 'Светлая';
      case 'dark':
      default:
        return 'Тёмная';
    }
  }

  String _unitSystemLabel(String value) {
    switch (value) {
      case 'imperial':
        return 'Мили / галлоны';
      case 'metric':
      default:
        return 'Км / литры';
    }
  }

  Future<void> _toggleUnitSystem(String currentUnitSystem) async {
    if (_controller.isActionLoading) {
      return;
    }

    final nextValue = currentUnitSystem == 'metric' ? 'imperial' : 'metric';

    await _controller.updateUnitSystem(nextValue);

    if (!mounted) return;

    if (_controller.actionErrorMessage != null) {
      _showMessage(_controller.actionErrorMessage!);
      return;
    }

    _showMessage('Система измерений сохранена');
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  void _showStub(String message) {
    _showMessage(message);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pageListenable,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _panelColor(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colors.onSurface.withOpacity(0.04),
                  ),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
            AppColors.headerStart,
            AppColors.headerEnd,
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
          if (_controller.isRefreshing &&
              !_controller.isLoading &&
              !_controller.isActionLoading)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.primary,
              ),
            ),
          if (_controller.isActionLoading || _authController.isLoading)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (_controller.isLoading && _controller.settings == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.errorMessage != null && _controller.settings == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: colors.error,
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                _controller.errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _controller.refreshSettings,
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    final settings = _controller.settings;

    if (settings == null) {
      return Center(
        child: Text(
          'Настройки не найдены',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurface.withOpacity(0.54),
            fontSize: 14,
          ),
        ),
      );
    }

    final controlsEnabled =
        !_controller.isActionLoading && !_authController.isLoading;

    return RefreshIndicator(
      onRefresh: _controller.refreshSettings,
      child: ListView(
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
            isEnabled: controlsEnabled,
            onChanged: _controller.updateNotificationsEnabled,
          ),
          SettingsSwitchTile(
            icon: Icons.calendar_month,
            title: 'Напоминания о ТО',
            subtitle: 'Предупреждать о плановом обслуживании автомобиля',
            value: settings.serviceRemindersEnabled,
            isEnabled: controlsEnabled,
            onChanged: _controller.updateServiceRemindersEnabled,
          ),
          SettingsSwitchTile(
            icon: Icons.car_repair,
            title: 'Ошибки диагностики',
            subtitle: 'Показывать критичные ошибки автомобиля',
            value: settings.diagnosticsAlertsEnabled,
            isEnabled: controlsEnabled,
            onChanged: _controller.updateDiagnosticsAlertsEnabled,
          ),
          const SizedBox(height: 14),
          const SettingsSectionTitle(
            title: 'Помощник',
          ),
          SettingsSwitchTile(
            icon: Icons.smart_toy_outlined,
            title: 'AI-помощник',
            subtitle: 'Разрешить работу виртуального помощника',
            value: settings.aiAssistantEnabled,
            isEnabled: controlsEnabled,
            onChanged: _controller.updateAiAssistantEnabled,
          ),
          SettingsSwitchTile(
            icon: Icons.mic_none_outlined,
            title: 'Голосовой режим',
            subtitle: 'Использовать голосовые команды помощника',
            value: settings.voiceAssistantEnabled,
            isEnabled: controlsEnabled,
            onChanged: _controller.updateVoiceAssistantEnabled,
          ),
          const SizedBox(height: 14),
          const SettingsSectionTitle(
            title: 'Приложение',
          ),
          SettingsActionTile(
            icon: Icons.dark_mode_outlined,
            title: 'Тема приложения',
            subtitle: _themeModeLabel(settings.themeMode),
            isEnabled: controlsEnabled,
            onTap: () {
              _showThemeModeSheet(settings.themeMode);
            },
          ),
          SettingsActionTile(
            icon: Icons.straighten_outlined,
            title: 'Единицы измерения',
            subtitle: _unitSystemLabel(settings.unitSystem),
            isEnabled: controlsEnabled,
            onTap: () {
              _toggleUnitSystem(settings.unitSystem);
            },
          ),
          SettingsActionTile(
            icon: Icons.lock_outline,
            title: 'Смена пароля',
            subtitle: 'Добавим следующим этапом',
            isEnabled: controlsEnabled,
            onTap: () {
              _showStub('Смену пароля подключим следующим этапом');
            },
          ),
          SettingsActionTile(
            icon: Icons.storage_outlined,
            title: 'Данные приложения',
            subtitle: 'Синхронизация с backend и локальное хранилище',
            isEnabled: controlsEnabled,
            onTap: () {
              _showStub('Раздел данных подключим позже');
            },
          ),
          SettingsActionTile(
            icon: Icons.info_outline,
            title: 'О приложении',
            subtitle: 'Проект ТО • версия 0.1.0',
            isEnabled: controlsEnabled,
            onTap: () {
              _showStub('Версия 0.1.0');
            },
          ),
          SettingsActionTile(
            icon: Icons.logout_rounded,
            title: 'Выйти из аккаунта',
            subtitle: 'Завершить текущую сессию',
            isDanger: true,
            isEnabled: !_authController.isLoading,
            onTap: _handleLogout,
          ),
        ],
      ),
    );
  }

  Color _panelColor(BuildContext context) {
    final theme = Theme.of(context);

    if (theme.brightness == Brightness.dark) {
      return AppColors.darkPanel;
    }

    return AppColors.lightPanel;
  }

  Color _sheetColor(BuildContext context) {
    final theme = Theme.of(context);

    if (theme.brightness == Brightness.dark) {
      return AppColors.darkCard;
    }

    return AppColors.lightSurface;
  }
}