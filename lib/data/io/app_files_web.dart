import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../../core/build_info.dart';
import 'app_files.dart';

/// The app's files in the web app: one IndexedDB store per app, apart from
/// the database (CLAUDE.md rule 7: names never change).
AppFiles createAppFiles() =>
    IndexedDbAppFiles(isDevBuild ? 'gymlog_dev_files' : 'gymlog_files');

/// Files as entries `folder/name` → bytes in an IndexedDB object store.
/// Writes are done when the browser confirmed the transaction.
final class IndexedDbAppFiles implements AppFiles {
  IndexedDbAppFiles(this._dbName);

  final String _dbName;
  static const _store = 'files';
  Future<web.IDBDatabase>? _db;

  Future<web.IDBDatabase> _open() => _db ??= () {
    final done = Completer<web.IDBDatabase>();
    final request = web.window.indexedDB.open(_dbName, 1);
    request
      ..onupgradeneeded = ((web.Event _) {
        (request.result! as web.IDBDatabase).createObjectStore(_store);
      }).toJS
      ..onsuccess = ((web.Event _) {
        done.complete(request.result! as web.IDBDatabase);
      }).toJS
      ..onerror = ((web.Event _) {
        done.completeError(StateError('IndexedDB: ${request.error?.message}'));
      }).toJS;
    return done.future;
  }();

  static String _key(String folder, String name) => '$folder/$name';

  Future<web.IDBObjectStore> _objects(String mode) async =>
      (await _open()).transaction(_store.toJS, mode).objectStore(_store);

  static Future<JSAny?> _result(web.IDBRequest request) {
    final done = Completer<JSAny?>();
    request
      ..onsuccess = ((web.Event _) => done.complete(request.result)).toJS
      ..onerror = ((web.Event _) {
        done.completeError(StateError('IndexedDB: ${request.error?.message}'));
      }).toJS;
    return done.future;
  }

  static Future<void> _committed(web.IDBTransaction transaction) {
    final done = Completer<void>();
    transaction
      ..oncomplete = ((web.Event _) => done.complete()).toJS
      ..onerror = ((web.Event _) {
        done.completeError(
          StateError('IndexedDB: ${transaction.error?.message}'),
        );
      }).toJS
      ..onabort = ((web.Event _) {
        done.completeError(StateError('IndexedDB: aborted'));
      }).toJS;
    return done.future;
  }

  @override
  Future<void> write(String folder, String name, Uint8List bytes) async {
    final objects = await _objects('readwrite');
    objects.put(bytes.toJS, _key(folder, name).toJS);
    await _committed(objects.transaction);
  }

  @override
  Future<Uint8List?> read(String folder, String name) async {
    final objects = await _objects('readonly');
    final value = await _result(objects.get(_key(folder, name).toJS));
    return (value as JSUint8Array?)?.toDart;
  }

  @override
  Future<List<String>> list(String folder) async {
    final objects = await _objects('readonly');
    final keys = await _result(objects.getAllKeys()) as JSArray<JSString>?;
    final prefix = '$folder/';
    return [
      for (final key in keys?.toDart ?? const <JSString>[])
        if (key.toDart.startsWith(prefix)) key.toDart.substring(prefix.length),
    ];
  }

  @override
  Future<void> delete(String folder, String name) async {
    final objects = await _objects('readwrite');
    objects.delete(_key(folder, name).toJS);
    await _committed(objects.transaction);
  }
}
