import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import jwt, { SignOptions } from 'jsonwebtoken';
import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import {
  RegisterRequestDto,
  RegisterResponseDto,
} from './dto/register.dto';

import {
  LoginRequestDto,
  LoginResponseDto,
  MeResponseDto,
  UpdateMeRequestDto,
  UpdateMeResponseDto,
  ChangePasswordRequestDto,
  ChangePasswordResponseDto,
  ForgotPasswordRequestDto,
  ForgotPasswordResponseDto,
  ResetPasswordRequestDto,
  ResetPasswordResponseDto,
  LogoutResponseDto,
} from './dto/auth.dto';

import { PublicUserDto } from './dto/common.dto';

const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const usernameRegex = /^[a-zA-Z0-9_]{3,20}$/;
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$/;

const publicUserSelect = {
  id: true,
  email: true,
  username: true,
  avatarUrl: true,
  createdAt: true,
  updatedAt: true,
} as const;

type PublicUserFromDb = {
  id: string;
  email: string;
  username: string;
  avatarUrl: string | null;
  createdAt: Date;
  updatedAt: Date;
};

function isNonEmptyString(value: unknown): value is string {
  return typeof value === 'string' && value.trim().length > 0;
}

function validateEmail(email: string): void {
  if (email.length > 30 || !emailRegex.test(email)) {
    throw new AppError(400, 'Email has invalid format');
  }
}

function validateUsername(username: string): void {
  if (!usernameRegex.test(username)) {
    throw new AppError(
      400,
      'Username must be 3-20 characters and contain only letters, numbers and underscore'
    );
  }
}

function validatePassword(password: string, fieldName = 'Password'): void {
  if (!passwordRegex.test(password)) {
    throw new AppError(
      400,
      `${fieldName} must be at least 8 characters and contain uppercase letter, lowercase letter, number and special character`
    );
  }
}

function validateAvatarUrl(avatarUrl: unknown): void {
  if (avatarUrl === undefined || avatarUrl === null) {
    return;
  }

  if (typeof avatarUrl !== 'string' || avatarUrl.trim().length === 0) {
    throw new AppError(400, 'Avatar URL has invalid format');
  }

  try {
    const url = new URL(avatarUrl);

    if (url.protocol !== 'http:' && url.protocol !== 'https:') {
      throw new Error();
    }
  } catch {
    throw new AppError(400, 'Avatar URL has invalid format');
  }
}

function toPublicUserDto(user: PublicUserFromDb): PublicUserDto {
  return {
    id: user.id,
    email: user.email,
    username: user.username,
    avatarUrl: user.avatarUrl,
    createdAt: user.createdAt.toISOString(),
    updatedAt: user.updatedAt.toISOString(),
  };
}

function createAccessToken(user: { id: string; email: string }): string {
  const jwtSecret = process.env.JWT_SECRET;

  if (!jwtSecret) {
    throw new AppError(500, 'JWT_SECRET is not configured');
  }

  const jwtOptions: SignOptions = {
    expiresIn: '7d',
  };

  return jwt.sign(
    {
      userId: user.id,
      email: user.email,
    },
    jwtSecret,
    jwtOptions
  );
}

function hashToken(token: string): string {
  return crypto.createHash('sha256').update(token).digest('hex');
}

async function hashPassword(password: string) {
  const passwordSalt = await bcrypt.genSalt(12);
  const passwordHash = await bcrypt.hash(password, passwordSalt);

  return {
    passwordSalt,
    passwordHash,
  };
}

