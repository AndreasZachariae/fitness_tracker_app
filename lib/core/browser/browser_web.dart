import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Asks the browser to keep the app's data under storage pressure; `true`
/// when it will (or already does). Safari answers for web apps on the home
/// screen; in a tab it may refuse.
Future<bool> persistStorage() async {
  try {
    final storage = web.window.navigator.storage;
    if ((await storage.persisted().toDart).toDart) return true;
    return (await storage.persist().toDart).toDart;
  } on Object {
    return false;
  }
}

/// Whether the page runs cross-origin isolated (needed for OPFS in Safari).
bool get crossOriginIsolated => web.window.crossOriginIsolated;

/// Hands [bytes] to the browser as a download named [fileName]. The link
/// stays valid for a minute: Safari reads it only after the click returned.
Future<void> downloadFile(
  Uint8List bytes,
  String fileName,
  String mimeType,
) async {
  final blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}
