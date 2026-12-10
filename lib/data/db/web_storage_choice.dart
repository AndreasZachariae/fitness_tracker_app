import 'package:drift_flutter/drift_flutter.dart'
    show WasmStorageImplementation, WebStorageApi;

/// Where the web app opens its database (2.2.0, CLAUDE.md rule 7).
///
/// drift alone would start a new, empty database in IndexedDB whenever the
/// browser cannot use OPFS on one start (e.g. the service worker for the
/// isolation headers failed): the trainings would seem gone and new sets
/// would land in a second database. Here a database that exists, or that
/// this browser [remembered] from an earlier start, is only opened in its
/// own storage. Returns `null` when that storage is not available right
/// now: the app then asks to reload instead of opening anything.
WasmStorageImplementation? chooseWebStorage({
  required Iterable<WasmStorageImplementation> available,
  required Set<WebStorageApi> existing,
  required WebStorageApi? remembered,
}) {
  // Enum order is drift's preference (OPFS before IndexedDB, shared first).
  final sorted = available.toList()..sort((a, b) => a.index - b.index);
  WasmStorageImplementation? bestFor(WebStorageApi api) {
    for (final implementation in sorted) {
      if (implementation.storageApi == api) return implementation;
    }
    return null;
  }

  if (remembered != null) return bestFor(remembered);
  if (existing.isNotEmpty) {
    // Unknown to this browser's memory (a database from 2.2.0 stage 1):
    // OPFS first, as drift prefers it.
    for (final api in WebStorageApi.values) {
      if (!existing.contains(api)) continue;
      return bestFor(api);
    }
  }
  return sorted.firstOrNull ?? WasmStorageImplementation.inMemory;
}
