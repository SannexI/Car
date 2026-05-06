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
              height: 240,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chartSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );

                  final chartMetrics = _ChartMetrics(
                    size: chartSize,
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
                        final offset = chartMetrics.pointOffset(index);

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
                          pointOffset:
                              chartMetrics.pointOffset(selectedPointIndex!),
                          maxWidth: constraints.maxWidth,
                        ),
                    ],
                  );
                },
              ),
            ),

          const SizedBox(height: 10),

          Row(
            children: [
              _InfoChip(
                label: 'Операций',
                value: '${widget.entries.length}',
              ),
              const SizedBox(width: 8),
              _InfoChip(
                label: 'Сумма',
                value:
                    '${widget.entries.fold<double>(0, (sum, item) => sum + item.amount).toStringAsFixed(0)} ₽',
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

  static const double leftAxisWidth = 54;
  static const double rightPadding = 14;
  static const double topPadding = 16;
  static const double bottomAxisHeight = 34;

  const _ChartMetrics({
    required this.size,
    required this.points,
  });

  Rect get chartRect {
    return Rect.fromLTWH(
      leftAxisWidth,
      topPadding,
      size.width - leftAxisWidth - rightPadding,
      size.height - topPadding - bottomAxisHeight,
    );
  }

  double get maxAmount {
    final maxValue = points.fold<double>(
      0,
      (max, point) => point.amount > max ? point.amount : max,
    );

    return _niceMax(maxValue);
  }

  Offset pointOffset(int index) {
    final rect = chartRect;
    final point = points[index];

    final x = points.length == 1
        ? rect.left + rect.width / 2
        : rect.left + (rect.width / (points.length - 1)) * index;

    final normalizedY = point.amount / maxAmount;
    final y = rect.bottom - rect.height * normalizedY;

    return Offset(x, y);
  }

  static double _niceMax(double value) {
    if (value <= 0) return 1000;

    final rough = value * 1.18;
    final power = math.pow(10, rough.toStringAsFixed(0).length - 1).toDouble();
    final normalized = rough / power;

    if (normalized <= 2) return 2 * power;
    if (normalized <= 5) return 5 * power;
    return 10 * power;
  }
}

class _ExpenseGraphPainter extends CustomPainter {
  final List<_ExpenseGraphPoint> points;
  final int? selectedIndex;

  const _ExpenseGraphPainter({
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

    _drawGridAndAxis(canvas, rect, maxAmount);
    _drawLine(canvas, metrics);
    _drawPointHighlights(canvas, metrics);
  }

  void _drawGridAndAxis(Canvas canvas, Rect rect, double maxAmount) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = Colors.white.withOpacity(0.22)
      ..strokeWidth = 1.2;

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

    final labels = [
      maxAmount,
      maxAmount / 2,
      0,
    ];

    for (int i = 0; i < labels.length; i++) {
      final value = labels[i];
      final y = i == 0
          ? rect.top
          : i == 1
              ? rect.top + rect.height / 2
              : rect.bottom;

      canvas.drawLine(
        Offset(rect.left, y),
        Offset(rect.right, y),
        gridPaint,
      );

      _drawText(
        canvas,
        '${value.toStringAsFixed(0)}₽',
        Offset(0, y - 7),
        color: Colors.white54,
        fontSize: 10,
      );
    }

  }

  void _drawLine(Canvas canvas, _ChartMetrics metrics) {
    if (points.isEmpty) return;

    final rect = metrics.chartRect;
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF4A4DFF).withOpacity(0.30),
          Colors.transparent,
        ],
      ).createShader(rect);

    final path = Path();

    for (int i = 0; i < points.length; i++) {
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

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    for (int i = 0; i < points.length; i++) {
      final offset = metrics.pointOffset(i);

      final isSelected = selectedIndex == i;

      canvas.drawCircle(
        offset,
        isSelected ? 7 : 5,
        Paint()..color = const Color(0xFF4A4DFF),
      );

      canvas.drawCircle(
        offset,
        isSelected ? 4 : 3,
        Paint()..color = Colors.white,
      );

      _drawText(
        canvas,
        '${points[i].day}',
        Offset(offset.dx - 5, rect.bottom + 10),
        color: Colors.white54,
        fontSize: 10,
      );
    }
  }

  void _drawPointHighlights(Canvas canvas, _ChartMetrics metrics) {
    if (selectedIndex == null) return;

    final point = metrics.pointOffset(selectedIndex!);
    final rect = metrics.chartRect;

    final verticalPaint = Paint()
      ..color = const Color(0xFF8EA2FF).withOpacity(0.28)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(point.dx, rect.top),
      Offset(point.dx, rect.bottom),
      verticalPaint,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    required Color color,
    required double fontSize,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ExpenseGraphPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex;
  }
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

  @override
  Widget build(BuildContext context) {
    final tooltipWidth = math.min(260.0, maxWidth - 24);
    final left = (pointOffset.dx - tooltipWidth / 2)
        .clamp(8.0, maxWidth - tooltipWidth - 8);

    return Positioned(
      left: left,
      top: math.max(8, pointOffset.dy - 92),
      child: Container(
        width: tooltipWidth,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF4A4DFF).withOpacity(0.45),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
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
                color: Color(0xFF8EA2FF),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Сумма: ${point.amount.toStringAsFixed(0)} ₽',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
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
                        entry.description ?? entry.title,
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