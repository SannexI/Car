import { AiMessageRole, Prisma } from '@prisma/client';

import { AiMessageDto } from '../dto/ai.dto';

export const aiMessageSelect = Prisma.validator<Prisma.AiMessageSelect>()({
  id: true,
  role: true,
  content: true,
  createdAt: true,
  updatedAt: true,
});

export type AiMessagePayload = Prisma.AiMessageGetPayload<{
  select: typeof aiMessageSelect;
}>;

export function toAiMessageDto(message: AiMessagePayload): AiMessageDto {
  return {
    id: message.id,
    text: message.content,
    isUser: message.role === AiMessageRole.USER,
    role: message.role,
    createdAt: message.createdAt.toISOString(),
    updatedAt: message.updatedAt.toISOString(),
  };
}