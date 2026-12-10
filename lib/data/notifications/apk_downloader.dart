import 'package:flutter/services.dart';

import '../../core/l10n/strings_de.dart';
import '../../core/notifications.dart';
import '../../domain/reminders.dart';

/// State of an update download (1.6.1).
/// [stale]: finished, but the APK holds another version than expected
/// (GitHub still delivered the previous file); removed again (1.6.2).
enum ApkDownloadStatus { pending, running, paused, done, failed, stale }

typedef ApkDownloadState = ({
  ApkDownloadStatus status,
  int received,

  /// Total size in bytes; `null` while unknown.
  int? total,

  /// File name in Download/GymLog, once known.
  String? file,

  /// For [ApkDownloadStatus.stale]: the version found in the file.
  String? found,
});

/// The update APK via Android's download manager (1.6.1): Android downloads
/// into Download/GymLog; at the end GymLog notifies (1.6.2) and opens the
/// folder, where the user taps the file and Android installs it. GymLog never installs anything itself (no
/// REQUEST_INSTALL_PACKAGES, Play Protect, 1.2.2). Only one APK is kept:
/// earlier GymLog downloads are removed before a new one starts.
abstract interface class ApkDownloader {
  /// Starts the download of [url] (a GitHub release file) as [fileName]
  /// (with the version, see `apkFileName`) and returns its id; the same
  /// version still running or already there is not started again. The APK
  /// must contain [version], else it ends as stale (1.6.2).
  Future<int> start(String url, String fileName, String version);

  /// Progress of download [id]; `null` if Android does not know it.
  Future<ApkDownloadState?> query(int id);

  /// Removes all GymLog APK downloads with their files.
  Future<void> removeAll();

  /// Opens the folder Download/GymLog in "Dateien" (1.6.2), else in
  /// another file app or the download list (2.1.1); false when no app
  /// could show it.
  Future<bool> openFolder();
}

/// Without APK downloads (2.2.0, web app: it updates itself).
final class NoApkDownloader implements ApkDownloader {
  const NoApkDownloader();

  @override
  Future<int> start(String url, String fileName, String version) =>
      Future.error(UnsupportedError('No APK downloads'));

  @override
  Future<ApkDownloadState?> query(int id) async => null;

  @override
  Future<void> removeAll() async {}

  @override
  Future<bool> openFolder() async => false;
}

final class PlatformApkDownloader implements ApkDownloader {
  const PlatformApkDownloader();

  static const _channel = MethodChannel('de.gymlog.app/downloads');

  @override
  Future<int> start(String url, String fileName, String version) async =>
      (await _channel.invokeMethod<int>('start', {
        'url': url,
        'name': fileName,
        'version': version,
        // The native notification at the end; texts live in Dart.
        'done': {
          'title': S.updateDownloadedTitle,
          'body': S.updateDownloadedBody,
          'staleTitle': S.updateStaleTitle,
          'staleBody': S.updateStaleBody,
          'channelId': NotificationChannel.updates.id,
          'channelName': NotificationChannel.updates.label,
          'notificationId': '${ReminderIds.updateDownloaded}',
        },
      }))!;

  @override
  Future<ApkDownloadState?> query(int id) async {
    final map = await _channel.invokeMapMethod<String, Object?>('query', {
      'id': id,
    });
    if (map == null) return null;
    final total = map['total'] as int? ?? -1;
    return (
      status: ApkDownloadStatus.values.byName(map['status']! as String),
      received: map['received'] as int? ?? 0,
      total: total > 0 ? total : null,
      file: map['file'] as String?,
      found: map['found'] as String?,
    );
  }

  @override
  Future<void> removeAll() => _channel.invokeMethod<void>('removeAll');

  @override
  Future<bool> openFolder() async =>
      await _channel.invokeMethod<bool>('openFolder') ?? false;
}
