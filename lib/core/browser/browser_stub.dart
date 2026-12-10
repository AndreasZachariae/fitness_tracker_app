import 'dart:typed_data';

/// Asks the browser to keep the app's data under storage pressure; `true`
/// when it will (or already does). Only in the browser.
Future<bool> persistStorage() async => false;

/// Whether the page runs cross-origin isolated (needed for OPFS in Safari).
bool get crossOriginIsolated => false;

/// Hands [bytes] to the browser as a download named [fileName].
Future<void> downloadFile(
  Uint8List bytes,
  String fileName,
  String mimeType,
) async => throw UnsupportedError('Only in the browser');
