import express, {Request, Response} from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { authRoutes } from './modules/auth/auth.routers';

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

