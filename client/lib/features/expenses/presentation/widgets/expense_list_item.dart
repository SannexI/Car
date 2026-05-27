import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/units/app_unit_formatter.dart';
import '../../../../core/units/app_unit_system_controller.dart';
import '../../domain/entities/expense_entry.dart';

class ExpenseListItem extends StatelessWidget {
  final ExpenseEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const ExpenseListItem({
    super.key,
    required this.entry,
    this.onTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  IconData _resolveIcon() {
    switch (entry.category) {
      case 'fuel':
        return Icons.local_gas_station_outlined;
      case 'service':
        return Icons.build_outlined;
      case 'parts':
        return Icons.car_repair_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  Color _resolveAccent() {
    switch (entry.category) {
      case 'fuel':
        return const Color(0xFFD18B3F);
      case 'service':
        return const Color(0xFF4A4DFF);
      case 'parts':
        return const Color(0xFF8D8D8D);
      default:
        return const Color(0xFF00BFA5);
    }
  }

  String _subtitle() {
    final parts = <String>[];

    final description = entry.description?.trim();

    if (description != null && description.isNotEmpty) {
      parts.add(description);
    } else {
      parts.add('Без описания');
    }

    if (entry.distanceKm != null) {
      parts.add('+${AppUnitFormatter.distanceKm(entry.distanceKm!)}');
    }

    if (entry.odometer != null) {
      parts.add('итог: ${AppUnitFormatter.odometerKm(entry.odometer!)}');
    }

    if (entry.liters != null) {
      parts.add(AppUnitFormatter.volumeLiters(entry.liters!));
    }

    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppUnitSystemController.instance,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final accent = _resolveAccent();

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        _resolveIcon(),
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _subtitle(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface.withOpacity(0.54),
                              fontSize: 12,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppUnitFormatter.amountRub(entry.amount),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ActionButton(
                              icon: Icons.edit_outlined,
                              color: colors.onSurface.withOpacity(0.72),
                              onTap: onEditTap,
                            ),
                            const SizedBox(width: 6),
                            _ActionButton(
                              icon: Icons.delete_outline,
                              color: AppColors.danger,
                              onTap: onDeleteTap,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.black.withOpacity(0.04),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: color,
        ),
      ),
    );
  }
}