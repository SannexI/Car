-- CreateEnum
CREATE TYPE "DiagnosticSeverity" AS ENUM ('CRITICAL', 'WARNING', 'INFO');

-- CreateEnum
CREATE TYPE "DiagnosticStatus" AS ENUM ('ACTIVE', 'RESOLVED');

-- CreateTable
CREATE TABLE "diagnostic_records" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "vehicleId" TEXT,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "recommendation" TEXT NOT NULL,
    "errorCode" TEXT,
    "mileage" INTEGER NOT NULL,
    "severity" "DiagnosticSeverity" NOT NULL,
    "status" "DiagnosticStatus" NOT NULL,
    "date" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "diagnostic_records_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "diagnostic_attachments" (
    "id" TEXT NOT NULL,
    "recordId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "fileName" TEXT NOT NULL,
    "fileUrl" TEXT NOT NULL,
    "mimeType" TEXT,
    "sizeBytes" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "diagnostic_attachments_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "diagnostic_records_userId_idx" ON "diagnostic_records"("userId");

-- CreateIndex
CREATE INDEX "diagnostic_records_vehicleId_idx" ON "diagnostic_records"("vehicleId");

-- CreateIndex
CREATE INDEX "diagnostic_records_userId_date_idx" ON "diagnostic_records"("userId", "date");

-- CreateIndex
CREATE INDEX "diagnostic_records_userId_status_idx" ON "diagnostic_records"("userId", "status");

-- CreateIndex
CREATE INDEX "diagnostic_records_userId_severity_idx" ON "diagnostic_records"("userId", "severity");

-- CreateIndex
CREATE INDEX "diagnostic_attachments_recordId_idx" ON "diagnostic_attachments"("recordId");

-- AddForeignKey
ALTER TABLE "diagnostic_records" ADD CONSTRAINT "diagnostic_records_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagnostic_records" ADD CONSTRAINT "diagnostic_records_vehicleId_fkey" FOREIGN KEY ("vehicleId") REFERENCES "vehicles"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagnostic_attachments" ADD CONSTRAINT "diagnostic_attachments_recordId_fkey" FOREIGN KEY ("recordId") REFERENCES "diagnostic_records"("id") ON DELETE CASCADE ON UPDATE CASCADE;
