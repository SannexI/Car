class DiagnosticAttachment {
  final String id;
  final String title;
  final String fileName;
  final String fileUrl;
  final String? mimeType;
  final int? sizeBytes;
  final DateTime createdAt;

  const DiagnosticAttachment({
    required this.id,
    required this.title,
    required this.fileName,
    required this.fileUrl,
    this.mimeType,
    this.sizeBytes,
    required this.createdAt,
  });

  String get filePath => fileUrl;

  String get type {
    final lowerFileName = fileName.toLowerCase();
    final lowerMimeType = mimeType?.toLowerCase() ?? '';

    if (lowerMimeType.contains('pdf') || lowerFileName.endsWith('.pdf')) {
      return 'pdf';
    }

    if (lowerMimeType.contains('image') ||
        lowerFileName.endsWith('.jpg') ||
        lowerFileName.endsWith('.jpeg') ||
        lowerFileName.endsWith('.png') ||
        lowerFileName.endsWith('.webp')) {
      return 'image';
    }

    return 'file';
  }

  DateTime get addedAt => createdAt;
}