import 'dart:typed_data';

Future<void> openDiagnosticFileUrl({
  required String url,
}) async {
  throw UnsupportedError('Открытие файлов по URL не поддерживается');
}

Future<void> openDiagnosticFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String contentType,
}) async {
  throw UnsupportedError('Открытие файлов не поддерживается на этой платформе');
}