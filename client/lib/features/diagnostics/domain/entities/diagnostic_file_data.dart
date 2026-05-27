import 'dart:typed_data';

class DiagnosticFileData {
  final Uint8List bytes;
  final String fileName;
  final String contentType;

  const DiagnosticFileData({
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });
}