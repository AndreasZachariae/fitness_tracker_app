import 'package:drift_flutter/drift_flutter.dart'
    show MissingBrowserFeature, WasmStorageImplementation;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/browser.dart';
import '../core/build_info.dart';
import '../core/clock.dart';
import '../core/notifications.dart';
import '../core/platform.dart';
import '../domain/heart_rate.dart';
import '../domain/history.dart';
import '../domain/models/models.dart';
import '../domain/records.dart';
import '../domain/robot/loadout.dart';
import '../domain/robot/robot.dart';
import '../domain/statistics.dart';
import '../domain/updates.dart';
import 'db/database.dart';
import 'demo/dev_tools.dart';
import 'feedback/feedback_sender.dart';
import 'io/app_files.dart';
import 'io/data_transfer_service.dart';
import 'io/file_gateway.dart';
import 'io/fitnotes_import_service.dart';
import 'notifications/apk_downloader.dart';
import 'notifications/challenge_service.dart';
import 'notifications/reminder_service.dart';
import 'notifications/update_checker.dart';
import 'repositories/body_weight_repository.dart';
import 'repositories/exercise_repository.dart';
import 'repositories/heart_rate_repository.dart';
import 'repositories/maintenance_repository.dart';
import 'repositories/plan_repository.dart';
import 'repositories/robot_repository.dart';
import 'repositories/session_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/stats_repository.dart';

/// The app database. Tests override this with an in-memory database.
/// Where the web app keeps its data (2.2.0); shown under „Über“.
typedef WebStorageInfo = ({
  /// drift's choice, e.g. `opfsLocks`, `sharedIndexedDb`, `inMemory`.
  WasmStorageImplementation implementation,

  /// The browser promised not to delete it under storage pressure.
  bool persistent,

  /// The page runs cross-origin isolated (needed for OPFS in Safari).
  bool isolated,

  /// Browser features drift missed, for the phone test.
  Set<MissingBrowserFeature> missing,
});

/// Null outside the browser and until the database is open.
class WebStorageNotifier extends Notifier<WebStorageInfo?> {
  @override
  WebStorageInfo? build() => null;

  void set(WebStorageInfo info) => state = info;
}

final webStorageProvider =
    NotifierProvider<WebStorageNotifier, WebStorageInfo?>(
      WebStorageNotifier.new,
    );

/// True when the web app's database lies in a storage the browser does not
/// offer on this start (2.2.0): nothing is opened, the app asks to reload.
class WebStorageBlockedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void block() => state = true;
}

final webStorageBlockedProvider =
    NotifierProvider<WebStorageBlockedNotifier, bool>(
      WebStorageBlockedNotifier.new,
    );

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open(
    clock: ref.watch(clockProvider),
    onWebBlocked: () => ref.read(webStorageBlockedProvider.notifier).block(),
    onWebStorage: (result) async {
      final persistent = await persistStorage();
      ref.read(webStorageProvider.notifier).set((
        implementation: result.chosenImplementation,
        persistent: persistent,
        isolated: crossOriginIsolated,
        missing: result.missingFeatures,
      ));
    },
  );
  ref.onDispose(db.close);
  return db;
});

final exerciseRepositoryProvider = Provider<ExerciseRepository>(
  (ref) =>
      ExerciseRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) =>
      PlanRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) =>
      SessionRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final bodyWeightRepositoryProvider = Provider<BodyWeightRepository>(
  (ref) => BodyWeightRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => MaintenanceRepository(ref.watch(databaseProvider)),
);

