import 'package:drift_flutter/drift_flutter.dart'
    show WasmStorageImplementation;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/strings_de.dart';
import '../data/providers.dart';

/// A red bar above the whole app when the browser keeps nothing (2.2.0, e.g.
/// a private tab): sets would be lost on closing, so it must be obvious.
class WebStorageWarning extends ConsumerWidget {
  const WebStorageWarning({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(webStorageProvider);
    if (storage?.implementation != WasmStorageImplementation.inMemory) {
      return child;
    }
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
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
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
