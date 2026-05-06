import 'dart:math' as math;
import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    final fuel = categoryTotals['fuel'] ?? 0;
    final service = categoryTotals['service'] ?? 0;
    final parts = categoryTotals['parts'] ?? 0;
    final other = categoryTotals['other'] ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.04),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Расходы:',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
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
                    values: [fuel, service, parts, other],
                    colors: const [
                      Color(0xFFD18B3F),
                      Color(0xFF4A4DFF),
                      Color(0xFF8D8D8D),
                      Color(0xFF00BFA5),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${_formatAmount(totalAmount)} ₽\n$periodLabel',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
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
                      color: const Color(0xFFD18B3F),
                      label: 'Заправки',
                      amount: fuel,
                    ),
                    const SizedBox(height: 8),
                    _LegendItem(
                      color: const Color(0xFF4A4DFF),
                      label: 'Техобслуживание',
                      amount: service,
                    ),
                    const SizedBox(height: 8),
                    _LegendItem(
                      color: const Color(0xFF8D8D8D),
                      label: 'Запчасти',
                      amount: parts,
                    ),
                    const SizedBox(height: 8),
                    _LegendItem(
                      color: const Color(0xFF00BFA5),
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

  static String _formatAmount(double amount) {
    return amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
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
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          '${amount.toStringAsFixed(0)} ₽',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RingChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _RingChartPainter({
    required this.values,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (sum, item) => sum + item);

    final strokeWidth = 12.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final backgroundPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, backgroundPaint);

    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    const gap = 0.08;

    for (int i = 0; i < values.length; i++) {
      final value = values[i];
      if (value <= 0) continue;

      final sweep = (value / total) * math.pi * 2;

      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final adjustedSweep = sweep > gap ? sweep - gap : sweep;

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
    return oldDelegate.values != values;
  }
}