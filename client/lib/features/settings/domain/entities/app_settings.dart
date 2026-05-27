class AppSettings {
  final String id;
  final String userId;

  final String userName;
  final String email;
  final String currentVehicleLabel;

  final String themeMode;
  final String unitSystem;
  final String language;

  final bool notificationsEnabled;
  final bool serviceRemindersEnabled;
  final bool diagnosticsAlertsEnabled;
  final bool aiAssistantEnabled;
  final bool voiceAssistantEnabled;

  const AppSettings({
    required this.id,
    required this.userId,
    required this.userName,
    required this.email,
    required this.currentVehicleLabel,
    required this.themeMode,
    required this.unitSystem,
    required this.language,
    required this.notificationsEnabled,
    required this.serviceRemindersEnabled,
    required this.diagnosticsAlertsEnabled,
    required this.aiAssistantEnabled,
    required this.voiceAssistantEnabled,
  });

  bool get darkThemeEnabled => themeMode == 'dark';

  AppSettings copyWith({
    String? id,
    String? userId,
    String? userName,
    String? email,
    String? currentVehicleLabel,
    String? themeMode,
    String? unitSystem,
    String? language,
    bool? notificationsEnabled,
    bool? serviceRemindersEnabled,
    bool? diagnosticsAlertsEnabled,
    bool? aiAssistantEnabled,
    bool? voiceAssistantEnabled,
  }) {
    return AppSettings(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      currentVehicleLabel: currentVehicleLabel ?? this.currentVehicleLabel,
      themeMode: themeMode ?? this.themeMode,
      unitSystem: unitSystem ?? this.unitSystem,
      language: language ?? this.language,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      serviceRemindersEnabled:
          serviceRemindersEnabled ?? this.serviceRemindersEnabled,
      diagnosticsAlertsEnabled:
          diagnosticsAlertsEnabled ?? this.diagnosticsAlertsEnabled,
      aiAssistantEnabled:
          aiAssistantEnabled ?? this.aiAssistantEnabled,
      voiceAssistantEnabled:
          voiceAssistantEnabled ?? this.voiceAssistantEnabled,
    );
  }
}