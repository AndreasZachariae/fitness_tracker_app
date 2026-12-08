import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/data/notifications/challenge_service.dart';
import 'package:gymlog/data/notifications/reminder_service.dart';
import 'package:gymlog/data/repositories/robot_repository.dart';
import 'package:gymlog/data/repositories/session_repository.dart';
import 'package:gymlog/data/repositories/settings_repository.dart';
import 'package:gymlog/data/repositories/stats_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/reminders.dart';
import 'package:gymlog/domain/robot/robot_code.dart';

import '../../helpers/fake_device.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late FakeNotifications notifications;
  late ChallengeService service;
  late RobotRepository robot;
  final clock = FixedClock(testNow);

  setUp(() {
    db = newTestDatabase();
    notifications = FakeNotifications();
    robot = RobotRepository(db, clock);
    service = ChallengeService(
      StatsRepository(db),
      robot,
      notifications,
      clock,
      SettingsRepository(db),
    );
  });
  tearDown(() => db.close());

  Future<int> train() async {
    final r = Repos(db);
    final legs = await addExercise(
      r,
      'Kniebeuge',
      ExerciseType.weightReps,
      ExerciseCategory.legs,
    );
    final sessions = SessionRepository(
      db,
      FixedClock(testNow.subtract(const Duration(hours: 2))),
    );
    final id = await sessions.start(
      exercises: [SessionExerciseDraft(exerciseId: legs, targetSets: 3)],
    );
    final d = await sessions.getDetails(id);
    for (var i = 0; i < 3; i++) {
      await sessions.addSet(d[0].sessionExercise.id, weightKg: 60, reps: 8);
    }
    await sessions.finishSession(id);
    return id;
  }

  test('after a training: a challenger with the same stages, stored and '
      'announced', () async {
    final id = await train();
    final challenger = (await service.afterTraining(id))!;
    final state = await robot.get();
    expect(state.challengeSessionId, id);
    expect(state.challengeFought, isFalse);
    expect(decodeRobot(state.challengeCode!).robot, challenger);
    // A quarter of battery: every own strength at most 1, untrained ones 0
    // (eleventh phone test) – the challenger gets the same values.
    expect(challenger.strengths.values.every((v) => v <= 1), isTrue);
    expect(challenger.strengths.values, contains(1));
    final shown = notifications.shown.single;
    expect(shown.id, ReminderIds.challenge);
    expect(shown.payload, NotificationPayloads.challenge);
    expect(shown.body, contains(challenger.name));

    // The same training twice: nothing new.
    expect(await service.afterTraining(id), isNull);
    expect(notifications.shown, hasLength(1));

    // Fought once (whatever the outcome): grey until the next training.
    await robot.challengeFought(state.challengeCode!);
    expect((await robot.get()).challengeFought, isTrue);
    await robot.challengeFought('BF5-other');
    expect((await robot.get()).challengeFought, isTrue);
  });

  test(
    'robot notifications off (2.1.1): the challenger comes, silently',
    () async {
      await SettingsRepository(db)
          .update((s) => s.copyWith(notifyRobot: false));
      final id = await train();
      expect(await service.afterTraining(id), isNotNull);
      expect((await robot.get()).challengeSessionId, id);
      expect(notifications.shown, isEmpty);
    },
  );
}
