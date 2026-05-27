import 'dart:html' as html;
import 'dart:typed_data';

Future<void> openDiagnosticFileUrl({
  required String url,
}) async {
  html.window.open(url, '_blank');
}

Future<void> openDiagnosticFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String contentType,
}) async {
  final blob = html.Blob(
    [bytes],
    contentType.isEmpty ? 'application/octet-stream' : contentType,
  );

  final url = html.Url.createObjectUrlFromBlob(blob);

  final anchor = html.AnchorElement(href: url)
    ..target = '_blank'
    ..rel = 'noopener';

  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();

  Future.delayed(const Duration(minutes: 5), () {
    html.Url.revokeObjectUrl(url);
  });
}