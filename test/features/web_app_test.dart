import 'dart:io';
import 'dart:typed_data';

import 'package:drift_flutter/drift_flutter.dart'
    show MissingBrowserFeature, WasmStorageImplementation, WebStorageApi;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/device.dart';
import 'package:gymlog/core/heart_rate_monitor.dart';
import 'package:gymlog/core/home_bridge.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/core/notifications.dart';
import 'package:gymlog/core/platform.dart';
import 'package:gymlog/core/robot_exchange.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/data/db/web_storage_choice.dart';
import 'package:gymlog/data/demo/demo_data.dart';
import 'package:gymlog/data/io/app_files_io.dart';
import 'package:gymlog/data/io/file_gateway.dart';
import 'package:gymlog/data/notifications/apk_downloader.dart';
import 'package:gymlog/data/notifications/update_checker.dart';
import 'package:gymlog/data/providers.dart';
import 'package:gymlog/data/repositories/maintenance_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/widgets/web_shell.dart';

import '../helpers/fake_device.dart';
import '../helpers/fake_files.dart';
import '../helpers/pump_app.dart';
import '../helpers/seed.dart';
import '../helpers/test_db.dart';

/// The web app for the iPhone (2.2.0): what the browser lacks is replaced
/// or left out, never an error.
void main() {
  late AppDatabase db;
  late Directory tmp;

  setUp(() {
    db = newTestDatabase();
    tmp = Directory.systemTemp.createTempSync('gymlog-web');
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  Future<void> openAbout(WidgetTester tester) async {
    await tester.tap(find.byTooltip(S.openSettings));
    await settle(tester);
    await tester.dragUntilVisible(
      find.text(S.sectionAbout),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.ensureVisible(find.text(S.sectionAbout));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.sectionAbout));
    await settle(tester);
  }

  test('the web app gets stand-ins for what Safari lacks', () {
    final web = ProviderContainer(
      overrides: [
        platformFeaturesProvider.overrideWithValue(PlatformFeatures.web),
      ],
    );
    addTearDown(web.dispose);
    expect(web.read(notificationGatewayProvider), isA<NoNotifications>());
    expect(web.read(deviceFeedbackProvider), isA<NoFeedback>());
    expect(web.read(restAlarmProvider), isA<NoRestAlarm>());
    expect(web.read(heartRateMonitorProvider), isA<NoHeartRateMonitor>());
    expect(web.read(homeBridgeProvider), isA<NoHomeBridge>());
    expect(web.read(robotExchangeProvider), isA<ShareOnlyRobotExchange>());
    expect(web.read(apkDownloaderProvider), isA<NoApkDownloader>());
    expect(web.read(releaseSourceProvider), isA<NoReleases>());
    expect(web.read(fileGatewayProvider), isA<WebFileGateway>());

    final android = ProviderContainer();
    addTearDown(android.dispose);
    expect(android.read(platformFeaturesProvider), PlatformFeatures.android);
    expect(
      android.read(notificationGatewayProvider),
      isA<PlatformNotifications>(),
    );
    expect(android.read(fileGatewayProvider), isA<PlatformFileGateway>());
    expect(android.read(releaseSourceProvider), isA<GitHubReleases>());
  });

  test('stand-ins answer without errors', () async {
    expect(await const NoReleases().latest(), isNull);
    expect(
      await const NoHeartRateMonitor().availability(),
      HeartRateAvailability.unsupported,
    );
    expect(await const NoHeartRateMonitor().scan().isEmpty, isTrue);
    expect(await const ShareOnlyRobotExchange().nfcStatus(), (
      supported: false,
      enabled: false,
    ));
    expect(await const ShareOnlyRobotExchange().scanQr(), isNull);
    expect(await const NoNotifications().scheduledIds(), isEmpty);
    expect(await const NoApkDownloader().openFolder(), isFalse);
    expect(await const NoHomeBridge().placedWidgets(), isEmpty);
  });

  test('app files: write, read, list per folder, delete', () async {
    final files = DirectoryAppFiles(() async => tmp);
    expect(await files.list('safety-copies'), isEmpty);
    expect(await files.read('safety-copies', 'a.json'), isNull);
    await files.write('safety-copies', 'a.json', Uint8List.fromList([1, 2]));
    await files.write('safety-copies', 'b.json', Uint8List.fromList([3]));
    await files.write('.', 'draft.json', Uint8List.fromList([4]));
    expect(
      await files.list('safety-copies'),
      unorderedEquals(['a.json', 'b.json']),
    );
    expect(await files.read('safety-copies', 'a.json'), [1, 2]);
    // The root folder "." is where 1.8.0 kept the feedback draft.
    expect(File('${tmp.path}/draft.json').readAsBytesSync(), [4]);
    await files.delete('safety-copies', 'a.json');
    await files.delete('safety-copies', 'missing.json');
    expect(await files.list('safety-copies'), ['b.json']);
  });

  test('the DEV and the release web app keep separate databases', () {
    // Both live on andreaszachariae.github.io (CLAUDE.md rule 7). In tests
    // kIsWeb is false: the Android name stays as it always was.
    expect(AppDatabase.fileName, 'gymlog');
  });

  group('storage of the web database', () {
    const opfs = WasmStorageImplementation.opfsLocks;
    const idb = WasmStorageImplementation.unsafeIndexedDb;
    const sharedIdb = WasmStorageImplementation.sharedIndexedDb;

    test('first start: the best storage the browser offers', () {
      expect(
        chooseWebStorage(
          available: [idb, opfs, sharedIdb],
          existing: {},
          remembered: null,
        ),
        opfs,
      );
      expect(
        chooseWebStorage(available: [], existing: {}, remembered: null),
        WasmStorageImplementation.inMemory,
      );
    });

    test('an existing database stays in its storage', () {
      expect(
        chooseWebStorage(
          available: [opfs, idb],
          existing: {WebStorageApi.indexedDb},
          remembered: null,
        ),
        idb,
      );
      expect(
        chooseWebStorage(
          available: [opfs, idb, sharedIdb],
          existing: {WebStorageApi.indexedDb},
          remembered: WebStorageApi.indexedDb,
        ),
        sharedIdb,
      );
    });

    test('its storage missing on this start: nothing is opened', () {
      // OPFS needs the isolation headers from sw.js; without them drift
      // would start an empty database in IndexedDB.
      expect(
        chooseWebStorage(
          available: [idb],
          existing: {WebStorageApi.opfs},
          remembered: null,
        ),
        isNull,
      );
      expect(
        chooseWebStorage(
          available: [idb],
          existing: {},
          remembered: WebStorageApi.opfs,
        ),
        isNull,
      );
    });

    test('the remembered storage wins over a stray second database', () {
      expect(
        chooseWebStorage(
          available: [opfs, idb],
          existing: {WebStorageApi.opfs, WebStorageApi.indexedDb},
          remembered: WebStorageApi.indexedDb,
        ),
        idb,
      );
      expect(
        chooseWebStorage(
          available: [opfs, idb],
          existing: {WebStorageApi.opfs, WebStorageApi.indexedDb},
          remembered: null,
        ),
        opfs,
      );
    });
  });

  testWidgets('storage not available: a page asks to reload', (tester) async {
    phone(tester);
    await pumpApp(tester, db: db, features: PlatformFeatures.web);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(webStorageBlockedProvider.notifier).block();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('web-storage-blocked')), findsOneWidget);
    expect(find.text(S.webStorageBlockedTitle), findsOneWidget);
    expect(find.text(S.reloadApp), findsOneWidget);
    expect(find.text(S.tabStats), findsNothing);
    await disposeApp(tester, db);
  });

  testWidgets('web: no update check, no automatic backup download, „Über“ '
      'shows the storage instead of updates', (tester) async {
    phone(tester);
    // Data with finished trainings and no backup yet: on Android the
    // automatic backup would be due.
    await dbWork(
      tester,
      () =>
          MaintenanceRepository(db).replaceAll(generateDemoData(now: testNow)),
    );
    final releases = FakeReleases('9.0.0');
    final files = FakeFileGateway(tmp);
    final notifications = FakeNotifications();
    await pumpApp(
      tester,
      db: db,
      releases: releases,
      files: files,
      notifications: notifications,
      reminderSync: true,
      features: PlatformFeatures.web,
    );
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(releases.calls, 0);
    expect(files.downloads, isEmpty);

    await openAbout(tester);
    expect(find.text(S.checkForUpdates), findsNothing);
    expect(find.text(S.webStorage), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('Android: „Über“ has no storage line', (tester) async {
    phone(tester);
    await pumpApp(tester, db: db);
    await openAbout(tester);
    expect(find.text(S.checkForUpdates), findsOneWidget);
    expect(find.text(S.webStorage), findsNothing);
    await disposeApp(tester, db);
  });

  testWidgets('a browser that keeps nothing gets a red warning', (
    tester,
  ) async {
    phone(tester);
    await pumpApp(tester, db: db, features: PlatformFeatures.web);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    expect(find.byKey(const ValueKey('web-storage-warning')), findsNothing);

    container.read(webStorageProvider.notifier).set((
      implementation: WasmStorageImplementation.opfsLocks,
      persistent: true,
      isolated: true,
      missing: const {},
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('web-storage-warning')), findsNothing);
    await openAbout(tester);
    expect(find.text(S.webStorageOpfs), findsOneWidget);
    expect(find.textContaining(S.webStoragePersistent), findsOneWidget);

    container.read(webStorageProvider.notifier).set((
      implementation: WasmStorageImplementation.inMemory,
      persistent: false,
      isolated: false,
      missing: const {MissingBrowserFeature.indexedDb},
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('web-storage-warning')), findsOneWidget);
    expect(find.text(S.webStorageMissing), findsOneWidget);
    expect(find.text(S.webStorageNone), findsOneWidget);
    await disposeApp(tester, db);
  });

  group('frame of the web app', () {
    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

    testWidgets('the home bar of the iPhone keeps the tab bar free', (
      tester,
    ) async {
      phone(tester);
      await pumpApp(tester, db: db, features: PlatformFeatures.web);
      final bar = find.byType(NavigationBar);
      final before = tester.getBottomLeft(bar).dy;
      containerOf(tester)
          .read(safeAreaProvider.notifier)
          .set(const EdgeInsets.only(bottom: 34));
      await tester.pumpAndSettle();
      expect(MediaQuery.paddingOf(tester.element(bar)).bottom, 34);
      expect(tester.getBottomLeft(bar).dy, before);
      expect(
        tester.getTopLeft(find.text(S.tabStats)).dy,
        lessThan(before - 34),
      );
      await disposeApp(tester, db);
    });

    testWidgets('Android ignores the frame of the web app', (tester) async {
      phone(tester);
      await pumpApp(tester, db: db);
      final container = containerOf(tester);
      container.read(webUpdateProvider.notifier).set(true);
      container
          .read(safeAreaProvider.notifier)
          .set(const EdgeInsets.only(bottom: 34));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('web-update')), findsNothing);
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(NavigationBar))).bottom,
        0,
      );
      await disposeApp(tester, db);
    });

    testWidgets('a new version is offered, but not during a training', (
      tester,
    ) async {
      phone(tester);
      await pumpApp(tester, db: db, features: PlatformFeatures.web);
      final container = containerOf(tester);
      container.read(webUpdateProvider.notifier).set(true);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('web-update')), findsOneWidget);
      expect(find.text(S.webUpdateReady), findsOneWidget);
      expect(find.text(S.reloadApp), findsOneWidget);
      // The app below stays (in Chrome it once went blank). That VoiceOver
      // reads the bar only the browser test can check.
      expect(find.text(S.tabStats), findsOneWidget);

      final r = Repos(db);
      await dbWork(tester, () async {
        final id = await addExercise(r, 'Bankdrücken');
        await r.sessions.start(
          exercises: [SessionExerciseDraft(exerciseId: id, targetSets: 3)],
        );
      });
      await settle(tester);
      expect(find.byKey(const ValueKey('web-update')), findsNothing);
      await disposeApp(tester, db);
    });

    testWidgets('sideways the app asks to turn the phone', (tester) async {
      tester.view.physicalSize = const Size(2340, 1080);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await pumpApp(tester, db: db, features: PlatformFeatures.web);
      expect(find.byKey(const ValueKey('web-landscape')), findsOneWidget);
      expect(find.text(S.rotateToPortrait), findsOneWidget);
      // The app below keeps its state but takes no taps.
      await tester.tap(find.text(S.tabStats), warnIfMissed: false);
      await settle(tester);
      tester.view.physicalSize = const Size(1080, 2340);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('web-landscape')), findsNothing);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
        reason: 'the tap on „Statistik“ did not go through',
      );
      await disposeApp(tester, db);
    });
  });
}
