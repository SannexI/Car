class AppSettings {
  final String userName;
  final String email;
  final String currentVehicleLabel;
  final bool notificationsEnabled;
  final bool serviceRemindersEnabled;
  final bool diagnosticsAlertsEnabled;
  final bool darkThemeEnabled;

  const AppSettings({
    required this.userName,
    required this.email,
    required this.currentVehicleLabel,
    required this.darkThemeEnabled,
    required this.notificationsEnabled,
    required this.diagnosticsAlertsEnabled,
    required this.serviceRemindersEnabled,
  });

  AppSettings copyWith ({
    String? userName,
    String? email,
    String? currentVehicleLabel,
    bool? notificationsEnabled,
    bool? serviceRemindersEnabled,
    bool? diagnosticsAlertsEnabled,
    bool? darkThemeEnabled,
  }) {
    return AppSettings(
      userName: userName ?? this.userName,
      email: email ?? this.email, 
      currentVehicleLabel: currentVehicleLabel ?? this.currentVehicleLabel, 
      darkThemeEnabled: darkThemeEnabled ?? this.darkThemeEnabled, 
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled, 
      diagnosticsAlertsEnabled: diagnosticsAlertsEnabled ?? this.diagnosticsAlertsEnabled, 
      serviceRemindersEnabled: serviceRemindersEnabled ?? this.serviceRemindersEnabled,
    );
  }
}