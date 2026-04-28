class DocumentItem {
  final String id;
  final String type;
  final String title;
  final String description;
  final DateTime? expiresAt;
  final String? fileUrl;

  const DocumentItem ({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.expiresAt,
    this.fileUrl,
  });
}