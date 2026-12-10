import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/browser.dart' as browser;
import '../core/l10n/strings_de.dart';
import '../core/platform.dart';
import '../data/providers.dart';

/// Space the iPhone needs at the screen edges (notch, home bar), measured
/// by the browser (2.2.0). Flutter's web engine does not report it, so the
/// web app adds it to [MediaQuery] itself.
class SafeAreaNotifier extends Notifier<EdgeInsets> {
  @override
  EdgeInsets build() {
    if (!ref.watch(platformFeaturesProvider).isWeb) return EdgeInsets.zero;
    final sub = browser.safeAreaChanges().listen((_) => state = _read());
    ref.onDispose(sub.cancel);
    return _read();
  }

  /// For tests.
  void set(EdgeInsets insets) => state = insets;

  static EdgeInsets _read() {
    final i = browser.safeAreaInsets();
    return EdgeInsets.fromLTRB(i.left, i.top, i.right, i.bottom);
  }
}

final safeAreaProvider = NotifierProvider<SafeAreaNotifier, EdgeInsets>(
  SafeAreaNotifier.new,
);

/// A new version of the web app is downloaded and waits (2.2.0); it starts
/// only when the user taps „Neu laden“, never by itself.
class WebUpdateNotifier extends Notifier<bool> {
  @override
  bool build() {
    if (!ref.watch(platformFeaturesProvider).isWeb) return false;
    final sub = browser.updateReadyChanges().listen(
      (_) => state = browser.updateReady,
    );
    ref.onDispose(sub.cancel);
    return browser.updateReady;
  }

  /// For tests.
  void set(bool ready) => state = ready;
}

final webUpdateProvider = NotifierProvider<WebUpdateNotifier, bool>(
  WebUpdateNotifier.new,
);

/// The frame of the web app (2.2.0): the iPhone's safe areas in
/// [MediaQuery], the hint for a new version (not during a training) and a
/// notice in landscape, which iOS does not lock. Outside the browser it
/// only returns [child].
class WebShell extends ConsumerWidget {
  const WebShell({required this.child, super.key});

  final Widget child;

  /// Below this height a landscape screen is a phone turned sideways.
  static const phoneLandscapeHeight = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(platformFeaturesProvider).isWeb) return child;
    final media = MediaQuery.of(context);
    final insets = ref.watch(safeAreaProvider);
    final viewPadding = EdgeInsets.fromLTRB(
      math.max(media.viewPadding.left, insets.left),
      math.max(media.viewPadding.top, insets.top),
      math.max(media.viewPadding.right, insets.right),
      math.max(media.viewPadding.bottom, insets.bottom),
    );
    // As Flutter does it: the keyboard covers the home bar.
    final padding = viewPadding.copyWith(
      bottom: math.max(0, viewPadding.bottom - media.viewInsets.bottom),
    );
    final size = media.size;
    final landscape =
        size.width > size.height && size.height < phoneLandscapeHeight;
    final training = ref.watch(activeSessionProvider).value != null;
    final update = ref.watch(webUpdateProvider) && !training;

    // The same structure whatever is shown: the app below (with its
    // navigator) keeps its place in the tree, or it would lose its state.
    return MediaQuery(
      data: media.copyWith(padding: padding, viewPadding: viewPadding),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (update) const _UpdateBar(),
              Expanded(
                key: const ValueKey('web-content'),
                // Own semantics container: each page route blocks the
                // semantics painted before it (ModalBarrier), which would
                // hide the bar from VoiceOver.
                child: Semantics(
                  container: true,
                  child: Builder(
                    builder: (context) => MediaQuery.removePadding(
                      context: context,
                      removeTop: update,
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (landscape) const _Landscape(),
        ],
      ),
    );
  }
}

class _UpdateBar extends StatelessWidget {
  const _UpdateBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('web-update'),
      color: scheme.primaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
          child: Row(
            children: [
              Icon(Icons.system_update, color: scheme.onPrimaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  S.webUpdateReady,
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
              ),
              const TextButton(
                onPressed: browser.applyUpdate,
                child: Text(S.reloadApp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Covers the app while the phone lies sideways; the app below keeps its
/// state (a running training goes on) but takes no taps.
class _Landscape extends StatelessWidget {
  const _Landscape();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlockSemantics(
      child: AbsorbPointer(
        child: Material(
          key: const ValueKey('web-landscape'),
          color: theme.colorScheme.surface,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.screen_rotation,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: Text(
                      S.rotateToPortrait,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
