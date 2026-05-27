import '../../domain/entities/diagnostic_attachment.dart';

class DiagnosticAttachmentModel extends DiagnosticAttachment {
  const DiagnosticAttachmentModel({
    required super.id,
    required super.title,
    required super.fileName,
    required super.fileUrl,
    super.mimeType,
    super.sizeBytes,
    required super.createdAt,
  });

  factory DiagnosticAttachmentModel.fromJson(Map<String, dynamic> json) {
    return DiagnosticAttachmentModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Вложение',
      fileName: json['fileName'] as String? ?? 'file',
      fileUrl: json['fileUrl'] as String? ?? '',
      mimeType: json['mimeType'] as String?,
      sizeBytes: _parseIntOrNull(json['sizeBytes']),
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  factory DiagnosticAttachmentModel.fromMap(Map<String, dynamic> map) {
    return DiagnosticAttachmentModel.fromJson(map);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'filePath': fileUrl,
      'type': type,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'createdAt': createdAt.toIso8601String(),
      'addedAt': createdAt.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }

    return DateTime.parse(value).toLocal();
  }

  static int? _parseIntOrNull(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is num) return value.toInt();

    if (value is String) {
      return int.tryParse(value);
    }

    return null;
  }
}