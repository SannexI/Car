import 'dart:typed_data';

class DocumentFileData {
  final Uint8List bytes;
  final String fileName;
  final String contentType;

  const DocumentFileData({
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });
}