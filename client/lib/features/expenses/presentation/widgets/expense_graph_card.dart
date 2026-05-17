import 'dart:math' as math;

import 'package:flutter/material.dart';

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

    if (selectedPointIndex != null && selectedPointIndex! >= points.length) {
      selectedPointIndex = null;
    }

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
          Text(
            '${widget.title}:',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (points.isEmpty)
            const SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  'Нет данных для построения графика',
                  style: TextStyle(
                    color: Colors.white54,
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
                  final metrics = _ChartMetrics(
                    size: Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    ),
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
                          ),
                        ),
                      ),
                      ...List.generate(points.length, (index) {
                        final offset = metrics.pointOffset(index);

                        return Positioned(
                          left: offset.dx - 18,
                          top: offset.dy - 18,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              setState(() {
                                selectedPointIndex =
                                    selectedPointIndex == index ? null : index;
                              });
                            },
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: selectedPointIndex == index ? 14 : 10,
                                  height: selectedPointIndex == index ? 14 : 10,
                                  decoration: BoxDecoration(
                                    color: selectedPointIndex == index
                                        ? const Color(0xFF8EA2FF)
                                        : Colors.white,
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
                          pointOffset: metrics.pointOffset(selectedPointIndex!),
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
                value: '${totalAmount.toStringAsFixed(0)} ₽',
              ),
              _InfoChip(
                label: 'Пробег',
                value: totalDistanceKm <= 0 ? '—' : '$totalDistanceKm км',
              ),
              _InfoChip(
                label: 'Топливо',
                value: totalLiters <= 0
                    ? '—'
                    : '${_formatDouble(totalLiters)} л',
              ),
              _InfoChip(
                label: 'Средний',
                value: averageConsumption == null
                    ? '—'
                    : '${averageConsumption.toStringAsFixed(1)} л/100 км',
              ),
            ],
          ),
        ],
      ),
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

  static String _formatDouble(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(1);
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

  static const double leftPadding = 48;
  static const double rightPadding = 16;
  static const double topPadding = 18;
  static const double bottomPadding = 34;

  const _ChartMetrics({
    required this.size,
    required this.points,
  });

  double get maxAmount {
    final rawMax = points.map((point) => point.amount).fold<double>(0, math.max);

    if (rawMax <= 0) {
      return 1;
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

  _ExpenseGraphPainter({
    required this.points,
    required this.selectedIndex,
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
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.16)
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
          const Color(0xFF4A4DFF).withOpacity(0.24),
          const Color(0xFF4A4DFF).withOpacity(0),
        ],
      ).createShader(rect);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF4A4DFF)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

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
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${label.value.toStringAsFixed(0)}₽',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          0,
          label.y - textPainter.height / 2,
        ),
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

      final textPainter = TextPainter(
        text: TextSpan(
          text: points[i].day.toString(),
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          offset.dx - textPainter.width / 2,
          rect.bottom + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExpenseGraphPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex;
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
      parts.add('+${entry.distanceKm} км');
    }

    if (entry.liters != null) {
      parts.add('${entry.liters!.toStringAsFixed(1)} л');
    }

    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final double left = (pointOffset.dx - 105).clamp(0.0, math.max(0, maxWidth - 210));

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
              'Сумма: ${point.amount.toStringAsFixed(0)} ₽',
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
                      '${entry.amount.toStringAsFixed(0)} ₽',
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
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(12),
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