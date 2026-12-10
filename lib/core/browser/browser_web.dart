import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

@JS('bodyfitTones')
external void _tones(JSArray<JSNumber> tones, int hz, int volume);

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

/// Loads the page again, like pulling down in Safari.
void reloadPage() => web.window.location.reload();

web.HTMLElement? _insetProbe;

/// Space at the screen edges the app must keep free: the notch and the home
/// bar of the iPhone (CSS `env(safe-area-inset-*)`, via the variables
/// `--sat` … in index.html), in logical pixels.
({double top, double right, double bottom, double left}) safeAreaInsets() {
  final probe = _insetProbe ??= () {
    final div = web.document.createElement('div') as web.HTMLElement;
    div.style.cssText =
        'position:fixed;top:0;left:0;width:0;height:0;visibility:hidden;'
        'pointer-events:none;'
        'padding:var(--sat) var(--sar) var(--sab) var(--sal)';
    web.document.body?.append(div);
    return div;
  }();
  final style = web.window.getComputedStyle(probe);
  double px(String value) =>
      double.tryParse(value.replaceAll('px', '').trim()) ?? 0;
  return (
    top: px(style.paddingTop),
    right: px(style.paddingRight),
    bottom: px(style.paddingBottom),
    left: px(style.paddingLeft),
  );
}

/// Fires when [safeAreaInsets] may have changed (rotation, resize).
Stream<void> safeAreaChanges() =>
    _events(web.window, const ['resize', 'orientationchange']);

/// Whether a new version of the web app is downloaded and waits (set by
/// flutter_bootstrap.js).
bool get updateReady =>
    web.document.documentElement?.getAttribute('data-bodyfit-update') == '1';

/// Fires when a new version is ready.
Stream<void> updateReadyChanges() =>
    _events(web.window, const ['bodyfit-update']);

/// Starts the waiting version (flutter_bootstrap.js); the page reloads
/// itself once it took over.
void applyUpdate() =>
    web.window.dispatchEvent(web.Event('bodyfit-apply-update'));

Stream<void> _events(web.EventTarget target, List<String> types) {
  late final StreamController<void> controller;
  final listener = ((web.Event _) => controller.add(null)).toJS;
  controller = StreamController<void>.broadcast(
    onListen: () {
      for (final type in types) {
        target.addEventListener(type, listener);
      }
    },
    onCancel: () {
      for (final type in types) {
        target.removeEventListener(type, listener);
      }
    },
  );
  return controller.stream;
}

/// Plays [tones] (ms: tone, pause, tone …) at [hz] with [volume] % via Web
/// Audio (flutter_bootstrap.js unlocks it with the first tap, as Safari
/// demands). Nothing when the browser has no audio.
void playTones(List<int> tones, int hz, int volume) {
  if (!web.window.hasProperty('bodyfitTones'.toJS).toDart) return;
  _tones([for (final t in tones) t.toJS].toJS, hz, volume);
}

/// The system for the feedback form: "iOS 17.4" on the iPhone (from the
/// user agent), otherwise "Web".
String systemLabel() {
  final agent = web.window.navigator.userAgent;
  final ios = RegExp(r'(?:iPhone|CPU) OS (\d+)_(\d+)').firstMatch(agent);
  if (ios != null) return 'iOS ${ios[1]}.${ios[2]}';
  return 'Web';
}
