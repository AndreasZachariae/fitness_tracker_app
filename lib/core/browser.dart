/// Functions of the browser for the web app (2.2.0). Outside the browser
/// (Android, tests) they do nothing.
library;

export 'browser/browser_stub.dart'
    if (dart.library.js_interop) 'browser/browser_web.dart';
