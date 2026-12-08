// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/regions.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;
import 'generated/schema_v13.dart' as v13;
import 'generated/schema_v14.dart' as v14;
import 'generated/schema_v15.dart' as v15;
import 'generated/schema_v16.dart' as v16;
import 'generated/schema_v17.dart' as v17;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;
import 'generated/schema_v9.dart' as v9;

/// Migrations must keep every user data row (CLAUDE.md, rule 4).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // Every possible upgrade path ends in the schema of the code.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('migration from v1 to v2 keeps all data (groups added empty)', () async {
    const t = '2026-11-02T17:00:00.000Z';
    final oldExercises = [
      const v1.ExercisesData(
        id: 1,
        name: 'Bankdrücken',
        type: 'weight_reps',
        category: 'chest',
        incrementKg: 2.5,
        restSec: 120,
        includeInStrengthIndex: 1,
        notes: 'Griff eng',
        archived: 0,
        createdAt: t,
      ),
      const v1.ExercisesData(
        id: 2,
        name: 'Plank',
        type: 'timed',
        incrementKg: 2.5,
        includeInStrengthIndex: 0,
        notes: '',
        archived: 1,
        createdAt: t,
      ),
    ];
    final expectedExercises = [
      const v2.ExercisesData(
        id: 1,
        name: 'Bankdrücken',
        type: 'weight_reps',
        category: 'chest',
        incrementKg: 2.5,
        restSec: 120,
        includeInStrengthIndex: 1,
        notes: 'Griff eng',
        archived: 0,
        createdAt: t,
      ),
      const v2.ExercisesData(
        id: 2,
        name: 'Plank',
        type: 'timed',
        incrementKg: 2.5,
        includeInStrengthIndex: 0,
        notes: '',
        archived: 1,
        createdAt: t,
      ),
    ];
    final oldPlans = [
      const v1.PlansData(id: 1, name: 'Push', position: 0, createdAt: t),
    ];
    final expectedPlans = [
      const v2.PlansData(id: 1, name: 'Push', position: 0, createdAt: t),
    ];
    final oldPlanExercises = [
      const v1.PlanExercisesData(
        id: 1,
        planId: 1,
        exerciseId: 1,
        position: 0,
        targetSets: 3,
        targetReps: 10,
        restSec: 90,
      ),
      const v1.PlanExercisesData(
        id: 2,
        planId: 1,
        exerciseId: 2,
        position: 1,
        targetSets: 2,
        targetDurationSec: 45,
      ),
    ];
    final expectedPlanExercises = [
      const v2.PlanExercisesData(
        id: 1,
        planId: 1,
        exerciseId: 1,
        position: 0,
        targetSets: 3,
        targetReps: 10,
        restSec: 90,
      ),
      const v2.PlanExercisesData(
        id: 2,
        planId: 1,
        exerciseId: 2,
        position: 1,
        targetSets: 2,
        targetDurationSec: 45,
      ),
    ];
    final oldSessions = [
      const v1.SessionsData(
        id: 1,
        planId: 1,
        planNameSnapshot: 'Push',
        startedAt: t,
        endedAt: '2026-11-02T18:00:00.000Z',
        notes: 'gut',
      ),
      const v1.SessionsData(id: 2, startedAt: t, notes: ''),
    ];
    final expectedSessions = [
      const v2.SessionsData(
        id: 1,
        planId: 1,
        planNameSnapshot: 'Push',
        startedAt: t,
        endedAt: '2026-11-02T18:00:00.000Z',
        notes: 'gut',
      ),
      const v2.SessionsData(id: 2, startedAt: t, notes: ''),
    ];
    final oldSessionExercises = [
      const v1.SessionExercisesData(
        id: 1,
        sessionId: 1,
        exerciseId: 1,
        position: 0,
        targetSets: 3,
        targetReps: 10,
        status: 'done',
        completedAt: '2026-11-02T17:20:00.000Z',
      ),
      const v1.SessionExercisesData(
        id: 2,
        sessionId: 2,
        exerciseId: 1,
        position: 0,
        targetSets: 3,
        status: 'active',
      ),
    ];
    final expectedSessionExercises = [
      const v2.SessionExercisesData(
        id: 1,
        sessionId: 1,
        exerciseId: 1,
        position: 0,
        targetSets: 3,
        targetReps: 10,
        status: 'done',
        completedAt: '2026-11-02T17:20:00.000Z',
      ),
      const v2.SessionExercisesData(
        id: 2,
        sessionId: 2,
        exerciseId: 1,
        position: 0,
        targetSets: 3,
        status: 'active',
      ),
    ];
    final oldSets = [
      const v1.SetEntriesData(
        id: 1,
        sessionExerciseId: 1,
        setIndex: 1,
        weightKg: 62.5,
        reps: 10,
        isWarmup: 0,
        completedAt: '2026-11-02T17:10:00.000Z',
      ),
      const v1.SetEntriesData(
        id: 2,
        sessionExerciseId: 2,
        setIndex: 1,
        weightKg: 65,
        reps: 8,
        isWarmup: 0,
        completedAt: '2026-11-03T17:10:00.000Z',
      ),
    ];
    final expectedSets = [
      const v2.SetEntriesData(
        id: 1,
        sessionExerciseId: 1,
        setIndex: 1,
        weightKg: 62.5,
        reps: 10,
        isWarmup: 0,
        completedAt: '2026-11-02T17:10:00.000Z',
      ),
      const v2.SetEntriesData(
        id: 2,
        sessionExerciseId: 2,
        setIndex: 1,
        weightKg: 65,
        reps: 8,
        isWarmup: 0,
        completedAt: '2026-11-03T17:10:00.000Z',
      ),
    ];
    final oldBodyWeights = [
      const v1.BodyWeightEntriesData(
        id: 1,
        date: '2026-11-02',
        weightKg: 81.4,
        createdAt: t,
      ),
    ];
    final expectedBodyWeights = [
      const v2.BodyWeightEntriesData(
        id: 1,
        date: '2026-11-02',
        weightKg: 81.4,
        createdAt: t,
      ),
    ];
    final oldSettings = [
      const v1.AppSettingsData(
        id: 1,
        defaultSets: 4,
        defaultRestSec: 120,
        restTimerEnabled: 1,
        vibrationEnabled: 0,
        keepScreenOn: 1,
        autoActivateNext: 1,
        themeMode: 'dark',
        lastSelectedPlanId: 1,
        lastBackupAt: '2026-11-01T08:00:00.000Z',
        backupReminderDays: 7,
      ),
    ];
    final expectedSettings = [
      const v2.AppSettingsData(
        id: 1,
        defaultSets: 4,
        defaultRestSec: 120,
        restTimerEnabled: 1,
        vibrationEnabled: 0,
        keepScreenOn: 1,
        autoActivateNext: 1,
        themeMode: 'dark',
        lastSelectedPlanId: 1,
        lastBackupAt: '2026-11-01T08:00:00.000Z',
        backupReminderDays: 7,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.exercises, oldExercises);
        batch.insertAll(oldDb.plans, oldPlans);
        batch.insertAll(oldDb.planExercises, oldPlanExercises);
        batch.insertAll(oldDb.sessions, oldSessions);
        batch.insertAll(oldDb.sessionExercises, oldSessionExercises);
        batch.insertAll(oldDb.setEntries, oldSets);
        batch.insertAll(oldDb.bodyWeightEntries, oldBodyWeights);
        batch.insertAll(oldDb.appSettings, oldSettings);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.exercises).get(), expectedExercises);
        expect(await newDb.select(newDb.plans).get(), expectedPlans);
        expect(
          await newDb.select(newDb.planExercises).get(),
          expectedPlanExercises,
        );
        expect(await newDb.select(newDb.sessions).get(), expectedSessions);
        expect(
          await newDb.select(newDb.sessionExercises).get(),
          expectedSessionExercises,
        );
        expect(await newDb.select(newDb.setEntries).get(), expectedSets);
        expect(
          await newDb.select(newDb.bodyWeightEntries).get(),
          expectedBodyWeights,
        );
        expect(await newDb.select(newDb.appSettings).get(), expectedSettings);
        expect(await newDb.select(newDb.planGroups).get(), isEmpty);
        expect(await newDb.select(newDb.sessionSupersets).get(), isEmpty);
      },
    );
  });

  test('migration from v2 to v3: machines get the default step, cable '
      'curls levels; all rows and set weights unchanged (1.1.0)', () async {
    const t = '2026-11-07T17:00:00.000Z';
    v2.ExercisesData ex2(
      int id,
      String name,
      double inc, [
      String type = 'weight_reps',
    ]) => v2.ExercisesData(
      id: id,
      name: name,
      type: type,
      incrementKg: inc,
      includeInStrengthIndex: 1,
      notes: id == 1 ? 'Sitz 4' : '',
      archived: 0,
      createdAt: t,
    );
    v3.ExercisesData ex3(
      v2.ExercisesData e, {
      String mode = 'kg',
      double? levelKg,
    }) => v3.ExercisesData(
      id: e.id,
      name: e.name,
      type: e.type,
      incrementKg: e.incrementKg,
      includeInStrengthIndex: e.includeInStrengthIndex,
      notes: e.notes,
      archived: e.archived,
      createdAt: e.createdAt,
      stepMode: mode,
      incrementLbs: 15,
      levelKg: levelKg,
    );
    final old = [
      ex2(1, 'Latzug', 5),
      ex2(2, 'brustpresse (maschine)', 5), // case of the user does not matter
      ex2(3, 'Bizepscurls am Kabel', 2.5),
      ex2(4, 'Bankdrücken', 2.5),
      ex2(5, 'Meine Maschine', 5), // own exercise: unchanged
      ex2(6, 'Kurzhantel-Curls', 2),
    ];
    final expected = [
      ex3(old[0], mode: 'standard'),
      ex3(old[1], mode: 'standard'),
      ex3(old[2], mode: 'levels', levelKg: 4.5),
      ex3(old[3]),
      ex3(old[4]),
      ex3(old[5]),
    ];
    const session = v2.SessionsData(id: 1, startedAt: t, endedAt: t, notes: '');
    const sessionExercise = v2.SessionExercisesData(
      id: 1,
      sessionId: 1,
      exerciseId: 3,
      position: 0,
      targetSets: 3,
      status: 'done',
    );
    const set = v2.SetEntriesData(
      id: 1,
      sessionExerciseId: 1,
      setIndex: 1,
      weightKg: 40,
      reps: 10,
      isWarmup: 0,
      completedAt: t,
    );
    const oldSettings = v2.AppSettingsData(
      id: 1,
      defaultSets: 3,
      defaultRestSec: 90,
      restTimerEnabled: 1,
      vibrationEnabled: 1,
      keepScreenOn: 1,
      autoActivateNext: 0,
      themeMode: 'system',
      backupReminderDays: 30,
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.exercises, old);
        batch.insert(oldDb.sessions, session);
        batch.insert(oldDb.sessionExercises, sessionExercise);
        batch.insert(oldDb.setEntries, set);
        batch.insert(oldDb.appSettings, oldSettings);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.exercises).get(), expected);
        final sets = await newDb.select(newDb.setEntries).get();
        expect(sets.single.weightKg, 40, reason: 'kg values stay');
        final settings = (await newDb.select(newDb.appSettings).get()).single;
        expect(settings.defaultStep, 15);
        expect(settings.defaultStepUnit, 'lbs');
        expect(settings.backupReminderDays, 30);
        expect(await newDb.select(newDb.sessions).get(), hasLength(1));
      },
    );
  });

  test('migration from v3 to v4: plans active, no training days, '
      'notification settings with defaults (1.2.0)', () async {
    const t = '2026-11-09T17:00:00.000Z';
    const oldPlans = [
      v3.PlansData(id: 1, name: 'Oberkörper', position: 0, createdAt: t),
      v3.PlansData(id: 2, name: 'Cardio', position: 1, createdAt: t),
    ];
    const oldSettings = v3.AppSettingsData(
      id: 1,
      defaultSets: 4,
      defaultRestSec: 120,
      restTimerEnabled: 1,
      vibrationEnabled: 0,
      keepScreenOn: 1,
      autoActivateNext: 0,
      themeMode: 'dark',
      lastSelectedPlanId: 2,
      lastBackupAt: '2026-11-01T08:00:00.000Z',
      backupReminderDays: 30,
      defaultStep: 15,
      defaultStepUnit: 'lbs',
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.plans, oldPlans);
        batch.insert(oldDb.appSettings, oldSettings);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.plans).get(), [
          for (final p in oldPlans)
            v4.PlansData(
              id: p.id,
              name: p.name,
              position: p.position,
              createdAt: p.createdAt,
              active: 1,
            ),
        ]);
        expect(await newDb.select(newDb.planSchedules).get(), isEmpty);
        final s = (await newDb.select(newDb.appSettings).get()).single;
        expect(
          (s.defaultSets, s.defaultRestSec, s.vibrationEnabled, s.themeMode),
          (4, 120, 0, 'dark'),
        );
        expect(
          (s.lastSelectedPlanId, s.lastBackupAt),
          (2, oldSettings.lastBackupAt),
        );
        expect((s.defaultStep, s.defaultStepUnit), (15.0, 'lbs'));
        expect(
          (s.notifyEvening, s.eveningMinute, s.notifyBefore, s.beforeMinutes),
          (1, 1200, 1, 60),
        );
        expect(
          (s.notifyRest, s.notifyOpenSession, s.notifyBackup, s.notifyStreak),
          (1, 1, 1, 1),
        );
        expect(s.checkUpdates, 1);
        expect(s.bookingUrl, contains('optioffice.eu'));
        expect((s.lastUpdateCheckAt, s.latestVersion), (null, null));
        expect(s.notificationsAsked, 0);
      },
    );
  });

  test('migration from v4 to v5: exercises keep everything, the set timer '
      'counts up (1.3.0)', () async {
    const t = '2026-11-09T17:00:00.000Z';
    const oldExercises = [
      v4.ExercisesData(
        id: 1,
        name: 'Plank',
        type: 'timed',
        category: 'core',
        incrementKg: 2.5,
        restSec: 45,
        includeInStrengthIndex: 0,
        notes: 'Ellbogen unter den Schultern',
        archived: 0,
        createdAt: t,
        stepMode: 'kg',
        incrementLbs: 15,
      ),
      v4.ExercisesData(
        id: 2,
        name: 'Beinpresse',
        type: 'weight_reps',
        incrementKg: 5,
        includeInStrengthIndex: 1,
        notes: '',
        archived: 1,
        createdAt: t,
        stepMode: 'levels',
        incrementLbs: 15,
        levelKg: 4.5,
      ),
    ];
    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.exercises, oldExercises);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.exercises).get(), [
          for (final e in oldExercises)
            v5.ExercisesData(
              id: e.id,
              name: e.name,
              type: e.type,
              category: e.category,
              incrementKg: e.incrementKg,
              restSec: e.restSec,
              includeInStrengthIndex: e.includeInStrengthIndex,
              notes: e.notes,
              archived: e.archived,
              createdAt: e.createdAt,
              stepMode: e.stepMode,
              incrementLbs: e.incrementLbs,
              levelKg: e.levelKg,
              timerCountdown: 0,
            ),
        ]);
      },
    );
  });

  test('migration from v5 to v6: sessions and settings stay, no heart rate '
      'yet (1.5.0)', () async {
    const t = '2026-11-09T17:00:00.000Z';
    const session = v5.SessionsData(
      id: 1,
      planNameSnapshot: 'Push',
      startedAt: t,
      endedAt: '2026-11-09T18:00:00.000Z',
      notes: 'gut',
    );
    const oldSettings = v5.AppSettingsData(
      id: 1,
      defaultSets: 4,
      defaultRestSec: 120,
      restTimerEnabled: 1,
      vibrationEnabled: 1,
      keepScreenOn: 1,
      autoActivateNext: 0,
      themeMode: 'dark',
      backupReminderDays: 30,
      defaultStep: 2.5,
      defaultStepUnit: 'kg',
      notifyEvening: 0,
      eveningMinute: 1140,
      notifyBefore: 1,
      beforeMinutes: 60,
      notifyRest: 1,
      notifyOpenSession: 1,
      notifyBackup: 1,
      notifyStreak: 0,
      checkUpdates: 1,
      bookingUrl: 'https://example.org',
      notificationsAsked: 1,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(oldDb.sessions, session);
        batch.insert(oldDb.appSettings, oldSettings);
      },
      validateItems: (newDb) async {
        final sessions = await newDb.select(newDb.sessions).get();
        expect(sessions.single.notes, 'gut');
        expect(await newDb.select(newDb.heartRateSamples).get(), isEmpty);
        final s = (await newDb.select(newDb.appSettings).get()).single;
        expect(
          (s.defaultSets, s.notifyStreak, s.bookingUrl),
          (4, 0, 'https://example.org'),
        );
        expect((s.hrDeviceId, s.hrDeviceName), (null, null));
      },
    );
  });

  test('migration from v6 to v7: the 1.5.0 heart rate series of finished '
      'trainings become summaries; a running one keeps its buffer', () async {
    String t(int seconds) => DateTime.utc(
      2026,
      11,
      9,
      17,
    ).add(Duration(seconds: seconds)).toIso8601String();
    await verifier.testWithDataIntegrity(
      oldVersion: 6,
      newVersion: 7,
      createOld: v6.DatabaseAtV6.new,
      createNew: v7.DatabaseAtV7.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.exercises,
            v6.ExercisesData(
              id: 1,
              name: 'Bankdrücken',
              type: 'weight_reps',
              incrementKg: 2.5,
              includeInStrengthIndex: 1,
              notes: '',
              archived: 0,
              createdAt: t(0),
              stepMode: 'kg',
              incrementLbs: 15,
              timerCountdown: 0,
            ),
          )
          ..insertAll(oldDb.sessions, [
            v6.SessionsData(id: 1, startedAt: t(0), endedAt: t(600), notes: ''),
            v6.SessionsData(id: 2, startedAt: t(3600), notes: ''),
          ])
          ..insert(
            oldDb.sessionExercises,
            v6.SessionExercisesData(
              id: 1,
              sessionId: 1,
              exerciseId: 1,
              position: 0,
              targetSets: 1,
              status: 'done',
              completedAt: t(120),
            ),
          )
          ..insert(
            oldDb.setEntries,
            v6.SetEntriesData(
              id: 1,
              sessionExerciseId: 1,
              setIndex: 1,
              weightKg: 60,
              reps: 10,
              isWarmup: 0,
              completedAt: t(120),
            ),
          )
          // 1.5.0 stored a value every 5 s.
          ..insertAll(oldDb.heartRateSamples, [
            for (var i = 0; i < 12; i++)
              v6.HeartRateSamplesData(
                id: i + 1,
                sessionId: 1,
                recordedAt: t(60 + i * 5),
                bpm: 100 + i,
              ),
            v6.HeartRateSamplesData(
              id: 100,
              sessionId: 2,
              recordedAt: t(3700),
              bpm: 90,
            ),
          ]);
      },
      validateItems: (newDb) async {
        final rest = await newDb.select(newDb.heartRateSamples).get();
        expect(rest.map((h) => h.sessionId), [2], reason: 'running one');
        final kept = (await newDb.select(newDb.sessionHeartRates).get()).single;
        expect((kept.sessionId, kept.maxBpm, kept.minBpm), (1, 111, 100));
        expect(kept.curve, ',106');
        final set = (await newDb.select(newDb.setEntries).get()).single;
        // 60–120 s: 100 … 111; the peak until 140 s.
        expect((set.hrAvg, set.hrPeak), (106, 111));
        final se = (await newDb.select(newDb.sessionExercises).get()).single;
        expect(se.hrMax, 111);
      },
    );
  });

  test('migration from v7 to v8: profile empty, exercises without heart rate '
      'options, summaries kept (1.6.0)', () async {
    const t = '2026-11-09T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 8,
      createOld: v7.DatabaseAtV7.new,
      createNew: v8.DatabaseAtV8.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.exercises,
            const v7.ExercisesData(
              id: 1,
              name: 'Plank',
              type: 'timed',
              incrementKg: 2.5,
              includeInStrengthIndex: 0,
              notes: '',
              archived: 0,
              createdAt: t,
              stepMode: 'kg',
              incrementLbs: 15,
              timerCountdown: 1,
            ),
          )
          ..insert(
            oldDb.sessions,
            const v7.SessionsData(id: 1, startedAt: t, endedAt: t, notes: ''),
          )
          ..insert(
            oldDb.sessionHeartRates,
            const v7.SessionHeartRatesData(
              sessionId: 1,
              avgBpm: 120,
              maxBpm: 160,
              minBpm: 90,
              seconds: 600,
              histogram: '120:600',
              curve: '120',
            ),
          );
      },
      validateItems: (newDb) async {
        final e = (await newDb.select(newDb.exercises).get()).single;
        expect(
          (e.timerCountdown, e.restByHeartRate, e.hrTargetMinutes),
          (1, 0, null),
        );
        final h = (await newDb.select(newDb.sessionHeartRates).get()).single;
        expect((h.avgBpm, h.histogram, h.recoveryBpm), (120, '120:600', null));
        final s = (await newDb.select(newDb.appSettings).get()).singleOrNull;
        if (s != null) {
          expect((s.hrMax, s.sex, s.hrWarnBpm), (null, null, null));
        }
      },
    );
  });

  test(
    'migration from v8 to v9: profile kept, threshold empty (1.6.1)',
    () async {
      await verifier.testWithDataIntegrity(
        oldVersion: 8,
        newVersion: 9,
        createOld: v8.DatabaseAtV8.new,
        createNew: v9.DatabaseAtV9.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.appSettings,
            const v8.AppSettingsCompanion(
              id: Value(1),
              hrMax: Value(185),
              birthYear: Value(1990),
              sex: Value('male'),
              hrWarnBpm: Value(176),
              hrPauseBpm: Value(105),
            ),
          );
        },
        validateItems: (newDb) async {
          final s = (await newDb.select(newDb.appSettings).get()).single;
          expect(
            (s.hrMax, s.birthYear, s.sex, s.hrWarnBpm, s.hrPauseBpm),
            (185, 1990, 'male', 176, 105),
          );
          // The LSHF cannot be derived from the maximum: entered anew.
          expect(s.hrThreshold, null);
        },
      );
    },
  );

  test('migration from v9 to v10: vibration off becomes 0 %, on 100 % '
      '(1.6.3)', () async {
    for (final (enabled, strength) in [(0, 0), (1, 100)]) {
      await verifier.testWithDataIntegrity(
        oldVersion: 9,
        newVersion: 10,
        createOld: v9.DatabaseAtV9.new,
        createNew: v10.DatabaseAtV10.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.appSettings,
            v9.AppSettingsCompanion(
              id: const Value(1),
              vibrationEnabled: Value(enabled),
              hrThreshold: const Value(170),
            ),
          );
        },
        validateItems: (newDb) async {
          final s = (await newDb.select(newDb.appSettings).get()).single;
          expect(
            (s.vibrationEnabled, s.vibrationStrength, s.hrThreshold),
            (enabled, strength, 170),
          );
        },
      );
    }
  });

  test('migration from v10 to v11: weights kept without scale values, '
      'standard view (1.7.0)', () async {
    const t = '2026-11-09T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 10,
      newVersion: 11,
      createOld: v10.DatabaseAtV10.new,
      createNew: v11.DatabaseAtV11.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.bodyWeightEntries,
            const v10.BodyWeightEntriesData(
              id: 1,
              date: '2026-11-09',
              weightKg: 80.5,
              createdAt: t,
            ),
          )
          ..insert(
            oldDb.appSettings,
            const v10.AppSettingsCompanion(
              id: Value(1),
              vibrationStrength: Value(60),
            ),
          );
      },
      validateItems: (newDb) async {
        final w = (await newDb.select(newDb.bodyWeightEntries).get()).single;
        expect(
          (w.weightKg, w.musclePct, w.fatPct, w.waterPct, w.boneKg),
          (80.5, null, null, null, null),
        );
        final s = (await newDb.select(newDb.appSettings).get()).single;
        expect((s.vibrationStrength, s.trainingLayout), (60, 'standard'));
      },
    );
  });

  test('migration from v11 to v12: every row stays, the robot tables start '
      'empty (2.0.0)', () async {
    const t = '2026-12-05T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 11,
      newVersion: 12,
      createOld: v11.DatabaseAtV11.new,
      createNew: v12.DatabaseAtV12.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.sessions,
            const v11.SessionsCompanion(
              id: Value(1),
              startedAt: Value(t),
              endedAt: Value('2026-12-05T18:00:00.000Z'),
              notes: Value('gut'),
            ),
          )
          ..insert(
            oldDb.bodyWeightEntries,
            const v11.BodyWeightEntriesCompanion(
              id: Value(1),
              date: Value('2026-12-05'),
              weightKg: Value(80.5),
              createdAt: Value(t),
              fatPct: Value(18.5),
            ),
          )
          ..insert(
            oldDb.appSettings,
            const v11.AppSettingsCompanion(
              id: Value(1),
              vibrationStrength: Value(60),
              trainingLayout: Value('mount'),
            ),
          );
      },
      validateItems: (newDb) async {
        final s = (await newDb.select(newDb.sessions).get()).single;
        expect(
          (s.startedAt, s.endedAt, s.notes),
          (t, '2026-12-05T18:00:00.000Z', 'gut'),
        );
        final w = (await newDb.select(newDb.bodyWeightEntries).get()).single;
        expect((w.weightKg, w.fatPct), (80.5, 18.5));
        final a = (await newDb.select(newDb.appSettings).get()).single;
        expect((a.vibrationStrength, a.trainingLayout), (60, 'mount'));
        expect(await newDb.select(newDb.robot).get(), isEmpty);
        expect(await newDb.select(newDb.robotBattles).get(), isEmpty);
      },
    );
  });

  test('migration from v12 to v13: the robot keeps its name and choices, '
      'long names have their own column (2.0.0)', () async {
    const t = '2026-12-05T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 12,
      newVersion: 13,
      createOld: v12.DatabaseAtV12.new,
      createNew: v13.DatabaseAtV13.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.robot,
            const v12.RobotCompanion(
              id: Value(1),
              name: Value('Blech'),
              builtAt: Value(t),
              named: Value(1),
              paint: Value('red'),
              unlockedModules: Value('armor_plates'),
              passiveSlots: Value('armor_plates'),
            ),
          )
          ..insert(
            oldDb.robotBattles,
            const v12.RobotBattlesCompanion(
              id: Value(1),
              foughtAt: Value(t),
              kind: Value('practice'),
              opponentName: Value('Rostlaube'),
              opponentCode: Value('BF3-x'),
              ownCode: Value('BF3-y'),
              seed: Value(7),
              outcome: Value('win'),
              rulesVersion: Value(3),
            ),
          );
      },
      validateItems: (newDb) async {
        final r = (await newDb.select(newDb.robot).get()).single;
        expect(
          (r.name, r.longName, r.named, r.paint, r.passiveSlots),
          ('Blech', null, 1, 'red', 'armor_plates'),
        );
        final b = (await newDb.select(newDb.robotBattles).get()).single;
        expect((b.opponentName, b.seed, b.outcome), ('Rostlaube', 7, 'win'));
      },
    );
  });

  test('migration from v13 to v14: the category moves to category_v2, the '
      'machines of the library become cardio (2.0.0)', () async {
    const t = '2026-12-06T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 13,
      newVersion: 14,
      createOld: v13.DatabaseAtV13.new,
      createNew: v14.DatabaseAtV14.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        v13.ExercisesCompanion exercise(int id, String name, String? c) =>
            v13.ExercisesCompanion(
              id: Value(id),
              name: Value(name),
              type: const Value('timed'),
              category: Value(c),
              includeInStrengthIndex: const Value(0),
              createdAt: const Value(t),
            );
        batch.insertAll(oldDb.exercises, [
          exercise(1, 'Laufband', 'other'),
          exercise(2, 'Rudergerät', 'other'),
          // Own exercises and other categories stay as they are.
          exercise(3, 'Joggen im Park', 'other'),
          exercise(4, 'Seilspringen', 'full_body'),
          exercise(5, 'Stepper', null),
        ]);
      },
      validateItems: (newDb) async {
        final rows = await newDb.select(newDb.exercises).get();
        // The category now lives in category_v2 …
        expect(
          {for (final e in rows) e.name: e.categoryV2},
          {
            'Laufband': 'cardio',
            'Rudergerät': 'cardio',
            'Joggen im Park': 'other',
            'Seilspringen': 'full_body',
            'Stepper': null,
          },
        );
        // … the old column is left untouched.
        expect(
          {for (final e in rows) e.name: e.category},
          {
            'Laufband': 'other',
            'Rudergerät': 'other',
            'Joggen im Park': 'other',
            'Seilspringen': 'full_body',
            'Stepper': null,
          },
        );
      },
    );
  });

  test('migration from v14 to v15: robot and battles stay, no challenger '
      'yet (2.0.0)', () async {
    const t = '2026-12-06T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 14,
      newVersion: 15,
      createOld: v14.DatabaseAtV14.new,
      createNew: v15.DatabaseAtV15.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.robot,
            const v14.RobotCompanion(
              id: Value(1),
              name: Value('Blech'),
              builtAt: Value(t),
            ),
          )
          ..insert(
            oldDb.robotBattles,
            const v14.RobotBattlesCompanion(
              id: Value(1),
              foughtAt: Value(t),
              kind: Value('nfc'),
              opponentName: Value('Rosti'),
              opponentCode: Value('BF4-x'),
              ownCode: Value('BF4-y'),
              seed: Value(3),
              outcome: Value('loss'),
              rulesVersion: Value(4),
            ),
          );
      },
      validateItems: (newDb) async {
        final r = (await newDb.select(newDb.robot).get()).single;
        expect(
          (r.name, r.challengeCode, r.challengeSessionId, r.challengeBeaten),
          ('Blech', null, null, 0),
        );
        final b = (await newDb.select(newDb.robotBattles).get()).single;
        expect((b.kind, b.challenge, b.outcome), ('nfc', 0, 'loss'));
      },
    );
  });

  test('migration from v15 to v16: the robot keeps its program and modules, '
      'no combat modules yet (2.1.0)', () async {
    const t = '2026-12-06T17:00:00.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 15,
      newVersion: 16,
      createOld: v15.DatabaseAtV15.new,
      createNew: v16.DatabaseAtV16.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.robot,
          const v15.RobotCompanion(
            id: Value(1),
            name: Value('Blech'),
            builtAt: Value(t),
            program: Value('tornado_kick,winch'),
            unlockedModules: Value('memory_expansion,armor_plates'),
          ),
        );
      },
      validateItems: (newDb) async {
        final r = (await newDb.select(newDb.robot).get()).single;
        expect(
          (r.name, r.program, r.unlockedModules, r.attackMods),
          ('Blech', 'tornado_kick,winch', 'memory_expansion,armor_plates', ''),
        );
      },
    );
  });

  test('migration from v16 to v17: the settings keep their values, the '
      'robot notifications are on (2.1.1)', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 16,
      newVersion: 17,
      createOld: v16.DatabaseAtV16.new,
      createNew: v17.DatabaseAtV17.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.appSettings,
          const v16.AppSettingsCompanion(
            id: Value(1),
            notifyStreak: Value(0),
            trainingLayout: Value('mount'),
          ),
        );
      },
      validateItems: (newDb) async {
        final s = (await newDb.select(newDb.appSettings).get()).single;
        expect(
          (s.notifyStreak, s.trainingLayout, s.notifyRobot),
          (0, 'mount', 1),
        );
      },
    );
  });

  test('combat modules are stored and read again (schema 16)', () async {
    final schema = await verifier.schemaAt(16);
    final clock = FixedClock(DateTime.utc(2026, 12, 7, 17));
    final db = AppDatabase(schema.newConnection(), libraryClock: clock);
    addTearDown(db.close);
    final robot = (await db.robotDao.get())!;
    const mods = {
      RobotRegion.legs: AttackMod.risk,
      RobotRegion.core: AttackMod.recuperation,
    };
    await db.robotDao.write(robot.copyWith(mods: mods));
    expect((await db.robotDao.get())!.mods, mods);
  });

  test('after the upgrade to 13 names up to 20 characters fit', () async {
    final schema = await verifier.schemaAt(12);
    final clock = FixedClock(DateTime.utc(2026, 12, 6, 17));
    final db = AppDatabase(schema.newConnection(), libraryClock: clock);
    addTearDown(db.close);
    final robot = (await db.robotDao.get())!;
    await db.robotDao.write(
      robot.copyWith(name: 'Blechbüchsen-Armee 2', named: true),
    );
    expect((await db.robotDao.get())!.name, 'Blechbüchsen-Armee 2');
    await db.robotDao.write(robot.copyWith(name: 'Rosti', named: true));
    expect((await db.robotDao.get())!.name, 'Rosti');
  });

  test('after the upgrade to 12 the app builds its robot once', () async {
    final schema = await verifier.schemaAt(11);
    final clock = FixedClock(DateTime.utc(2026, 12, 5, 17));
    final db = AppDatabase(schema.newConnection(), libraryClock: clock);
    addTearDown(db.close);
    final robot = await db.robotDao.get();
    expect(robot!.builtAt, DateTime.utc(2026, 12, 5, 17));
    expect(robot.name, 'Robo');
    expect(robot.program == null, isTrue);
    // Never rebuilt: a later start keeps the first day.
    await db.robotDao.ensureRow(DateTime.utc(2027));
    expect((await db.robotDao.get())!.builtAt, DateTime.utc(2026, 12, 5, 17));
  });

  test('after the upgrade the app reads the old data and can group', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO exercises (id, name, type, include_in_strength_index, '
      "created_at) VALUES (1, 'Bank', 'weight_reps', 1, "
      "'2026-11-01T10:00:00.000Z'), (2, 'Rudern', 'weight_reps', 1, "
      "'2026-11-01T10:00:00.000Z');"
      "INSERT INTO plans (id, name, position, created_at) VALUES (1, 'A', 0, "
      "'2026-11-01T10:00:00.000Z');"
      'INSERT INTO plan_exercises (id, plan_id, exercise_id, position, '
      'target_sets) VALUES (1, 1, 1, 0, 3), (2, 1, 2, 1, 3);',
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    final entries = await db.plansDao.getEntries(1);
    expect(entries.map((e) => e.planExercise.groupId), [null, null]);
    // The new tables and columns are usable right away.
    await db.customStatement(
      "INSERT INTO plan_groups (id, plan_id, kind) VALUES (1, 1, 'superset')",
    );
    await db.customStatement(
      'UPDATE plan_exercises SET group_id = 1 WHERE plan_id = 1',
    );
    expect(
      (await db.plansDao.getEntries(1)).map((e) => e.planExercise.groupId),
      [1, 1],
    );
    // Deleting the group keeps the exercises (ON DELETE SET NULL).
    await db.customStatement('PRAGMA foreign_keys = ON');
    await db.customStatement('DELETE FROM plan_groups WHERE id = 1');
    expect(
      (await db.plansDao.getEntries(1)).map((e) => e.planExercise.groupId),
      [null, null],
    );
  });
}
