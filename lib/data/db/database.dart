import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../core/build_info.dart';
import '../../core/clock.dart';
import '../../domain/legacy_steps.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/regions.dart';
import '../heart_rate/heart_rate_summarizer.dart';
import 'converters.dart';
import 'daos/body_weight_dao.dart';
import 'daos/exercises_dao.dart';
import 'daos/plans_dao.dart';
import 'daos/robot_dao.dart';
import 'daos/sessions_dao.dart';
import 'daos/settings_dao.dart';
import 'database.steps.dart';
import 'storage_time.dart';
import 'tables.dart';
import 'web_database.dart';

part 'database.g.dart';

/// The app database (SPEC §5).
@DriftDatabase(
  tables: [
    Exercises,
    Plans,
    PlanExercises,
    PlanGroups,
    PlanSchedules,
    Sessions,
    SessionExercises,
    SessionSupersets,
    SetEntries,
    BodyWeightEntries,
    AppSettingsTable,
    HeartRateSamples,
    SessionHeartRates,
    RobotTable,
    RobotBattles,
  ],
  daos: [
    ExercisesDao,
    PlansDao,
    SessionsDao,
    BodyWeightDao,
    SettingsDao,
    RobotDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// With [libraryClock] a newly created database starts with the exercise
  /// library (v1.0.0); without it (tests) the database starts empty.
  AppDatabase(super.executor, {this.libraryClock});

  /// Opens the database file of the app (in the app documents directory,
  /// separate per package, so the DEV app has its own data). In the web app
  /// (2.2.0) SQLite runs in a worker and keeps the file in the browser
  /// (OPFS or IndexedDB, chosen once and kept, see [openWebDatabase]);
  /// [onWebStorage] learns which, [onWebBlocked] that the database's storage
  /// is not available on this start.
  factory AppDatabase.open({
    required Clock clock,
    void Function(WasmDatabaseResult result)? onWebStorage,
    void Function()? onWebBlocked,
  }) => AppDatabase(
    kIsWeb
        ? openWebDatabase(
            name: fileName,
            onOpened: onWebStorage ?? (_) {},
            onBlocked: onWebBlocked ?? () {},
          )
        : driftDatabase(name: fileName),
    libraryClock: clock,
  );

  /// Name of the database. The release and the DEV web app live on the
  /// same origin, so their names differ (2.2.0; CLAUDE.md rule 7: never
  /// change them). On Android the package keeps them apart.
  static const fileName = kIsWeb && isDevBuild ? 'gymlog_dev' : 'gymlog';

  /// Clock for the creation time of the library exercises.
  final Clock? libraryClock;

  /// Current schema version. Changes only via migration (CLAUDE.md, rule 4).
  static const currentSchemaVersion = 17;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(appSettingsTable).insert(AppSettings.defaults.toInsertable());
      // Only on the very first start; existing databases are never changed
      // (Settings → Übungen can add the library later).
      if (libraryClock case final clock?) {
        await exercisesDao.addMissingLibraryExercises(storageTime(clock.now()));
      }
    },
    // Only additive steps (CLAUDE.md, rule 4); each step has a data
    // integrity test in test/data/db/migrations/gymlog/.
    onUpgrade: stepByStep(
      // M9: supersets and rotations.
      from1To2: (m, schema) async {
        await m.createTable(schema.planGroups);
        await m.createIndex(schema.planGroupsPlan);
        await m.addColumn(schema.planExercises, schema.planExercises.groupId);
        await m.createTable(schema.sessionSupersets);
        await m.createIndex(schema.sessionSupersetsSession);
        await m.addColumn(
          schema.sessionExercises,
          schema.sessionExercises.supersetId,
        );
      },
      // 1.1.0: weight steps (lbs plates, levels) and the default step.
      from2To3: (m, schema) async {
        await m.addColumn(schema.exercises, schema.exercises.stepMode);
        await m.addColumn(schema.exercises, schema.exercises.incrementLbs);
        await m.addColumn(schema.exercises, schema.exercises.levelKg);
        await m.addColumn(schema.appSettings, schema.appSettings.defaultStep);
        await m.addColumn(
          schema.appSettings,
          schema.appSettings.defaultStepUnit,
        );
        // Built-in machine and cable exercises use the new default step;
        // logged sets keep their kg values (decided by the user).
        Future<void> setMode(List<String> names, String mode, [double? kg]) =>
            customStatement(
              'UPDATE exercises SET step_mode = ?, level_kg = ? '
              "WHERE type = 'weight_reps' AND name COLLATE NOCASE IN "
              '(${List.filled(names.length, '?').join(', ')})',
              [mode, kg, ...names],
            );
        await setMode(v3StandardStepExercises, 'standard');
        await setMode(v3LevelExercises, 'levels', v3LevelKg);
      },
      // 1.2.0: training days of plans, notifications, update check.
      from3To4: (m, schema) async {
        await m.addColumn(schema.plans, schema.plans.active);
        await m.createTable(schema.planSchedules);
        await m.createIndex(schema.planSchedulesDay);
        final settings = schema.appSettings;
        for (final column in [
          settings.notifyEvening,
          settings.eveningMinute,
          settings.notifyBefore,
          settings.beforeMinutes,
          settings.notifyRest,
          settings.notifyOpenSession,
          settings.notifyBackup,
          settings.notifyStreak,
          settings.checkUpdates,
          settings.bookingUrl,
          settings.lastUpdateCheckAt,
          settings.latestVersion,
          settings.notificationsAsked,
        ]) {
          await m.addColumn(settings, column);
        }
      },
      // 1.3.0: countdown for the set timer of timed exercises.
      from4To5: (m, schema) async {
        await m.addColumn(schema.exercises, schema.exercises.timerCountdown);
      },
      // 1.5.0: heart rate from a Bluetooth monitor.
      from5To6: (m, schema) async {
        await m.createTable(schema.heartRateSamples);
        await m.createIndex(schema.heartRateSamplesSession);
        await m.addColumn(schema.appSettings, schema.appSettings.hrDeviceId);
        await m.addColumn(schema.appSettings, schema.appSettings.hrDeviceName);
      },
      // 1.5.1: only summaries of the heart rate are kept.
      from6To7: (m, schema) async {
        await m.createTable(schema.sessionHeartRates);
        await m.addColumn(schema.setEntries, schema.setEntries.hrAvg);
        await m.addColumn(schema.setEntries, schema.setEntries.hrPeak);
        await m.addColumn(
          schema.sessionExercises,
          schema.sessionExercises.hrAvg,
        );
        await m.addColumn(
          schema.sessionExercises,
          schema.sessionExercises.hrMax,
        );
        // The series of finished trainings (1.5.0) becomes summaries.
        await summarizeFinishedHeartRates(this, schema8: false);
      },
      // 1.6.0: heart rate profile, pause by heart rate, warm-up targets.
      from7To8: (m, schema) async {
        final s = schema.appSettings;
        for (final c in [
          s.hrMax,
          s.birthYear,
          s.sex,
          s.hrWarnBpm,
          s.hrPauseBpm,
        ]) {
          await m.addColumn(s, c);
        }
        final e = schema.exercises;
        for (final c in [
          e.restByHeartRate,
          e.hrTargetRange,
          e.hrTargetBpm,
          e.hrTargetMinutes,
        ]) {
          await m.addColumn(e, c);
        }
        await m.addColumn(schema.setEntries, schema.setEntries.hrTargetSec);
        await m.addColumn(
          schema.sessionHeartRates,
          schema.sessionHeartRates.recoveryBpm,
        );
      },
      // 1.6.1: zones after the lactate threshold (the maximum stays unused).
      from8To9: (m, schema) async {
        await m.addColumn(schema.appSettings, schema.appSettings.hrThreshold);
      },
      // 1.6.3: vibration strength; the old switch "off" becomes 0 %.
      from9To10: (m, schema) async {
        await m.addColumn(
          schema.appSettings,
          schema.appSettings.vibrationStrength,
        );
        await customStatement(
          'UPDATE app_settings SET vibration_strength = '
          'CASE WHEN vibration_enabled = 1 THEN 100 ELSE 0 END',
        );
      },
      // 1.7.0: more body values (optional) and the training view.
      from10To11: (m, schema) async {
        final body = schema.bodyWeightEntries;
        for (final column in [
          body.musclePct,
          body.fatPct,
          body.waterPct,
          body.boneKg,
        ]) {
          await m.addColumn(body, column);
        }
        await m.addColumn(
          schema.appSettings,
          schema.appSettings.trainingLayout,
        );
      },
      // 2.0.0: the robot and its battles. New tables only; the robot row is
      // built at the first start with the app clock (beforeOpen).
      from11To12: (m, schema) async {
        await m.createTable(schema.robot);
        await m.createTable(schema.robotBattles);
      },
      // 2.0.0 (third phone test): robot names up to 20 characters. The
      // check of 12 on `name` stays (changing it would rebuild the table);
      // longer names go into the new column in full.
      from12To13: (m, schema) async {
        await m.addColumn(schema.robot, schema.robot.longName);
      },
      // 2.0.0: the new category "cardio". The CHECK of `category` cannot
      // change without rebuilding the table (rule 4), so the category moves
      // into the new column `category_v2`, all of it; then the six machines
      // of the library become cardio (as named there). Own exercises keep
      // their category. The old column stays, unused.
      from13To14: (m, schema) async {
        await m.addColumn(schema.exercises, schema.exercises.categoryV2);
        await customStatement('UPDATE exercises SET category_v2 = category');
        await customStatement(
          "UPDATE exercises SET category_v2 = 'cardio' "
          "WHERE category_v2 = 'other' AND name IN "
          "('Laufband', 'Crosstrainer', 'Fahrradergometer', 'Rudergerät', "
          "'Stepper', 'Seilspringen')",
        );
      },
      // 2.0.0: challengers after every training. New columns only; a battle
      // against one is "practice" with `challenge` set (the CHECK of
      // `kind` cannot change without rebuilding the table, rule 4).
      from14To15: (m, schema) async {
        final robot = schema.robot;
        await m.addColumn(robot, robot.challengeCode);
        await m.addColumn(robot, robot.challengeSessionId);
        await m.addColumn(robot, robot.challengeBeaten);
        await m.addColumn(schema.robotBattles, schema.robotBattles.challenge);
      },
      // 2.1.0: combat modules on the attacks (twelfth phone test). One new
      // column; the bought memory expansions keep their code and become
      // hotswaps.
      from15To16: (m, schema) async {
        await m.addColumn(schema.robot, schema.robot.attackMods);
      },
      // 2.1.1: a switch for the robot's notifications (on by default).
      from16To17: (m, schema) async {
        await m.addColumn(schema.appSettings, schema.appSettings.notifyRobot);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Durable writes: a committed set survives app kill and power loss.
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA synchronous = FULL');
      // Only on the current schema (migration tests stop at older ones).
      if (details.versionNow == schemaVersion) {
        await settingsDao.ensureRow();
        // 2.0.0: skill points count from the day the robot was built.
        if (libraryClock case final clock?) {
          await robotDao.ensureRow(storageTime(clock.now()));
        }
      }
    },
  );
}
