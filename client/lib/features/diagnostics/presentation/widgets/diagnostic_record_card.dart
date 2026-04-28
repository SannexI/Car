import 'package:flutter/material.dart';
import '../../domain/entities/diagnostic_record.dart';
import 'diagnostic_status_chip.dart';

class DiagnosticRecordCard extends StatelessWidget {
  final DiagnosticRecord record;

  const DiagnosticRecordCard({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final severityColor = _severityColor(record.severity);
    final statusColor = _statusColor(record.status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white70.withOpacity(0.25)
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
          Row(
            children: [
              DiagnosticStatusChip(
                label: _severityLabel(record.severity), 
                color: severityColor,
              ),
              if (record.errorCode != null) ... [
                const SizedBox(width: 8),
                DiagnosticStatusChip(
                  label: record.errorCode!, 
                  color: const Color(0xFF8EA2FF),
                ),
              ],
              const SizedBox(width: 8), 
              DiagnosticStatusChip(
                label: '${record.mileage} км', 
                color: Colors.white54,
              ),
            ],  
          ),
          const SizedBox(height: 12),
          Text(
            record.description,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF101010),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              record.recommendation,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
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
    switch(status) {
      case 'active':
        return const Color(0xFFFF5252);
      case 'resolved':
        return const Color(0xFF20C997);
      default: 
        return Colors.white54;
    }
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
        Icons.car_repair_outlined,
        color: color,
      ),
    );
  }

  String _dateLabel (DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
  
  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Активно';
      case 'resolved':
        return 'Восстановлено';
      default:
        return status;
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
}