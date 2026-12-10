// Drives the web app in headless Chrome through Flutter's semantics tree
// (2.2.0). Flutter draws everything into a canvas; with semantics switched
// on, every button, text and field also exists as an element with a label,
// which this driver finds, taps and reads.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:puppeteer/puppeteer.dart';

/// iPhone 13/14/15 in portrait (CSS pixels).
const iphone = DeviceViewport(
  width: 390,
  height: 844,
  deviceScaleFactor: 3,
  isMobile: true,
  hasTouch: true,
);

/// The same phone turned sideways.
const iphoneLandscape = DeviceViewport(
  width: 844,
  height: 390,
  deviceScaleFactor: 3,
  isMobile: true,
  hasTouch: true,
  isLandscape: true,
);

/// One browser tab with the web app and everything it logged.
class AppTab {
  AppTab(this.page) {
    page.onConsole.listen((m) {
      final line = '${m.type.name}: ${m.text}';
      console.add(line);
      if (m.type == ConsoleMessageType.error) errors.add(line);
    });
    page.onError.listen((e) => errors.add('page error: $e'));
    page.onPageCrashed.listen((_) => errors.add('page crashed'));
  }

  final Page page;
  final console = <String>[];
  final errors = <String>[];

  /// Opens [url], waits until Flutter has drawn its first frame and
  /// switches semantics on.
  Future<void> open(String url) async {
    await page.goto(url, wait: Until.load);
    await ready();
  }

  /// Reloads like pulling down in Safari, then waits as in [open].
  Future<void> reload() async {
    await page.reload(wait: Until.load);
    await ready();
  }

  /// Waits for the Flutter view (the bootstrap may reload the page once
  /// for the service worker) and switches semantics on.
  Future<void> ready({Duration timeout = const Duration(seconds: 60)}) async {
    await _until(
      'Flutter view',
      () async =>
          await page.evaluate<bool>(
            '() => !!document.querySelector("flt-semantics-placeholder")',
          ) ==
          true,
      timeout,
    );
    await page.evaluate<void>(
      '() => document.querySelector("flt-semantics-placeholder").click()',
    );
    await _until(
      'semantics',
      () async => (await labels()).isNotEmpty,
      const Duration(seconds: 15),
    );
  }

  /// All labels and texts the semantics tree shows right now.
  Future<List<String>> labels() async {
    final raw = await page.evaluate<List<dynamic>>(_labelsJs);
    return raw.cast<String>();
  }

  /// Waits until an element with [text] (exact, or contained if
  /// [contains]) is shown.
  Future<void> waitFor(
    String text, {
    bool contains = false,
    Duration timeout = const Duration(seconds: 20),
  }) => _until(
    '„$text“',
    () async => (await _find(text, contains: contains)) != null,
    timeout,
  );

  /// Waits until no element with [text] is shown.
  Future<void> waitGone(
    String text, {
    Duration timeout = const Duration(seconds: 20),
  }) => _until('no „$text“', () async => (await _find(text)) == null, timeout);

  /// Whether an element with [text] is shown.
  Future<bool> has(String text, {bool contains = false}) async =>
      (await _find(text, contains: contains)) != null;

  /// A real tap at the element's position: the browser counts it as a
  /// user gesture, which a file picker or the share sheet needs.
  Future<void> press(String text, {bool contains = false}) async {
    await waitFor(text, contains: contains);
    ({double x, double y})? box;
    await _until('„$text“ standing still', () async {
      final before = await _find(text, contains: contains);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      box = await _find(text, contains: contains);
      return box != null && before == box;
    }, const Duration(seconds: 10));
    await page.mouse.click(Point(box!.x, box!.y));
    await settle();
  }

  /// Taps the element with [text]. Clicks the element itself, so Flutter taps exactly that widget, also
  /// while pages still slide. Waits until it stands still first.
  Future<void> tap(String text, {bool contains = false}) async {
    await waitFor(text, contains: contains);
    await _until('„$text“ standing still', () async {
      final before = await _find(text, contains: contains);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final now = await _find(text, contains: contains);
      return now != null && before == now;
    }, const Duration(seconds: 10));
    final clicked = await page.evaluate<bool>(
      _findJs.replaceFirst(
        'return best && {x: best.x, y: best.y};',
        'if (best) best.el.click(); return !!best;',
      ),
      args: [text, contains],
    );
    if (!clicked) throw StateError('„$text“ vanished before the tap');
    await settle();
  }

