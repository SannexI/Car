import express, {Request, Response} from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { authRoutes } from './modules/auth/auth.routers';
import { vehiclesRoutes } from './modules/vehicles/vehicles.routes';
import { expensesRoutes } from './modules/expenses/expenses.routes';
import { calendarRoutes } from './modules/calendar/calendar.routes';
import { documentsRoutes } from './modules/documents/documents.routes';
import path from 'path';

dotenv.config();
export const app = express();

app.use(cors());
app.use(express.json())

app.get('/', (_req: Request, res: Response) => {
    res.redirect('/health');
});
  
  app.get('/health', (_req: Request, res: Response) => {
    res.json({
      status: 'ok',
      message: 'Backend is running',
    });
});

app.use('/api/auth', authRoutes);
app.use('/api/vehicles', vehiclesRoutes);
app.use('/api/expenses', expensesRoutes);
app.use('/api/calendar', calendarRoutes);
app.use('/api/documents', documentsRoutes);

