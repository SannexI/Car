import 'package:flutter/material.dart';

import '../../domain/entities/expense_entry.dart';

class ExpenseListItem extends StatelessWidget {
  final ExpenseEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const ExpenseListItem({
    super.key,
    required this.entry,
    this.onTap,
    this.onEditTap,
    this.onDeleteTap,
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

  String _subtitle() {
    final parts = <String>[];

    final description = entry.description?.trim();

    if (description != null && description.isNotEmpty) {
      parts.add(description);
    } else {
      parts.add('Без описания');
    }

    if (entry.distanceKm != null) {
      parts.add('+${entry.distanceKm} км');
    }

    if (entry.odometer != null) {
      parts.add('итог: ${entry.odometer} км');
    }

    if (entry.liters != null) {
      parts.add('${_formatDouble(entry.liters!)} л');
    }

    return parts.join(' • ');
  }

  String _formatDouble(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _resolveAccent();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _subtitle(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${entry.amount.toStringAsFixed(0)} ₽',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ActionButton(
                          icon: Icons.edit_outlined,
                          color: Colors.white70,
                          onTap: onEditTap,
                        ),
                        const SizedBox(width: 6),
                        _ActionButton(
                          icon: Icons.delete_outline,
                          color: Colors.redAccent,
                          onTap: onDeleteTap,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: color,
        ),
      ),
    );
  }
}