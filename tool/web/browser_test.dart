// Tests the built web app (2.2.0) in headless Chrome, as far as a browser
// in the container can: start, isolation, storage, sets surviving reloads
// and restarts, the storage guard, release and DEV side by side, no
// requests to other sites. Safari itself only runs on the iPhone.
//
//   dart run tool/web/browser_test.dart <release build> <dev build> <out>
//
// Started by scripts/test-web.sh (builds both, finds Chrome).
import 'dart:io';

import 'package:puppeteer/puppeteer.dart' show Browser;

import 'browser/driver.dart';

/// Texts of the app (lib/core/l10n/strings_de.dart; the tool cannot import
/// Flutter code).
abstract final class T {
  static const noPlan = 'Noch kein Trainingsplan';
  static const settings = 'Einstellungen öffnen';
  static const demo = 'Demo-Daten erzeugen';
  static const create = 'Erzeugen';
  static const about = 'Version, Updates und Feedback';
  static const storage = 'Speicher im Browser';
  static const start = 'Training starten';
  static const saveSet = 'Satz speichern';
  static const set2 = 'Satz 2 von 3';
  static const blocked = 'Daten gerade nicht erreichbar';
  static const reload = 'Neu laden';
  static const update = 'Neue Version bereit';
  static const rotate = 'Bitte das iPhone ins Hochformat drehen.';
  static const tabTraining = 'Training';
  static const heartRate = 'Pulsmesser';
  static const notifications = 'Benachrichtigungen';
  static const trainingSettings = 'Training';
  static const sound = 'Ton am Pausenende';
  static const data = 'Daten';
  static const createBackup = 'Backup erstellen';
  static const backupReady = 'Backup bereit';
  static const share = 'Teilen';
  static const restore = 'Backup wiederherstellen';
  static const restoreConfirm = 'Wiederherstellen';
  static const plan = 'Oberkörper';
}

/// Chrome on Linux has no share sheet: like Safari's, it takes the file;
/// the test reads it back from `window.bodyfitShared`.
const _fakeShareSheet = '''
() => {
  navigator.canShare = () => true;
  navigator.share = async (data) => {
    const file = data.files[0];
    window.bodyfitShared = { name: file.name, text: await file.text() };
  };
}
''';

