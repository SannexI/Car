import 'package:flutter/material.dart';

import 'calendar_day_cell.dart';

class CalendarGrid extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Function(DateTime date) onDateTap;
  final List<Color> Function(DateTime date) markerColors;

  const CalendarGrid({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.onDateTap,
    required this.markerColors,
  });

  @override
  Widget build(BuildContext context) {
    const weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

    final firstDayOfMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    );

    final daysInMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      0,
    ).day;

    final leadingEmptyDays = firstDayOfMonth.weekday - 1;
    final totalCells = leadingEmptyDays + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final visibleCells = rowCount * 7;

    return LayoutBuilder(
      builder: (context, constraints) {
        const weekHeaderHeight = 28.0;

        final gridHeight = (constraints.maxHeight - weekHeaderHeight)
            .clamp(1.0, double.infinity)
            .toDouble();

        final cellWidth = constraints.maxWidth / 7;
        final cellHeight = gridHeight / rowCount;
        final childAspectRatio = cellWidth / cellHeight;

        return Column(
          children: [
            SizedBox(
              height: weekHeaderHeight,
              child: Row(
                children: weekDays.map((day) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visibleCells,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: childAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final dayIndex = index - leadingEmptyDays;

                  if (dayIndex < 0 || dayIndex >= daysInMonth) {
                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white24,
                          width: 0.6,
                        ),
                      ),
                    );
                  }

                  final dayNumber = dayIndex + 1;

                  final date = DateTime(
                    focusedMonth.year,
                    focusedMonth.month,
                    dayNumber,
                  );

                  return CalendarDayCell(
                    dayNumber: dayNumber,
                    markerColors: markerColors(date),
                    isSelected: selectedDate.year == date.year &&
                        selectedDate.month == date.month &&
                        selectedDate.day == date.day,
                    onTap: () => onDateTap(date),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}