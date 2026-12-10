/// Opens the database of the web app (2.2.0). Not available outside the
/// browser; Android uses `driftDatabase` directly.
library;

export 'web/web_database_stub.dart'
    if (dart.library.js_interop) 'web/web_database_web.dart';
