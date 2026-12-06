import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../core/clock.dart';
import '../../core/home_bridge.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/offscreen.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/robot_share.dart';
import '../../widgets/snackbars.dart';
import 'home_widgets.dart';
import 'robot_fight.dart';

/// The app and the home screen (2.0.0): a message with a robot code shared
/// to the app starts the battle, a tap on a widget opens the robot tab, and
/// the widgets get new pictures when the app starts and whenever it goes to
/// the background (Android only shows them; no work while the app is shut).
/// Invisible; wraps the whole app.
class HomeLink extends ConsumerStatefulWidget {
  const HomeLink({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HomeLink> createState() => _HomeLinkState();
}

class _HomeLinkState extends ConsumerState<HomeLink>
    with WidgetsBindingObserver {
  StreamSubscription<AppIntent>? _intents;
  bool _rendering = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final bridge = ref.read(homeBridgeProvider);
    _intents = bridge.intents.listen(_handle);
    unawaited(_start(bridge));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_intents?.cancel());
    super.dispose();
  }

  Future<void> _start(HomeBridge bridge) async {
    final first = await bridge.initialIntent();
    if (first != null) await _handle(first);
    await _renderWidgets();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden) unawaited(_renderWidgets());
  }

  /// Runs [work] once the robot, battles and plans are known (the app may
  /// have just started); null if they do not come. Listens meanwhile:
  /// Riverpod pauses providers that nobody listens to.
  Future<T?> _withRobot<T>(Future<T?> Function() work) async {
    final ready = Completer<void>();
    void check() {
      if (ready.isCompleted) return;
      if (ref.read(loadoutProvider) != null &&
          ref.read(robotBattlesProvider).hasValue &&
          ref.read(plansProvider).hasValue &&
          ref.read(planSchedulesProvider).hasValue) {
        ready.complete();
      }
    }

    final subscriptions = [
      for (final p in <ProviderListenable<Object?>>[
        loadoutProvider,
        robotBattlesProvider,
        plansProvider,
        planSchedulesProvider,
      ])
        ref.listenManual<Object?>(p, (_, _) => check()),
    ];
    try {
      check();
      await ready.future.timeout(const Duration(seconds: 20));
      if (!mounted) return null;
      return await work();
    } on TimeoutException {
      return null;
    } finally {
      for (final s in subscriptions) {
        s.close();
      }
    }
  }

  Future<void> _handle(AppIntent intent) async {
    if (!mounted) return;
    final router = ref.read(routerProvider);
    switch (intent) {
      case OpenRobotIntent():
        router.go(AppRoutes.robot);
      case SharedTextIntent(:final text):
        final code = findRobotCode(text);
        if (code == null) {
          showMessage(context, S.robotSharedNoCode);
          return;
        }
        final started = await _withRobot(() async {
          if (!mounted || ownFighter(ref) == null) return false;
          router.go(AppRoutes.robotFight);
          final request = codeRequest(context, ref, code, BattleKind.textCode);
          if (request != null) {
            unawaited(router.push(AppRoutes.battle, extra: request));
          }
          return true;
        });
        if (started != true && mounted) {
          showMessage(context, S.robotSharedNotReady);
        }
    }
  }

  /// New pictures for the widgets on the home screen, if there are any.
  Future<void> _renderWidgets() async {
    if (_rendering || !mounted) return;
    _rendering = true;
    try {
      final bridge = ref.read(homeBridgeProvider);
      final placed = await bridge.placedWidgets();
      if (placed.isEmpty) return;
      final data = await _withRobot(() async {
        final status = ref.read(robotStatusProvider);
        final loadout = ref.read(loadoutProvider);
        final state = ref.read(robotStateProvider).value;
        if (status == null || loadout == null || state == null) return null;
        return homeWidgetDataOf(
          status: status,
          loadout: loadout,
          state: state,
          battles: ref.read(robotBattlesProvider).value ?? const [],
          plans: ref.read(plansProvider).value ?? const [],
          schedules: ref.read(planSchedulesProvider).value ?? const [],
          now: ref.read(clockProvider).now(),
        );
      });
      if (data == null || !mounted) return;
      final render = ref.read(pngRendererProvider);
      // Sharp on the phone, small enough for Android's widget memory.
      final ratio = math.min(
        WidgetsBinding
                .instance
                .platformDispatcher
                .implicitView
                ?.devicePixelRatio ??
            2.5,
        2.5,
      );
      final images = <String, Uint8List>{};
      for (final size in HomeWidgetSize.values) {
        for (final b in Brightness.values) {
          images['${size.name}_${b.name}'] = await render(
            HomeWidgetView(size: size, data: data),
            size: homeWidgetCanvas(size, placed[size]),
            pixelRatio: ratio,
            brightness: b,
          );
        }
      }
      await bridge.updateWidgets(images);
    } on Object {
      // The widgets keep their last pictures.
    } finally {
      _rendering = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
