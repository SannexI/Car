-- CreateEnum
CREATE TYPE "SettingsThemeMode" AS ENUM ('SYSTEM', 'LIGHT', 'DARK');

-- CreateEnum
CREATE TYPE "SettingsUnitSystem" AS ENUM ('METRIC', 'IMPERIAL');

-- CreateTable
CREATE TABLE "user_settings" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "themeMode" "SettingsThemeMode" NOT NULL DEFAULT 'DARK',
    "unitSystem" "SettingsUnitSystem" NOT NULL DEFAULT 'METRIC',
    "language" TEXT NOT NULL DEFAULT 'ru',
    "notificationsEnabled" BOOLEAN NOT NULL DEFAULT true,
    "serviceRemindersEnabled" BOOLEAN NOT NULL DEFAULT true,
    "diagnosticsAlertsEnabled" BOOLEAN NOT NULL DEFAULT true,
    "aiAssistantEnabled" BOOLEAN NOT NULL DEFAULT true,
    "voiceAssistantEnabled" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "user_settings_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "user_settings_userId_key" ON "user_settings"("userId");

-- CreateIndex
CREATE INDEX "user_settings_userId_idx" ON "user_settings"("userId");

-- AddForeignKey
ALTER TABLE "user_settings" ADD CONSTRAINT "user_settings_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
