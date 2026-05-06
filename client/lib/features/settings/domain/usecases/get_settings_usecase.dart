import '../entities/app_settings.dart';
import '../repository/settings_repository.dart';

class GetSettingsUseCase {
  final SettingsRepository repository;
  const GetSettingsUseCase(this.repository);

  Future<AppSettings> call() {
    return repository.getSettings();
  }
}