class DiagnosticAttachment {
  final String id;
  final String title;
  final String fileName;
  final String filePath;
  final String type;
  final DateTime addedAt;

  const DiagnosticAttachment({
    required this.id,
    required this.title,
    required this.fileName,
    required this.filePath,
    required this.type,
    required this.addedAt,
  });
}