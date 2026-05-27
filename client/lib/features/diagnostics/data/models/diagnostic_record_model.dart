import '../../domain/entities/diagnostic_record.dart';
import 'diagnostic_attachment_model.dart';

class DiagnosticRecordModel extends DiagnosticRecord {
  const DiagnosticRecordModel({
    required super.id,
    required super.title,
    required super.description,
    required super.recommendation,
    required super.date,
    required super.mileage,
    required super.severity,
    required super.status,
    super.vehicleId,
    super.errorCode,
    super.attachments = const [],
  });

  factory DiagnosticRecordModel.fromJson(Map<String, dynamic> json) {
    return DiagnosticRecordModel(
      id: json['id'] as String? ?? '',
      vehicleId: json['vehicleId'] as String?,
      title: json['title'] as String? ?? 'Диагностика',
      description: json['description'] as String? ?? '',
      recommendation: json['recommendation'] as String? ?? '',
      date: _parseDate(json['date']) ?? DateTime.now(),
      mileage: _parseInt(json['mileage']),
      severity: _normalizeSeverity(json['severity']),
      status: _normalizeStatus(json['status']),
      errorCode: json['errorCode'] as String?,
      attachments: (json['attachments'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DiagnosticAttachmentModel.fromJson)
          .toList(),
    );
  }

  factory DiagnosticRecordModel.fromMap(Map<String, dynamic> map) {
    return DiagnosticRecordModel.fromJson(map);
  }

  Map<String, dynamic> toCreateJson() {
    return {
      if (vehicleId != null && vehicleId!.trim().isNotEmpty)
        'vehicleId': vehicleId,
      'title': title.trim(),
      'description': description.trim(),
      'recommendation':
          recommendation.trim().isEmpty ? null : recommendation.trim(),
      'errorCode': errorCode == null || errorCode!.trim().isEmpty
          ? null
          : errorCode!.trim(),
      'mileage': mileage,
      'severity': _toApiSeverity(severity),
      'status': _toApiStatus(status),
      'date': _dateOnlyToUtcIso(date),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      if (vehicleId != null && vehicleId!.trim().isNotEmpty)
        'vehicleId': vehicleId,
      'title': title.trim(),
      'description': description.trim(),
      'recommendation':
          recommendation.trim().isEmpty ? null : recommendation.trim(),
      'errorCode': errorCode == null || errorCode!.trim().isEmpty
          ? null
          : errorCode!.trim(),
      'mileage': mileage,
      'severity': _toApiSeverity(severity),
      'status': _toApiStatus(status),
      'date': _dateOnlyToUtcIso(date),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'title': title,
      'description': description,
      'recommendation': recommendation,
      'date': date.toIso8601String(),
      'mileage': mileage,
      'severity': severity,
      'status': status,
      'errorCode': errorCode,
      'attachments': attachments.map((attachment) {
        return DiagnosticAttachmentModel(
          id: attachment.id,
          title: attachment.title,
          fileName: attachment.fileName,
          fileUrl: attachment.fileUrl,
          mimeType: attachment.mimeType,
          sizeBytes: attachment.sizeBytes,
          createdAt: attachment.createdAt,
        ).toMap();
      }).toList(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }

    return DateTime.parse(value).toLocal();
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;

    if (value is num) return value.toInt();

    if (value is String) {
      return int.tryParse(value) ?? 0;
    }

    return 0;
  }

  static String _dateOnlyToUtcIso(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      12,
    ).toIso8601String();
  }

  static String _normalizeSeverity(dynamic value) {
    final rawValue = value?.toString().trim().toUpperCase();

    switch (rawValue) {
      case 'CRITICAL':
      case 'КРИТИЧНО':
        return 'critical';

      case 'WARNING':
      case 'ВНИМАНИЕ':
        return 'warning';

      case 'INFO':
      case 'ИНФО':
        return 'info';

      default:
        return 'warning';
    }
  }

  static String _normalizeStatus(dynamic value) {
    final rawValue = value?.toString().trim().toUpperCase();

    switch (rawValue) {
      case 'ACTIVE':
      case 'АКТИВНО':
        return 'active';

      case 'RESOLVED':
      case 'УСТРАНЕНО':
        return 'resolved';

      default:
        return 'active';
    }
  }

  static String _toApiSeverity(String value) {
    switch (value.toLowerCase().trim()) {
      case 'critical':
        return 'CRITICAL';

      case 'info':
        return 'INFO';

      case 'warning':
      default:
        return 'WARNING';
    }
  }

  static String _toApiStatus(String value) {
    switch (value.toLowerCase().trim()) {
      case 'resolved':
        return 'RESOLVED';

      case 'active':
      default:
        return 'ACTIVE';
    }
  }
}