import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ExpensePeriodFilter extends StatelessWidget {
  final String focusedMonthLabel;
  final bool canGoPrev;
  final bool canGoNext;
  final String selectedCategory;
  final VoidCallback onPrevTap;
  final VoidCallback onNextTap;
  final ValueChanged<String> onCategorySelected;

  const ExpensePeriodFilter({
    super.key,
    required this.focusedMonthLabel,
    required this.canGoPrev,
    required this.canGoNext,
    required this.selectedCategory,
    required this.onPrevTap,
    required this.onNextTap,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _monthArrowButton(
              context: context,
              icon: Icons.chevron_left,
              onTap: canGoPrev ? onPrevTap : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _monthBox(context),
            ),
            const SizedBox(width: 8),
            _monthArrowButton(
              context: context,
              icon: Icons.chevron_right,
              onTap: canGoNext ? onNextTap : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _categoryChip(context, 'Все', 'all'),
              _categoryChip(context, 'Заправки', 'fuel'),
              _categoryChip(context, 'Сервис', 'service'),
              _categoryChip(context, 'Запчасти', 'parts'),
              _categoryChip(context, 'Прочее', 'other'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _monthBox(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Text(
        focusedMonthLabel,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _categoryChip(
    BuildContext context,
    String title,
    String value,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = selectedCategory == value;

    final inactiveColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final activeColor = isDark ? AppColors.darkBlueButton : colors.primary;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => onCategorySelected(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? activeColor
                  : isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
            ),
          ),
          child: Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isSelected
                  ? Colors.white
                  : colors.onSurface.withOpacity(0.68),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _monthArrowButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Icon(
          icon,
          color: onTap == null
              ? colors.onSurface.withOpacity(0.24)
              : colors.onSurface.withOpacity(0.72),
        ),
      ),
    );
  }
}