/*
import 'package:flutter/material.dart';

class AiQuickActions extends StatelessWidget {
  final ValueChanged<String> onSelected;

  const AiQuickActions({
    super.key,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      'Что по ТО?',
      'Проверь диагностику',
      'Сколько расходов?',
      'Какие документы важны?',
      'Что с пробегом?',
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final text = actions[index];

          return GestureDetector(
            onTap: () => onSelected(text),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1C20),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withOpacity(0.07),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
*/