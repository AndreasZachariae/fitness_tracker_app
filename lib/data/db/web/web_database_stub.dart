import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart' show WasmDatabaseResult;

/// Only in the browser.
DatabaseConnection openWebDatabase({
  required String name,
  required void Function(WasmDatabaseResult result) onOpened,
  required void Function() onBlocked,
}) => throw UnsupportedError('The web database exists only in the browser.');
