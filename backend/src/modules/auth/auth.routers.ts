import { Router } from "express";
import { authController } from "./auth.controller";
import { authMiddleware } from "../../shared/middlewares/auth.middleware";

export const authRoutes = Router();

authRoutes.post('/register', authController.register);
authRoutes.post('/login', authController.login);

authRoutes.get('/me', authMiddleware, authController.me);
authRoutes.patch('/me', authMiddleware, authController.updateMe);

authRoutes.patch(
  '/change-password',
  authMiddleware,
  authController.changePassword
);

authRoutes.post('/forgot-password', authController.forgotPassword);
authRoutes.post('/reset-password', authController.resetPassword);

authRoutes.post('/logout', authMiddleware, authController.logout);