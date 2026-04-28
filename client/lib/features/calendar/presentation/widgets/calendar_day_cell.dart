import 'package:flutter/material.dart';

class CalendarDayCell extends StatelessWidget {
  final int dayNumber;
  final bool isSelected;
  final List<Color> markerColors;
  final VoidCallback onTap;

  const CalendarDayCell({
    super.key,
    required this.dayNumber,
    required this.markerColors,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final visibleMarkers = markerColors.take(3).toList();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1D2B52) : Colors.transparent,
          border: Border.all(
            color: Colors.white24,
            width: 0.6,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$dayNumber',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),

            if (visibleMarkers.isNotEmpty)
              Positioned(
                bottom: 6,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: visibleMarkers.map((color) {
                    return Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}