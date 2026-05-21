class DocumentItem {
  final String id;
  final String? vehicleId;

  final String type;
  final String title;

  final String? series;
  final String? number;
  final String? issuedBy;
  final DateTime? issuedAt;

  final String description;
  final DateTime? expiresAt;
  final String? fileUrl;

  const DocumentItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.vehicleId,
    this.series,
    this.number,
    this.issuedBy,
    this.issuedAt,
    this.expiresAt,
    this.fileUrl,
  });
}