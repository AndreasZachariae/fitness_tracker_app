import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/repositories/session_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/features/robot/robot_icon.dart';
import 'package:gymlog/features/robot/sprites/pixel_grid.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';
import 'package:gymlog/features/robot/stat_icons.dart';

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
    expect(find.byKey(const ValueKey('robot-sprite')), findsOneWidget);
    // No speech bubble any more (wish of the human).
    expect(find.byKey(const ValueKey('robot-speech')), findsNothing);
    // Antenna included as tall as the other symbols (24 dp box).
    final icon = tester.getRect(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
    );
    expect(icon.height, 24);
    final face = tester.getRect(
      find.descendant(
        of: find.descendant(of: bar, matching: find.byType(RobotIcon)),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(face.top, greaterThanOrEqualTo(icon.top));
    expect(face.bottom, lessThanOrEqualTo(icon.bottom));
    expect(face.height, greaterThanOrEqualTo(18));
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

    // Everything on one screen: nothing to scroll.
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('robot-list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, 0);

    // The values above the robot: one training this week, one week of
    // streak, no record, no cardio.
    Finder value(String key, String text) => find.descendant(
      of: find.byKey(ValueKey('value-$key')),
      matching: find.text(text),
    );
    // The first week of training: a quarter of the battery, which costs
    // 2 hit points and 20 % (2.1.1: always by the charge).
    expect(value('hp', '4/8'), findsOneWidget);
    expect(value('battery', S.batteryQuarters(1)), findsOneWidget);
    expect(value('precision', '56 %'), findsOneWidget);
    expect(value('luck', '5 %'), findsOneWidget);
    // Start chance: 50 % without any advantage.
    expect(value('initiative', '50 %'), findsOneWidget);

    // Below: program tiles, two empty slots, "Kämpfen" and "Upgrades" with
    // the free skill points.
    expect(find.byKey(const ValueKey('program-tile-4')), findsOneWidget);
    expect(find.text(S.robotSlotEmpty), findsNWidgets(2));
    expect(find.byKey(const ValueKey('robot-fight')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('robot-points')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );

    Finder label(String code) => find.byKey(ValueKey('robot-label-$code'));
    // The pixel robot and a label per region. A quarter of battery allows
    // strength 1: the other three pips of every region are crossed out.
    expect(find.byKey(const ValueKey('robot-sprite')), findsOneWidget);
    expect(
      find.descendant(
        of: label('legs'),
        matching: find.byKey(const ValueKey('pip-blocked-1')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('pip-blocked-2')), findsNWidgets(6));
    expect(find.byKey(const ValueKey('pip-blocked-3')), findsNothing);
    // Crossed swords on "Kämpfen".
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('robot-fight')),
        matching: find.byType(SwordsIcon),
      ),
      findsOneWidget,
    );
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
        '${S.robotRegionLabel('Beine', 75)}, ${S.robotStrength(1)}, '
        '${S.robotStrengthCap(1)}',
      ),
      findsOneWidget,
    );

    // Tapping a value explains it, short and line by line with symbols
    // (twelfth phone test).
    await tester.tap(find.byKey(const ValueKey('value-precision')));
    await tester.pumpAndSettle();
    expect(find.text(S.infoPrecision), findsOneWidget);
    expect(find.text(S.infoBase('75 %')), findsOneWidget);
    expect(find.text(S.infoPart('+1 %', S.infoStreakWeeks(1))), findsOneWidget);
    expect(find.text(S.infoPrecisionRule), findsOneWidget);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('value-hp')));
    await tester.pumpAndSettle();
    expect(find.text(S.infoHitPointsRule), findsOneWidget);
    expect(find.text(S.infoBase('5')), findsOneWidget);
    expect(find.text(S.infoPart('+1', S.infoTrainings(1))), findsOneWidget);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    // The battery: one row per charge with its effects, the current marked.
    await tester.tap(find.byKey(const ValueKey('value-battery')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('battery-table')), findsOneWidget);
    for (var level = 0; level <= 4; level++) {
      expect(find.byKey(ValueKey('battery-row-$level')), findsOneWidget);
    }
    expect(find.text(S.infoBatteryLevel(0)), findsOneWidget);
    expect(find.text(S.infoNoPenalty), findsNWidgets(2)); // full and ¾
    expect(find.text(S.infoBatteryCharge), findsOneWidget);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();

    // Tapping a label explains the attack: damage in bold, where it comes
    // from line by line; the hint about uncategorized exercises.
    await tester.tap(label('legs'));
    await tester.pumpAndSettle();
    expect(
      find.text(S.robotRegionSheetTitle('Beine', 'Tornado-Kick')),
      findsOneWidget,
    );
    // All attacks alike: damage = strength (thirteenth phone test).
    expect(find.textContaining('Schaden 1', findRichText: true), findsWidgets);
    expect(find.text(S.infoRegionShare('Beine', 75)), findsOneWidget);
    expect(find.text(S.infoRegionRank(1, 3)), findsOneWidget);
    // Legs would give 3, a quarter of battery allows 1.
    expect(find.text(S.infoRegionCap(1, 1)), findsOneWidget);
    expect(find.text(S.infoRegionDamage(1, 1)), findsOneWidget);
    expect(find.text(S.infoRegionRanks), findsOneWidget);
    expect(find.text(S.robotUncategorized(1)), findsOneWidget);
    await tester.ensureVisible(find.text(S.robotToExercises));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotToExercises));
    await settle(tester);
    expect(find.text('Ohne'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('fits on a small phone', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
    expect(tester.takeException(), isNull);
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('robot-list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, 0);
    await disposeApp(tester, db);
  });
}
