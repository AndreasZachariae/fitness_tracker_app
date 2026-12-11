import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'package:gymlog/core/device.dart';
import 'package:gymlog/core/heart_rate_monitor.dart';
import 'package:gymlog/core/home_bridge.dart';
import 'package:gymlog/core/notifications.dart';
import 'package:gymlog/core/robot_exchange.dart';
import 'package:gymlog/data/feedback/feedback_sender.dart';
import 'package:gymlog/data/notifications/apk_downloader.dart';
import 'package:gymlog/data/notifications/update_checker.dart';
import 'package:gymlog/domain/feedback.dart';
import 'package:gymlog/domain/heart_rate.dart';

/// Records calls instead of vibrating.
final class FakeFeedback implements DeviceFeedback {
  final calls = <String>[];

  /// The strength of each call, in order (1.6.3).
  final strengths = <int>[];

  @override
  Future<void> restOver(int strength) async {
    calls.add('restOver');
    strengths.add(strength);
  }

  @override
  Future<void> heartRateWarning(int strength) async {
    calls.add('heartRateWarning');
    strengths.add(strength);
  }

  @override
  Future<void> record(int strength) async {
    calls.add('record');
    strengths.add(strength);
  }

  @override
  Future<void> testPulse(int strength) async {
    calls.add('testPulse');
    strengths.add(strength);
  }
}

/// Records scheduled and cancelled rest alarms.
final class FakeRestAlarm implements RestAlarm {
  final calls = <String>[];
  DateTime? scheduledAt;
  int? strength;

  @override
  Future<void> schedule(DateTime at, int strength) async {
    scheduledAt = at;
    this.strength = strength;
    calls.add('schedule');
  }

  @override
  Future<void> cancel() async {
    scheduledAt = null;
    calls.add('cancel');
  }
}

final class FakeScreenAwake implements ScreenAwake {
  final states = <bool>[];

  bool get on => states.isNotEmpty && states.last;

  @override
  Future<void> set(bool on) async => states.add(on);
}

/// A notification as the fake saw it.
typedef FakeNotification = ({
  int id,
  DateTime? at,
  String title,
  String body,
  String? payload,
  List<NotificationButton> buttons,
});

/// Records notifications instead of showing them (1.2.0).
final class FakeNotifications implements NotificationGateway {
  final scheduled = <int, FakeNotification>{};
  final shown = <FakeNotification>[];
  final cancelled = <int>[];
  NotificationTap? onTap;
  int permissionRequests = 0;

  @override
  Future<void> init(NotificationTap onTap) async => this.onTap = onTap;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    NotificationChannel channel = NotificationChannel.reminders,
    String? payload,
    List<NotificationButton> buttons = const [],
  }) async => scheduled[id] = (
    id: id,
    at: at,
    title: title,
    body: body,
    payload: payload,
    buttons: buttons,
  );

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    NotificationChannel channel = NotificationChannel.reminders,
    String? payload,
  }) async => shown.add((
    id: id,
    at: null,
    title: title,
    body: body,
    payload: payload,
    buttons: const [],
  ));

  @override
  Future<void> showTimer({
    required int id,
    required DateTime at,
    required bool countDown,
    required String title,
    required String body,
  }) async => shown.add((
    id: id,
    at: at,
    title: title,
    body: body,
    payload: countDown ? 'countDown' : 'countUp',
    buttons: const [],
  ));

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<List<int>> scheduledIds() async => [...scheduled.keys];
}

/// A fixed answer of the GitHub releases (null = offline).
final class FakeReleases implements ReleaseSource {
  FakeReleases([this.version, this.notes = '### Neu\n- Etwas Neues']);

  String? version;
  String notes;
  String? apkUrl = 'https://example.org/gymlog.apk';
  String? apkAssetUrl;
  int calls = 0;

  @override
  Future<ReleaseInfo?> latest() async {
    calls++;
    final v = version;
    return v == null
        ? null
        : ReleaseInfo(
            version: v,
            notes: notes,
            pageUrl: 'https://example.org/releases/$v',
            apkUrl: apkUrl,
            apkAssetUrl: apkAssetUrl,
            apkSize: 3,
          );
  }
}

/// Android's download manager under the test's control (1.6.1).
final class FakeApkDownloader implements ApkDownloader {
  final started = <String>[];
  int removed = 0;
  int opened = 0;
  bool fail = false;
  ApkDownloadState state = (
    status: ApkDownloadStatus.pending,
    received: 0,
    total: null,
    file: null,
    found: null,
  );

  @override
  Future<int> start(String url, String fileName, String version) async {
    if (fail) throw StateError('no download');
    started.add('$url → $fileName ($version)');
    return started.length;
  }

  @override
  Future<ApkDownloadState?> query(int id) async => state;

  @override
  Future<void> removeAll() async => removed++;

  /// What [openFolder] answers (false: no file app).
  bool folderOpens = true;

  @override
  Future<bool> openFolder() async {
    opened++;
    return folderOpens;
  }
}

/// The feedback form under the test's control (1.8.0).
final class FakeFeedbackSender implements FeedbackSender {
  final sent = <FeedbackMessage>[];
  bool accept = true;

