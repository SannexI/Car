import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AddExpenseTypeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const AddExpenseTypeTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final inactiveColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final activeColor = isDark ? AppColors.darkBlueButton : colors.primary;

    final tileColor = isSelected ? activeColor : inactiveColor;

    final borderColor = isSelected
        ? activeColor
        : isDark
            ? AppColors.darkBorder
            : AppColors.lightBorder;

    final iconBoxColor = isSelected
        ? Colors.white.withOpacity(0.10)
        : colors.onSurface.withOpacity(0.055);

    final iconColor = isSelected ? Colors.white : colors.onSurface;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBoxColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isSelected ? Colors.white : colors.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? Colors.white.withOpacity(0.72)
                          : colors.onSurface.withOpacity(0.54),
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isSelected
                  ? Colors.white.withOpacity(0.78)
                  : colors.onSurface.withOpacity(0.34),
            ),
          ],
        ),
      ),
    );
  }
}