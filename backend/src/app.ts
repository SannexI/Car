import express, {Request, Response} from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import cookieParser from 'cookie-parser';
import { authRoutes } from './modules/auth/auth.routers';
import { vehiclesRoutes } from './modules/vehicles/vehicles.routes';
import { expensesRoutes } from './modules/expenses/expenses.routes';
import { calendarRoutes } from './modules/calendar/calendar.routes';
import { documentsRoutes } from './modules/documents/documents.routes';
import { diagnosticsRoutes } from './modules/diagnostics/diagnostics.routes';
import { settingsRoutes } from './modules/settings/settings.routes';
import { notificationsRoutes } from './modules/notifications/notification.routes';
import { pushDevicesRoutes } from './modules/notifications/push-devices.routes';
import { aiRoutes } from './modules/ai/ai.routes';

dotenv.config();
export const app = express();

app.use(cors({
  origin: true,
  credentials: true,
  exposedHeaders: [
    'Content-Disposition',
    'Content-Type',
    'Content-Length',
    'X-File-Name',
  ],
}));
app.use(cookieParser());
app.use(express.json());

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
app.use('/api/diagnostics', diagnosticsRoutes);
app.use('/api/settings', settingsRoutes);
app.use('/api/notifications', notificationsRoutes);
app.use('/api/push/devices', pushDevicesRoutes);
app.use('/api/ai', aiRoutes);

app.use((req: Request, res: Response) => {
  res.status(404).json({
    message: `Route not found: ${req.method} ${req.originalUrl}`,
  });
});