  @override
  Future<bool> send(FeedbackMessage message) async {
    if (!accept) return false;
    sent.add(message);
    return true;
  }
}

/// The feedback draft in memory (1.8.0).
final class FakeFeedbackDraftStore implements FeedbackDraftStore {
  ({FeedbackKind kind, String text})? draft;

  @override
  Future<({FeedbackKind kind, String text})?> load() async => draft;

  @override
  Future<void> save(FeedbackKind kind, String text) async =>
      draft = (kind: kind, text: text);

  @override
  Future<void> clear() async => draft = null;
}

/// A heart rate monitor under the test's control (1.5.0).
final class FakeHeartRateMonitor implements HeartRateMonitor {
  HeartRateAvailability state = HeartRateAvailability.ready;
  bool grantOnRequest = true;

  /// Answer when not granted: denied or blocked for good (1.6.3).
  HeartRatePermission refusal = HeartRatePermission.denied;
  int settingsOpened = 0;
  final devices = <HeartRateDevice>[];
  final connects = <String>[];
  int permissionRequests = 0;
  StreamController<HeartRateReading>? _current;

  /// Whether a heart rate stream is open (connected).
  bool get connected => _current != null && !_current!.isClosed;

  /// Sends a value on the open connection.
  void beat(int bpm, {bool rr = false}) => _current?.add((bpm: bpm, hasRr: rr));

  /// The connection drops.
  void lose() {
    _current?.addError(const HeartRateConnectionLost());
    unawaited(_current?.close());
    _current = null;
  }

  @override
  Future<HeartRateAvailability> availability() async => state;

  @override
  Future<HeartRatePermission> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) state = HeartRateAvailability.ready;
    return grantOnRequest ? HeartRatePermission.granted : refusal;
  }

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  @override
  Stream<HeartRateDevice> scan() => Stream.fromIterable(devices);

  @override
  Stream<HeartRateReading> heartRate(String deviceId) {
    connects.add(deviceId);
    late final StreamController<HeartRateReading> controller;
    controller = StreamController<HeartRateReading>(
      onCancel: () {
        if (_current == controller) _current = null;
      },
    );
    _current = controller;
    return controller.stream;
  }
}

/// NFC and QR scanner without a phone (2.0.0).
final class FakeRobotExchange implements RobotExchange {
  FakeRobotExchange({this.status = (supported: true, enabled: true)});

  NfcStatus status;
  String? readyCode;
  String? scanCode;
  bool stopped = false;
  int settingsOpened = 0;

  /// What the next QR scan returns.
  String? nextQr;
  final _received = StreamController<String>.broadcast();

  /// The other phone sends [code].
  void receive(String code) => _received.add(code);

  @override
  Future<NfcStatus> nfcStatus() async => status;

  @override
  Future<void> nfcReady(String code) async {
    readyCode = code;
    scanCode = null;
    stopped = false;
  }

  @override
  Future<void> nfcScan(String code) async {
    scanCode = code;
    readyCode = null;
    stopped = false;
  }

  @override
  Future<void> nfcStop() async {
    readyCode = null;
    scanCode = null;
    stopped = true;
  }

  @override
  Stream<String> get received => _received.stream;

  @override
  Future<void> openNfcSettings() async => settingsOpened++;

  @override
  Future<String?> scanQr() async {
    if (scanError case final error?) throw error;
    return nextQr;
  }

  /// Thrown by the next scans instead of returning [nextQr].
  ScanException? scanError;

  final shared = <String>[];

  @override
  Future<void> shareText(String text) async => shared.add(text);

  /// Pictures shared with [shareCard], with their text.
  final cards = <(Uint8List, String)>[];

  @override
  Future<void> shareCard(Uint8List png, String text) async =>
      cards.add((png, text));
}

/// The home screen without Android (2.0.0): no widgets unless [placed] says
/// so; [send] delivers a shared message or widget tap while the app runs.
final class FakeHomeBridge implements HomeBridge {
  FakeHomeBridge({this.initial, Map<HomeWidgetSize, Size>? placed})
    : placed = placed ?? {};

  AppIntent? initial;
  Map<HomeWidgetSize, Size> placed;
  final updates = <Map<String, Uint8List>>[];
  final _intents = StreamController<AppIntent>.broadcast();

  void send(AppIntent intent) => _intents.add(intent);

  @override
  Future<AppIntent?> initialIntent() async {
    final first = initial;
    initial = null;
    return first;
  }

  @override
  Stream<AppIntent> get intents => _intents.stream;

  @override
  Future<Map<HomeWidgetSize, Size>> placedWidgets() async => placed;

  @override
  Future<void> updateWidgets(Map<String, Uint8List> images) async =>
      updates.add(images);
}

/// Rendering without real time (2.0.0): records what would be drawn and
/// returns a stand-in for the PNG.
final class FakePngRenderer {
  final rendered = <({Widget child, Size size, Brightness brightness})>[];

  Future<Uint8List> call(
    Widget child, {
    required Size size,
    required double pixelRatio,
    Brightness brightness = Brightness.light,
  }) async {
    rendered.add((child: child, size: size, brightness: brightness));
    return Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
  }
}
