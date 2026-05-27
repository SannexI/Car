import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum GarageSummaryCardType {
  maintenance,
  expenses,
}

class GarageSummaryCard extends StatelessWidget {
  final GarageSummaryCardType type;

  final String? title;
  final String? subtitle;

  final double? amount;
  final String? monthLabel;

  final VoidCallback? onEditTap;
  final VoidCallback? onOpenTap;
  final VoidCallback? onPreviousTap;
  final VoidCallback? onNextTap;
  final VoidCallback? onChartTap;

  const GarageSummaryCard.maintenance({
    super.key,
    required this.title,
    required this.subtitle,
    this.onEditTap,
    this.onOpenTap,
  })  : type = GarageSummaryCardType.maintenance,
        amount = null,
        monthLabel = null,
        onPreviousTap = null,
        onNextTap = null,
        onChartTap = null;

  const GarageSummaryCard.expenses({
    super.key,
    required this.amount,
    required this.monthLabel,
    this.onPreviousTap,
    this.onNextTap,
    this.onChartTap,
  })  : type = GarageSummaryCardType.expenses,
        title = null,
        subtitle = null,
        onEditTap = null,
        onOpenTap = null;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case GarageSummaryCardType.maintenance:
        return _buildMaintenanceCard(context);
      case GarageSummaryCardType.expenses:
        return _buildExpensesCard(context);
    }
  }

  Widget _buildMaintenanceCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cardColor = _cardColor(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.onSurface.withOpacity(0.06),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colors.primary.withOpacity(0.10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.onSurface.withOpacity(0.16),
                  ),
                ),
                child: Icon(
                  Icons.priority_high_rounded,
                  color: colors.onSurface,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title ?? '',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(0.68),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Запланировано',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _smallActionButton(
                  context: context,
                  text: 'Открыть',
                  onTap: onOpenTap,
                  filled: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cardColor = _cardColor(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.onSurface.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Расходы:',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(0.76),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onPreviousTap,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: colors.onSurface.withOpacity(0.70),
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${_formatAmount(amount ?? 0)} ₽',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onChartTap,
                child: Container(
                  width: 64,
                  height: 56,
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: colors.onSurface.withOpacity(0.24),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Icon(
                    Icons.show_chart_rounded,
                    color: colors.onSurface,
                    size: 42,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onNextTap,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurface.withOpacity(0.70),
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            monthLabel ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(0.58),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallActionButton({
    required BuildContext context,
    required String text,
    VoidCallback? onTap,
    bool filled = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? (filled ? AppColors.darkBlueButton : AppColors.darkButton)
        : (filled ? colors.primary.withOpacity(0.12) : AppColors.lightButton);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 32,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? Colors.white : colors.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Color _cardColor(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (theme.brightness == Brightness.dark) {
      return AppColors.darkCard;
    }

    return colors.surface;
  }

  static String _formatAmount(double value) {
    final raw = value.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (int i = 0; i < raw.length; i++) {
      final reversedIndex = raw.length - i;
      buffer.write(raw[i]);

      if (reversedIndex > 1 && reversedIndex % 3 == 1) {
        buffer.write(' ');
      }
    }

    return buffer.toString();
  }
}