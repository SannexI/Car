import 'package:flutter/material.dart';

enum AiFastCommandMode {
  none,

  expenseMenu,
  expenseFuel,
  expenseService,
  expenseOther,

  calendarMenu,
  calendarService,
  calendarCheck,
  calendarOther,

  documentMenu,
  documentOsago,
  documentCasco,
  documentLicense,
  documentSts,
  documentPts,
  documentOther,

  diagnosticMenu,
  diagnosticError,
  diagnosticProblem,
  diagnosticCritical,

  otherCommandsMenu,
}

class AiAssistantActionsPanel extends StatelessWidget {
  final AiFastCommandMode mode;
  final ValueChanged<String> onQuestionSelected;
  final ValueChanged<AiFastCommandMode> onModeChanged;
  final VoidCallback onCancelMode;

  const AiAssistantActionsPanel({
    super.key,
    required this.mode,
    required this.onQuestionSelected,
    required this.onModeChanged,
    required this.onCancelMode,
  });

  @override
  Widget build(BuildContext context) {
    if (mode == AiFastCommandMode.expenseMenu) {
      return _buildExpenseTypeMenu();
    }

    if (mode == AiFastCommandMode.calendarMenu) {
      return _buildCalendarTypeMenu();
    }

    if (mode == AiFastCommandMode.documentMenu) {
      return _buildDocumentTypeMenu();
    }

    if (mode == AiFastCommandMode.diagnosticMenu) {
      return _buildDiagnosticTypeMenu();
    }

    if (mode == AiFastCommandMode.otherCommandsMenu) {
      return _buildOtherCommandsMenu();
    }

    if (mode != AiFastCommandMode.none) {
      return _buildInstruction();
    }

    return _buildDefaultActions();
  }

