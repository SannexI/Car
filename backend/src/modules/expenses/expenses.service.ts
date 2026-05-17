import { Prisma } from '@prisma/client';

import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import {
  CreateExpenseDto,
  ExpenseDto,
  ExpenseSummaryDto,
  UpdateExpenseDto,
} from './dto/expense.dto';

import {
  expenseSelect,
  toExpenseDto,
} from './mapper/expense.mapper';

import {
  parseExpenseCategory,
  parseOptionalDate,
  validateAmount,
  validateExpenseCategory,
  validateOptionalDistanceKm,
  validateOptionalLiters,
  validateOptionalOdometer,
} from './validator/expense.validators';

function getStringQueryParam(
  query: Record<string, unknown>,
  key: string,
): string | undefined {
  const value = query[key];

  if (value === undefined || value === null || value === '') {
    return undefined;
  }

  if (typeof value !== 'string') {
    throw new AppError(400, `Query param "${key}" must be a string`);
  }

  return value;
}

async function ensureVehicleBelongsToUser(
  vehicleId: string,
  userId: string,
): Promise<void> {
  const vehicle = await prisma.vehicle.findFirst({
    where: {
      id: vehicleId,
      userId,
    },
    select: {
      id: true,
    },
  });

  if (!vehicle) {
    throw new AppError(404, 'Vehicle not found');
  }
}

async function getVehicleForUser(
  vehicleId: string,
  userId: string,
): Promise<{
  id: string;
  currentOdometer: number;
}> {
  const vehicle = await prisma.vehicle.findFirst({
    where: {
      id: vehicleId,
      userId,
    },
    select: {
      id: true,
      currentOdometer: true,
    },
  });

  if (!vehicle) {
    throw new AppError(404, 'Vehicle not found');
  }

  return vehicle;
}

async function updateVehicleOdometerIfGreater(params: {
  userId: string;
  vehicleId: string;
  odometer?: number | null;
}): Promise<void> {
  const { userId, vehicleId, odometer } = params;

  if (odometer === undefined || odometer === null) {
    return;
  }

  await prisma.vehicle.updateMany({
    where: {
      id: vehicleId,
      userId,
      currentOdometer: {
        lt: odometer,
      },
    },
    data: {
      currentOdometer: odometer,
    },
  });
}

async function updateVehicleOdometer(params: {
  userId: string;
  vehicleId: string;
  odometer: number;
}): Promise<void> {
  const { userId, vehicleId, odometer } = params;

  await prisma.vehicle.updateMany({
    where: {
      id: vehicleId,
      userId,
    },
    data: {
      currentOdometer: odometer,
    },
  });
}

async function recalculateVehicleOdometer(params: {
  userId: string;
  vehicleId: string;
}): Promise<void> {
  const { userId, vehicleId } = params;

  const maxOdometerExpense = await prisma.expense.findFirst({
    where: {
      userId,
      vehicleId,
      odometer: {
        not: null,
      },
    },
    orderBy: {
      odometer: 'desc',
    },
    select: {
      odometer: true,
    },
  });

  const nextOdometer = maxOdometerExpense?.odometer;

  if (typeof nextOdometer !== 'number') {
    return;
  }

  await updateVehicleOdometer({
    userId,
    vehicleId,
    odometer: nextOdometer,
  });
}

class ExpensesService {
  async getExpenses(
    userId: string,
    query: Record<string, unknown>,
  ): Promise<ExpenseDto[]> {
    const vehicleId = getStringQueryParam(query, 'vehicleId');
    const category = parseExpenseCategory(query.category);

    const dateFrom = parseOptionalDate(query.dateFrom, 'dateFrom');
    const dateTo = parseOptionalDate(query.dateTo, 'dateTo');

    if (vehicleId) {
      await ensureVehicleBelongsToUser(vehicleId, userId);
    }

    const where: Prisma.ExpenseWhereInput = {
      userId,
      ...(vehicleId ? { vehicleId } : {}),
      ...(category ? { category } : {}),
      ...(dateFrom || dateTo
        ? {
            expenseDate: {
              ...(dateFrom ? { gte: dateFrom } : {}),
              ...(dateTo ? { lt: dateTo } : {}),
            },
          }
        : {}),
    };

    const expenses = await prisma.expense.findMany({
      where,
      orderBy: {
        expenseDate: 'desc',
      },
      select: expenseSelect,
    });

    return expenses.map(toExpenseDto);
  }

