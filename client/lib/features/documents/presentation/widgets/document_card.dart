import 'package:flutter/material.dart';

import '../../domain/entities/document_item.dart';

class DocumentCard extends StatelessWidget {
  final DocumentItem document;

  const DocumentCard({
    super.key,
    required this.document,
  });

  IconData _resolveIcon() {
    switch (document.type) {
      case 'insurance':
        return Icons.shield_outlined;
      case 'pts':
        return Icons.description_outlined;
      case 'license':
        return Icons.badge_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Нет данных';
    return 'До ${date.day}.${date.month}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                _resolveIcon(),
                color: Colors.white70,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  document.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.white54,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              document.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _formatDate(document.expiresAt),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Редактировать',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}