/// The current settings, updated live.
final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Demo data and data reset, DEV app only.
final devToolsProvider = Provider<DevTools>(
  (ref) => DevTools(
    ref.watch(maintenanceRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

// Live data streams for the UI.

final plansProvider = StreamProvider<List<Plan>>(
  (ref) => ref.watch(planRepositoryProvider).watchPlans(),
);

final planEntriesProvider = StreamProvider.family<List<PlanEntry>, int>(
  (ref, planId) => ref.watch(planRepositoryProvider).watchEntries(planId),
);

/// Supersets and rotations of a plan by id (M9).
final planGroupsProvider = StreamProvider.family<Map<int, PlanGroup>, int>(
  (ref, planId) => ref.watch(planRepositoryProvider).watchGroups(planId),
);

final planEntryCountsProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(planRepositoryProvider).watchEntryCounts(),
);

/// Non-archived exercises, sorted by name.
final activeExercisesProvider = StreamProvider<List<Exercise>>(
  (ref) => ref.watch(exerciseRepositoryProvider).watchActive(),
);

final archivedExercisesProvider = StreamProvider<List<Exercise>>(
  (ref) => ref.watch(exerciseRepositoryProvider).watchArchived(),
);

/// All exercises including archived ones, by id.
final exercisesByIdProvider = StreamProvider<Map<int, Exercise>>(
  (ref) => ref
      .watch(exerciseRepositoryProvider)
      .watchAll()
      .map((list) => {for (final e in list) e.id: e}),
);

final recentExercisesProvider = StreamProvider<List<Exercise>>(
  (ref) => ref.watch(exerciseRepositoryProvider).watchRecentlyUsed(),
);

final lastPerformancesProvider = StreamProvider<Map<int, LastPerformance>>(
  (ref) => ref.watch(sessionRepositoryProvider).watchLastPerformances(),
);

final activeSessionProvider = StreamProvider<Session?>(
  (ref) => ref.watch(sessionRepositoryProvider).watchActive(),
);

final sessionDetailsProvider =
    StreamProvider.family<List<SessionExerciseDetail>, int>(
      (ref, sessionId) =>
          ref.watch(sessionRepositoryProvider).watchDetails(sessionId),
    );

/// Supersets of a session by id (M9).
final sessionSupersetsProvider =
    StreamProvider.family<Map<int, SessionSuperset>, int>(
      (ref, sessionId) =>
          ref.watch(sessionRepositoryProvider).watchSupersets(sessionId),
    );

/// Exercise record per session exercise of a session (1.6.3).
final sessionRecordsProvider =
    StreamProvider.family<Map<int, ExerciseRecordStatus>, int>(
      (ref, sessionId) =>
          ref.watch(sessionRepositoryProvider).watchSessionRecords(sessionId),
    );

final historyProvider = StreamProvider<List<SessionSummary>>(
  (ref) => ref.watch(sessionRepositoryProvider).watchHistory(),
);

final sessionProvider = StreamProvider.family<Session?, int>(
  (ref, id) => ref.watch(sessionRepositoryProvider).watchSession(id),
);

final bodyWeightsProvider = StreamProvider<List<BodyWeightEntry>>(
  (ref) => ref.watch(bodyWeightRepositoryProvider).watchAll(),
);

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => StatsRepository(ref.watch(databaseProvider)),
);

/// All data of the statistics tab, updated live.
final statsDataProvider = StreamProvider<StatsData>(
  (ref) => ref.watch(statsRepositoryProvider).watch(),
);

final robotRepositoryProvider = Provider<RobotRepository>(
  (ref) =>
      RobotRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// The user's choices for the robot (2.0.0).
final robotStateProvider = StreamProvider<RobotState>(
  (ref) => ref.watch(robotRepositoryProvider).watch(),
);

/// The robot (2.0.0) from the statistics data on today's date; null while
/// loading. Skill points count from the local day the robot was built.
final robotStatusProvider = Provider<RobotStatus?>((ref) {
  final data = ref.watch(statsDataProvider).value;
  final state = ref.watch(robotStateProvider).value;
  if (data == null || state == null) return null;
  final today = LocalDate.fromDateTime(ref.watch(clockProvider).now());
  return robotStatus(
    data,
    today: today,
    builtOn: LocalDate.fromDateTime(state.builtAt),
  );
});

/// What the robot takes into a battle (2.0.0); null while loading.
final loadoutProvider = Provider<Loadout?>((ref) {
  final robot = ref.watch(robotStatusProvider);
  final state = ref.watch(robotStateProvider).value;
  if (robot == null || state == null) return null;
  return loadoutOf(robot, state);
});

/// Challengers after every training (2.0.0).
final challengeServiceProvider = Provider<ChallengeService>(
  (ref) => ChallengeService(
    ref.watch(statsRepositoryProvider),
    ref.watch(robotRepositoryProvider),
    ref.watch(notificationGatewayProvider),
    ref.watch(clockProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

final robotBattlesProvider = StreamProvider<List<RobotBattle>>(
  (ref) => ref.watch(robotRepositoryProvider).watchBattles(),
);

/// Version info of the installed app.
typedef AppInfo = ({String version, String buildNumber});

final appInfoProvider = FutureProvider<AppInfo>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return (version: info.version, buildNumber: info.buildNumber);
});

final fileGatewayProvider = Provider<FileGateway>(
  (ref) => ref.watch(platformFeaturesProvider).isWeb
      ? const WebFileGateway()
      : const PlatformFileGateway(),
);

/// The app's own files: safety copies and the feedback draft (2.2.0).
final appFilesProvider = Provider<AppFiles>((ref) => createAppFiles());

/// The update APK via Android's download manager (1.6.1).
final apkDownloaderProvider = Provider<ApkDownloader>(
  (ref) => ref.watch(platformFeaturesProvider).appUpdates
      ? const PlatformApkDownloader()
      : const NoApkDownloader(),
);

/// Feedback to the Google form (1.8.0).
final feedbackSenderProvider = Provider<FeedbackSender>(
  (ref) => GoogleFormFeedbackSender(),
);

/// The unsent feedback text (1.8.0), next to the safety copies.
final feedbackDraftStoreProvider = Provider<FeedbackDraftStore>(
  (ref) => AppFilesFeedbackDraftStore(ref.watch(appFilesProvider)),
);

/// Android API level, for the feedback (1.8.0); null when unknown.
final androidSdkProvider = FutureProvider<int?>((ref) async {
  try {
    return await const MethodChannel('de.gymlog.app/device')
        .invokeMethod<int>('sdkInt');
  } on Object {
    return null;
  }
});

final heartRateRepositoryProvider = Provider<HeartRateRepository>(
  (ref) => HeartRateRepository(ref.watch(databaseProvider)),
);

/// What is kept of a finished training's heart rate (1.5.1).
final sessionHeartRateProvider = StreamProvider.family<SessionHeartRate?, int>(
  (ref, sessionId) =>
      ref.watch(heartRateRepositoryProvider).watchSummary(sessionId),
);

/// The average distribution of earlier trainings of the same plan (or of
/// all), for the violin plot (1.5.1).
final earlierHeartRateProvider = FutureProvider.family<Map<int, double>, int>((
  ref,
  sessionId,
) async {
  ref.watch(sessionHeartRateProvider(sessionId));
  final earlier = await ref
      .read(heartRateRepositoryProvider)
      .earlierSummaries(sessionId);
  return averageDistribution([for (final e in earlier) e.distribution]);
});

/// Buffered heart rate of the running training (1.5.0), updated live.
final heartRateSamplesProvider =
    StreamProvider.family<List<HeartRateSample>, int>(
      (ref, sessionId) =>
          ref.watch(heartRateRepositoryProvider).watchSamples(sessionId),
    );

/// Import of a FitNotes workout (1.4.0).
final fitNotesImportProvider = Provider<FitNotesImportService>(
  (ref) => FitNotesImportService(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final dataTransferProvider = Provider<DataTransferService>(
  (ref) => DataTransferService(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    files: ref.watch(fileGatewayProvider),
    appFiles: ref.watch(appFilesProvider),
    appVersion: () async {
      final info = await ref.read(appInfoProvider.future);
      return '${info.version}+${info.buildNumber}';
    },
  ),
);

/// Training days of all plans (1.2.0).
final planSchedulesProvider = StreamProvider<List<PlanScheduleEntry>>(
  (ref) => ref.watch(planRepositoryProvider).watchAllSchedules(),
);

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ReminderService(
    gateway: ref.watch(notificationGatewayProvider),
    plans: ref.watch(planRepositoryProvider),
    sessions: ref.watch(sessionRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// A newer version found by the update check, or null (1.2.0). Shown as a
/// dot on the gear and on "Über" (1.2.2).
final knownUpdateProvider = Provider<String?>((ref) {
  final known = ref.watch(settingsProvider).value?.latestVersion;
  final info = ref.watch(appInfoProvider).value;
  if (known == null || info == null) return null;
  return isNewerVersion(known, info.version) ? known : null;
});

/// The release app looks for releases, the DEV app for the pre-release "dev".
final releaseSourceProvider = Provider<ReleaseSource>(
  (ref) => ref.watch(platformFeaturesProvider).appUpdates
      ? GitHubReleases(dev: isDevBuild)
      : const NoReleases(),
);

final updateCheckerProvider = Provider<UpdateChecker>(
  (ref) => UpdateChecker(
    source: ref.watch(releaseSourceProvider),
    settings: ref.watch(settingsRepositoryProvider),
    gateway: ref.watch(notificationGatewayProvider),
    clock: ref.watch(clockProvider),
    installedVersion: () async =>
        (await ref.read(appInfoProvider.future)).version,
  ),
);
