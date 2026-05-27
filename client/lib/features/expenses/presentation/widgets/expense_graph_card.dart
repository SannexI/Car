import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/units/app_unit_formatter.dart';
import '../../../../core/units/app_unit_system_controller.dart';
import '../../domain/entities/expense_entry.dart';

class ExpenseGraphCard extends StatefulWidget {
  final String title;
  final List<ExpenseEntry> entries;

  const ExpenseGraphCard({
    super.key,
    required this.title,
    required this.entries,
  });

  @override
  State<ExpenseGraphCard> createState() => _ExpenseGraphCardState();
}

class _ExpenseGraphCardState extends State<ExpenseGraphCard> {
  int? selectedPointIndex;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppUnitSystemController.instance,
      builder: (context, _) {
        final points = _buildPoints(widget.entries);

        final totalAmount = widget.entries.fold<double>(
          0,
          (sum, item) => sum + item.amount,
        );

        final totalLiters = widget.entries.fold<double>(
          0,
          (sum, item) => sum + (item.liters ?? 0),
        );

        final totalDistanceKm = widget.entries.fold<int>(
          0,
          (sum, item) => sum + (item.distanceKm ?? 0),
        );

        final averageConsumption = totalDistanceKm > 0 && totalLiters > 0
            ? totalLiters / totalDistanceKm * 100
            : null;

        if (selectedPointIndex != null &&
            selectedPointIndex! >= points.length) {
          selectedPointIndex = null;
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard :  AppColors.lightCard,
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
                '${widget.title}:',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withOpacity(isDark ? 0.78 : 0.72),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (points.isEmpty)
                SizedBox(
                  height: 220,
                  child: Center(
                    child: Text(
                      'Нет данных для построения графика',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface.withOpacity(0.54),
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 250,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );

                      final metrics = _ChartMetrics(
                        size: size,
                        points: points,
                      );

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ExpenseGraphPainter(
                                points: points,
                                selectedIndex: selectedPointIndex,
                                lineColor: const Color(0xFF4A4DFF),
                                fillColor: const Color(0xFF4A4DFF),
                                pointColor: const Color(0xFF6F6AFF),
                                gridColor: isDark
                                    ? Colors.white.withOpacity(0.06)
                                    : colors.onSurface.withOpacity(0.10),
                                axisColor: isDark
                                    ? Colors.white.withOpacity(0.14)
                                    : colors.onSurface.withOpacity(0.18),
                                axisTextColor: isDark
                                    ? Colors.white.withOpacity(0.48)
                                    : colors.onSurface.withOpacity(0.52),
                              ),
                            ),
                          ),
                          ...List.generate(points.length, (index) {
                            final offset = metrics.pointOffset(index);
                            final isSelected = selectedPointIndex == index;

                            return Positioned(
                              left: offset.dx - 18,
                              top: offset.dy - 18,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  setState(() {
                                    selectedPointIndex =
                                        isSelected ? null : index;
                                  });
                                },
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      width: isSelected ? 14 : 10,
                                      height: isSelected ? 14 : 10,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF6F6AFF),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFF4A4DFF),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF4A4DFF)
                                                .withOpacity(0.45),
                                            blurRadius: 12,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (selectedPointIndex != null)
                            _GraphTooltip(
                              point: points[selectedPointIndex!],
                              pointOffset:
                                  metrics.pointOffset(selectedPointIndex!),
                              maxWidth: constraints.maxWidth,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    label: 'Операций',
                    value: '${widget.entries.length}',
                  ),
                  _InfoChip(
                    label: 'Сумма',
                    value: AppUnitFormatter.amountRub(totalAmount),
                  ),
                  _InfoChip(
                    label: 'Пробег',
                    value: totalDistanceKm <= 0
                        ? '—'
                        : AppUnitFormatter.distanceKm(totalDistanceKm),
                  ),
                  _InfoChip(
                    label: 'Топливо',
                    value: totalLiters <= 0
                        ? '—'
                        : AppUnitFormatter.volumeLiters(totalLiters),
                  ),
                  _InfoChip(
                    label: 'Средний расход',
                    value: averageConsumption == null
                        ? '—'
                        : AppUnitFormatter.fuelConsumptionLitersPer100Km(
                            averageConsumption,
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  List<_ExpenseGraphPoint> _buildPoints(List<ExpenseEntry> entries) {
    final grouped = <int, List<ExpenseEntry>>{};

    for (final entry in entries) {
      grouped.putIfAbsent(entry.date.day, () => []);
      grouped[entry.date.day]!.add(entry);
    }

    final days = grouped.keys.toList()..sort();

    return days.map((day) {
      final dayEntries = grouped[day]!;
      final amount = dayEntries.fold<double>(
        0,
        (sum, entry) => sum + entry.amount,
      );

      return _ExpenseGraphPoint(
        day: day,
        amount: amount,
        entries: dayEntries,
      );
    }).toList();
  }
}

class _ExpenseGraphPoint {
  final int day;
  final double amount;
  final List<ExpenseEntry> entries;

  const _ExpenseGraphPoint({
    required this.day,
    required this.amount,
    required this.entries,
  });
}

class _ChartMetrics {
  final Size size;
  final List<_ExpenseGraphPoint> points;

  static const double leftPadding = 56;
  static const double rightPadding = 16;
  static const double topPadding = 18;
  static const double bottomPadding = 34;

  const _ChartMetrics({
    required this.size,
    required this.points,
  });

  double get maxAmount {
    final double rawMax = points
        .map((point) => point.amount)
        .fold<double>(0.0, math.max);

    if (rawMax <= 0) {
      return 1000;
    }

    return _niceMax(rawMax);
  }

  Rect get chartRect {
    return Rect.fromLTWH(
      leftPadding,
      topPadding,
      math.max(1, size.width - leftPadding - rightPadding),
      math.max(1, size.height - topPadding - bottomPadding),
    );
  }

  Offset pointOffset(int index) {
    final rect = chartRect;

    if (points.isEmpty) {
      return Offset(rect.left, rect.bottom);
    }

    final x = points.length == 1
        ? rect.left
        : rect.left + rect.width * index / (points.length - 1);

    final normalizedY = points[index].amount / maxAmount;
    final y = rect.bottom - rect.height * normalizedY;

    return Offset(x, y);
  }

  static double _niceMax(double value) {
    if (value <= 1000) {
      return 1000;
    }

    final rounded = (value / 1000).ceil() * 1000;

    return rounded.toDouble();
  }
}

class _ExpenseGraphPainter extends CustomPainter {
  final List<_ExpenseGraphPoint> points;
  final int? selectedIndex;
  final Color lineColor;
  final Color fillColor;
  final Color pointColor;
  final Color gridColor;
  final Color axisColor;
  final Color axisTextColor;

  _ExpenseGraphPainter({
    required this.points,
    required this.selectedIndex,
    required this.lineColor,
    required this.fillColor,
    required this.pointColor,
    required this.gridColor,
    required this.axisColor,
    required this.axisTextColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final metrics = _ChartMetrics(
      size: size,
      points: points,
    );

    final rect = metrics.chartRect;
    final maxAmount = metrics.maxAmount;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.2;

    for (var i = 0; i <= 4; i++) {
      final y = rect.top + rect.height * i / 4;

      canvas.drawLine(
        Offset(rect.left, y),
        Offset(rect.right, y),
        gridPaint,
      );
    }

    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left, rect.bottom),
      axisPaint,
    );

    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.right, rect.bottom),
      axisPaint,
    );

    _drawYAxisLabels(
      canvas: canvas,
      rect: rect,
      maxAmount: maxAmount,
    );

    _drawXAxisLabels(
      canvas: canvas,
      rect: rect,
      metrics: metrics,
    );

    if (points.isEmpty) return;

    final path = Path();

    for (var i = 0; i < points.length; i++) {
      final offset = metrics.pointOffset(i);

      if (i == 0) {
        path.moveTo(offset.dx, offset.dy);
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(metrics.pointOffset(points.length - 1).dx, rect.bottom)
      ..lineTo(metrics.pointOffset(0).dx, rect.bottom)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor.withOpacity(0.24),
          fillColor.withOpacity(0),
        ],
      ).createShader(rect);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    for (var i = 0; i < points.length; i++) {
      final offset = metrics.pointOffset(i);
      final isSelected = selectedIndex == i;

      final glowPaint = Paint()
        ..color = pointColor.withOpacity(isSelected ? 0.28 : 0.16)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        offset,
        isSelected ? 10 : 7,
        glowPaint,
      );

      final pointPaint = Paint()
        ..color = isSelected ? Colors.white : pointColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        offset,
        isSelected ? 5 : 4,
        pointPaint,
      );
    }

    if (selectedIndex != null && selectedIndex! < points.length) {
      final offset = metrics.pointOffset(selectedIndex!);

      final selectedPaint = Paint()
        ..color = Colors.white.withOpacity(0.14)
        ..strokeWidth = 1;

      canvas.drawLine(
        Offset(offset.dx, rect.top),
        Offset(offset.dx, rect.bottom),
        selectedPaint,
      );
    }
  }

  void _drawYAxisLabels({
    required Canvas canvas,
    required Rect rect,
    required double maxAmount,
  }) {
    final labels = [
      _AxisLabel(value: maxAmount, y: rect.top),
      _AxisLabel(value: maxAmount / 2, y: rect.top + rect.height / 2),
      _AxisLabel(value: 0, y: rect.bottom),
    ];

    for (final label in labels) {
      _drawText(
        canvas: canvas,
        text: AppUnitFormatter.amountRub(label.value),
        offset: Offset(
          0,
          label.y - 7,
        ),
        maxWidth: 50,
        align: TextAlign.right,
      );
    }
  }

  void _drawXAxisLabels({
    required Canvas canvas,
    required Rect rect,
    required _ChartMetrics metrics,
  }) {
    for (var i = 0; i < points.length; i++) {
      final offset = metrics.pointOffset(i);

      _drawText(
        canvas: canvas,
        text: points[i].day.toString(),
        offset: Offset(
          offset.dx - 14,
          rect.bottom + 8,
        ),
        maxWidth: 28,
        align: TextAlign.center,
      );
    }
  }

  void _drawText({
    required Canvas canvas,
    required String text,
    required Offset offset,
    required double maxWidth,
    required TextAlign align,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: axisTextColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout(maxWidth: maxWidth);

    textPainter.paint(
      canvas,
      offset,
    );
  }

  @override
  bool shouldRepaint(covariant _ExpenseGraphPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.axisColor != axisColor ||
        oldDelegate.axisTextColor != axisTextColor;
  }
}

