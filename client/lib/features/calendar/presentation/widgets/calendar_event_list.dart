import 'package:flutter/material.dart';

import '../../domain/entities/calendar_event.dart';

class CalendarEventList extends StatelessWidget {
  final List<CalendarEvent> events;
  final ValueChanged<CalendarEvent> onEventTap;

  const CalendarEventList({
    super.key,
    required this.events,
    required this.onEventTap,
  });

  Color _parseColor(String hex) {
    try {
      var value = hex.trim().replaceAll('#', '');

      if (value.startsWith('0x')) {
        value = value.substring(2);
      }

      if (value.length == 6) {
        value = 'FF$value';
      }

      return Color(int.parse(value, radix: 16));
    } catch (_) {
      return const Color(0xFF4A4DFF);
    }
  }

  bool _isCustomType(String type) {
    final normalized = type.toLowerCase().trim();

    return normalized == 'custom' ||
        normalized == 'custom_service' ||
        normalized == 'custom_document' ||
        normalized == 'custom_label' ||
        normalized == 'label' ||
        normalized == 'my' ||
        normalized == 'personal';
  }

  String _typeLabel(String type) {
    final normalized = type.toLowerCase().trim();

    if (normalized == 'custom_service') {
      return 'ТО';
    }

    if (normalized == 'custom_document') {
      return 'Документы';
    }

    if (_isCustomType(normalized)) {
      return 'Моя метка';
    }

    if (normalized == 'document' ||
        normalized == 'documents' ||
        normalized == 'docs' ||
        normalized == 'документ') {
      return 'Документы';
    }

    if (normalized == 'service' ||
        normalized == 'maintenance' ||
        normalized == 'то' ||
        normalized == 'service_event') {
      return 'ТО';
    }

    if (normalized == 'diagnostic' || normalized == 'diagnostics') {
      return 'Диагностика';
    }

    return type;
  }

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Text(
        'На выбранную дату событий нет',
        style: TextStyle(color: Colors.white54),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final event = events[index];
        final canEdit = _isCustomType(event.type);

        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onEventTap(event),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF171717),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: _parseColor(event.colorHex),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (event.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          event.description,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        _typeLabel(event.type),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  canEdit ? Icons.edit_outlined : Icons.chevron_right_rounded,
                  color: Colors.white38,
                  size: canEdit ? 18 : 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}