  /// Scrolls the content under the middle of the screen until [text] is
  /// shown (Flutter only builds what is near the screen).
  Future<void> scrollTo(String text, {int maxSteps = 30}) async {
    for (var i = 0; i < maxSteps; i++) {
      final box = await _find(text);
      final height = page.viewport!.height;
      if (box != null && box.y > 60 && box.y < height - 120) return;
      await page.mouse.move(Point(page.viewport!.width / 2, height / 2));
      await page.mouse.wheel(deltaY: box != null && box.y <= 60 ? -200 : 250);
      await settle(const Duration(milliseconds: 300));
    }
    throw StateError(
      '„$text“ not found by scrolling. Shown: ${await labels()}',
    );
  }

  /// Position of the element with [text], or null.
  Future<({double x, double y})?> position(String text) => _find(text);

  /// Waits until [script] (a JS function) returns true.
  Future<void> waitForJs(
    String script, {
    Duration timeout = const Duration(seconds: 60),
  }) => _until(
    script,
    () async => await page.evaluate<bool>(script) == true,
    timeout,
  );

  /// Taps „Zurück“ until the main screen with its tab bar is shown.
  Future<void> goHome() async {
    for (var i = 0; i < 8; i++) {
      await settle(const Duration(milliseconds: 400));
      if (await has('Statistik') && !await has('Zurück')) return;
      try {
        await tap('Zurück');
      } on Object {
        // Gone while a page slid away; look again.
      }
    }
    throw StateError('Main screen not reached. Shown: ${await labels()}');
  }

  /// Opens the settings; during a training the Training tab has no button
  /// for them, the statistics tab has.
  Future<void> openSettings() async {
    if (!await has('Einstellungen öffnen')) await tap('Statistik');
    await tap('Einstellungen öffnen');
  }

  /// Types [text] into the focused field.
  Future<void> type(String text) async {
    await page.keyboard.type(text);
    await settle();
  }

  /// Lets animations and database writes finish.
  Future<void> settle([
    Duration duration = const Duration(milliseconds: 700),
  ]) => Future<void>.delayed(duration);

  /// Saves a screenshot to [file].
  Future<void> screenshot(File file) async {
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(await page.screenshot());
  }

  Future<({double x, double y})?> _find(
    String text, {
    bool contains = false,
  }) async {
    final found = await page.evaluate<Map<dynamic, dynamic>?>(
      _findJs,
      args: [text, contains],
    );
    if (found == null) return null;
    return (
      x: (found['x'] as num).toDouble(),
      y: (found['y'] as num).toDouble(),
    );
  }

