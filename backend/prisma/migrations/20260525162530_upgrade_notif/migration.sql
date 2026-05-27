/*
  Warnings:

  - A unique constraint covering the columns `[userId,eventKey]` on the table `Notification` will be added. If there are existing duplicate values, this will fail.

*/
-- CreateEnum
CREATE TYPE "NotificationPriority" AS ENUM ('LOW', 'NORMAL', 'HIGH', 'CRITICAL');

-- CreateEnum
CREATE TYPE "NotificationSource" AS ENUM ('DOCUMENTS', 'CALENDAR', 'DIAGNOSTICS', 'EXPENSES', 'AI', 'SYSTEM');

-- CreateEnum
CREATE TYPE "PushDevicePlatform" AS ENUM ('ANDROID', 'IOS', 'WEB');

-- AlterEnum
ALTER TYPE "NotificationType" ADD VALUE 'AI';

-- AlterTable
ALTER TABLE "Notification" ADD COLUMN     "eventKey" TEXT,
ADD COLUMN     "priority" "NotificationPriority" NOT NULL DEFAULT 'NORMAL',
ADD COLUMN     "source" "NotificationSource" NOT NULL DEFAULT 'SYSTEM';

-- CreateTable
CREATE TABLE "PushDevice" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "platform" "PushDevicePlatform" NOT NULL,
    "fcmToken" TEXT NOT NULL,
    "deviceName" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "lastUsedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PushDevice_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "PushDevice_fcmToken_key" ON "PushDevice"("fcmToken");

-- CreateIndex
CREATE INDEX "PushDevice_userId_idx" ON "PushDevice"("userId");

-- CreateIndex
CREATE INDEX "PushDevice_userId_isActive_idx" ON "PushDevice"("userId", "isActive");

-- CreateIndex
CREATE INDEX "Notification_userId_source_idx" ON "Notification"("userId", "source");

-- CreateIndex
CREATE INDEX "Notification_userId_priority_idx" ON "Notification"("userId", "priority");

-- CreateIndex
CREATE UNIQUE INDEX "Notification_userId_eventKey_key" ON "Notification"("userId", "eventKey");

-- AddForeignKey
ALTER TABLE "PushDevice" ADD CONSTRAINT "PushDevice_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
