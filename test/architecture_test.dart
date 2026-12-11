import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the architecture rules from SPEC §4 and CLAUDE.md.
void main() {
  List<File> dartFiles(String dir) => Directory(dir).existsSync()
      ? Directory(dir)
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .toList()
      : <File>[];

  test('domain is pure Dart (no Flutter imports)', () {
    for (final file in dartFiles('lib/domain')) {
      final source = file.readAsStringSync();
      expect(
        RegExp(r'''import\s+['"](package:flutter|dart:ui)''').hasMatch(source),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('no print calls in app code', () {
    for (final file in dartFiles('lib')) {
      if (file.path.endsWith('.g.dart')) continue;
      expect(
        RegExp(r'(^|[^\w.])print\(').hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('main manifest: only the approved permissions', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    // Lines with tools:node="remove" take permissions of plugins out.
    final permissions =
        RegExp(r'<uses-permission\s+android:name="([^"]+)"([^>]*)/>')
            .allMatches(manifest)
            .where((m) => !m.group(2)!.contains('tools:node="remove"'))
            .map((m) => m.group(1))
            .toList();
    // Exact alarm for the rest-over vibration in the background (1.0.1).
    // 1.2.0 (approved): notifications, rescheduling after a reboot and the
    // update check on GitHub – the only network access besides the APK
    // download by Android's download manager (1.6.1). No
    // REQUEST_INSTALL_PACKAGES: an app that installs downloaded APKs itself
    // is blocked by Play Protect as harmful (1.2.2); the user does it.
    // 1.5.0 (approved): Bluetooth heart rate monitor, without location.
    // 2.0.0 (approved 05.12.2026): NFC for robot battles; no camera – the
    // QR scanner of the Play services shows the camera itself.
    expect(permissions, [
      'android.permission.VIBRATE',
      'android.permission.USE_EXACT_ALARM',
      'android.permission.SCHEDULE_EXACT_ALARM',
      'android.permission.POST_NOTIFICATIONS',
      'android.permission.RECEIVE_BOOT_COMPLETED',
      'android.permission.INTERNET',
      'android.permission.BLUETOOTH_SCAN',
      'android.permission.BLUETOOTH_CONNECT',
      'android.permission.NFC',
    ]);
    expect(manifest, isNot(contains('CAMERA')));
    expect(
      manifest,
      contains('"android.permission.ACCESS_NETWORK_STATE" tools:node="remove"'),
      reason: 'the code scanner library adds it',
    );
    // The NFC card of a robot battle: only the system may bind it, and it
    // is no payment card.
    expect(
      manifest,
      contains(
        'android:name=".RobotHceService" android:exported="true"\n'
        '            android:permission="android.permission.BIND_NFC_SERVICE"',
      ),
    );
    final aid = File('android/app/src/main/res/xml/apduservice.xml')
        .readAsStringSync();
    expect(aid, contains('android:category="other"'));
    expect(aid, contains('F0424F4459464954'));
    for (final feature in ['nfc', 'nfc.hce']) {
      expect(
        manifest,
        contains('"android.hardware.$feature" android:required="false"'),
      );
    }
    expect(
      manifest,
      contains(
        '"android.permission.BLUETOOTH_SCAN" '
        'android:usesPermissionFlags="neverForLocation"',
      ),
    );
    expect(manifest, isNot(contains('LOCATION')));
    for (final legacy in ['BLUETOOTH', 'BLUETOOTH_ADMIN']) {
      expect(
        manifest,
        contains('"android.permission.$legacy" tools:node="remove"'),
        reason: 'the plugin adds it for Android ≤ 11',
      );
    }
    expect(
      manifest,
      contains(
        '"android.permission.SCHEDULE_EXACT_ALARM" '
        'android:maxSdkVersion="32"',
      ),
    );
  });

  test('network only for the update check on GitHub (1.2.0) and the '
      'feedback form (1.8.0)', () {
    const allowed = {
      'lib/data/notifications/update_checker.dart',
      'lib/data/feedback/feedback_sender.dart',
    };
    final users = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            RegExp(r'HttpClient|package:http/|Socket\b')
                .hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(users.toSet(), allowed);
    // 1.8.0 (approved by the human): the feedback goes to the Google form
    // only, nowhere else.
    final feedback = File('lib/domain/feedback.dart').readAsStringSync();
    expect(
      RegExp(r'https://([^/\s]+)/')
          .allMatches(feedback)
          .map((m) => m.group(1))
          .toSet(),
      {'docs.google.com'},
    );
    final sender = File(allowed.last).readAsStringSync();
    expect(sender, contains('FeedbackForm.submitUri'));
    final checker = File(allowed.first).readAsStringSync();
    expect(
      RegExp(r'https://([^/\s]+)/')
          .allMatches(checker)
          .map((m) => m.group(1))
          .toSet(),
      {'github.com', 'api.github.com'},
    );
  });

  test(
    'update APK only from github.com, never installed by GymLog (1.6.1)',
    () {
      // Android's download manager fetches the file the user tapped; the user
      // installs it (no REQUEST_INSTALL_PACKAGES, see the permission test).
      final downloads = File(
        'android/app/src/main/kotlin/de/gymlog/app/ApkDownloads.kt',
      ).readAsStringSync();
      // Only https, the download address or the asset in the GitHub API.
      for (final rule in [
        'uri.scheme == "https"',
        'uri.host == "github.com"',
        'uri.host == "api.github.com" && ASSET_PATH.matches',
      ]) {
        expect(downloads, contains(rule), reason: rule);
      }
      final kotlin = [
        for (final file in Directory(
          'android/app/src/main/kotlin',
        ).listSync(recursive: true))
          if (file is File) file.readAsStringSync(),
      ].join('\n');
      for (final forbidden in [
        'PackageInstaller',
        'ACTION_INSTALL_PACKAGE',
        'HttpURLConnection',
      ]) {
        expect(kotlin, isNot(contains(forbidden)), reason: forbidden);
      }
      // GymLog opens only the folder (1.6.2), never an APK itself.
      final views = RegExp(r'setDataAndType\([^)]*\)').allMatches(kotlin);
      expect(views, isNotEmpty);
      for (final v in views) {
        expect(v.group(0), contains('MIME_TYPE_DIR'));
      }
      // "Download complete" only from the system's download provider.
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(
        manifest,
        contains(
          'android:permission='
          '"android.permission.SEND_DOWNLOAD_COMPLETED_INTENTS"',
        ),
      );
    },
  );

  test('drawables named only from Dart survive resource shrinking (1.3.1)', () {
    // Release builds remove resources the native code does not reference;
    // without the notification icon Android rejected every notification.
    final named = {
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final m in RegExp(
            r"'(ic_[a-z0-9_]+)'",
          ).allMatches(file.readAsStringSync()))
            m.group(1)!,
    };
    expect(named, contains('ic_notification'));
    final keep = File('android/app/src/main/res/raw/keep.xml')
        .readAsStringSync();
    for (final name in named) {
      expect(keep, contains('@drawable/$name'), reason: name);
      expect(
        File('android/app/src/main/res/drawable-mdpi/$name.png').existsSync(),
        isTrue,
        reason: name,
      );
    }
    // The release check refuses an APK without the icon.
    final check = File('scripts/release-build.sh').readAsStringSync();
    expect(check, contains("'drawable/ic_notification'"));
    expect(check, contains("'drawable/ic_notification_large'"));
  });

  test('the release app is not shrunk, like the tested DEV app (2.2.1)', () {
    // R8 ran only on release builds and broke what worked in DEV: the QR
    // scanner (2.2.1), Bluetooth (1.6.3).
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final release = RegExp(
      r'^        release \{\n(.*?)^        \}',
      multiLine: true,
      dotAll: true,
    ).firstMatch(gradle)!.group(1)!;
    expect(release, contains('isMinifyEnabled = false'));
    expect(release, contains('isShrinkResources = false'));
  });

  test('application id and debug suffix are unchanged', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('namespace = "de.gymlog.app"'));
    expect(gradle, contains('applicationId = "de.gymlog.app"'));
    expect(gradle, contains('applicationIdSuffix = ".dev"'));
  });
}
