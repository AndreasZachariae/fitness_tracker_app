import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/repositories/session_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/robot_icon.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// Tab "Roboter" (2.0.0, stage 1: the place in the navigation).
void main() {
  test('the pixel icon is a square raster of # and .', () {
    for (final pixels in [RobotIcon.filledPixels, RobotIcon.outlinePixels]) {
      expect(pixels, hasLength(12));
      for (final row in pixels) {
        expect(row, hasLength(12));
        expect(row, matches(RegExp(r'^[#.]+$')));
      }
      // Symmetric like the robot.
      for (final row in pixels) {
        expect(row.split('').reversed.join(), row);
      }
    }
  });

  testWidgets('second tab is the robot with its pixel icon', (tester) async {
    final db = await pumpApp(tester);
    final bar = find.byType(NavigationBar);
    final destinations = tester
        .widget<NavigationBar>(bar)
        .destinations
        .cast<NavigationDestination>();
    expect(destinations.elementAt(1).label, S.tabRobot);
    expect(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: bar, matching: find.text(S.tabRobot)));
    await settle(tester);
    expect(find.text(S.robotFirstTraining), findsOneWidget);
    // Selected: the filled head in the bar.
    final icons = tester.widgetList<RobotIcon>(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
    );
    expect(icons.single.filled, isTrue);
    await disposeApp(tester, db);
  });

  testWidgets('stage 2: the values of the last 7 days as a list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final db = newTestDatabase();
    final r = Repos(db);
    await dbWork(tester, () async {
      final squat = await addExercise(
        r,
        'Kniebeuge',
        ExerciseType.weightReps,
        ExerciseCategory.legs,
      );
      final curl = await addExercise(
        r,
        'Curl',
        ExerciseType.weightReps,
        ExerciseCategory.arms,
      );
      final odd = await addExercise(r, 'Ohne');
      final clock = FixedClock(testNow.subtract(const Duration(days: 1)));
      final repo = SessionRepository(db, clock);
      final id = await repo.start(
        exercises: [
          SessionExerciseDraft(exerciseId: squat, targetSets: 3),
          SessionExerciseDraft(exerciseId: curl, targetSets: 1),
          SessionExerciseDraft(exerciseId: odd, targetSets: 1),
        ],
      );
      final d = await repo.getDetails(id);
      for (final (i, n) in [3, 1, 1].indexed) {
        for (var k = 0; k < n; k++) {
          clock.advance(const Duration(minutes: 3));
          await repo.addSet(d[i].sessionExercise.id, weightKg: 50, reps: 10);
        }
      }
      clock.advance(const Duration(minutes: 30));
      await repo.finishSession(id);
    });
    await pumpApp(tester, db: db);
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);

    expect(find.text(S.robotPreview), findsOneWidget);
    expect(find.text(S.robotUncategorized(1)), findsOneWidget);
    expect(find.text('Beine 75 %'), findsOneWidget);
    expect(find.text('Arme 25 %'), findsOneWidget);
    expect(find.text('Brust 0 %'), findsOneWidget);
    // Streak of 1 week: stage capped at 1 everywhere.
    expect(find.text('Tornado-Kick · Stufe 1'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('robot-region-legs')),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == S.robotStrength(4),
        ),
      ),
      findsOneWidget,
    );

    await tester.dragUntilVisible(
      find.text(S.robotSkillPoints),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text(S.robotBatteryState(Battery.full)), findsOneWidget);
    expect(find.text('1 Woche in Folge'), findsOneWidget);
    expect(find.text('67,5 %'), findsOneWidget);
    expect(find.text('10'), findsOneWidget); // hit points
    expect(find.text('5 %'), findsOneWidget); // luck
    expect(find.text('2'), findsOneWidget); // start skill points

    // Back to the top, where the hint is.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotToExercises));
    await settle(tester);
    expect(find.text('Ohne'), findsOneWidget);
    await disposeApp(tester, db);
  });
}
