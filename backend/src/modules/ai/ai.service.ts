import { AiMessageRole } from '@prisma/client';

import { prisma } from '../../prisma';
import { AppError } from '../../shared/errors/app-error';

import {
  AiMessagesListDto,
  SendAiMessageDto,
  SendAiMessageResponseDto,
} from './dto/ai.dto';

import {
  aiMessageSelect,
  toAiMessageDto,
} from './mapper/ai.mapper';

import { aiRuleEngineService } from './ai-rule-engine.service';

class AiService {
  async getMessages(userId: string): Promise<AiMessagesListDto> {
    const messages = await prisma.aiMessage.findMany({
      where: {
        userId,
      },
      select: aiMessageSelect,
      orderBy: {
        createdAt: 'asc',
      },
      take: 100,
    });

    return {
      messages: messages.map(toAiMessageDto),
    };
  }

  async sendMessage(
    userId: string,
    dto: SendAiMessageDto,
  ): Promise<SendAiMessageResponseDto> {
    await this.ensureUserExists(userId);

    const assistantAnswer = await aiRuleEngineService.handleMessage({
      userId,
      text: dto.text,
    });

    const [userMessage, assistantMessage] = await prisma.$transaction([
      prisma.aiMessage.create({
        data: {
          userId,
          role: AiMessageRole.USER,
          content: dto.text,
        },
        select: aiMessageSelect,
      }),
      prisma.aiMessage.create({
        data: {
          userId,
          role: AiMessageRole.ASSISTANT,
          content: assistantAnswer,
        },
        select: aiMessageSelect,
      }),
    ]);

    const messages = await prisma.aiMessage.findMany({
      where: {
        userId,
      },
      select: aiMessageSelect,
      orderBy: {
        createdAt: 'asc',
      },
      take: 100,
    });

    return {
      userMessage: toAiMessageDto(userMessage),
      assistantMessage: toAiMessageDto(assistantMessage),
      messages: messages.map(toAiMessageDto),
    };
  }

  async clearMessages(userId: string): Promise<AiMessagesListDto> {
    await prisma.aiMessage.deleteMany({
      where: {
        userId,
      },
    });

    return {
      messages: [],
    };
  }

  private async ensureUserExists(userId: string): Promise<void> {
    const user = await prisma.user.findUnique({
      where: {
        id: userId,
      },
      select: {
        id: true,
      },
    });

    if (!user) {
      throw new AppError(404, 'Пользователь не найден');
    }
  }
}

export const aiService = new AiService();