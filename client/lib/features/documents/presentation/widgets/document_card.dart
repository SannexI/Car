import 'package:flutter/material.dart';

import '../../domain/entities/document_item.dart';

class DocumentCard extends StatelessWidget {
  final DocumentItem document;
  final VoidCallback onTap;

  const DocumentCard({
    super.key,
    required this.document,
    required this.onTap,
  });

  IconData _resolveIcon() {
    switch (document.type) {
      case 'REGISTRATION_CERTIFICATE':
        return Icons.credit_card_outlined;
      case 'VEHICLE_PASSPORT':
        return Icons.description_outlined;
      case 'OSAGO':
        return Icons.shield_outlined;
      case 'CASCO':
        return Icons.verified_user_outlined;
      case 'DRIVER_LICENSE':
        return Icons.badge_outlined;
      case 'POWER_OF_ATTORNEY':
        return Icons.assignment_ind_outlined;
      case 'PURCHASE_CONTRACT':
        return Icons.receipt_long_outlined;
      case 'LEASE_AGREEMENT':
        return Icons.car_rental_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  String _typeLabel() {
    switch (document.type) {
      case 'REGISTRATION_CERTIFICATE':
        return 'СТС';
      case 'VEHICLE_PASSPORT':
        return 'ПТС';
      case 'OSAGO':
        return 'ОСАГО';
      case 'CASCO':
        return 'КАСКО';
      case 'DRIVER_LICENSE':
        return 'Водительское удостоверение';
      case 'POWER_OF_ATTORNEY':
        return 'Доверенность';
      case 'PURCHASE_CONTRACT':
        return 'Договор купли-продажи';
      case 'LEASE_AGREEMENT':
        return 'Лизинг / аренда';
      default:
        return 'Прочее';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Не указано';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day.$month.$year';
  }

  Color _dateColor(DateTime? date) {
    if (date == null) {
      return Colors.white70;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = date.difference(today).inDays;

    if (diff < 0) {
      return const Color(0xFFFF5252);
    }

    if (diff <= 30) {
      return const Color(0xFFFFC107);
    }

    return Colors.white70;
  }

  bool _hasText(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final hasFile =
        document.fileUrl != null && document.fileUrl!.trim().isNotEmpty;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1C20),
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
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _resolveIcon(),
                    color: Colors.white70,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _typeLabel(),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_hasText(document.series) || _hasText(document.number))
              _infoRow(
                'Серия / номер',
                [
                  if (_hasText(document.series)) document.series!.trim(),
                  if (_hasText(document.number)) document.number!.trim(),
                ].join(' '),
              ),
            if (document.issuedAt != null)
              _infoRow('Дата выдачи', _formatDate(document.issuedAt)),
            if (_hasText(document.issuedBy))
              _infoRow('Кем выдан', document.issuedBy!.trim()),
            if (document.description.trim().isNotEmpty)
              _infoRow('Описание', document.description),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    document.expiresAt == null
                        ? 'Срок действия не указан'
                        : 'До ${_formatDate(document.expiresAt)}',
                    style: TextStyle(
                      color: _dateColor(document.expiresAt),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (hasFile)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF101010),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.attach_file,
                          color: Colors.white54,
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Файл',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}