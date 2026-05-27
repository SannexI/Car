import { Prisma } from '@prisma/client';

import { SettingsDto } from '../dto/settings.dto';

export const settingsSelect = Prisma.validator<Prisma.UserSettingsSelect>()({
  id: true,
  userId: true,

  themeMode: true,
  unitSystem: true,
  language: true,

  notificationsEnabled: true,
  serviceRemindersEnabled: true,
  diagnosticsAlertsEnabled: true,
  aiAssistantEnabled: true,
  voiceAssistantEnabled: true,

  createdAt: true,
  updatedAt: true,
});

export type SettingsPayload = Prisma.UserSettingsGetPayload<{
  select: typeof settingsSelect;
}>;

export function toSettingsDto(settings: SettingsPayload): SettingsDto {
  return {
    id: settings.id,
    userId: settings.userId,

    themeMode: settings.themeMode,
    unitSystem: settings.unitSystem,
    language: settings.language,

    notificationsEnabled: settings.notificationsEnabled,
    serviceRemindersEnabled: settings.serviceRemindersEnabled,
    diagnosticsAlertsEnabled: settings.diagnosticsAlertsEnabled,
    aiAssistantEnabled: settings.aiAssistantEnabled,
    voiceAssistantEnabled: settings.voiceAssistantEnabled,

    createdAt: settings.createdAt.toISOString(),
    updatedAt: settings.updatedAt.toISOString(),
  };
}