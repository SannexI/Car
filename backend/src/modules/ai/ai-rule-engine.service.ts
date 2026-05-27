import { aiActionsService } from './ai-actions.service';
import { aiCommandParserService } from './ai-command-parser.service';
import { aiContextService } from './ai-context.service';

class AiRuleEngineService {
  async handleMessage(params: {
    userId: string;
    text: string;
  }): Promise<string> {
    const { userId, text } = params;

    const command = aiCommandParserService.parse(text);

    if (command) {
      return aiActionsService.executeCommand({
        userId,
        command,
      });
    }

    return this.buildRuleBasedAnswer({
      userId,
      text,
    });
  }

  private async buildRuleBasedAnswer(params: {
    userId: string;
    text: string;
  }): Promise<string> {
    const { userId, text } = params;
    const normalized = this.normalize(text);


    if (this.isTripCheckQuestion(normalized)) {
      return aiContextService.buildTripCheckAnswer(userId);
    }
    
    if (this.isCanDriveQuestion(normalized)) {
      return aiContextService.buildCanDriveAnswer(userId);
    }
    
    if (this.isPriorityPlanQuestion(normalized)) {
      return aiContextService.buildPriorityPlanAnswer(userId);
    }
    
    if (this.isImportantNowQuestion(normalized)) {
      return aiContextService.buildImportantNowAnswer(userId);
    }

    if (this.isMaintenanceQuestion(normalized)) {
      return aiContextService.buildMaintenanceAnswer(userId);
    }

    if (this.isDiagnosticsQuestion(normalized)) {
      return aiContextService.buildDiagnosticsAnswer(userId);
    }

    if (this.isExpensesQuestion(normalized)) {
      return aiContextService.buildExpensesAnswer(userId);
    }

    if (this.isDocumentsQuestion(normalized)) {
      return aiContextService.buildDocumentsAnswer(userId);
    }

    

    if (this.isOdometerQuestion(normalized)) {
      return aiContextService.buildOdometerAnswer(userId);
    }

    if (this.isGeneralStatusQuestion(normalized)) {
      return aiContextService.buildGeneralStatusAnswer(userId);
    }

    return [
      'Я работаю в лёгком режиме без тяжёлой LLM-модели.',
      '',
      'Я могу отвечать по вашим данным из приложения и выполнять простые команды.',
      '',
      'Что можно спросить:',
      '• Что по ТО?',
      '• Проверь диагностику',
      '• Сколько расходов?',
      '• Какие документы важны?',
      '• Что с пробегом?',
      '',
      'Что можно сделать командой:',
      '• добавить расход: заправка, 92 бензин на 1300',
      '• добавь расход мойка на 800',
      '• запиши сервис замена масла на 6000',
      '• запланируй ТО завтра',
      '• напомни проверить тормоза 20 июня',
      '• добавь документ ОСАГО до 20 июня',
      '• добавь страховку до 15.07.2026',
      '• запиши права до 2030 года',
      '• добавь диагностику check engine критично',
      '• запиши ошибку P0301 пропуски зажигания',
      '• добавь проблему: троит двигатель',
    ].join('\n');
  }

  private isMaintenanceQuestion(text: string): boolean {
    return (
      text.includes('что по то') ||
      text.includes('по то') ||
      text.includes('техобслуж') ||
      text.includes('обслужив') ||
      text.includes('сервис') ||
      text.includes('календар') ||
      text.includes('ближайшее то') ||
      text.includes('плановое то')
    );
  }


  private isImportantNowQuestion(text: string): boolean {
    return (
      text.includes('что сейчас важно') ||
      text.includes('что важно') ||
      text.includes('важное сейчас') ||
      text.includes('главное сейчас') ||
      text.includes('что по машине') ||
      text.includes('что по авто')
    );
  }
  
  private isTripCheckQuestion(text: string): boolean {
    return (
      text.includes('перед поездкой') ||
      text.includes('перед дальней поездкой') ||
      text.includes('что проверить перед поездкой') ||
      text.includes('что проверить в дорогу') ||
      text.includes('проверить перед дорогой') ||
      text.includes('собираюсь в дорогу')
    );
  }
  
  private isCanDriveQuestion(text: string): boolean {
    return (
      text.includes('можно ли ехать') ||
      text.includes('можно ехать') ||
      text.includes('безопасно ехать') ||
      text.includes('можно ли ездить') ||
      text.includes('опасно ли ехать')
    );
  }
  
  private isPriorityPlanQuestion(text: string): boolean {
    return (
      text.includes('что сделать в первую очередь') ||
      text.includes('с чего начать') ||
      text.includes('план действий') ||
      text.includes('приоритет') ||
      text.includes('что сначала')
    );
  }

  private isDiagnosticsQuestion(text: string): boolean {
    return (
      text.includes('проверь диагност') ||
      text.includes('диагност') ||
      text.includes('ошиб') ||
      text.includes('check engine') ||
      text.includes('чек engine') ||
      text.includes('проблем')
    );
  }

  private isExpensesQuestion(text: string): boolean {
    return (
      text.includes('сколько расходов') ||
      text.includes('сводка расходов') ||
      text.includes('что по расход') ||
      text.includes('расходы') ||
      text.includes('затраты') ||
      text.includes('траты') ||
      text.includes('бензин') ||
      text.includes('заправки')
    );
  }

  private isDocumentsQuestion(text: string): boolean {
    return (
      text.includes('какие документы') ||
      text.includes('документы важ') ||
      text.includes('документ') ||
      text.includes('осаго') ||
      text.includes('страхов') ||
      text.includes('права') ||
      text.includes('птс') ||
      text.includes('стс')
    );
  }

  private isOdometerQuestion(text: string): boolean {
    return (
      text.includes('что с пробег') ||
      text.includes('пробег') ||
      text.includes('одометр') ||
      text.includes('километраж') ||
      text.includes('сколько проехал')
    );
  }

  private isGeneralStatusQuestion(text: string): boolean {
    return (
      text.includes('что важно') ||
      text.includes('что сейчас важно') ||
      text.includes('что проверить') ||
      text.includes('состояние авто') ||
      text.includes('состояние машины') ||
      text.includes('что с машиной') ||
      text.includes('что с авто')
    );
  }

  private normalize(text: string): string {
    return text
      .toLowerCase()
      .replace(/ё/g, 'е')
      .replace(/\s+/g, ' ')
      .trim();
  }
}

export const aiRuleEngineService = new AiRuleEngineService();