import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'platform.dart';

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

  /// Scans a QR code; null when cancelled.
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
  Future<String?> scanQr() => _scanner.invokeMethod<String>('scan');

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
