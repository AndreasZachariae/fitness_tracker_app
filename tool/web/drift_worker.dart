// Web worker of the database (2.2.0). Compiled to web/drift_worker.js by
// tool/web/update-db-assets.sh; drift runs SQLite in it (OPFS or IndexedDB).
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