  async getExpenseById(
    userId: string,
    expenseId: string,
  ): Promise<ExpenseDto> {
    const expense = await prisma.expense.findFirst({
      where: {
        id: expenseId,
        userId,
      },
      select: expenseSelect,
    });

    if (!expense) {
      throw new AppError(404, 'Expense not found');
    }

    return toExpenseDto(expense);
  }

  async createExpense(
    userId: string,
    dto: CreateExpenseDto,
  ): Promise<ExpenseDto> {
    if (!dto.vehicleId) {
      throw new AppError(400, 'Vehicle is required');
    }

    if (!dto.title || dto.title.trim().length < 2) {
      throw new AppError(400, 'Title is required');
    }

    validateExpenseCategory(dto.category);
    validateAmount(dto.amount);
    validateOptionalOdometer(dto.odometer);
    validateOptionalDistanceKm(dto.distanceKm);
    validateOptionalLiters(dto.liters);

    const vehicle = await getVehicleForUser(dto.vehicleId, userId);

    const expenseDate =
      parseOptionalDate(dto.expenseDate, 'expenseDate') ?? new Date();

    const distanceKm = dto.distanceKm ?? null;

    const nextOdometer =
      distanceKm !== null
        ? vehicle.currentOdometer + distanceKm
        : dto.odometer ?? null;

    const expense = await prisma.expense.create({
      data: {
        userId,
        vehicleId: dto.vehicleId,

        title: dto.title.trim(),
        category: dto.category,
        amount: dto.amount,
        currency: dto.currency ?? 'RUB',

        odometer: nextOdometer,
        distanceKm,

        fuelType: dto.fuelType?.trim() || null,
        liters: dto.liters ?? null,

        expenseDate,
        note: dto.note?.trim() || null,
      },
      select: expenseSelect,
    });

    if (distanceKm !== null && nextOdometer !== null) {
      await updateVehicleOdometer({
        userId,
        vehicleId: dto.vehicleId,
        odometer: nextOdometer,
      });
    } else {
      await updateVehicleOdometerIfGreater({
        userId,
        vehicleId: dto.vehicleId,
        odometer: dto.odometer,
      });
    }

    return toExpenseDto(expense);
  }

  async updateExpense(
    userId: string,
    expenseId: string,
    dto: UpdateExpenseDto,
  ): Promise<ExpenseDto> {
    const existing = await prisma.expense.findFirst({
      where: {
        id: expenseId,
        userId,
      },
      select: {
        id: true,
        vehicleId: true,
        distanceKm: true,
      },
    });

    if (!existing) {
      throw new AppError(404, 'Expense not found');
    }

    if (dto.title !== undefined && dto.title.trim().length < 2) {
      throw new AppError(400, 'Title must contain at least 2 characters');
    }

    if (dto.category !== undefined) {
      validateExpenseCategory(dto.category);
    }

    if (dto.amount !== undefined) {
      validateAmount(dto.amount);
    }

    if (dto.odometer !== undefined) {
      validateOptionalOdometer(dto.odometer);
    }

    if (dto.distanceKm !== undefined) {
      validateOptionalDistanceKm(dto.distanceKm);
    }

    if (dto.liters !== undefined) {
      validateOptionalLiters(dto.liters);
    }

    const expenseDate =
      dto.expenseDate !== undefined
        ? parseOptionalDate(dto.expenseDate, 'expenseDate')
        : undefined;

    let nextOdometerFromDistance: number | undefined;

    if (dto.distanceKm !== undefined) {
      const vehicle = await getVehicleForUser(existing.vehicleId, userId);

      const oldDistance = existing.distanceKm ?? 0;
      const newDistance = dto.distanceKm ?? 0;
      const distanceDelta = newDistance - oldDistance;

      nextOdometerFromDistance = Math.max(
        0,
        vehicle.currentOdometer + distanceDelta,
      );
    }

    const expense = await prisma.expense.update({
      where: {
        id: expenseId,
      },
      data: {
        ...(dto.title !== undefined
          ? {
              title: dto.title.trim(),
            }
          : {}),

        ...(dto.category !== undefined
          ? {
              category: dto.category,
            }
          : {}),

        ...(dto.amount !== undefined
          ? {
              amount: dto.amount,
            }
          : {}),

        ...(dto.currency !== undefined
          ? {
              currency: dto.currency,
            }
          : {}),

        ...(dto.distanceKm !== undefined
          ? {
              distanceKm: dto.distanceKm,
              odometer: nextOdometerFromDistance ?? null,
            }
          : {}),

        ...(dto.distanceKm === undefined && dto.odometer !== undefined
          ? {
              odometer: dto.odometer,
            }
          : {}),

        ...(dto.fuelType !== undefined
          ? {
              fuelType: dto.fuelType?.trim() || null,
            }
          : {}),

        ...(dto.liters !== undefined
          ? {
              liters: dto.liters,
            }
          : {}),

        ...(expenseDate !== undefined
          ? {
              expenseDate,
            }
          : {}),

        ...(dto.note !== undefined
          ? {
              note: dto.note?.trim() || null,
            }
          : {}),
      },
      select: expenseSelect,
    });

    if (nextOdometerFromDistance !== undefined) {
      await updateVehicleOdometer({
        userId,
        vehicleId: existing.vehicleId,
        odometer: nextOdometerFromDistance,
      });
    } else if (dto.odometer !== undefined) {
      await recalculateVehicleOdometer({
        userId,
        vehicleId: existing.vehicleId,
      });
    }

    return toExpenseDto(expense);
  }

