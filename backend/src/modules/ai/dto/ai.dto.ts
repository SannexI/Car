import { AiMessageRole } from '@prisma/client';

export interface AiMessageDto {
  id: string;
  text: string;
  isUser: boolean;
  role: AiMessageRole;
  createdAt: string;
  updatedAt: string;
}

export interface SendAiMessageDto {
  text: string;
}

export interface AiMessagesListDto {
  messages: AiMessageDto[];
}

export interface SendAiMessageResponseDto {
  userMessage: AiMessageDto;
  assistantMessage: AiMessageDto;
  messages: AiMessageDto[];
}