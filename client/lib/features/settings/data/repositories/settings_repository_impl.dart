import '../../domain/entities/app_settings.dart';
import '../../domain/repository/settings_repository.dart';
import '../mocks/settings_mock_data.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  AppSettings _settings  = SettingsMockData.settings;

  @override
  Future<AppSettings> getSettings() async {
    await Future.delayed(Duration(milliseconds: 300));
    return _settings;
  }

  @override
  Future<AppSettings> updateSettings(AppSettings settings) async {
    await Future.delayed(Duration(milliseconds: 150));
    _settings = AppSettingsModel.fromEntity(settings);
    return _settings;
  }
}