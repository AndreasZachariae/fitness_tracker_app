import 'package:drift_flutter/drift_flutter.dart'
    show WasmStorageImplementation;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/browser.dart';
import '../core/l10n/strings_de.dart';
import '../core/platform.dart';
import '../data/providers.dart';

/// A red bar above the whole app when the browser keeps nothing (2.2.0, e.g.
/// a private tab): sets would be lost on closing, so it must be obvious.
/// When the database's storage is not available on this start, a page with
/// „Neu laden“ replaces the app: nothing was opened, nothing is lost.
class WebStorageWarning extends ConsumerWidget {
  const WebStorageWarning({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(platformFeaturesProvider).isWeb) return child;
    if (ref.watch(webStorageBlockedProvider)) return const _Blocked();
    final storage = ref.watch(webStorageProvider);
    final warn = storage?.implementation == WasmStorageImplementation.inMemory;
    final scheme = Theme.of(context).colorScheme;
    // The same structure with and without the bar: the app below keeps its
    // place in the tree (the answer of the database comes after the first
    // frame).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warn)
          Material(
            key: const ValueKey('web-storage-warning'),
            color: scheme.errorContainer,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: scheme.onErrorContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        S.webStorageMissing,
                        style: TextStyle(color: scheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          key: const ValueKey('web-storage-content'),
          // Own semantics container, so the routes below do not hide the
          // bar from VoiceOver (see WebShell).
          child: Semantics(
            container: true,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: warn,
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      key: const ValueKey('web-storage-blocked'),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_clock_outlined,
                  size: 56,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  S.webStorageBlockedTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  S.webStorageBlockedText,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: reloadPage,
                  icon: const Icon(Icons.refresh),
                  label: const Text(S.reloadApp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