export const authService = {
  async register(input: RegisterRequestDto): Promise<RegisterResponseDto> {
    if (
      !isNonEmptyString(input.email) ||
      !isNonEmptyString(input.username) ||
      !isNonEmptyString(input.password)
    ) {
      throw new AppError(400, 'Email, username and password are required');
    }

    const email = input.email.trim().toLowerCase();
    const username = input.username.trim();
    const password = input.password;

    validateEmail(email);
    validateUsername(username);
    validatePassword(password);

    const existingUser = await prisma.user.findFirst({
      where: {
        OR: [{ email }, { username }],
      },
    });

    if (existingUser) {
      throw new AppError(409, 'User with this email or username already exists');
    }

    const { passwordHash, passwordSalt } = await hashPassword(password);

    const user = await prisma.user.create({
      data: {
        email,
        username,
        passwordHash,
        passwordSalt,
        passwordUpdatedAt: new Date(),
      },
      select: publicUserSelect,
    });

    const token = createAccessToken(user);

    return {
      user: toPublicUserDto(user),
      token,
    };
  },

  async login(input: LoginRequestDto): Promise<LoginResponseDto> {
    if (!isNonEmptyString(input.email) || !isNonEmptyString(input.password)) {
      throw new AppError(400, 'Email and password are required');
    }

    const identifier = input.email.trim();
    const password = input.password;

    const user = await prisma.user.findFirst({
      where: {
        OR: [
          {email: identifier.toLowerCase()},
          {username: identifier},
        ],
      },
    });

    if (!user) {
      throw new AppError(401, 'Invalid email or password');
    }

    const isPasswordValid = await bcrypt.compare(password, user.passwordHash);

    if (!isPasswordValid) {
      throw new AppError(401, 'Invalid email or password');
    }

    const token = createAccessToken(user);

    return {
      user: toPublicUserDto(user),
      token,
    };
  },

  async me(userId: string): Promise<MeResponseDto> {
    const user = await prisma.user.findUnique({
      where: {
        id: userId,
      },
      select: publicUserSelect,
    });

    if (!user) {
      throw new AppError(404, 'User not found');
    }

    return {
      user: toPublicUserDto(user),
    };
  },

  async updateMe(
    userId: string,
    input: UpdateMeRequestDto
  ): Promise<UpdateMeResponseDto> {
    const data: {
      username?: string;
      avatarUrl?: string | null;
    } = {};

    if (input.username !== undefined) {
      if (!isNonEmptyString(input.username)) {
        throw new AppError(400, 'Username cannot be empty');
      }

      const username = input.username.trim();

      validateUsername(username);

      const existingUser = await prisma.user.findFirst({
        where: {
          username,
          NOT: {
            id: userId,
          },
        },
      });

      if (existingUser) {
        throw new AppError(409, 'Username already exists');
      }

      data.username = username;
    }

    if (input.avatarUrl !== undefined) {
      validateAvatarUrl(input.avatarUrl);

      data.avatarUrl =
        input.avatarUrl === null ? null : input.avatarUrl.trim();
    }

    if (Object.keys(data).length === 0) {
      throw new AppError(400, 'Nothing to update');
    }

    const user = await prisma.user.update({
      where: {
        id: userId,
      },
      data,
      select: publicUserSelect,
    });

    return {
      user: toPublicUserDto(user),
    };
  },

  async changePassword(
    userId: string,
    input: ChangePasswordRequestDto
  ): Promise<ChangePasswordResponseDto> {
    if (
      !isNonEmptyString(input.currentPassword) ||
      !isNonEmptyString(input.newPassword)
    ) {
      throw new AppError(400, 'Current password and new password are required');
    }

    const currentPassword = input.currentPassword;
    const newPassword = input.newPassword;

    validatePassword(newPassword, 'New password');

    if (currentPassword === newPassword) {
      throw new AppError(
        400,
        'New password must be different from current password'
      );
    }

    const user = await prisma.user.findUnique({
      where: {
        id: userId,
      },
    });

    if (!user) {
      throw new AppError(404, 'User not found');
    }

    const isCurrentPasswordValid = await bcrypt.compare(
      currentPassword,
      user.passwordHash
    );

    if (!isCurrentPasswordValid) {
      throw new AppError(401, 'Current password is incorrect');
    }

    const { passwordHash, passwordSalt } = await hashPassword(newPassword);

    await prisma.user.update({
      where: {
        id: userId,
      },
      data: {
        passwordHash,
        passwordSalt,
        passwordUpdatedAt: new Date(),
      },
    });

    return {
      message: 'Password changed successfully',
    };
  },

  async forgotPassword(
    input: ForgotPasswordRequestDto
  ): Promise<ForgotPasswordResponseDto> {
    if (!isNonEmptyString(input.email)) {
      throw new AppError(400, 'Email is required');
    }

    const email = input.email.trim().toLowerCase();

    validateEmail(email);

    const user = await prisma.user.findUnique({
      where: {
        email,
      },
    });

    const message = 'If user exists, reset token has been generated';

    if (!user) {
      return {
        message,
      };
    }

    const resetToken = crypto.randomBytes(32).toString('hex');
    const resetPasswordTokenHash = hashToken(resetToken);
    const resetPasswordExpiresAt = new Date(Date.now() + 15 * 60 * 1000);

    await prisma.user.update({
      where: {
        id: user.id,
      },
      data: {
        resetPasswordTokenHash,
        resetPasswordExpiresAt,
      },
    });

    if (process.env.NODE_ENV === 'production') {
      return {
        message,
      };
    }

    return {
      message,
      devResetToken: resetToken,
    };
  },

  async resetPassword(
    input: ResetPasswordRequestDto
  ): Promise<ResetPasswordResponseDto> {
    if (
      !isNonEmptyString(input.token) ||
      !isNonEmptyString(input.newPassword)
    ) {
      throw new AppError(400, 'Token and new password are required');
    }

    const token = input.token;
    const newPassword = input.newPassword;

    validatePassword(newPassword, 'New password');

    const resetPasswordTokenHash = hashToken(token);

    const user = await prisma.user.findFirst({
      where: {
        resetPasswordTokenHash,
        resetPasswordExpiresAt: {
          gt: new Date(),
        },
      },
    });

    if (!user) {
      throw new AppError(400, 'Invalid or expired reset token');
    }

    const { passwordHash, passwordSalt } = await hashPassword(newPassword);

    await prisma.user.update({
      where: {
        id: user.id,
      },
      data: {
        passwordHash,
        passwordSalt,
        passwordUpdatedAt: new Date(),
        resetPasswordTokenHash: null,
        resetPasswordExpiresAt: null,
      },
    });

    return {
      message: 'Password reset successfully',
    };
  },

  async logout(): Promise<LogoutResponseDto> {
    return {
      message: 'Logged out successfully. Remove token on client.',
    };
  },
};