class _AxisLabel {
  final double value;
  final double y;

  const _AxisLabel({
    required this.value,
    required this.y,
  });
}

class _GraphTooltip extends StatelessWidget {
  final _ExpenseGraphPoint point;
  final Offset pointOffset;
  final double maxWidth;

  const _GraphTooltip({
    required this.point,
    required this.pointOffset,
    required this.maxWidth,
  });

  String _entryLabel(ExpenseEntry entry) {
    final parts = <String>[];

    final description = entry.description?.trim();

    if (description != null && description.isNotEmpty) {
      parts.add(description);
    } else {
      parts.add(entry.title);
    }

    if (entry.distanceKm != null) {
      parts.add('+${AppUnitFormatter.distanceKm(entry.distanceKm!)}');
    }

    if (entry.liters != null) {
      parts.add(AppUnitFormatter.volumeLiters(entry.liters!));
    }

    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final double left = (pointOffset.dx - 105).clamp(
      0.0,
      math.max(0, maxWidth - 210),
    );

    return Positioned(
      left: left,
      top: math.max(0, pointOffset.dy - 100),
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF4A4DFF).withOpacity(0.55),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${point.day} число',
              style: const TextStyle(
                color: Color(0xFF9EA8FF),
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Сумма: ${AppUnitFormatter.amountRub(point.amount)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ...point.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _entryLabel(entry),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppUnitFormatter.amountRub(entry.amount),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.035),
        ),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}