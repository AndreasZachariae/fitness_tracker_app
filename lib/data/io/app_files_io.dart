import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'app_files.dart';

/// The app's files on Android, in the app documents directory.
AppFiles createAppFiles() =>
    DirectoryAppFiles(getApplicationDocumentsDirectory);

/// Files below a directory; folders are created when needed.
final class DirectoryAppFiles implements AppFiles {
  DirectoryAppFiles(this._root);

  final Future<Directory> Function() _root;

  Future<File> _file(String folder, String name) async =>
      File('${(await _root()).path}/$folder/$name');

  @override
  Future<void> write(String folder, String name, Uint8List bytes) async {
    final file = await _file(folder, name);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<Uint8List?> read(String folder, String name) async {
    final file = await _file(folder, name);
    return file.existsSync() ? file.readAsBytes() : null;
  }

  @override
  Future<List<String>> list(String folder) async {
    final dir = Directory('${(await _root()).path}/$folder');
    if (!dir.existsSync()) return const [];
    return [
      for (final f in dir.listSync().whereType<File>()) f.uri.pathSegments.last,
    ];
  }

  @override
  Future<void> delete(String folder, String name) async {
    final file = await _file(folder, name);
    if (file.existsSync()) await file.delete();
  }
}
