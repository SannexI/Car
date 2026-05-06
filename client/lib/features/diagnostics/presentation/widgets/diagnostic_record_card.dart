import 'package:flutter/material.dart';

import '../../domain/entities/diagnostic_record.dart';
import 'diagnostic_status_chip.dart';

class DiagnosticRecordCard extends StatelessWidget {
  final DiagnosticRecord record;
  final VoidCallback onTap;

  const DiagnosticRecordCard({
    super.key,
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final severityColor = _severityColor(record.severity);
    final statusColor = _statusColor(record.status);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildIcon(severityColor),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dateLabel(record.date),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                DiagnosticStatusChip(
                  label: _statusLabel(record.status),
                  color: statusColor,
                ),
              ],
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DiagnosticStatusChip(
                  label: _severityLabel(record.severity),
                  color: severityColor,
                ),

                if (record.errorCode != null && record.errorCode!.isNotEmpty)
                  DiagnosticStatusChip(
                    label: record.errorCode!,
                    color: const Color(0xFF8EA2FF), //Код ошибки с ODB
                  ),

                DiagnosticStatusChip(
                  label: '${record.mileage} км',
                  color: Colors.white54,
                ),

                if (record.attachments.isNotEmpty)
                  DiagnosticStatusChip(
                    label: 'PDF: ${record.attachments.length}',
                    color: const Color(0xFF20C997),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              record.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.35,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: const [
                Text(
                  'Открыть и редактировать',
                  style: TextStyle(
                    color: Color(0xFF8EA2FF),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFF8EA2FF),
                  size: 12,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(Color color) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.car_repair,
        color: color,
      ),
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return const Color(0xFFFF5252);
      case 'warning':
        return const Color(0xFFFFC107);
      case 'info':
        return const Color(0xFF2B6BFF);
      default:
        return Colors.white54;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return const Color(0xFFFF5252);
      case 'resolved':
        return const Color(0xFF20C997);
      default:
        return Colors.white54;
    }
  }

  String _severityLabel(String severity) {
    switch (severity) {
      case 'critical':
        return 'Критично';
      case 'warning':
        return 'Внимание';
      case 'info':
        return 'Инфо';
      default:
        return severity;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Активно';
      case 'resolved':
        return 'Устранено';
      default:
        return status;
    }
  }

  String _dateLabel(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}