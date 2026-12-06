import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the app was opened from outside (2.0.0).
sealed class AppIntent {
  const AppIntent();
}

/// A message shared to the app ("Teilen", usually with a robot code).
final class SharedTextIntent extends AppIntent {
  const SharedTextIntent(this.text);

  final String text;
}

/// A tap on a home screen widget: show the robot.
final class OpenRobotIntent extends AppIntent {
  const OpenRobotIntent();
}

/// The three home screen widgets (2.0.0).
enum HomeWidgetSize { small, medium, large }

/// The app's connection to the home screen (2.0.0): shared messages, widget
/// taps and the pictures of the widgets. Injectable for tests.
abstract interface class HomeBridge {
  /// The reason of the start, once; null for a normal start.
  Future<AppIntent?> initialIntent();

  /// Reasons while the app runs.
  Stream<AppIntent> get intents;

  /// Sizes with at least one widget on the home screen, with the size of
  /// the first one in dp ([Size.zero] if the launcher does not tell).
  Future<Map<HomeWidgetSize, Size>> placedWidgets();

  /// New pictures, named `<size>_light` / `<size>_dark`.
  Future<void> updateWidgets(Map<String, Uint8List> images);
}

final class MethodChannelHomeBridge implements HomeBridge {
  MethodChannelHomeBridge() {
    _intentsChannel.setMethodCallHandler((call) async {
      if (call.method == 'intent') {
        final intent = _parse(call.arguments);
        if (intent != null) _intents.add(intent);
      }
    });
  }

  static const _intentsChannel = MethodChannel('de.gymlog.app/intents');
  static const _widgets = MethodChannel('de.gymlog.app/widgets');
  final _intents = StreamController<AppIntent>.broadcast();

  static AppIntent? _parse(Object? raw) {
    if (raw is! Map) return null;
    return switch (raw['type']) {
      'share' when raw['text'] is String => SharedTextIntent(
        raw['text'] as String,
      ),
      'open' => const OpenRobotIntent(),
      _ => null,
    };
  }

  @override
  Future<AppIntent?> initialIntent() async {
    try {
      return _parse(await _intentsChannel.invokeMethod<Object?>('initial'));
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Stream<AppIntent> get intents => _intents.stream;

  @override
  Future<Map<HomeWidgetSize, Size>> placedWidgets() async {
    try {
      final placed =
          await _widgets.invokeMapMethod<String, Object?>('placed') ?? {};
      return {
        for (final s in HomeWidgetSize.values)
          if (placed[s.name] case [final num w, final num h])
            s: Size(w.toDouble(), h.toDouble())
          else if (placed.containsKey(s.name))
            s: Size.zero,
      };
    } on MissingPluginException {
      return {};
    } on PlatformException {
      return {};
    }
  }

  @override
  Future<void> updateWidgets(Map<String, Uint8List> images) =>
      _widgets.invokeMethod<void>('update', {'images': images});
}

final homeBridgeProvider = Provider<HomeBridge>(
  (ref) => MethodChannelHomeBridge(),
);
