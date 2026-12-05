import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/actions.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// Robot tab, stage 4: name, battle program, modules, paint (2.0.0).
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await pumpApp(tester, db: db);
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
  }

  final list = find.byKey(const ValueKey('robot-list'));
  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.dragUntilVisible(f, list, const Offset(0, -250));
    await tester.pumpAndSettle();
  }

  /// Picks [code] in the open action sheet (scrolls to it).
  Future<void> pick(WidgetTester tester, String code) async {
    final item = find.byKey(ValueKey('robot-pick-$code'));
    await tester.scrollUntilVisible(
      item,
      150,
      scrollable: find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(item);
    await settle(tester);
  }

  Future<RobotState> stored(WidgetTester tester) async =>
      (await dbWork<RobotState?>(tester, () => db.robotDao.get()))!;

  testWidgets('the robot asks for a name once', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('robot-name-prompt')), findsOneWidget);
    await tester.tap(find.text(S.robotNameButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Viel zu lang ist das');
    await tester.tap(find.widgetWithText(TextButton, S.save));
    await settle(tester);
    expect(find.text(S.robotNameTooLong), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Blech');
    await tester.tap(find.widgetWithText(TextButton, S.save));
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Blech'), findsOneWidget);
    expect(find.byKey(const ValueKey('robot-name-prompt')), findsNothing);
    expect((await stored(tester)).named, isTrue);

    // Rename later with the pencil.
    await tester.tap(find.byTooltip(S.robotRename));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rosti');
    await tester.tap(find.widgetWithText(TextButton, S.save));
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Rosti'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('battle program: pick an action, back to the default', (
    tester,
  ) async {
    await open(tester);
    final first = find.byKey(const ValueKey('robot-slot-0'));
    await scrollTo(tester, first);
    // No training yet: every strength 1, the default goes by region order.
    expect(find.text('1. Hydraulikpresse'), findsOneWidget);
    expect(find.text(S.robotProgramDefault), findsOneWidget);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.text(S.robotChooseAction(1)), findsOneWidget);
    // No module unlocked: only the six attacks and "wait".
    expect(find.byKey(const ValueKey('robot-pick-jammer')), findsNothing);
    await pick(tester, 'sixpack_battery');
    expect(find.text('1. Sixpack-Akku'), findsOneWidget);
    expect((await stored(tester)).program, [
      RobotAction.sixpackBattery,
      RobotAction.winch,
      RobotAction.tornadoKick,
      RobotAction.shoulderCannon,
      RobotAction.rocketFist,
    ]);

    // The same action twice in a row overheats.
    await tester.tap(find.byKey(const ValueKey('robot-slot-1')));
    await tester.pumpAndSettle();
    await pick(tester, 'sixpack_battery');
    expect(find.textContaining(S.robotOverheated(1)), findsNothing); // min. 1

    await tester.ensureVisible(find.text(S.robotProgramReset));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotProgramReset));
    await settle(tester);
    expect((await stored(tester)).program, isNull);
    expect(find.text('1. Hydraulikpresse'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('modules: unlock with the start points and put into a slot', (
    tester,
  ) async {
    await open(tester);
    await scrollTo(tester, find.byKey(const ValueKey('robot-points')));
    expect(find.text(S.robotPointsFree(4)), findsOneWidget);
    expect(find.text(S.robotSlotFree(1)), findsOneWidget);

    final unlock = find.byKey(const ValueKey('robot-unlock-armor_plates'));
    await scrollTo(tester, unlock);
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(find.text(S.robotUnlockTitle('Panzerplatten')), findsOneWidget);
    await tester.tap(find.text(S.robotUnlockConfirm).last);
    await settle(tester);
    expect((await stored(tester)).unlockedModules, [RobotModule.armorPlates]);

    // 2 points left: a module for 3 stays locked.
    final next = find.byKey(const ValueKey('robot-unlock-emergency_reserve'));
    await scrollTo(tester, next);
    expect(tester.widget<OutlinedButton>(next).onPressed, isNull);

    final equip = find.byKey(const ValueKey('robot-equip-armor_plates'));
    await scrollTo(tester, equip);
    await tester.tap(equip);
    await settle(tester);
    expect((await stored(tester)).passiveSlots, [RobotModule.armorPlates]);
    await tester.drag(list, const Offset(0, 400));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const ValueKey('robot-points')));
    expect(find.text(S.robotPointsFree(2)), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Panzerplatten'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('paint jobs: locked until enough trainings', (tester) async {
    await open(tester);
    final blue = find.byKey(const ValueKey('robot-paint-blue'));
    await scrollTo(tester, blue);
    expect(tester.widget<ChoiceChip>(blue).onSelected, isNull);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('robot-paint-steel')))
          .selected,
      isTrue,
    );
    await disposeApp(tester, db);
  });
}
