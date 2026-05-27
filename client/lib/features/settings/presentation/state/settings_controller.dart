import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_controller.dart';
import '../../../../core/units/app_unit_system_controller.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repository/settings_repository.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/update_settings_usecase.dart';

class SettingsController extends ChangeNotifier {
  static AppSettings? _cachedSettings;

  static void clearCache() {
    _cachedSettings = null;
  }

  late final GetSettingsUseCase _getSettingsUseCase;
  late final UpdateSettingsUseCase _updateSettingsUseCase;

  bool _isDisposed = false;

  bool _hasPendingGlobalApply = false;
  AppSettings? _pendingGlobalSettings;

  String? _lastAppliedThemeMode;
  String? _lastAppliedUnitSystem;

  SettingsController({
    SettingsRepository? repository,
  }) {
    final settingsRepository = repository ?? SettingsRepositoryImpl();
    _getSettingsUseCase = GetSettingsUseCase(settingsRepository);
    _updateSettingsUseCase = UpdateSettingsUseCase(settingsRepository);
  }

  bool isLoading = false;
  bool isActionLoading = false;
  bool isRefreshing = false;

  String? errorMessage;
  String? actionErrorMessage;

  AppSettings? settings;

  Future<void> loadSettings({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedSettings != null) {
      settings = _cachedSettings;
      errorMessage = null;
      isLoading = false;

      _applyGlobalPreferences(_cachedSettings!);
      _safeNotify();

      await _refreshSettingsSilently();
      return;
    }

    try {
      isLoading = true;
      errorMessage = null;
      _safeNotify();

      final loadedSettings = await _getSettingsUseCase();

      settings = loadedSettings;
      _cachedSettings = loadedSettings;

      _applyGlobalPreferences(loadedSettings);
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isLoading = false;
      _safeNotify();
    }
  }

  Future<void> refreshSettings() async {
    await loadSettings(forceRefresh: true);
  }

  Future<void> _refreshSettingsSilently() async {
    if (isRefreshing) {
      return;
    }

    try {
      isRefreshing = true;
      _safeNotify();

      final loadedSettings = await _getSettingsUseCase();

      settings = loadedSettings;
      _cachedSettings = loadedSettings;

      _applyGlobalPreferences(loadedSettings);
      errorMessage = null;
    } catch (_) {
      // Тихий refresh не должен ломать экран, если backend временно не ответил.
    } finally {
      isRefreshing = false;
      _safeNotify();
    }
  }

  Future<void> updateThemeMode(String value) async {
    await _updateSettings(
      settings?.copyWith(
        themeMode: value,
      ),
    );
  }

  Future<void> updateUnitSystem(String value) async {
    await _updateSettings(
      settings?.copyWith(
        unitSystem: value,
      ),
    );
  }

  Future<void> updateNotificationsEnabled(bool value) async {
    await _updateSettings(
      settings?.copyWith(
        notificationsEnabled: value,
      ),
    );
  }

  Future<void> updateServiceRemindersEnabled(bool value) async {
    await _updateSettings(
      settings?.copyWith(
        serviceRemindersEnabled: value,
      ),
    );
  }

  Future<void> updateDiagnosticsAlertsEnabled(bool value) async {
    await _updateSettings(
      settings?.copyWith(
        diagnosticsAlertsEnabled: value,
      ),
    );
  }

  Future<void> updateAiAssistantEnabled(bool value) async {
    await _updateSettings(
      settings?.copyWith(
        aiAssistantEnabled: value,
      ),
    );
  }

  Future<void> updateVoiceAssistantEnabled(bool value) async {
    await _updateSettings(
      settings?.copyWith(
        voiceAssistantEnabled: value,
      ),
    );
  }

  Future<void> _updateSettings(AppSettings? updatedSettings) async {
    if (updatedSettings == null || isActionLoading) {
      return;
    }

    final previousSettings = settings;

    try {
      isActionLoading = true;
      actionErrorMessage = null;

      settings = updatedSettings;
      _cachedSettings = updatedSettings;

      _applyGlobalPreferences(updatedSettings);
      _safeNotify();

      final savedSettings = await _updateSettingsUseCase(updatedSettings);

      settings = savedSettings;
      _cachedSettings = savedSettings;

      _applyGlobalPreferences(savedSettings);
    } catch (e) {
      settings = previousSettings;
      _cachedSettings = previousSettings;

      if (previousSettings != null) {
        _applyGlobalPreferences(previousSettings);
      }

      actionErrorMessage = _formatException(e);
    } finally {
      isActionLoading = false;
      _safeNotify();
    }
  }

  void _applyGlobalPreferences(AppSettings currentSettings) {
    _pendingGlobalSettings = currentSettings;

    if (_hasPendingGlobalApply) {
      return;
    }

    _hasPendingGlobalApply = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hasPendingGlobalApply = false;

      final settingsToApply = _pendingGlobalSettings;

      if (settingsToApply == null) {
        return;
      }

      if (_lastAppliedThemeMode != settingsToApply.themeMode) {
        AppThemeController.instance.setThemeMode(settingsToApply.themeMode);
        _lastAppliedThemeMode = settingsToApply.themeMode;
      }

      if (_lastAppliedUnitSystem != settingsToApply.unitSystem) {
        AppUnitSystemController.instance.setUnitSystem(
          settingsToApply.unitSystem,
        );
        _lastAppliedUnitSystem = settingsToApply.unitSystem;
      }
    });
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String _formatException(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}