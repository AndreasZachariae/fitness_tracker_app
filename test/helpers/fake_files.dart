import 'dart:io';
import 'dart:typed_data';

import 'package:gymlog/data/io/file_gateway.dart';

/// In-memory file gateway for tests.
final class FakeFileGateway implements FileGateway {
  FakeFileGateway(this.documents);

  final Directory documents;
  final shared = <(String, Uint8List)>[];
  final saved = <(String, Uint8List)>[];
  final downloads = <(String, Uint8List)>[];
  Uint8List? nextPick;
  bool dismissShare = false;

  @override
  Future<bool> share(Uint8List bytes, String fileName, String mimeType) async {
    if (dismissShare) return false;
    shared.add((fileName, bytes));
    return true;
  }

  @override
  Future<String> saveToDownloads(
    Uint8List bytes,
    String fileName,
    String mimeType,
  ) async {
    downloads.add((fileName, bytes));
    return 'Download/GymLog/$fileName';
  }

  @override
  Future<bool> saveAs(Uint8List bytes, String fileName, String mimeType) async {
    saved.add((fileName, bytes));
    return true;
  }

  @override
  Future<Uint8List?> pickFile() async => nextPick;

  /// How often the backup picker (in Download/GymLog) was opened.
  int backupPicks = 0;

  @override
  Future<Uint8List?> pickBackup() async {
    backupPicks++;
    return nextPick;
  }

  /// The prefix and count of every pruning.
  final pruned = <(String, int)>[];

  @override
  Future<void> pruneDownloads(String prefix, int keep) async {
    pruned.add((prefix, keep));
    final own = [
      for (final d in downloads)
        if (d.$1.startsWith(prefix)) d,
    ];
    for (final d in own.take(own.length > keep ? own.length - keep : 0)) {
      downloads.remove(d);
    }
  }

  @override
  Future<Directory> documentsDirectory() async => documents;
}