  Widget _buildDefaultActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            switch (index) {
              case 0:
                return _chip(
                  text: 'Добавить расход',
                  icon: Icons.add_rounded,
                  isPrimary: true,
                  onTap: () => onModeChanged(AiFastCommandMode.expenseMenu),
                );

              case 1:
                return _chip(
                  text: 'Календарь',
                  icon: Icons.calendar_month_rounded,
                  isPrimary: true,
                  onTap: () => onModeChanged(AiFastCommandMode.calendarMenu),
                );

              case 2:
                return _chip(
                  text: 'Документ',
                  icon: Icons.description_outlined,
                  isPrimary: true,
                  onTap: () => onModeChanged(AiFastCommandMode.documentMenu),
                );

              case 3:
                return _chip(
                  text: 'Диагностика',
                  icon: Icons.car_repair_rounded,
                  isPrimary: true,
                  onTap: () => onModeChanged(AiFastCommandMode.diagnosticMenu),
                );

              default:
                return _chip(
                  text: 'Другие команды',
                  icon: Icons.more_horiz_rounded,
                  onTap: () => onModeChanged(AiFastCommandMode.otherCommandsMenu),
                );
            }
          },
        ),
      ),
    );
  }

  Widget _buildOtherCommandsMenu() {
    return _menuPanel(
      title: 'Другие команды',
      subtitle: 'Здесь быстрые вопросы, которые подгружают данные из приложения.',
      children: [
        _questionChip(
          text: 'Что сейчас важно?',
          icon: Icons.priority_high_rounded,
        ),
        _questionChip(
          text: 'Перед поездкой',
          icon: Icons.route_rounded,
        ),
        _questionChip(
          text: 'Можно ли ехать?',
          icon: Icons.health_and_safety_outlined,
        ),
        _questionChip(
          text: 'Что сначала?',
          icon: Icons.playlist_add_check_rounded,
        ),
        _questionChip(
          text: 'Что по ТО?',
          icon: Icons.build_circle_outlined,
        ),
        _questionChip(
          text: 'Проверь диагностику',
          icon: Icons.car_repair_rounded,
        ),
        _questionChip(
          text: 'Сколько расходов?',
          icon: Icons.payments_outlined,
        ),
        _questionChip(
          text: 'Какие документы важны?',
          icon: Icons.description_outlined,
        ),
        _questionChip(
          text: 'Что с пробегом?',
          icon: Icons.speed_rounded,
        ),
        _chip(
          text: 'Отмена',
          icon: Icons.close_rounded,
          onTap: onCancelMode,
        ),
      ],
    );
  }

  Widget _buildExpenseTypeMenu() {
    return _menuPanel(
      title: 'Какой расход добавить?',
      subtitle: 'Выберите тип, а потом заполните короткую форму в поле ввода.',
      children: [
        _chip(
          text: 'Заправка',
          icon: Icons.local_gas_station_rounded,
          isPrimary: true,
          onTap: () => onModeChanged(AiFastCommandMode.expenseFuel),
        ),
        _chip(
          text: 'Сервис',
          icon: Icons.build_rounded,
          onTap: () => onModeChanged(AiFastCommandMode.expenseService),
        ),
        _chip(
          text: 'Прочее',
          icon: Icons.receipt_long_rounded,
          onTap: () => onModeChanged(AiFastCommandMode.expenseOther),
        ),
        _chip(
          text: 'Отмена',
          icon: Icons.close_rounded,
          onTap: onCancelMode,
        ),
      ],
    );
  }

  Widget _buildCalendarTypeMenu() {
    return _menuPanel(
      title: 'Что добавить в календарь?',
      subtitle: 'Выберите тип события, потом укажите дату или короткое описание.',
      children: [
        _chip(
          text: 'ТО / сервис',
          icon: Icons.build_circle_outlined,
          isPrimary: true,
          onTap: () => onModeChanged(AiFastCommandMode.calendarService),
        ),
        _chip(
          text: 'Проверка',
          icon: Icons.fact_check_outlined,
          onTap: () => onModeChanged(AiFastCommandMode.calendarCheck),
        ),
        _chip(
          text: 'Другое событие',
          icon: Icons.event_note_rounded,
          onTap: () => onModeChanged(AiFastCommandMode.calendarOther),
        ),
        _chip(
          text: 'Отмена',
          icon: Icons.close_rounded,
          onTap: onCancelMode,
        ),
      ],
    );
  }

  Widget _buildDocumentTypeMenu() {
    return _menuPanel(
      title: 'Какой документ добавить?',
      subtitle: 'Выберите тип документа, потом укажите срок действия.',
      children: [
        _chip(
          text: 'ОСАГО',
          icon: Icons.policy_outlined,
          isPrimary: true,
          onTap: () => onModeChanged(AiFastCommandMode.documentOsago),
        ),
        _chip(
          text: 'КАСКО',
          icon: Icons.verified_user_outlined,
          onTap: () => onModeChanged(AiFastCommandMode.documentCasco),
        ),
        _chip(
          text: 'Права',
          icon: Icons.badge_outlined,
          onTap: () => onModeChanged(AiFastCommandMode.documentLicense),
        ),
        _chip(
          text: 'СТС',
          icon: Icons.credit_card_rounded,
          onTap: () => onModeChanged(AiFastCommandMode.documentSts),
        ),
        _chip(
          text: 'ПТС',
          icon: Icons.article_outlined,
          onTap: () => onModeChanged(AiFastCommandMode.documentPts),
        ),
        _chip(
          text: 'Другое',
          icon: Icons.description_outlined,
          onTap: () => onModeChanged(AiFastCommandMode.documentOther),
        ),
        _chip(
          text: 'Отмена',
          icon: Icons.close_rounded,
          onTap: onCancelMode,
        ),
      ],
    );
  }

  Widget _buildDiagnosticTypeMenu() {
    return _menuPanel(
      title: 'Что добавить в диагностику?',
      subtitle: 'Выберите тип записи и опишите проблему в поле ввода.',
      children: [
        _chip(
          text: 'Код ошибки',
          icon: Icons.error_outline_rounded,
          isPrimary: true,
          onTap: () => onModeChanged(AiFastCommandMode.diagnosticError),
        ),
        _chip(
          text: 'Проблема',
          icon: Icons.report_problem_outlined,
          onTap: () => onModeChanged(AiFastCommandMode.diagnosticProblem),
        ),
        _chip(
          text: 'Критично',
          icon: Icons.warning_amber_rounded,
          onTap: () => onModeChanged(AiFastCommandMode.diagnosticCritical),
        ),
        _chip(
          text: 'Отмена',
          icon: Icons.close_rounded,
          onTap: onCancelMode,
        ),
      ],
    );
  }

  Widget _buildInstruction() {
    final data = _instructionData(mode);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF2B6BFF).withOpacity(0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _panelTitle(
              title: data.title,
              subtitle: data.subtitle,
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                data.example,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              data.explanation,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(
                  text: 'Сменить тип',
                  icon: Icons.swap_horiz_rounded,
                  onTap: () => onModeChanged(data.parentMode),
                ),
                _chip(
                  text: 'Отмена',
                  icon: Icons.close_rounded,
                  onTap: onCancelMode,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuPanel({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _panelTitle(
              title: title,
              subtitle: subtitle,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: children,
            ),
          ],
        ),
      ),
    );
  }

  Widget _panelTitle({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _questionChip({
    required String text,
    required IconData icon,
  }) {
    return _chip(
      text: text,
      icon: icon,
      onTap: () {
        onCancelMode();
        onQuestionSelected(text);
      },
    );
  }

  Widget _chip({
    required String text,
    required VoidCallback onTap,
    IconData? icon,
    bool isPrimary = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFF2B6BFF) : const Color(0xFF1A1D22),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isPrimary
                ? const Color(0xFF2B6BFF)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: Colors.white,
                size: 17,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _FastInstructionData _instructionData(AiFastCommandMode mode) {
    switch (mode) {
      case AiFastCommandMode.expenseFuel:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.expenseMenu,
          title: 'Добавление заправки',
          subtitle: 'Введите топливо, литры и сумму через запятую.',
          example: '92, 20, 1500',
          explanation: 'Это значит: АИ-92, 20 литров, 1500 ₽.',
        );

      case AiFastCommandMode.expenseService:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.expenseMenu,
          title: 'Добавление сервиса',
          subtitle: 'Введите название работы и сумму.',
          example: 'замена масла, 6000',
          explanation: 'Это значит: сервисная работа «замена масла» на 6000 ₽.',
        );

      case AiFastCommandMode.expenseOther:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.expenseMenu,
          title: 'Добавление прочего расхода',
          subtitle: 'Введите название расхода и сумму.',
          example: 'мойка, 800',
          explanation: 'Это значит: расход «мойка» на 800 ₽.',
        );

      case AiFastCommandMode.calendarService:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.calendarMenu,
          title: 'Добавление ТО / сервиса',
          subtitle: 'Введите дату или работу с датой.',
          example: 'завтра\nили\nзамена масла, 20 июня',
          explanation: 'Я создам событие календаря для планового ТО или сервиса.',
        );

      case AiFastCommandMode.calendarCheck:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.calendarMenu,
          title: 'Добавление проверки',
          subtitle: 'Введите, что и когда проверить.',
          example: 'тормоза 20 июня\nили\nшины завтра',
          explanation: 'Я создам напоминание о проверке автомобиля.',
        );

      case AiFastCommandMode.calendarOther:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.calendarMenu,
          title: 'Добавление события',
          subtitle: 'Введите название события и дату.',
          example: 'поездка в сервис 15.07.2026',
          explanation: 'Я создам пользовательское событие в календаре.',
        );

      case AiFastCommandMode.documentOsago:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.documentMenu,
          title: 'Добавление ОСАГО',
          subtitle: 'Введите срок действия.',
          example: '20 июня\nили\n15.07.2026',
          explanation: 'Я добавлю документ ОСАГО с указанным сроком.',
        );

      case AiFastCommandMode.documentCasco:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.documentMenu,
          title: 'Добавление КАСКО',
          subtitle: 'Введите срок действия.',
          example: '20 июня\nили\n15.07.2026',
          explanation: 'Я добавлю документ КАСКО с указанным сроком.',
        );

      case AiFastCommandMode.documentLicense:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.documentMenu,
          title: 'Добавление водительских прав',
          subtitle: 'Введите срок действия.',
          example: '2030\nили\n12.08.2030',
          explanation: 'Если указать только год, я поставлю срок до конца этого года.',
        );

      case AiFastCommandMode.documentSts:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.documentMenu,
          title: 'Добавление СТС',
          subtitle: 'Введите срок действия.',
          example: '20 июня\nили\n15.07.2026',
          explanation: 'Я добавлю СТС и привяжу к основному автомобилю, если он есть.',
        );

      case AiFastCommandMode.documentPts:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.documentMenu,
          title: 'Добавление ПТС',
          subtitle: 'Введите срок действия.',
          example: '20 июня\nили\n15.07.2026',
          explanation: 'Я добавлю ПТС и привяжу к основному автомобилю, если он есть.',
        );

      case AiFastCommandMode.documentOther:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.documentMenu,
          title: 'Добавление другого документа',
          subtitle: 'Введите название и срок.',
          example: 'диагностическая карта до 20 июня',
          explanation: 'Я добавлю документ с указанным сроком. Файл можно прикрепить позже.',
        );

      case AiFastCommandMode.diagnosticError:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.diagnosticMenu,
          title: 'Добавление кода ошибки',
          subtitle: 'Введите код и описание.',
          example: 'P0301 пропуски зажигания',
          explanation: 'Я создам активную диагностическую запись с кодом ошибки.',
        );

      case AiFastCommandMode.diagnosticProblem:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.diagnosticMenu,
          title: 'Добавление проблемы',
          subtitle: 'Опишите симптом.',
          example: 'троит двигатель',
          explanation: 'Я создам активную диагностическую запись по описанию проблемы.',
        );

      case AiFastCommandMode.diagnosticCritical:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.diagnosticMenu,
          title: 'Добавление критичной диагностики',
          subtitle: 'Опишите критичную проблему.',
          example: 'check engine',
          explanation: 'Я создам критичную активную запись диагностики.',
        );

      case AiFastCommandMode.none:
      case AiFastCommandMode.expenseMenu:
      case AiFastCommandMode.calendarMenu:
      case AiFastCommandMode.documentMenu:
      case AiFastCommandMode.diagnosticMenu:
      case AiFastCommandMode.otherCommandsMenu:
        return const _FastInstructionData(
          parentMode: AiFastCommandMode.none,
          title: '',
          subtitle: '',
          example: '',
          explanation: '',
        );
    }
  }
}

class _FastInstructionData {
  final AiFastCommandMode parentMode;
  final String title;
  final String subtitle;
  final String example;
  final String explanation;

  const _FastInstructionData({
    required this.parentMode,
    required this.title,
    required this.subtitle,
    required this.example,
    required this.explanation,
  });
}