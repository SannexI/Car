import 'package:flutter/material.dart';

import 'ai_action_button.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final VoidCallback onGarageTap;
  final VoidCallback onAiTap;
  final VoidCallback onExpensesTap;

  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onGarageTap,
    required this.onAiTap,
    required this.onExpensesTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1C20),
                borderRadius: BorderRadius.only(
                      topLeft: Radius.zero,
                      topRight: Radius.zero,
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.36),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _BottomBarItem(
                      icon: Icons.garage_outlined,
                      label: 'Гараж',
                      isSelected: currentIndex == 0,
                      onTap: onGarageTap,
                    ),
                  ),

                  const SizedBox(width: 88),

                  Expanded(
                    child: _BottomBarItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Расходы',
                      isSelected: currentIndex == 1,
                      onTap: onExpensesTap,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 12,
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
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? Colors.white : Colors.white60;

    return InkWell(
      borderRadius: BorderRadius.only(
        topLeft: Radius.zero,
        topRight: Radius.zero,
        bottomLeft: Radius.circular(18),
        bottomRight: Radius.circular(18),
      ),
      onTap: onTap,
      child: SizedBox(
        height: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 27,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}