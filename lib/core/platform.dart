import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the device can do (2.2.0): the Android app has everything, the web
/// app (iPhone, added to the home screen) lacks what browsers do not offer.
///
/// The UI asks this provider, never `kIsWeb` itself, so widget tests can
/// check both variants by overriding it.
final class PlatformFeatures {
  const PlatformFeatures({
    required this.isWeb,
    required this.notifications,
    required this.vibration,
    required this.restAlarm,
    required this.heartRate,
    required this.nfc,
    required this.qrScanner,
    required this.homeWidgets,
    required this.appUpdates,
    required this.backupFolder,
    required this.sound,
  });

  /// The Android app.
  static const android = PlatformFeatures(
    isWeb: false,
    notifications: true,
    vibration: true,
    restAlarm: true,
    heartRate: true,
    nfc: true,
    qrScanner: true,
    homeWidgets: true,
    appUpdates: true,
    backupFolder: true,
    sound: false,
  );

  /// The web app: Safari has no Bluetooth, NFC or vibration, a web page
  /// cannot plan notifications without a push server, and it updates itself.
  static const web = PlatformFeatures(
    isWeb: true,
    notifications: false,
    vibration: false,
    restAlarm: false,
    heartRate: false,
    nfc: false,
    qrScanner: false,
    homeWidgets: false,
    appUpdates: false,
    backupFolder: false,
    sound: true,
  );

  /// Runs in the browser.
  final bool isWeb;

  /// Reminders and timer notifications (1.2.0).
  final bool notifications;

  /// Vibration at the end of a rest, for records and warnings.
  final bool vibration;

  /// Vibration at the end of a rest while the app is in the background.
  final bool restAlarm;

  /// Bluetooth heart rate monitor (1.5.0).
  final bool heartRate;

  /// Swapping robots by holding two phones together (2.0.0).
  final bool nfc;

  /// QR scanner of the Google Play services (2.0.0).
  final bool qrScanner;

  /// Home screen widgets (2.0.0).
  final bool homeWidgets;

  /// Update check on GitHub and APK download (1.2.0, 1.6.1).
  final bool appUpdates;

  /// Files in Download/GymLog: automatic backups, the backup picker that
  /// starts there (2.1.1).
  final bool backupFolder;

  /// A beep instead of the vibration (2.2.0, web app): end of a rest or a
  /// countdown, a record; only while the app is open.
  final bool sound;
}

final platformFeaturesProvider = Provider<PlatformFeatures>(
  (ref) => kIsWeb ? PlatformFeatures.web : PlatformFeatures.android,
);
