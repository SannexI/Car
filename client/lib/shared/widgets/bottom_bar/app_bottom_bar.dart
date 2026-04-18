import 'package:flutter/material.dart';
import 'ai_action_button.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final VoidCallback? onGarageTap;
  final VoidCallback? onExpensesTap;
  final VoidCallback? onAiTap;

  const AppBottomBar ({ 
    super.key, 
    required this.currentIndex,
    this.onAiTap,
    this.onExpensesTap,
    this.onGarageTap,
  });

  Color _itemColor(bool isActive) {
    return isActive ? Colors.white : Colors.white54;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0, 
            left: 0,
            right: 0,
            child: Container(
              height: 72,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 28),
              decoration: BoxDecoration(
                color: const Color(0xFF161616),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   _BottomBarItem(
                    icon: Icons.garage_outlined,
                    label: 'Гараж',
                    color: _itemColor(currentIndex == 0),
                    onTap: onGarageTap,
                  ),
                  const SizedBox(width: 72),
                  _BottomBarItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Расходы',
                    color: _itemColor(currentIndex == 2),
                    onTap: onExpensesTap,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: AiActionButton(
              onTap: onAiTap,
            ),
          ),
        ],
      ),
    );
  } 
}

class _BottomBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: (const EdgeInsets.symmetric(horizontal: 8, vertical: 10)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}