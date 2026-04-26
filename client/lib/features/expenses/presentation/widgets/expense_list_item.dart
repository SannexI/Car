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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(_resolveIcon(), color: Colors.white70),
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
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.description ?? '',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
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
            ),
          ),
        ],
      ),
    );
  }
}