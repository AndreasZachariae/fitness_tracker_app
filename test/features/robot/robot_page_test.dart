import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/repositories/session_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/robot_icon.dart';
import 'package:gymlog/features/robot/sprites/pixel_grid.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// Tab "Roboter" (2.0.0, stage 1: the place in the navigation).
void main() {
  test('the tab symbol is the face of the robot: antenna and ears', () {
    final head = robotHead();
    expect(head, hasLength(27));
    for (final row in head) {
      expect(row, hasLength(40));
    }
    expect(head.join(), contains(Px.screen));
    expect(head.join(), contains(Px.glow));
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
    expect(find.byKey(const ValueKey('robot-speech')), findsOneWidget);
    // Selected: the face in colour, otherwise grey.
    final icons = tester.widgetList<RobotIcon>(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
    );
    expect(icons.single.selected, isTrue);
    expect(
      find.descendant(
        of: find.byWidget(icons.single),
        matching: find.byType(ColorFiltered),
      ),
      findsNothing,
    );
    await tester.tap(
      find.descendant(of: bar, matching: find.text(S.tabTraining)),
    );
    await settle(tester);
    final grey = tester.widget<RobotIcon>(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
    );
    expect(grey.selected, isFalse);
    expect(
      find.descendant(
        of: find.byWidget(grey),
        matching: find.byType(ColorFiltered),
      ),
      findsOneWidget,
    );
    await disposeApp(tester, db);
  });

  testWidgets('the robot with its regions, battery and values', (tester) async {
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

    // Speech bubble, the pixel robot and a label per region.
    expect(find.byKey(const ValueKey('robot-speech')), findsOneWidget);
    expect(find.byKey(const ValueKey('robot-sprite')), findsOneWidget);
    Finder label(String code) => find.byKey(ValueKey('robot-label-$code'));
    expect(
      find.descendant(of: label('legs'), matching: find.text('75 %')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: label('arms'), matching: find.text('25 %')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: label('chest'), matching: find.text('0 %')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        '${S.robotRegionLabel('Beine', 75)}, ${S.robotStrength(4)}',
      ),
      findsOneWidget,
    );

    // Tapping a label explains the attack of the region.
    await tester.tap(label('legs'));
    await tester.pumpAndSettle();
    expect(
      find.text(S.robotRegionSheetTitle('Beine', 'Tornado-Kick')),
      findsOneWidget,
    );
    expect(find.text('Schaden 5'), findsOneWidget);
    expect(find.text(S.robotRegionSheetBody(75, 4)), findsOneWidget);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();

    expect(find.text(S.robotBatteryState(Battery.full)), findsOneWidget);
    expect(find.text('${S.robotStreak}: 1 Woche in Folge'), findsOneWidget);
    expect(find.text(S.robotUncategorized(1)), findsOneWidget);
    await tester.dragUntilVisible(
      find.text(S.robotSkillPoints),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('73 %'), findsOneWidget);
    expect(find.text('10'), findsOneWidget); // hit points
    expect(find.text('5 %'), findsOneWidget); // luck
    expect(find.text('4'), findsOneWidget); // start skill points

    // Back to the top, where the hint is.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(S.robotToExercises));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotToExercises));
    await settle(tester);
    expect(find.text('Ohne'), findsOneWidget);
    await disposeApp(tester, db);
  });
}
