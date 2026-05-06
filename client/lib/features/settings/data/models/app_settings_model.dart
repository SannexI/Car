import '../../domain/entities/app_settings.dart';

class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    required super.userName,
    required super.email,
    required super.currentVehicleLabel,
    required super.notificationsEnabled,
    required super.serviceRemindersEnabled,
    required super.diagnosticsAlertsEnabled,
    required super.darkThemeEnabled,
  });

  factory AppSettingsModel.fromMap(Map<String, dynamic> map) {
    return AppSettingsModel(
      userName: map['userName'] as String, 
      email: map['email'] as String, 
      currentVehicleLabel: map['currentVehicleLabel'] as String, 
      notificationsEnabled: map['notificationsEnabled'] as bool,  
      serviceRemindersEnabled: map['serviceRemindersEnabled'] as bool, 
      diagnosticsAlertsEnabled: map['diagnosticsAlertsEnabled'] as bool, 
      darkThemeEnabled: map['darkThemeEnabled'] as bool,
    );
  }

  factory AppSettingsModel.fromEntity(AppSettings settings) {
    return AppSettingsModel(
      userName: settings.userName, 
      email: settings.email, 
      currentVehicleLabel: settings.currentVehicleLabel, 
      notificationsEnabled: settings.notificationsEnabled, 
      serviceRemindersEnabled: settings.serviceRemindersEnabled, 
      diagnosticsAlertsEnabled: settings.diagnosticsAlertsEnabled, 
      darkThemeEnabled: settings.darkThemeEnabled
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userName':userName,
      'email':email,
      'currentVehicleLabel':currentVehicleLabel,
      'notificationsEnabled':notificationsEnabled,
      'serviceRemindersEnabled':serviceRemindersEnabled,
      'diagnosticsAlertsEnabled':diagnosticsAlertsEnabled,
      'darkThemeEnabled':darkThemeEnabled,
    };
  }

}