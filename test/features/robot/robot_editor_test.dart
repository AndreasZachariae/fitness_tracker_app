import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/features/robot/robot_icons.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// The robot's own pages (2.0.0): battle program, upgrades, module slots,
/// name and paint.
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
    await tester.ensureVisible(item);
    await tester.pumpAndSettle();
    await tester.tap(item);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await settle(tester);
  }

  Future<RobotState> stored(WidgetTester tester) async =>
      (await dbWork<RobotState?>(tester, () => db.robotDao.get()))!;

  testWidgets('wrench: name and paint job', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('robot-customize')));
    await settle(tester);
    expect(find.text(S.robotCustomize), findsOneWidget);
    final name = find.byKey(const ValueKey('customize-name'));
    await tester.enterText(name, '   ');
    await tester.tap(find.byKey(const ValueKey('customize-save')));
    await settle(tester);
    expect(find.text(S.robotNameInvalid), findsOneWidget);
    // At most 20 characters can be typed.
    await tester.enterText(name, 'Blechbüchsenarmee Nr. 2');
    expect(
      tester.widget<TextField>(name).controller!.text,
      'Blechbüchsenarmee Nr',
    );
    await tester.enterText(name, 'Blech');
    await tester.tap(find.byKey(const ValueKey('customize-save')));
    await settle(tester);
    expect(find.text(S.robotNameInvalid), findsNothing);
    expect((await stored(tester)).name, 'Blech');
    expect((await stored(tester)).named, isTrue);

    // Paint jobs unlock with trainings.
    final blue = find.byKey(const ValueKey('robot-paint-blue'));
    expect(tester.widget<ChoiceChip>(blue).onSelected, isNull);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('robot-paint-steel')))
          .selected,
      isTrue,
    );
    await back(tester);
    expect(find.widgetWithText(AppBar, 'Blech'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('battle program: tiles on the tab, its own page; combat '
      'modules in the slots, hotswap by the orange button', (tester) async {
    await open(tester);
    // No training yet: every attack 1, in body order.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('program-tile-0')),
        matching: find.byIcon(actionIcon(RobotAction.hydraulicPress)),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('robot-program')));
    await settle(tester);
    expect(find.text('1. Hydraulikpresse'), findsOneWidget);
    expect(find.text(S.robotProgramDefault), findsOneWidget);
    expect(find.text(S.robotHotswaps(0, 1)), findsOneWidget);
    // The attack itself opens nothing (twelfth phone test).
    await tester.tap(find.text('1. Hydraulikpresse'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    // A combat module into the slot of the first attack.
    await tester.tap(find.byKey(const ValueKey('robot-mod-0')));
    await tester.pumpAndSettle();
    expect(find.text(S.robotChooseMod('Hydraulikpresse')), findsOneWidget);
    // Six standard modules, none of the shop.
    expect(find.byKey(const ValueKey('robot-pick-mod-sparks')), findsNothing);
    await pick(tester, 'mod-risk');
    expect((await stored(tester)).mods, {RobotRegion.chest: AttackMod.risk});
    expect(find.text(S.robotDamage(2)), findsOneWidget); // 1 + risk
    // Each module once: elsewhere it shows where it sits.
    await tester.tap(find.byKey(const ValueKey('robot-mod-1')));
    await tester.pumpAndSettle();
    expect(find.text(S.robotModUsedAt(1)), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    // Hotswap without active modules: the hint to the upgrades.
    await tester.tap(find.byKey(const ValueKey('robot-hotswap-0')));
    await tester.pumpAndSettle();
    expect(find.text(S.robotNoActiveModules), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('program-reset')));
    await settle(tester);
    expect((await stored(tester)).program, isNull);
    expect((await stored(tester)).mods, isEmpty);
    await back(tester);
    expect(find.byKey(const ValueKey('robot-program')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('upgrades: unlock with the start points; slots take them', (
    tester,
  ) async {
    await open(tester);
    // An empty slot leads to the upgrades while nothing is unlocked.
    await tester.tap(find.byKey(const ValueKey('robot-slot-card-0')));
    await tester.pumpAndSettle();
    expect(find.text(S.robotNoPassive), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('slot-upgrades')));
    await settle(tester);
    expect(find.text(S.robotPointsFree(4)), findsOneWidget);
    // Passive or active as a tag, not in the title.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('robot-kind-armor_plates')),
        matching: find.text(S.robotPassive),
      ),
      findsOneWidget,
    );
    expect(find.text('Panzerplatten'), findsOneWidget);

    final unlock = find.byKey(const ValueKey('robot-unlock-armor_plates'));
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(find.text(S.robotUnlockTitle('Panzerplatten')), findsOneWidget);
    await tester.tap(find.text(S.robotUnlockConfirm).last);
    await settle(tester);
    expect((await stored(tester)).unlockedModules, [RobotModule.armorPlates]);
    expect(
      find.byKey(const ValueKey('robot-owned-armor_plates')),
      findsOneWidget,
    );
    expect(find.text(S.robotPointsFree(2)), findsOneWidget);
    // 2 points left: a module for 3 stays locked.
    final next = find.byKey(const ValueKey('robot-unlock-emergency_reserve'));
    await tester.scrollUntilVisible(next, 200);
    expect(tester.widget<OutlinedButton>(next).onPressed, isNull);
    await back(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('robot-points')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    // Into the second slot: it goes into the first free one.
    await tester.tap(find.byKey(const ValueKey('robot-slot-card-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('slot-pick-armor_plates')));
    await settle(tester);
    expect((await stored(tester)).passiveSlots, [RobotModule.armorPlates]);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('robot-slot-card-0')),
        matching: find.text('Panzerplatten'),
      ),
      findsOneWidget,
    );
    expect(find.text(S.robotSlotEmpty), findsOneWidget);

    // Emptying it again.
    await tester.tap(find.byKey(const ValueKey('robot-slot-card-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('slot-clear')));
    await settle(tester);
    expect((await stored(tester)).passiveSlots, isEmpty);
    expect(find.text(S.robotSlotEmpty), findsNWidgets(2));
    await disposeApp(tester, db);
  });

  testWidgets(
    'module rack: one more slot per purchase; the current module is marked',
    (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const ValueKey('robot-upgrades')));
      await settle(tester);
      final unlock = find.byKey(const ValueKey('robot-unlock-module_rack'));
      await tester.scrollUntilVisible(unlock, 200);
      await tester.tap(unlock);
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.robotUnlockConfirm).last);
      await settle(tester);
      await back(tester);
      // Bought once: a third slot at once, nothing to put in.
      expect(find.byKey(const ValueKey('robot-slot-card-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('robot-slot-card-3')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('robot-slot-card-0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('slot-pick-module_rack')), findsNothing);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await settle(tester);
      expect((await stored(tester)).unlockedModules, [RobotModule.moduleRack]);

      // The module picker marks the module of the slot.
      await tester.tap(find.byKey(const ValueKey('robot-program')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('robot-mod-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('robot-pick-mod-pull')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('robot-mod-0')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('robot-pick-mod-pull')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      // Taking it out again.
      await tester.tap(find.byKey(const ValueKey('robot-mod-remove')));
      await settle(tester);
      expect((await stored(tester)).mods, isEmpty);
      await disposeApp(tester, db);
    },
  );

  testWidgets('hotswap puts an active module in place of an attack and '
      'frees its combat module; the shop sells combat modules', (tester) async {
    await open(tester);
    await dbWork(tester, () async {
      final r = (await db.robotDao.get())!;
      await db.robotDao.write(
        r.copyWith(
          unlockedModules: const [RobotModule.repairDrone],
          mods: const {RobotRegion.chest: AttackMod.pull},
        ),
      );
    });
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('robot-program')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('robot-hotswap-0')));
    await tester.pumpAndSettle();
    expect(find.text(S.robotHotswapTitle(1)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('robot-pick-repair_drone')));
    await settle(tester);
    final state = await stored(tester);
    expect(state.program!.first, RobotAction.repairDrone);
    expect(state.program, isNot(contains(RobotAction.hydraulicPress)));
    expect(state.mods, isEmpty, reason: 'the Hydraulikpresse lost its module');
    expect(find.text(S.robotHotswaps(1, 1)), findsOneWidget);
    // The module has no slot for a combat module.
    expect(find.byKey(const ValueKey('robot-mod-0')), findsNothing);
    // The attack comes back the same way.
    await tester.tap(find.byKey(const ValueKey('robot-hotswap-0')));
    await tester.pumpAndSettle();
    expect(find.text(S.robotHotswapBack('Hydraulikpresse')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('robot-pick-hydraulic_press')));
    await settle(tester);
    expect((await stored(tester)).program!.first, RobotAction.hydraulicPress);
    await back(tester);

    // Shop: the six standard modules and the ones to buy.
    await tester.tap(find.byKey(const ValueKey('robot-upgrades')));
    await settle(tester);
    final standard = find.byKey(const ValueKey('robot-mod-card-risk'));
    await tester.scrollUntilVisible(standard, 200);
    expect(find.text(S.upgradesStandard), findsWidgets);
    final buy = find.byKey(const ValueKey('robot-unlock-sparks'));
    await tester.scrollUntilVisible(buy, 200);
    await tester.ensureVisible(buy);
    await tester.pumpAndSettle();
    await tester.tap(buy);
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotUnlockConfirm).last);
    await settle(tester);
    expect(
      (await stored(tester)).unlockedModules,
      contains(RobotModule.sparks),
    );
    await disposeApp(tester, db);
  });
}
