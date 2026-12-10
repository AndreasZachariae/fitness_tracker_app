import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:web/web.dart' as web;

import '../web_storage_choice.dart';

/// Opens [name] with SQLite in a worker (`sqlite3.wasm`, `drift_worker.js`
/// next to the page) in the storage [chooseWebStorage] picks and remembers
/// that storage in this browser. When the database's storage is not
/// available on this start, [onBlocked] is called and the connection never
/// opens: nothing is created, nothing is written.
DatabaseConnection openWebDatabase({
  required String name,
  required void Function(WasmDatabaseResult result) onOpened,
  required void Function() onBlocked,
}) => DatabaseConnection.delayed(
  Future(() async {
    final probed = await WasmDatabase.probe(
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.js'),
      databaseName: name,
    );
    final key = 'bodyfit-storage-$name';
    final remembered = WebStorageApi.values
        .where((api) => api.name == _read(key))
        .firstOrNull;
    final implementation = chooseWebStorage(
      available: probed.availableStorages,
      existing: {
        for (final (api, existing) in probed.existingDatabases)
          if (existing == name) api,
      },
      remembered: remembered,
    );
    if (implementation == null) {
      onBlocked();
      return Completer<DatabaseConnection>().future;
    }
    final connection = await probed.open(implementation, name);
    if (implementation.storageApi case final api?) _write(key, api.name);
    onOpened(
      WasmDatabaseResult(connection, implementation, probed.missingFeatures),
    );
    return connection;
  }),
);

String? _read(String key) {
  try {
    return web.window.localStorage.getItem(key);
  } on Object {
    return null;
  }
}

void _write(String key, String value) {
  try {
    web.window.localStorage.setItem(key, value);
  } on Object {
    // Without localStorage the existing database still guards (probe).
  }
}
