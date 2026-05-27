import {
    SettingsThemeMode,
    SettingsUnitSystem,
} from '@prisma/client';
  
import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';
  
import {
    SettingsDto,
    UpdateSettingsDto,
} from './dto/settings.dto';
  
import {
    settingsSelect,
    toSettingsDto,
} from './mapper/settings.mapper';
  
import {
    parseOptionalBoolean,
    parseOptionalLanguage,
    parseOptionalThemeMode,
    parseOptionalUnitSystem,
} from './validator/settings.validators';
  
type SettingsUpdateData = {
    themeMode?: SettingsThemeMode;
    unitSystem?: SettingsUnitSystem;
    language?: string;
  
    notificationsEnabled?: boolean;
    serviceRemindersEnabled?: boolean;
    diagnosticsAlertsEnabled?: boolean;
    aiAssistantEnabled?: boolean;
    voiceAssistantEnabled?: boolean;
};
  
class SettingsService {
    async getSettings(userId: string): Promise<SettingsDto> {
      const settings = await prisma.userSettings.upsert({
        where: {
          userId,
        },
        update: {},
        create: {
          userId,
        },
        select: settingsSelect,
      });
  
      return toSettingsDto(settings);
    }
  
async updateSettings(
      userId: string,
      input: UpdateSettingsDto,
): Promise<SettingsDto> {
      const data: SettingsUpdateData = {};
  
      const themeMode = parseOptionalThemeMode(input.themeMode);
      const unitSystem = parseOptionalUnitSystem(input.unitSystem);
      const language = parseOptionalLanguage(input.language);
  
      const notificationsEnabled = parseOptionalBoolean(
        input.notificationsEnabled,
        'notificationsEnabled',
      );
  
      const serviceRemindersEnabled = parseOptionalBoolean(
        input.serviceRemindersEnabled,
        'serviceRemindersEnabled',
      );
  
      const diagnosticsAlertsEnabled = parseOptionalBoolean(
        input.diagnosticsAlertsEnabled,
        'diagnosticsAlertsEnabled',
      );
  
      const aiAssistantEnabled = parseOptionalBoolean(
        input.aiAssistantEnabled,
        'aiAssistantEnabled',
      );
  
      const voiceAssistantEnabled = parseOptionalBoolean(
        input.voiceAssistantEnabled,
        'voiceAssistantEnabled',
      );
  
      if (themeMode !== undefined) {
        data.themeMode = themeMode;
      }
  
      if (unitSystem !== undefined) {
        data.unitSystem = unitSystem;
      }
  
      if (language !== undefined) {
        data.language = language;
      }
  
      if (notificationsEnabled !== undefined) {
        data.notificationsEnabled = notificationsEnabled;
      }
  
      if (serviceRemindersEnabled !== undefined) {
        data.serviceRemindersEnabled = serviceRemindersEnabled;
      }
  
      if (diagnosticsAlertsEnabled !== undefined) {
        data.diagnosticsAlertsEnabled = diagnosticsAlertsEnabled;
      }
  
      if (aiAssistantEnabled !== undefined) {
        data.aiAssistantEnabled = aiAssistantEnabled;
      }
  
      if (voiceAssistantEnabled !== undefined) {
        data.voiceAssistantEnabled = voiceAssistantEnabled;
      }
  
      if (Object.keys(data).length === 0) {
        throw new AppError(400, 'Nothing to update');
      }
  
      const settings = await prisma.userSettings.upsert({
        where: {
          userId,
        },
        update: data,
        create: {
          userId,
          ...data,
        },
        select: settingsSelect,
      });
  
      return toSettingsDto(settings);
    }
}
  
export const settingsService = new SettingsService();