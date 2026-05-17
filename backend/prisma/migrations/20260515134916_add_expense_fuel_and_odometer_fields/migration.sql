-- AlterTable
ALTER TABLE "expenses" ADD COLUMN     "fuelType" TEXT,
ADD COLUMN     "liters" DECIMAL(8,2),
ALTER COLUMN "currency" SET DEFAULT 'RUB';
