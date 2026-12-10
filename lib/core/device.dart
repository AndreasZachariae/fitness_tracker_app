import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'browser.dart' show playTones;
import 'platform.dart';

/// Vibration. Failures are ignored everywhere: a missing vibration must
/// never look like an error (data is already stored). Since 1.3.1 GymLog
/// vibrates at the end of a timer, not after "Satz speichern"; since 1.6.3
/// also once for a new exercise record. [strength] in % (1.6.3, setting
/// "Vibration"; callers skip 0).
abstract interface class DeviceFeedback {
  /// End of the rest or of a countdown: 3 × 300 ms (SPEC §6.2.1).
  Future<void> restOver(int strength);

  /// Heart rate above the warning limit (1.6.0): two long buzzes.
  Future<void> heartRateWarning(int strength);

  /// A new exercise record (1.6.3): one medium buzz.
  Future<void> record(int strength);

  /// One short pulse to feel the chosen strength (1.6.3).
  Future<void> testPulse(int strength);
}

/// Motor amplitude 1–255 for a strength in % (1.6.3).
int vibrationAmplitude(int strength) =>
    (255 * strength.clamp(1, 100) / 100).round().clamp(1, 255);

/// Vibrates at the end of a rest while the app is in the background or the
/// screen is locked (1.0.1): an exact Android alarm, no notification.
abstract interface class RestAlarm {
  /// Vibrates at [at] with [strength] % unless [cancel] is called before.
  /// Replaces an earlier alarm.
  Future<void> schedule(DateTime at, int strength);

  Future<void> cancel();
}

/// Keeps the display on while a session runs (SPEC §6.2).
abstract interface class ScreenAwake {
  Future<void> set(bool on);
}

final class PlatformFeedback implements DeviceFeedback {
  const PlatformFeedback();

  /// Wait, buzz, pause, buzz, pause, buzz (ms) at full strength; 1.3.1:
  /// 3 × 300 ms (1.3.0: 500/500/800 was too much). Same as RestAlarm.kt.
  static const restOverPattern = [0, 300, 250, 300, 250, 300];

  /// Two long buzzes, clearly different from the end of a rest (1.6.0).
  static const warningPattern = [0, 700, 300, 700];

  /// A new exercise record (1.6.3): one buzz of 400 ms.
  static const recordPattern = [0, 400];

  /// Test pulse of the strength setting (1.6.3).
  static const testPattern = [0, 150];

  /// Intensities for [pattern]: pauses 0, buzzes at [strength] %.
  static List<int> intensities(List<int> pattern, int strength) => [
    for (var i = 0; i < pattern.length; i++)
      i.isEven ? 0 : vibrationAmplitude(strength),
  ];

  static Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Not available on this device.
    }
  }

  /// Vibrates with the motor at full strength; falls back to the system
  /// haptics where there is no vibrator.
  static Future<void> _buzz(
    Future<void> Function() vibrate,
    Future<void> Function() fallback,
  ) => _safe(() async {
    if (await Vibration.hasVibrator()) {
      await vibrate();
    } else {
      await fallback();
    }
  });

  static Future<void> _pattern(List<int> pattern, int strength) => _buzz(
    () => Vibration.vibrate(
      pattern: pattern,
      intensities: intensities(pattern, strength),
    ),
    HapticFeedback.heavyImpact,
  );

  @override
  Future<void> heartRateWarning(int strength) =>
      _pattern(warningPattern, strength);

  @override
  Future<void> restOver(int strength) => _pattern(restOverPattern, strength);

  @override
  Future<void> record(int strength) => _pattern(recordPattern, strength);

  @override
  Future<void> testPulse(int strength) => _pattern(testPattern, strength);
}

final class PlatformRestAlarm implements RestAlarm {
  const PlatformRestAlarm();

  /// Implemented in android/app/src/main/kotlin/de/gymlog/app/RestAlarm.kt.
  static const _channel = MethodChannel('de.gymlog.app/rest_alarm');

  @override
  Future<void> schedule(DateTime at, int strength) => PlatformFeedback._safe(
    () => _channel.invokeMethod<void>('schedule', {
      'atMillis': at.millisecondsSinceEpoch,
      'amplitude': vibrationAmplitude(strength),
    }),
  );

  @override
  Future<void> cancel() =>
      PlatformFeedback._safe(() => _channel.invokeMethod<void>('cancel'));
}

final class PlatformScreenAwake implements ScreenAwake {
  const PlatformScreenAwake();

  @override
  Future<void> set(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } on Object {
      // Not available.
    }
  }
}

/// Without a vibration motor (2.2.0, web app: Safari cannot vibrate).
final class NoFeedback implements DeviceFeedback {
  const NoFeedback();

  @override
  Future<void> heartRateWarning(int strength) async {}

  @override
  Future<void> restOver(int strength) async {}

  @override
  Future<void> record(int strength) async {}

  @override
  Future<void> testPulse(int strength) async {}
}

/// Without alarms in the background (2.2.0, web app).
final class NoRestAlarm implements RestAlarm {
  const NoRestAlarm();

  @override
  Future<void> schedule(DateTime at, int strength) async {}

  @override
  Future<void> cancel() async {}
}

/// Beeps instead of vibrating (2.2.0, web app on the iPhone): the same
/// rhythm as the vibration, [strength] % as volume. Only while the app is
/// open; the iPhone's silent switch mutes it.
final class SoundFeedback implements DeviceFeedback {
  const SoundFeedback();

  /// Tone, pause, tone … (ms), like [PlatformFeedback.restOverPattern].
  static const restOverTones = [300, 250, 300, 250, 300];

  /// Two long tones (1.6.0 warning).
  static const warningTones = [700, 300, 700];

  /// A record: one tone, higher.
  static const recordTones = [400];

  static const testTones = [150];

  static Future<void> _play(List<int> tones, int strength, int hz) async {
    try {
      playTones(tones, hz, strength.clamp(0, 100));
    } on Object {
      // No sound in this browser.
    }
  }

  @override
  Future<void> restOver(int strength) => _play(restOverTones, strength, 880);

  @override
  Future<void> heartRateWarning(int strength) =>
      _play(warningTones, strength, 440);

  @override
  Future<void> record(int strength) => _play(recordTones, strength, 1320);

  @override
  Future<void> testPulse(int strength) => _play(testTones, strength, 880);
}

final deviceFeedbackProvider = Provider<DeviceFeedback>((ref) {
  final features = ref.watch(platformFeaturesProvider);
  if (features.vibration) return const PlatformFeedback();
  if (features.sound) return const SoundFeedback();
  return const NoFeedback();
});

final restAlarmProvider = Provider<RestAlarm>(
  (ref) => ref.watch(platformFeaturesProvider).restAlarm
      ? const PlatformRestAlarm()
      : const NoRestAlarm(),
);

final screenAwakeProvider = Provider<ScreenAwake>(
  (ref) => const PlatformScreenAwake(),
);
