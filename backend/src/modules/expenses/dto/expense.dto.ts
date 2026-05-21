import { ExpenseCategory } from '@prisma/client';

export interface CreateExpenseDto {
  vehicleId: string;

  title: string;
  category: ExpenseCategory;
  amount: number;
  currency?: string;

  distanceKm?: number;
  odometer?: number;
  fuelType?: string;
  liters?: number;

  expenseDate?: string;
  note?: string;
}

export interface UpdateExpenseDto {
  title?: string;
  category?: ExpenseCategory;
  amount?: number;
  currency?: string;

  distanceKm?: number | null;
  odometer?: number | null;
  fuelType?: string | null;
  liters?: number | null;

  expenseDate?: string;
  note?: string | null;
}

export interface ExpenseDto {
  id: string;
  vehicleId: string;

  title: string;
  category: ExpenseCategory;
  amount: number;
  currency: string;

  distanceKm: number | null;
  odometer: number | null;
  fuelType: string | null;
  liters: number | null;

  expenseDate: string;
  note: string | null;

  createdAt: string;
  updatedAt: string;
}

export interface ExpenseSummaryDto {
  totalAmount: number;
  currency: string;
  count: number;
  periodLabel: string;

  currentOdometer: number | null;
  periodDistance: number | null;

  totalFuelLiters: number;
  averageFuelConsumptionPer100Km: number | null;
}

export interface ExpenseMetaDto {
  minMonth: string;
  maxMonth: string;
  userCreatedAt: string;
}

export interface ExpenseQueryDto {
  vehicleId?: string;
  category?: ExpenseCategory;
  month?: string;
  dateFrom?: Date;
  dateTo?: Date;
}