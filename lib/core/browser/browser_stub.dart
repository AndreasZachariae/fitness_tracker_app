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

/// Loads the page again. Only in the browser.
void reloadPage() {}

/// Space at the screen edges the app must keep free: the notch and the home
/// bar of the iPhone, in logical pixels. Only in the browser.
({double top, double right, double bottom, double left}) safeAreaInsets() =>
    (top: 0, right: 0, bottom: 0, left: 0);

/// Fires when [safeAreaInsets] may have changed (rotation, resize).
Stream<void> safeAreaChanges() => const Stream.empty();

/// Whether a new version of the web app is downloaded and waits.
bool get updateReady => false;

/// Fires when a new version is ready.
Stream<void> updateReadyChanges() => const Stream.empty();

/// Starts the waiting version; the page reloads itself once it took over.
void applyUpdate() {}

/// Plays [tones] (ms: tone, pause, tone …) at [hz] with [volume] % (Web
/// Audio, unlocked by the first tap, see flutter_bootstrap.js). Only in
/// the browser.
void playTones(List<int> tones, int hz, int volume) {}

/// The system for the feedback form, e.g. "iOS 17.4"; "Web" when unknown.
String systemLabel() => '';
