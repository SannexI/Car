import { Router } from 'express';
import { authMiddleware } from '../../shared/middlewares/auth.middleware';
import { expensesController } from './expenses.controller';

export const expensesRoutes = Router();

expensesRoutes.use(authMiddleware);

expensesRoutes.get('/', expensesController.getExpenses);
expensesRoutes.post('/', expensesController.createExpense);

expensesRoutes.get('/summary', expensesController.getSummary);
expensesRoutes.get('/meta', expensesController.getMeta);

expensesRoutes.get('/:id', expensesController.getExpenseById);
expensesRoutes.patch('/:id', expensesController.updateExpense);
expensesRoutes.delete('/:id', expensesController.deleteExpense);