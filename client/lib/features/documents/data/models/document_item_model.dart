import '../../domain/entities/document_item.dart';

class DocumentItemModel extends DocumentItem {
  const DocumentItemModel({
    required super.id,
    required super.type,
    required super.title,
    required super.description,
    super.vehicleId,
    super.series,
    super.number,
    super.issuedBy,
    super.issuedAt,
    super.fileUrl,
    super.expiresAt,
  });

  factory DocumentItemModel.fromJson(Map<String, dynamic> json) {
    return DocumentItemModel(
      id: json['id'] as String? ?? '',
      vehicleId: json['vehicleId'] as String?,
      type: _normalizeDocumentType(json['type']),
      title: json['title'] as String? ?? 'Документ',

      series: json['series'] as String?,
      number: json['number'] as String?,
      issuedBy: json['issuedBy'] as String?,
      issuedAt: _parseDate(json['issuedAt']),

      description: json['description'] as String? ?? '',
      expiresAt: _parseDate(json['expiresAt']),
      fileUrl: json['fileUrl'] as String?,
    );
  }

  factory DocumentItemModel.fromMap(Map<String, dynamic> map) {
    return DocumentItemModel.fromJson(map);
  }

  Map<String, dynamic> toCreateJson() {
    return {
      if (vehicleId != null && vehicleId!.trim().isNotEmpty)
        'vehicleId': vehicleId,
      'type': _normalizeDocumentType(type),
      'title': title.trim(),

      'series': _nullIfEmpty(series),
      'number': _nullIfEmpty(number),
      'issuedBy': _nullIfEmpty(issuedBy),
      'issuedAt': issuedAt == null ? null : _dateOnlyToUtcIso(issuedAt!),

      'description': description.trim().isEmpty ? null : description.trim(),
      'expiresAt': expiresAt == null ? null : _dateOnlyToUtcIso(expiresAt!),
      'fileUrl': fileUrl == null || fileUrl!.trim().isEmpty
          ? null
          : fileUrl!.trim(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      if (vehicleId != null && vehicleId!.trim().isNotEmpty)
        'vehicleId': vehicleId,
      'type': _normalizeDocumentType(type),
      'title': title.trim(),

      'series': _nullIfEmpty(series),
      'number': _nullIfEmpty(number),
      'issuedBy': _nullIfEmpty(issuedBy),
      'issuedAt': issuedAt == null ? null : _dateOnlyToUtcIso(issuedAt!),

      'description': description.trim().isEmpty ? null : description.trim(),
      'expiresAt': expiresAt == null ? null : _dateOnlyToUtcIso(expiresAt!),
      'fileUrl': fileUrl == null || fileUrl!.trim().isEmpty
          ? null
          : fileUrl!.trim(),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'type': type,
      'title': title,

      'series': series,
      'number': number,
      'issuedBy': issuedBy,
      'issuedAt': issuedAt?.toIso8601String(),

      'description': description,
      'expiresAt': expiresAt?.toIso8601String(),
      'fileUrl': fileUrl,
    };
  }

  static String? _nullIfEmpty(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return value.trim();
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.isEmpty) {
      return null;
    }

    final parsed = DateTime.parse(value).toLocal();

    return DateTime(
      parsed.year,
      parsed.month,
      parsed.day,
    );
  }

  static String _dateOnlyToUtcIso(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      12,
    ).toIso8601String();
  }

  static String _normalizeDocumentType(dynamic value) {
    final rawValue = value?.toString().trim();

    if (rawValue == null || rawValue.isEmpty) {
      return 'OTHER';
    }

    final upperValue = rawValue.toUpperCase();

    switch (upperValue) {
      case 'REGISTRATION_CERTIFICATE':
      case 'STS':
      case 'СТС':
        return 'REGISTRATION_CERTIFICATE';

      case 'VEHICLE_PASSPORT':
      case 'PTS':
      case 'ПТС':
        return 'VEHICLE_PASSPORT';

      case 'OSAGO':
      case 'INSURANCE':
      case 'ОСАГО':
      case 'СТРАХОВКА':
        return 'OSAGO';

      case 'CASCO':
      case 'КАСКО':
        return 'CASCO';

      case 'DRIVER_LICENSE':
      case 'LICENSE':
      case 'ПРАВА':
      case 'ВОДИТЕЛЬСКОЕ УДОСТОВЕРЕНИЕ':
        return 'DRIVER_LICENSE';

      case 'POWER_OF_ATTORNEY':
      case 'ДОВЕРЕННОСТЬ':
        return 'POWER_OF_ATTORNEY';

      case 'PURCHASE_CONTRACT':
      case 'ДКП':
      case 'ДОГОВОР КУПЛИ-ПРОДАЖИ':
        return 'PURCHASE_CONTRACT';

      case 'LEASE_AGREEMENT':
      case 'LEASE':
      case 'ЛИЗИНГ':
      case 'АРЕНДА':
        return 'LEASE_AGREEMENT';

      case 'OTHER':
      case 'ДРУГОЕ':
        return 'OTHER';

      default:
        return 'OTHER';
    }
  }
}