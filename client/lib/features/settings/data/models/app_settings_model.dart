import '../../domain/entities/app_settings.dart';
import '../../../../core/theme/app_theme_mode_mapper.dart';
import '../../../../core/units/app_unit_system_mapper.dart';

class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    required super.id,
    required super.userId,
    required super.userName,
    required super.email,
    required super.currentVehicleLabel,
    required super.themeMode,
    required super.unitSystem,
    required super.language,
    required super.notificationsEnabled,
    required super.serviceRemindersEnabled,
    required super.diagnosticsAlertsEnabled,
    required super.aiAssistantEnabled,
    required super.voiceAssistantEnabled,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'User_Name',
      email: json['email'] as String? ?? 'example@gmail.com',
      currentVehicleLabel:
          json['currentVehicleLabel'] as String? ?? 'Автомобиль не выбран',
      themeMode: _normalizeThemeMode(json['themeMode']),
      unitSystem: _normalizeUnitSystem(json['unitSystem']),
      language: json['language'] as String? ?? 'ru',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      serviceRemindersEnabled:
          json['serviceRemindersEnabled'] as bool? ?? true,
      diagnosticsAlertsEnabled:
          json['diagnosticsAlertsEnabled'] as bool? ?? true,
      aiAssistantEnabled: json['aiAssistantEnabled'] as bool? ?? true,
      voiceAssistantEnabled:
          json['voiceAssistantEnabled'] as bool? ?? true,
    );
  }

  factory AppSettingsModel.fromMap(Map<String, dynamic> map) {
    return AppSettingsModel.fromJson(map);
  }

  factory AppSettingsModel.fromEntity(AppSettings settings) {
    return AppSettingsModel(
      id: settings.id,
      userId: settings.userId,
      userName: settings.userName,
      email: settings.email,
      currentVehicleLabel: settings.currentVehicleLabel,
      themeMode: settings.themeMode,
      unitSystem: settings.unitSystem,
      language: settings.language,
      notificationsEnabled: settings.notificationsEnabled,
      serviceRemindersEnabled: settings.serviceRemindersEnabled,
      diagnosticsAlertsEnabled: settings.diagnosticsAlertsEnabled,
      aiAssistantEnabled: settings.aiAssistantEnabled,
      voiceAssistantEnabled: settings.voiceAssistantEnabled,
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'themeMode': _toApiThemeMode(themeMode),
      'unitSystem': _toApiUnitSystem(unitSystem),
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'serviceRemindersEnabled': serviceRemindersEnabled,
      'diagnosticsAlertsEnabled': diagnosticsAlertsEnabled,
      'aiAssistantEnabled': aiAssistantEnabled,
      'voiceAssistantEnabled': voiceAssistantEnabled,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'email': email,
      'currentVehicleLabel': currentVehicleLabel,
      'themeMode': themeMode,
      'unitSystem': unitSystem,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'serviceRemindersEnabled': serviceRemindersEnabled,
      'diagnosticsAlertsEnabled': diagnosticsAlertsEnabled,
      'aiAssistantEnabled': aiAssistantEnabled,
      'voiceAssistantEnabled': voiceAssistantEnabled,
    };
  }

  static String _normalizeThemeMode(dynamic value) {
    return AppThemeModeMapper.fromApiThemeMode(value);
  }

  static String _normalizeUnitSystem(dynamic value) {
    return AppUnitSystemMapper.fromApiUnitSystem(value);
  }

  static String _toApiThemeMode(String value) {
    return AppThemeModeMapper.toApiThemeMode(value);
  }

  static String _toApiUnitSystem(String value) {
    return AppUnitSystemMapper.toApiUnitSystem(value);
  }
}