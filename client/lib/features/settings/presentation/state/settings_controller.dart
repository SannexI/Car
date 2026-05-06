import '../../domain/entities/app_settings.dart';
import '../../domain/repository/settings_repository.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/update_settings_usecase.dart';
import '../../data/repositories/settings_repository_impl.dart';
import 'package:flutter/material.dart';

class SettingsController extends ChangeNotifier {
  late final GetSettingsUseCase _getSettingsUseCase;
  late final UpdateSettingsUseCase _updateSettingsUseCase;

  SettingsController({
    SettingsRepository? repository,
  }) {
    final settingsRepository = repository ?? SettingsRepositoryImpl();
    _getSettingsUseCase = GetSettingsUseCase(settingsRepository);
    _updateSettingsUseCase = UpdateSettingsUseCase(settingsRepository);
  }

  bool isLoading = false;
  String? errorMessage;
  AppSettings? settings;

  Future<void> loadSettings() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
      
      settings = await _getSettingsUseCase();
    } catch (e) {
      errorMessage  = e.toString().replaceFirst('Excaption:', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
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

  Future<void> updateDarkThemeEnabled(bool value) async {
    await _updateSettings(
      settings?.copyWith(
        darkThemeEnabled: value,
      ),
    );
  }

  Future<void> _updateSettings(AppSettings? updateSettings) async {
    if (updateSettings == null) {
      return;
    }
    try {
      settings = updateSettings;
      notifyListeners();
      settings = await  _updateSettingsUseCase(updateSettings);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      notifyListeners();
    }
  }
}