Future<void> main(List<String> args) async {
  if (args.length != 3) {
    stderr.writeln('dart run tool/web/browser_test.dart <release> <dev> <out>');
    exit(64);
  }
  final out = Directory(args[2]);
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);
  final server = await PagesServer.start(
    release: Directory(args[0]),
    dev: Directory(args[1]),
  );
  final profile = Directory.systemTemp.createTempSync('bodyfit-chrome-');
  final checks = _Checks(out);

  Future<AppTab> newTab(Browser browser) async {
    final page = await browser.newPage();
    await page.evaluateOnNewDocument(_fakeShareSheet);
    return AppTab(page);
  }

  var browser = await launchChrome(profile, server);
  var tab = await newTab(browser);

  Future<void> restartBrowser() async {
    await browser.close();
    browser = await launchChrome(profile, server);
    tab = await newTab(browser);
  }

  Future<List<String>> opfsFiles() async =>
      (await tab.page.evaluate<List<dynamic>>('''
async () => {
  const out = [];
  async function walk(dir, path) {
    for await (const [name, handle] of dir.entries()) {
      out.push(path + name);
      if (handle.kind === 'directory') await walk(handle, path + name + '/');
    }
  }
  await walk(await navigator.storage.getDirectory(), '');
  return out;
}
''')).cast<String>();

  Future<List<String>> indexedDbNames() async =>
      (await tab.page.evaluate<List<dynamic>>(
        '() => indexedDB.databases().then(l => l.map(d => d.name))',
      )).cast<String>();

  try {
    await checks.run('DEV starts isolated, with its service worker', () async {
      await tab.open(server.devUrl);
      final state = await tab.page.evaluate<List<dynamic>>(
        '() => [crossOriginIsolated, !!navigator.serviceWorker.controller]',
      );
      _expect(state[0] == true, 'page not cross-origin isolated');
      _expect(state[1] == true, 'service worker does not control the page');
      await tab.waitFor(T.noPlan, contains: true);
      _expect(
        await tab.page.evaluate<bool>(
          '() => !document.getElementById("splash")',
        ),
        'start picture still shown',
      );
      _expect(!await tab.has(T.update), 'update hint on the first visit');
      final shell = await tab.page.evaluate<Map<dynamic, dynamic>>('''
async () => {
  const manifest = await (await fetch('manifest.json')).json();
  const status = async (u) => (await fetch(u)).status;
  return {
    name: manifest.name,
    title: document.title,
    touchIcon: await status(document.querySelector('link[rel=apple-touch-icon]').href),
    icons: await Promise.all(manifest.icons.map((i) => status(i.src))),
  };
}
''');
      _expect(shell['name'] == 'body.dev()', 'manifest name: ${shell['name']}');
      _expect(shell['title'] == 'body.dev()', 'title: ${shell['title']}');
      _expect(shell['touchIcon'] == 200, 'apple-touch-icon: $shell');
      _expect(
        (shell['icons'] as List).every((s) => s == 200),
        'manifest icons: $shell',
      );
      await tab.screenshot(File('${out.path}/01-dev-start.png'));
    }, tab: () => tab);

    await checks.run('DEV keeps its database in OPFS', () async {
      await tab.openSettings();
      await tab.scrollTo(T.about);
      await tab.tap(T.about);
      await tab.waitFor(T.storage, contains: true);
      _expect(await tab.has('OPFS'), 'About does not show OPFS');
      _expect(
        await tab.has('opfsLocks', contains: true),
        'not opfsLocks: ${await tab.labels()}',
      );
      await tab.screenshot(File('${out.path}/02-dev-about.png'));
      final files = await opfsFiles();
      _expect(
        files.any((f) => f.endsWith('gymlog_dev')),
        'no OPFS entry gymlog_dev: $files',
      );
      await tab.goHome();
    }, tab: () => tab);

    await checks.run(
      'a saved set survives a reload and a browser restart',
      () async {
        await tab.openSettings();
        await tab.scrollTo(T.demo);
        await tab.tap(T.demo);
        await tab.tap(T.create);
        await tab.waitFor('Demo-Daten erzeugt', contains: true);
        await tab.goHome();
        await tab.scrollTo(T.start);
        await tab.tap(T.start);
        await tab.tap(T.saveSet);
        await tab.waitFor(T.set2);
        await tab.screenshot(File('${out.path}/03-dev-set-saved.png'));

        await tab.reload();
        await tab.waitFor(T.set2);

        await restartBrowser();
        await tab.open(server.devUrl);
        await tab.waitFor(T.set2);
      },
      tab: () => tab,
    );

    await checks.run(
      'release runs next to DEV with its own database',
      () async {
        await tab.open(server.releaseUrl);
        await tab.waitFor(T.noPlan, contains: true);
        final files = await opfsFiles();
        _expect(
          files.any((f) => f.endsWith('/gymlog')),
          'no OPFS entry gymlog: $files',
        );
        _expect(
          !(await indexedDbNames()).contains('gymlog'),
          'release database in IndexedDB',
        );
        _expect(
          files.any((f) => f.endsWith('gymlog_dev')),
          'DEV database gone: $files',
        );
        await tab.screenshot(File('${out.path}/04-release-start.png'));
        await tab.open(server.devUrl);
        await tab.waitFor(T.set2);
      },
      tab: () => tab,
    );

    await checks.run(
      // go_router starts at the main screen again.
      'a reload deep inside never strands on a page without „Zurück“',
      () async {
        await tab.open(server.releaseUrl);
        await tab.waitFor(T.noPlan, contains: true);
        await tab.openSettings();
        await tab.scrollTo(T.about);
        await tab.tap(T.about);
        await tab.waitFor(T.storage, contains: true);
        await tab.reload();
        await tab.goHome();
        await tab.waitFor(T.noPlan, contains: true);
      },
      tab: () => tab,
    );

    await checks.run(
      'both apps start offline',
      () async {
        server.offline = true;
        try {
          await tab.open(server.releaseUrl);
          await tab.waitFor(T.noPlan, contains: true);
          await tab.open(server.devUrl);
          await tab.waitFor(T.set2);
          await restartBrowser();
          await tab.open(server.devUrl);
          await tab.waitFor(T.set2);
          await tab.screenshot(File('${out.path}/06-dev-offline.png'));
        } finally {
          server.offline = false;
        }
      },
      tab: () => tab,
      allowedErrors: ['net::ERR', 'Failed to fetch'],
    );

    await checks.run('a new version waits during a training, then starts on „Neu laden“', () async {
      server.nextVersion = true;
      // DEV with its running training: downloaded, but no hint.
      await tab.open(server.devUrl);
      await tab.waitFor(T.set2);
      await tab.page.evaluate<void>(
        '() => navigator.serviceWorker.getRegistration().then(r => r.update())',
      );
      await tab.waitForJs(
        '() => document.documentElement.dataset.bodyfitUpdate === "1"',
      );
      await tab.settle(const Duration(seconds: 1));
      _expect(!await tab.has(T.update), 'update hint during a training');
      _expect(await tab.has(T.set2), 'the training was reloaded');

      // Release without a training: the hint, and a tap starts it.
      await tab.open(server.releaseUrl);
      await tab.waitFor(T.noPlan, contains: true);
      await tab.page.evaluate<void>(
        '() => navigator.serviceWorker.getRegistration().then(r => r.update())',
      );
      await tab.waitFor(T.update, timeout: const Duration(seconds: 60));
      await tab.screenshot(File('${out.path}/07-release-update.png'));
      await tab.tap(T.reload);
      await tab.ready();
      await tab.waitFor(T.noPlan, contains: true);
      _expect(!await tab.has(T.update), 'hint still shown after the update');
      final caches = (await tab.page.evaluate<List<dynamic>>(
        '() => caches.keys()',
      )).cast<String>();
      final release = caches
          .where((c) => c.startsWith('bodyfit:/fitness_tracker_app/:'))
          .toList();
      _expect(
        release.length == 1 && release.single.contains(':next-'),
        'release caches after the update: $caches',
      );
      _expect(
        caches.any((c) => c.startsWith('bodyfit:/fitness_tracker_app/dev/:')),
        'the update removed the DEV cache: $caches',
      );
    }, tab: () => tab);

    await checks.run('the home bar and landscape on the iPhone', () async {
      await tab.open(server.devUrl);
      await tab.waitFor(T.set2);
      final before = (await tab.position(T.tabTraining))!.y;
      // Safari reports the home bar as safe-area-inset-bottom; Chrome has
      // none, so the CSS variable is set by hand.
      await tab.page.evaluate<void>(
        '() => { document.documentElement.style.setProperty("--sab", "34px");'
        ' window.dispatchEvent(new Event("resize")); }',
      );
      await tab.settle();
      final after = (await tab.position(T.tabTraining))!.y;
      _expect(
        (before - after - 34).abs() < 2,
        'tab bar labels moved ${before - after} px instead of 34',
      );
      await tab.screenshot(File('${out.path}/08-dev-home-bar.png'));

      await tab.page.setViewport(iphoneLandscape);
      await tab.waitFor(T.rotate);
      await tab.screenshot(File('${out.path}/09-dev-landscape.png'));
      await tab.page.setViewport(iphone);
      await tab.waitGone(T.rotate);
      await tab.waitFor(T.set2);
    }, tab: () => tab);

    await checks.run('settings show only what Safari can do', () async {
      await tab.open(server.devUrl);
      await tab.waitFor(T.set2);
      await tab.openSettings();
      await tab.waitFor(T.data);
      _expect(!await tab.has(T.heartRate), 'heart rate monitor offered');
      _expect(!await tab.has(T.notifications), 'notifications offered');
      await tab.tap(T.trainingSettings);
      await tab.waitFor(T.sound);
      await tab.screenshot(File('${out.path}/10-dev-sound.png'));
      await tab.goHome();
    }, tab: () => tab);

    await checks.run(
      'a backup from DEV moves into the release app (as from Android)',
      () async {
        await tab.open(server.devUrl);
        await tab.waitFor(T.set2);
        await tab.openSettings();
        await tab.tap(T.data);
        await tab.tap(T.createBackup);
        await tab.waitFor(T.backupReady);
        await tab.screenshot(File('${out.path}/11-dev-backup-ready.png'));
        await tab.press(T.share);
        await tab.waitForJs('() => !!window.bodyfitShared');
        final shared = await tab.page.evaluate<Map<dynamic, dynamic>>(
          '() => window.bodyfitShared',
        );
        final name = shared['name'] as String;
        final text = shared['text'] as String;
        _expect(
          name.startsWith('gymlog') && name.endsWith('.json'),
          'file name $name',
        );
        _expect(text.contains('"sessions"'), 'not a backup: ${text.length}');
        await tab.waitFor('Letztes Backup', contains: true);
        await tab.goHome();

        final file = File('${out.path}/$name')..writeAsStringSync(text);
        await tab.open(server.releaseUrl);
        await tab.waitFor(T.noPlan, contains: true);
        await tab.openSettings();
        await tab.tap(T.data);
        final chooser = tab.page.waitForFileChooser();
        await tab.press(T.restore);
        await (await chooser).accept([file]);
        await tab.tap(T.restoreConfirm);
        await tab.goHome();
        await tab.waitFor(T.plan, contains: true);
        await tab.screenshot(File('${out.path}/12-release-restored.png'));
      },
      tab: () => tab,
    );

    await checks.run(
      'without the service worker the app opens nothing and asks to reload',
      () async {
        await tab.page.evaluate<void>(
          '() => navigator.serviceWorker.getRegistrations()'
          '.then(l => Promise.all(l.map(r => r.unregister())))',
        );
        server.noServiceWorker = true;
        await tab.open(server.devUrl);
        await tab.waitFor(T.blocked);
        _expect(
          await tab.page.evaluate<bool>('() => crossOriginIsolated') == false,
          'page is isolated although sw.js is missing',
        );
        final idb = await indexedDbNames();
        _expect(
          !idb.contains('gymlog_dev'),
          'a second database was created in IndexedDB: $idb',
        );
        await tab.screenshot(File('${out.path}/05-dev-blocked.png'));

        server.noServiceWorker = false;
        await tab.tap(T.reload);
        await tab.ready();
        await tab.waitFor(T.set2);
      },
      tab: () => tab,
      // The missing sw.js is logged as an error on purpose.
      allowedErrors: ['sw.js', '404', 'Service worker'],
    );

    checks.check('no requests to other sites', () {
      _expect(server.foreign.isEmpty, 'requests: ${server.foreign}');
    });
  } finally {
    await browser.close();
    await server.close();
    profile.deleteSync(recursive: true);
  }

  exit(checks.report());
}

