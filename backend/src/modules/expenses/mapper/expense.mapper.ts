import { Prisma } from "@prisma/client";
import { ExpenseDto } from "../dto/expense.dto";

export const expenseSelect = {
    id: true,
    vehicleId: true,
    title: true,
    category: true,
    amount: true,
    currency: true,
    distanceKm: true,
    odometer: true,
    fuelType: true,
    liters: true,
    expenseDate: true,
    note: true,
    createdAt: true,
    updatedAt: true,
  } as const;
  
  export type ExpenseWithSelect = Prisma.ExpenseGetPayload<{
    select: typeof expenseSelect;
  }>;
  
  export function toExpenseDto(expense: ExpenseWithSelect): ExpenseDto {
    return {
      id: expense.id,
      vehicleId: expense.vehicleId,
      title: expense.title,
      category: expense.category,
      amount: Number(expense.amount),
      currency: expense.currency,
      distanceKm: expense.distanceKm,
      odometer: expense.odometer,
      fuelType: expense.fuelType,
      liters: expense.liters === null ? null : Number(expense.liters),
      expenseDate: expense.expenseDate.toISOString(),
      note: expense.note,
      createdAt: expense.createdAt.toISOString(),
      updatedAt: expense.updatedAt.toISOString(),
    };
  }