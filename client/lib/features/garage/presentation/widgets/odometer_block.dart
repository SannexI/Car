import 'package:flutter/material.dart';

import '../../../../core/units/app_unit_formatter.dart';
import '../../../../core/units/app_unit_system_controller.dart';

class OdometerBlock extends StatelessWidget {
  final int currentOdometer;
  final VoidCallback onAddTap;

  const OdometerBlock({
    super.key,
    required this.currentOdometer,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppUnitSystemController.instance,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        final odometerValue = AppUnitFormatter.odometerValueKm(
          currentOdometer,
        );

        final unitLabel = AppUnitFormatter.distanceUnitLabel();

        return Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: odometerValue,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    TextSpan(
                      text: ' $unitLabel пробега',
                      style: TextStyle(
                        color: colors.onSurface.withOpacity(0.74),
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onAddTap,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.onSurface.withOpacity(0.20),
                  ),
                ),
                child: Icon(
                  Icons.add,
                  color: colors.onSurface,
                  size: 24,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}