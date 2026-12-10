import 'dart:typed_data';

export 'app_files_io.dart'
    if (dart.library.js_interop) 'app_files_web.dart'
    show createAppFiles;

/// The app's own small files (2.2.0): safety copies before an import and the
/// unsent feedback. On Android they lie in the app's documents directory, in
/// the web app in the browser's storage (IndexedDB). Never visible to the
/// user, never synced.
abstract interface class AppFiles {
  /// Writes [bytes] as [name] in [folder]; replaces an existing file.
  Future<void> write(String folder, String name, Uint8List bytes);

  /// The bytes of [name] in [folder], `null` if there is none.
  Future<Uint8List?> read(String folder, String name);

  /// Names of the files in [folder], in no particular order.
  Future<List<String>> list(String folder);

  /// Removes [name] from [folder]; nothing happens if it is missing.
  Future<void> delete(String folder, String name);
}