  Future<void> _until(
    String what,
    Future<bool> Function() check,
    Duration timeout,
  ) async {
    final end = DateTime.now().add(timeout);
    while (true) {
      try {
        if (await check()) return;
      } on Object {
        // The page may be navigating (bootstrap reload); try again.
      }
      if (DateTime.now().isAfter(end)) {
        var shown = const <String>[];
        try {
          shown = await labels();
        } on Object {
          // Nothing to show.
        }
        throw TimeoutException('Waiting for $what. Shown: $shown');
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }
}

/// Text of a semantics element: its label, else its own text.
const _labelOf = '''
(e) => {
  const label = (e.getAttribute('aria-label') || '').trim();
  if (label) return label;
  let own = '';
  for (const n of e.childNodes) if (n.nodeType === 3) own += n.textContent;
  own = own.trim();
  if (own) return own;
  if (e.tagName === 'SPAN' || e.children.length === 0) return (e.textContent || '').trim();
  return '';
}
''';

const _labelsJs =
    '''
() => {
  const labelOf = $_labelOf;
  const out = [];
  for (const e of document.querySelectorAll('flt-semantics, flt-semantics *')) {
    const t = labelOf(e);
    if (t && !out.includes(t)) out.push(t);
  }
  return out;
}
''';

const _findJs =
    '''
(text, contains) => {
  const labelOf = $_labelOf;
  let best = null;
  for (const e of document.querySelectorAll('flt-semantics, flt-semantics *')) {
    const t = labelOf(e);
    // A list tile reads title and subtitle as one label, one per line.
    if (!t || !(contains ? t.includes(text) : t === text || t.split('\\n').includes(text))) continue;
    const r = e.getBoundingClientRect();
    if (r.width === 0 || r.height === 0) continue;
    if (r.bottom <= 0 || r.top >= innerHeight) continue;
    // The smallest match is the element itself, not a group around it.
    const area = r.width * r.height;
    if (!best || area < best.area) {
      best = {x: r.left + r.width / 2, y: r.top + r.height / 2, area, el: e};
    }
  }
  return best && {x: best.x, y: best.y};
}
''';

/// Serves the builds like GitHub Pages does: plain files with short
/// caching and without the isolation headers (those come from sw.js), the
/// release app under `/fitness_tracker_app/`, DEV under `…/dev/`.
///
/// It also acts as the browser's proxy: every request to another host
/// lands here, is refused and recorded in [foreign] (CLAUDE.md rule 6).
class PagesServer {
  PagesServer._(this._server, this.release, this.dev);

  /// A fixed [port] keeps the origin, and with it the storage, between
  /// two servers.
  static Future<PagesServer> start({
    Directory? release,
    Directory? dev,
    int port = 0,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    final pages = PagesServer._(server, release, dev);
    server.listen(pages._handle);
    return pages;
  }

  final HttpServer _server;

  /// Build served at `/fitness_tracker_app/`.
  Directory? release;

  /// Build served at `/fitness_tracker_app/dev/`.
  Directory? dev;

  /// Requests to other hosts (should stay empty).
  final foreign = <String>[];

  /// Requests per path, to see what the service worker fetched.
  final served = <String>[];

  /// While set, every request fails as if the phone were offline.
  bool offline = false;

  /// While set, `sw.js` names another version, as after a new release.
  bool nextVersion = false;

  /// While set, `sw.js` is missing: the service worker cannot install, the
  /// page stays without the isolation headers.
  bool noServiceWorker = false;

  int get port => _server.port;

  String get releaseUrl => 'http://127.0.0.1:$port/fitness_tracker_app/';

  String get devUrl => '${releaseUrl}dev/';

  /// Argument that sends Chrome's requests to other hosts here.
  String get proxyArg => '--proxy-server=127.0.0.1:$port';

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    final host = request.headers.host;
    if (request.method == 'CONNECT' ||
        (host != null && host != '127.0.0.1') ||
        request.uri.hasAuthority && request.uri.host != '127.0.0.1') {
      foreign.add('${request.method} ${request.uri}');
      response.statusCode = HttpStatus.forbidden;
      await response.close();
      return;
    }
    if (offline) {
      // A closed connection looks like no network to the browser.
      await response.detachSocket().then((s) => s.destroy());
      return;
    }
    final path = request.uri.path;
    served.add(path);
    const base = '/fitness_tracker_app/';
    Directory? root;
    var rest = '';
    if (path.startsWith('${base}dev/')) {
      root = dev;
      rest = path.substring('${base}dev/'.length);
    } else if (path.startsWith(base)) {
      root = release;
      rest = path.substring(base.length);
    }
    if (rest.isEmpty || rest.endsWith('/')) rest = '${rest}index.html';
    if (noServiceWorker && rest == 'sw.js') root = null;
    final file = root == null ? null : File('${root.path}/$rest');
    if (file == null || rest.contains('..') || !file.existsSync()) {
      response.statusCode = HttpStatus.notFound;
      response.write('404');
      await response.close();
      return;
    }
    response.headers
      ..set(HttpHeaders.contentTypeHeader, _type(rest))
      ..set(HttpHeaders.cacheControlHeader, 'max-age=600');
    if (rest == 'sw.js' && nextVersion) {
      final text = file.readAsStringSync();
      const marker = 'const VERSION = "';
      if (!text.contains(marker)) throw StateError('sw.js without VERSION');
      response.write(text.replaceFirst(marker, '${marker}next-'));
    } else {
      await response.addStream(file.openRead());
    }
    await response.close();
  }

  static String _type(String path) => switch (path.split('.').last) {
    'html' => 'text/html; charset=utf-8',
    'js' || 'mjs' => 'text/javascript; charset=utf-8',
    'wasm' => 'application/wasm',
    'json' => 'application/json; charset=utf-8',
    'png' => 'image/png',
    'ttf' => 'font/ttf',
    'otf' => 'font/otf',
    'txt' => 'text/plain; charset=utf-8',
    'bin' => 'application/octet-stream',
    _ => 'application/octet-stream',
  };
}

/// Starts headless Chrome with its own profile in [profile] (kept between
/// launches, like Safari keeps the storage of the web app).
Future<Browser> launchChrome(Directory profile, PagesServer server) {
  final chrome = Platform.environment['CHROME_EXECUTABLE'];
  if (chrome == null || chrome.isEmpty) {
    throw StateError('CHROME_EXECUTABLE is not set (tool/web/chrome.sh).');
  }
  return puppeteer.launch(
    executablePath: chrome,
    userDataDir: profile.path,
    defaultViewport: iphone,
    noSandboxFlag: true,
    args: [server.proxyArg],
  );
}

/// Pretty JSON for reports.
String pretty(Object? value) =>
    const JsonEncoder.withIndent('  ').convert(value);
