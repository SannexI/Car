import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<void> openDiagnosticFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String contentType,
}) async {
  final tempDir = await getTemporaryDirectory();

  final safeFileName = _safeFileName(fileName);
  final filePath = '${tempDir.path}/$safeFileName';

  final file = File(filePath);

  await file.writeAsBytes(
    bytes,
    flush: true,
  );

  final result = await OpenFilex.open(file.path);

  if (result.type != ResultType.done) {
    throw Exception(result.message);
  }
}

Future<void> openDiagnosticFileUrl({
  required String url,
}) async {
  throw UnsupportedError('На мобильном используем открытие через bytes');
}

String _safeFileName(String fileName) {
  final trimmed = fileName.trim();

  if (trimmed.isEmpty) {
    return 'diagnostic_file';
  }

  return trimmed.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
}