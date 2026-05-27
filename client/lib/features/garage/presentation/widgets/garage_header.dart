import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../notifications/presentation/widgets/notification_bell_button.dart';

class GarageHeader extends StatelessWidget {
  final String title;
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationTap;

  const GarageHeader({
    super.key,
    required this.title,
    required this.onMenuTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Row(
        children: [
          _headerIconButton(
            context: context,
            icon: Icons.menu_rounded,
            onTap: onMenuTap,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          // Был Stack с красной точкой всегда.
          // Теперь точку показывает NotificationBellButton только если unreadCount > 0.
          NotificationBellButton(
            onTap: onNotificationTap,
          ),
        ],
      ),
    );
  }

  Widget _headerIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkCard.withOpacity(0.92)
              : colors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colors.onSurface.withOpacity(isDark ? 0.04 : 0.08),
          ),
        ),
        child: Icon(
          icon,
          color: colors.onSurface,
          size: 24,
        ),
      ),
    );
  }
}