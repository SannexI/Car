-- AlterTable
ALTER TABLE "documents" ADD COLUMN     "issuedAt" TIMESTAMP(3),
ADD COLUMN     "issuedBy" TEXT,
ADD COLUMN     "number" TEXT,
ADD COLUMN     "series" TEXT;
