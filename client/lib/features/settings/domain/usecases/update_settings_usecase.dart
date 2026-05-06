import '../entities/app_settings.dart';
import '../repository/settings_repository.dart';

class UpdateSettingsUseCase {
  final SettingsRepository repository;
  const UpdateSettingsUseCase(this.repository);

  Future<AppSettings> call(AppSettings settings) {
    return repository.updateSettings(settings);
  }
}