import { AppError } from '../../../shared/errors/app-error';
import { SendAiMessageDto } from '../dto/ai.dto';

const MAX_AI_MESSAGE_LENGTH = 2000;

export function validateSendAiMessageDto(
  body: unknown,
): SendAiMessageDto {
  if (typeof body !== 'object' || body === null) {
    throw new AppError(400, 'Тело запроса должно быть объектом');
  }

  const candidate = body as Partial<SendAiMessageDto>;

  if (typeof candidate.text !== 'string') {
    throw new AppError(400, 'Сообщение должно быть текстом');
  }

  const text = candidate.text.trim();

  if (text.length < 1) {
    throw new AppError(400, 'Сообщение не может быть пустым');
  }

  if (text.length > MAX_AI_MESSAGE_LENGTH) {
    throw new AppError(
      400,
      `Сообщение слишком длинное. Максимум ${MAX_AI_MESSAGE_LENGTH} символов`,
    );
  }

  return {
    text,
  };
}