  async deleteExpense(
    userId: string,
    expenseId: string,
  ): Promise<{ success: boolean }> {
    const existing = await prisma.expense.findFirst({
      where: {
        id: expenseId,
        userId,
      },
      select: {
        id: true,
        vehicleId: true,
        odometer: true,
        distanceKm: true,
      },
    });

    if (!existing) {
      throw new AppError(404, 'Expense not found');
    }

    await prisma.expense.delete({
      where: {
        id: expenseId,
      },
    });

    if (existing.distanceKm !== null) {
      const vehicle = await getVehicleForUser(existing.vehicleId, userId);

      const nextOdometer = Math.max(
        0,
        vehicle.currentOdometer - existing.distanceKm,
      );

      await updateVehicleOdometer({
        userId,
        vehicleId: existing.vehicleId,
        odometer: nextOdometer,
      });
    } else if (existing.odometer !== null) {
      await recalculateVehicleOdometer({
        userId,
        vehicleId: existing.vehicleId,
      });
    }

    return {
      success: true,
    };
  }

  async getSummary(
    userId: string,
    query: Record<string, unknown>,
  ): Promise<ExpenseSummaryDto> {
    const vehicleId = getStringQueryParam(query, 'vehicleId');

    const dateFrom = parseOptionalDate(query.dateFrom, 'dateFrom');
    const dateTo = parseOptionalDate(query.dateTo, 'dateTo');

    const vehicleForSummary = vehicleId
      ? await getVehicleForUser(vehicleId, userId)
      : null;

    const where: Prisma.ExpenseWhereInput = {
      userId,
      ...(vehicleId ? { vehicleId } : {}),
      ...(dateFrom || dateTo
        ? {
            expenseDate: {
              ...(dateFrom ? { gte: dateFrom } : {}),
              ...(dateTo ? { lt: dateTo } : {}),
            },
          }
        : {}),
    };

    const result = await prisma.expense.aggregate({
      where,
      _sum: {
        amount: true,
        liters: true,
        distanceKm: true,
      },
      _count: {
        id: true,
      },
      _min: {
        odometer: true,
      },
      _max: {
        odometer: true,
      },
    });

    const latestExpenseWithOdometer = await prisma.expense.findFirst({
      where: {
        userId,
        ...(vehicleId ? { vehicleId } : {}),
        odometer: {
          not: null,
        },
      },
      orderBy: {
        odometer: 'desc',
      },
      select: {
        odometer: true,
      },
    });

    const totalAmount = Number(result._sum.amount ?? 0);
    const totalFuelLiters = Number(result._sum.liters ?? 0);
    const totalDistanceKm = Number(result._sum.distanceKm ?? 0);

    const minOdometer: number | null = result._min.odometer ?? null;
    const maxOdometer: number | null = result._max.odometer ?? null;

    const fallbackPeriodDistance =
      minOdometer !== null &&
      maxOdometer !== null &&
      maxOdometer > minOdometer
        ? maxOdometer - minOdometer
        : null;

    const periodDistance =
      totalDistanceKm > 0 ? totalDistanceKm : fallbackPeriodDistance;

    const averageFuelConsumptionPer100Km =
      periodDistance !== null && periodDistance > 0 && totalFuelLiters > 0
        ? Number(((totalFuelLiters / periodDistance) * 100).toFixed(1))
        : null;

    return {
      totalAmount,
      currency: 'RUB',
      count: result._count.id,
      periodLabel: 'За выбранный период',

      currentOdometer:
        vehicleForSummary?.currentOdometer ??
        latestExpenseWithOdometer?.odometer ??
        null,

      periodDistance,

      totalFuelLiters,
      averageFuelConsumptionPer100Km,
    };
  }
}

export const expensesService = new ExpensesService();