import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/units/app_unit_formatter.dart';

class ExpenseChartCard extends StatelessWidget {
  final double totalAmount;
  final String periodLabel;
  final Map<String, double> categoryTotals;

  const ExpenseChartCard({
    super.key,
    required this.totalAmount,
    required this.periodLabel,
    required this.categoryTotals,
  });

  static const _fuelColor = Color(0xFFD18B3F);
  static const _serviceColor = Color(0xFF4A4DFF);
  static const _partsColor = Color(0xFF8D8D8D);
  static const _otherColor = Color(0xFF00BFA5);

  @override
  Widget build(BuildContext context) {
    final fuel = categoryTotals['fuel'] ?? 0;
    final service = categoryTotals['service'] ?? 0;
    final parts = categoryTotals['parts'] ?? 0;
    final other = categoryTotals['other'] ?? 0;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.045)
              : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Расходы:',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(isDark ? 0.78 : 0.72),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 116,
                height: 116,
                child: CustomPaint(
                  painter: _RingChartPainter(
                    values: [
                      fuel,
                      service,
                      parts,
                      other,
                    ],
                    colors: const [
                      _fuelColor,
                      _serviceColor,
                      _partsColor,
                      _otherColor,
                    ],
                    backgroundColor: isDark
                        ? Colors.white.withOpacity(0.08)
                        : colors.onSurface.withOpacity(0.08),
                  ),
                  child: Center(
                    child: Text(
                      '${AppUnitFormatter.amountRub(totalAmount)}\n$periodLabel',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendItem(
                      color: _fuelColor,
                      label: 'Заправки',
                      amount: fuel,
                    ),
                    const SizedBox(height: 8),
                    _LegendItem(
                      color: _serviceColor,
                      label: 'Техобслуживание',
                      amount: service,
                    ),
                    const SizedBox(height: 8),
                    _LegendItem(
                      color: _partsColor,
                      label: 'Запчасти',
                      amount: parts,
                    ),
                    const SizedBox(height: 8),
                    _LegendItem(
                      color: _otherColor,
                      label: 'Прочее',
                      amount: other,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double amount;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.28),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface.withOpacity(0.70),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          AppUnitFormatter.amountRub(amount),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RingChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final Color backgroundColor;

  _RingChartPainter({
    required this.values,
    required this.colors,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(
      0,
      (sum, item) => sum + item,
    );

    const strokeWidth = 12.0;

    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      backgroundPaint,
    );

    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    const gap = 0.08;

    for (int i = 0; i < values.length; i++) {
      final value = values[i];

      if (value <= 0) continue;

      final sweep = (value / total) * math.pi * 2;
      final adjustedSweep = sweep > gap ? sweep - gap : sweep;

      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        startAngle,
        adjustedSweep,
        false,
        paint,
      );

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _RingChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}