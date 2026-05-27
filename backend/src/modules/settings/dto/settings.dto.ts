import {
    SettingsThemeMode,
    SettingsUnitSystem,
} from '@prisma/client';
  
  export interface UpdateSettingsDto {
    themeMode?: SettingsThemeMode;
    unitSystem?: SettingsUnitSystem;
    language?: string;
  
    notificationsEnabled?: boolean;
    serviceRemindersEnabled?: boolean;
    diagnosticsAlertsEnabled?: boolean;
    aiAssistantEnabled?: boolean;
    voiceAssistantEnabled?: boolean;
}
  
export interface SettingsDto {
    id: string;
    userId: string;
  
    themeMode: SettingsThemeMode;
    unitSystem: SettingsUnitSystem;
    language: string;
  
    notificationsEnabled: boolean;
    serviceRemindersEnabled: boolean;
    diagnosticsAlertsEnabled: boolean;
    aiAssistantEnabled: boolean;
    voiceAssistantEnabled: boolean;
  
    createdAt: string;
    updatedAt: string;
}