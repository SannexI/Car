type OllamaChatMessage = {
  role: 'system' | 'user' | 'assistant';
  content: string;
};

type OllamaChatResponse = {
  message?: {
    role?: string;
    content?: string;
  };
  done?: boolean;
};

class AiLocalLlmService {
  private getBaseUrl(): string {
    return process.env.OLLAMA_BASE_URL || 'http://localhost:11434';
  }

  private getModel(): string {
    return process.env.OLLAMA_MODEL || 'llama3.2';
  }

  private getKeepAlive(): string | number {
    return process.env.OLLAMA_KEEP_ALIVE ?? 0;
  }

  async generateAssistantAnswer(params: {
    userMessage: string;
    recentMessages: {
      role: 'user' | 'assistant';
      content: string;
    }[];
  }): Promise<string> {
    try {
      const messages: OllamaChatMessage[] = [
        {
          role: 'system',
          content:
            'Ты виртуальный автомобильный помощник в приложении для контроля обслуживания автомобиля. ' +
            'Отвечай по-русски, понятно, спокойно и практично. ' +
            'Не выдумывай данные автомобиля, если их нет в контексте. ' +
            'Если вопрос связан с опасной поломкой, тормозами, рулевым управлением, двигателем или электрикой, советуй обратиться к специалисту.',
        },
        ...params.recentMessages,
        {
          role: 'user',
          content: params.userMessage,
        },
      ];

      const response = await fetch(`${this.getBaseUrl()}/api/chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: this.getModel(),
          stream: false,
          keep_alive: this.getKeepAlive(),
          messages,
        }),
      });

      if (!response.ok) {
        console.error('[ollama:error]', response.status, await response.text());

        return this.buildFallbackAnswer(params.userMessage);
      }

      const data = (await response.json()) as OllamaChatResponse;
      const answer = data.message?.content?.trim();

      if (!answer) {
        return this.buildFallbackAnswer(params.userMessage);
      }

      return answer;
    } catch (error) {
      console.error('[ollama:request:error]', error);

      return this.buildFallbackAnswer(params.userMessage);
    }
  }

  private buildFallbackAnswer(userMessage: string): string {
    const normalized = userMessage.toLowerCase();

    if (
      normalized.includes('то') ||
      normalized.includes('обслуж') ||
      normalized.includes('масло')
    ) {
      return 'Локальная AI-модель сейчас недоступна. Но перед обслуживанием стоит проверить масло, фильтры, тормозную жидкость, состояние шин и ближайшие события календаря ТО.';
    }

    if (
      normalized.includes('ошиб') ||
      normalized.includes('диагност') ||
      normalized.includes('p0301') ||
      normalized.includes('р0301')
    ) {
      return 'Локальная AI-модель сейчас недоступна. По диагностике важно смотреть код ошибки, критичность, пробег и повторяемость проблемы. Если ошибка критичная, лучше не затягивать с проверкой.';
    }

    if (
      normalized.includes('расход') ||
      normalized.includes('бенз') ||
      normalized.includes('топлив')
    ) {
      return 'Локальная AI-модель сейчас недоступна. По расходам стоит смотреть динамику по месяцам, пробег, тип топлива и крупные категории затрат.';
    }

    return 'Локальная AI-модель сейчас недоступна. Проверь, что Ollama запущена, модель скачана и OLLAMA_BASE_URL указан правильно.';
  }
}

export const aiLocalLlmService = new AiLocalLlmService();