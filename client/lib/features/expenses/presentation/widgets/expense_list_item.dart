import 'package:flutter/material.dart';
import '../../domain/entities/expense_entry.dart';

class ExpenseListItem extends StatelessWidget {
  final ExpenseEntry entry;

  const ExpenseListItem({
    super.key,
    required this.entry,
  });

  IconData _resolveIcon() {
    switch (entry.category) {
      case 'fuel':
        return Icons.local_gas_station_outlined;
      case 'service':
        return Icons.build_outlined;
      case 'parts':
        return Icons.car_repair_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  Color _resolveAccent() {
    switch (entry.category) {
      case 'fuel':
        return const Color(0xFFD18B3F);
      case 'service':
        return const Color(0xFF4A4DFF);
      case 'parts':
        return const Color(0xFF8D8D8D);
      default:
        return const Color(0xFF00BFA5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _resolveAccent();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.03),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _resolveIcon(),
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.description ?? 'Без описания',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${entry.amount.toStringAsFixed(0)} ₽',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}