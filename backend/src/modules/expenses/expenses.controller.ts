import { RequestHandler, Response } from 'express';

import { AppError } from '../../shared/errors/app-error';
import { getAuthUser } from '../../shared/middlewares/auth.middleware';
import { getRequiredParam } from '../../shared/http/get-required-param';

import { expensesService } from './expenses.service';
import { CreateExpenseDto, UpdateExpenseDto } from './dto/expense.dto';

function handleControllerError(error: unknown, res: Response): void {
  if (error instanceof AppError) {
    res.status(error.statusCode).json({
      message: error.message,
    });
    return;
  }

  console.error(error);

  res.status(500).json({
    message: 'Internal server error',
  });
}

const getExpenses: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const expenses = await expensesService.getExpenses(
      user.id,
      req.query as Record<string, unknown>,
    );

    res.status(200).json({
      expenses,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getSummary: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const summary = await expensesService.getSummary(
      user.id,
      req.query as Record<string, unknown>,
    );

    res.status(200).json({
      summary,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getMeta: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);

    const meta = await expensesService.getMeta(user.id);

    res.status(200).json({
      meta,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const getExpenseById: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const expenseId = getRequiredParam(req, 'id');

    const expense = await expensesService.getExpenseById(user.id, expenseId);

    res.status(200).json({
      expense,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const createExpense: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const dto = (req.body ?? {}) as CreateExpenseDto;

    const expense = await expensesService.createExpense(user.id, dto);

    res.status(201).json({
      expense,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const updateExpense: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const expenseId = getRequiredParam(req, 'id');
    const dto = (req.body ?? {}) as UpdateExpenseDto;

    const expense = await expensesService.updateExpense(
      user.id,
      expenseId,
      dto,
    );

    res.status(200).json({
      expense,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

const deleteExpense: RequestHandler = async (req, res): Promise<void> => {
  try {
    const user = getAuthUser(req);
    const expenseId = getRequiredParam(req, 'id');

    await expensesService.deleteExpense(user.id, expenseId);

    res.status(200).json({
      success: true,
    });
  } catch (error) {
    handleControllerError(error, res);
  }
};

export const expensesController = {
  getExpenses,
  getSummary,
  getMeta,
  getExpenseById,
  createExpense,
  updateExpense,
  deleteExpense,
};