void _expect(bool condition, String message) {
  if (!condition) throw _Failed(message);
}

class _Failed implements Exception {
  _Failed(this.message);

  final String message;

  @override
  String toString() => message;
}

class _Checks {
  _Checks(this.out);

  final Directory out;
  final _results = <String>[];
  var _failed = 0;

  /// Runs one check; afterwards the tab must have logged no errors.
  Future<void> run(
    String name,
    Future<void> Function() body, {
    required AppTab Function() tab,
    List<String> allowedErrors = const [],
  }) async {
    final errorsBefore = tab().errors.length;
    try {
      await body();
      final errors = tab().errors
          .skip(errorsBefore)
          .where((e) => !allowedErrors.any(e.contains))
          .toList();
      _expect(errors.isEmpty, 'errors in the console: $errors');
      _pass(name);
    } on Object catch (e) {
      _fail(name, e);
      try {
        await tab().screenshot(
          File('${out.path}/failed-${_results.length}.png'),
        );
      } on Object {
        // No screenshot then.
      }
    }
  }

  void check(String name, void Function() body) {
    try {
      body();
      _pass(name);
    } on Object catch (e) {
      _fail(name, e);
    }
  }

  void _pass(String name) {
    _results.add('ok    $name');
    stdout.writeln('ok    $name');
  }

  void _fail(String name, Object error) {
    _failed++;
    _results.add('FAIL  $name\n      $error');
    stdout.writeln('FAIL  $name\n      $error');
  }

  int report() {
    final summary = _failed == 0
        ? 'Alle ${_results.length} Browser-Prüfungen grün.'
        : '$_failed von ${_results.length} Browser-Prüfungen fehlgeschlagen.';
    File('${out.path}/report.txt')
        .writeAsStringSync('${_results.join('\n')}\n\n$summary\n');
    stdout.writeln('\n$summary Bilder: ${out.path}');
    return _failed == 0 ? 0 : 1;
  }
}
