import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'platform.dart';

/// Why the QR scanner of the Play services did not open (2.2.1).
enum ScanProblem {
  /// Google is downloading the scanner; the next tap works.
  loading,

  /// The Play services may not use the camera.
  camera,

  /// The Play services are too old for the scanner.
  playServicesOld,

  /// Anything else; the error code helps to find it.
  unavailable,
}

class ScanException implements Exception {
  const ScanException(this.problem, [this.errorCode]);

  final ScanProblem problem;

  /// The error code of ML Kit, if any.
  final int? errorCode;

  @override
  String toString() => 'ScanException($problem, $errorCode)';
}

/// Maps an error of the scanner channel ([code], ML Kit error code in
/// [details]) to a [ScanProblem]; null when there is nothing to say (a scan
/// is already open).
ScanProblem? scanProblemFor(String code, Object? details) {
  if (code == 'loading') return ScanProblem.loading;
  return switch (details) {
    // CODE_SCANNER_TASK_IN_PROGRESS: the scanner is already open.
    204 => null,
    // CODE_SCANNER_CAMERA_PERMISSION_NOT_GRANTED.
    202 => ScanProblem.camera,
    // CODE_SCANNER_GOOGLE_PLAY_SERVICES_VERSION_TOO_OLD.
    207 => ScanProblem.playServicesOld,
    _ => ScanProblem.unavailable,
  };
}

/// NFC on this phone (2.0.0).
typedef NfcStatus = ({bool supported, bool enabled});

/// Swapping robot codes with another phone (2.0.0, docs/ROBOTER.md §5):
/// NFC (one phone emulates a card, the other reads it) and the QR scanner of
/// the Google Play services (no camera permission). Injectable for tests.
abstract interface class RobotExchange {
  Future<NfcStatus> nfcStatus();

  /// This phone answers with [code] when another one reads it.
  Future<void> nfcReady(String code);

  /// This phone reads the other one and sends [code] along.
  Future<void> nfcScan(String code);

  /// Neither: nothing is answered or read any more.
  Future<void> nfcStop();

  /// Codes received over NFC (both roles).
  Stream<String> get received;

  Future<void> openNfcSettings();

  /// Scans a QR code; null when cancelled. Throws [ScanException] when
  /// the scanner cannot start.
  Future<String?> scanQr();

  /// Shares the robot code as text (messenger, e-mail …).
  Future<void> shareText(String text);

  /// Shares the robot card [png] with [text] (the code and how to use it).
  Future<void> shareCard(Uint8List png, String text);
}

final class MethodChannelRobotExchange implements RobotExchange {
  MethodChannelRobotExchange() {
    _nfc.setMethodCallHandler((call) async {
      if (call.method == 'received' && call.arguments is String) {
        _received.add(call.arguments as String);
      }
    });
  }

  static const _nfc = MethodChannel('de.gymlog.app/nfc');
  static const _scanner = MethodChannel('de.gymlog.app/scanner');
  final _received = StreamController<String>.broadcast();

  @override
  Future<NfcStatus> nfcStatus() async {
    try {
      final map = await _nfc.invokeMapMethod<String, Object?>('status');
      return (
        supported: map?['supported'] == true,
        enabled: map?['enabled'] == true,
      );
    } on PlatformException {
      return (supported: false, enabled: false);
    } on MissingPluginException {
      return (supported: false, enabled: false);
    }
  }

  @override
  Future<void> nfcReady(String code) =>
      _nfc.invokeMethod<void>('ready', {'code': code});

  @override
  Future<void> nfcScan(String code) =>
      _nfc.invokeMethod<void>('scan', {'code': code});

  @override
  Future<void> nfcStop() async {
    try {
      await _nfc.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Nothing running.
    }
  }

  @override
  Stream<String> get received => _received.stream;

  @override
  Future<void> openNfcSettings() => _nfc.invokeMethod<void>('settings');

  @override
  Future<String?> scanQr() async {
    try {
      return await _scanner.invokeMethod<String>('scan');
    } on PlatformException catch (e) {
      final problem = scanProblemFor(e.code, e.details);
      if (problem == null) return null;
      throw ScanException(problem, e.details is int ? e.details as int : null);
    } on MissingPluginException {
      throw const ScanException(ScanProblem.unavailable);
    }
  }

  @override
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<void> shareCard(Uint8List png, String text) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/roboter.png');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        files: [XFile(file.path, mimeType: 'image/png')],
      ),
    );
  }
}

/// Without NFC and QR scanner (2.2.0, web app): only sharing through the
/// share menu; codes are typed or pasted.
final class ShareOnlyRobotExchange implements RobotExchange {
  const ShareOnlyRobotExchange();

  @override
  Future<NfcStatus> nfcStatus() async => (supported: false, enabled: false);

  @override
  Future<void> nfcReady(String code) async {}

  @override
  Future<void> nfcScan(String code) async {}

  @override
  Future<void> nfcStop() async {}

  @override
  Stream<String> get received => const Stream.empty();

  @override
  Future<void> openNfcSettings() async {}

  @override
  Future<String?> scanQr() async => null;

  @override
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<void> shareCard(Uint8List png, String text) async {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        files: [
          XFile.fromData(png, mimeType: 'image/png', name: 'roboter.png'),
        ],
        fileNameOverrides: const ['roboter.png'],
      ),
    );
  }
}

final robotExchangeProvider = Provider<RobotExchange>((ref) {
  final features = ref.watch(platformFeaturesProvider);
  return features.nfc || features.qrScanner
      ? MethodChannelRobotExchange()
      : const ShareOnlyRobotExchange();
});
