// Renders the robot tab with demo data to build/robot/page_*.png, to check
// the layout without a phone (2.0.0):
//
//   flutter test tool/robot/render_page_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/data/demo/demo_data.dart';
import 'package:gymlog/data/repositories/maintenance_repository.dart';
import 'package:gymlog/data/repositories/robot_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/robot_code.dart';

import '../../test/helpers/pump_app.dart';
import '../../test/helpers/seed.dart';
import '../../test/helpers/test_db.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File(file.startsWith('/') ? file : 'assets/fonts/$file')
        .readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont(Fonts.ui, [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'Barlow-$w.ttf',
    ]);
    // The real symbols instead of boxes, to compare the tab symbols.
    await _loadFont('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT'] ?? '/home/flutter/sdks/flutter'}'
          '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    await _loadFont(Fonts.numbers, [
      for (final w in ['Medium', 'SemiBold', 'Bold'])
        'BarlowSemiCondensed-$w.ttf',
    ]);
  });

  // Phones: (physical size, density). The tab must fit without scrolling.
  const phones = {
    'pixel': (Size(1080, 2340), 2.75),
    'tall': (Size(1080, 2400), 2.625),
    'big': (Size(1440, 3120), 3.5),
    'small': (Size(720, 1520), 2.0),
  };
  for (final dark in [false, true]) {
    for (final MapEntry(key: phone, value: (size, ratio)) in phones.entries) {
      if (dark && phone != 'pixel') continue;
      testWidgets('robot tab $phone ${dark ? 'dark' : 'light'}', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = ratio;
        tester.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final db = newTestDatabase();
        await tester.runAsync(
          () =>
              MaintenanceRepository(db)
                  .replaceAll(generateDemoData(now: testNow)),
        );
        await pumpApp(tester, db: db);
        await settle(tester);
        await tester.tap(find.text(S.tabRobot));
        await settle(tester);
        final scroll = tester.state<ScrollableState>(
          find.descendant(
            of: find.byKey(const ValueKey('robot-list')),
            matching: find.byType(Scrollable),
          ),
        );
        // ignore: avoid_print
        print('$phone: scroll extent ${scroll.position.maxScrollExtent}');
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final image = await tester.runAsync(
          () => boundary.toImage(pixelRatio: 1),
        );
        final bytes = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.png),
        );
        File('build/robot/page_${phone}_${dark ? 'dark' : 'light'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
        if (phone == 'pixel') {
          // The navigation bar in device pixels: is the robot as big as the
          // other symbols?
          final bar = tester.renderObject<RenderBox>(
            find.byType(NavigationBar),
          );
          final barImage = await tester.runAsync(
            () => boundary.toImage(pixelRatio: ratio),
          );
          final top = (bar.localToGlobal(Offset.zero).dy * ratio).round();
          final recorder = ui.PictureRecorder();
          final h = (bar.size.height * ratio).round();
          final w = size.width.round();
          Canvas(recorder).drawImageRect(
            barImage!,
            Rect.fromLTWH(0, top.toDouble(), w.toDouble(), h.toDouble()),
            Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
            Paint(),
          );
          final crop = await tester.runAsync(
            () => recorder.endRecording().toImage(w, h),
          );
          final cropBytes = await tester.runAsync(
            () => crop!.toByteData(format: ui.ImageByteFormat.png),
          );
          File('build/robot/navbar_${dark ? 'dark' : 'light'}.png')
              .writeAsBytesSync(cropBytes!.buffer.asUint8List());
        }
        if (phone == 'pixel' && !dark) {
          Future<void> shot(String name) async {
            final b = tester.renderObject<RenderRepaintBoundary>(
              find.byType(RepaintBoundary).first,
            );
            final img = await tester.runAsync(() => b.toImage(pixelRatio: 1));
            final data = await tester.runAsync(
              () => img!.toByteData(format: ui.ImageByteFormat.png),
            );
            File('build/robot/$name.png')
                .writeAsBytesSync(data!.buffer.asUint8List());
          }

          for (final (key, name) in [
            ('value-battery', 'sheet_battery'),
            ('value-precision', 'sheet_precision'),
            ('value-hp', 'sheet_hp'),
            ('robot-label-legs', 'sheet_legs'),
            ('robot-label-back', 'sheet_back'),
            ('robot-label-arms', 'sheet_arms'),
            ('robot-slot-card-0', 'sheet_slot'),
          ]) {
            await tester.tap(find.byKey(ValueKey(key)));
            await tester.pumpAndSettle();
            await shot(name);
            await tester.tapAt(const Offset(200, 60));
            await tester.pumpAndSettle();
          }
          for (final (key, name) in [
            ('robot-upgrades', 'upgrades'),
            ('robot-customize', 'customize'),
            ('robot-program', 'program'),
          ]) {
            await tester.tap(find.byKey(ValueKey(key)));
            await tester.pumpAndSettle();
            await shot(name);
            if (key == 'robot-upgrades') {
              await tester.tap(
                find.byKey(const ValueKey('upgrades-tab-combat')),
              );
              await tester.pumpAndSettle();
              await shot('upgrades_combat');
            }
            await tester.tap(find.byType(BackButton));
            await tester.pumpAndSettle();
          }
        }
        await disposeApp(tester, db);
      });
    }
  }
  testWidgets('robot tab on the battery', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final db = newTestDatabase();
    await tester.runAsync(
      () =>
          MaintenanceRepository(db).replaceAll(generateDemoData(now: testNow)),
    );
    // Two weeks and a day after the last demo training.
    await pumpApp(
      tester,
      db: db,
      clock: FixedClock(testNow.add(const Duration(days: 15))),
    );
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.png),
    );
    File('build/robot/page_drained.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    await disposeApp(tester, db);
  });

  testWidgets('robot tab with the module rack', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final db = newTestDatabase();
    await tester.runAsync(() async {
      await MaintenanceRepository(db)
          .replaceAll(generateDemoData(now: testNow));
      await db.robotDao.ensureRow(testNow.toUtc());
      final r = (await db.robotDao.get())!;
      await db.robotDao.write(
        r.copyWith(
          unlockedModules: const [
            RobotModule.moduleRack,
            RobotModule.armorPlates,
            RobotModule.repairDrone,
          ],
          passiveSlots: const [
            RobotModule.armorPlates,
            RobotModule.repairDrone,
          ],
        ),
      );
    });
    await pumpApp(tester, db: db);
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.png),
    );
    File('build/robot/page_rack.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    await disposeApp(tester, db);
  });

  // "Kämpfen", "Gegen Freunde", the practice sheet and the preview of an
  // opponent (eleventh phone test): one screen each, without scrolling.
  for (final MapEntry(key: phone, value: (size, ratio)) in phones.entries) {
    testWidgets('fight pages $phone', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      addTearDown(tester.view.reset);
      final db = newTestDatabase();
      await tester.runAsync(
        () =>
            MaintenanceRepository(db)
                .replaceAll(generateDemoData(now: testNow)),
      );
      await pumpApp(tester, db: db);
      await settle(tester);
      await tester.tap(find.text(S.tabRobot));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('robot-fight')));
      await settle(tester);
      Future<void> shot(String name) async {
        final b = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final img = await tester.runAsync(() => b.toImage(pixelRatio: 1));
        final data = await tester.runAsync(
          () => img!.toByteData(format: ui.ImageByteFormat.png),
        );
        File('build/robot/${name}_$phone.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      }

      double extent(String key) => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(ValueKey(key)),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .maxScrollExtent;
      // ignore: avoid_print
      print('$phone fight: scroll extent ${extent('fight-list')}');
      await shot('fight');
      await tester.tap(find.byKey(const ValueKey('practice-open')));
      await tester.pumpAndSettle();
      await shot('practice');
      // The coin flip before a practice battle (twelfth phone test).
      await tester.tap(find.byKey(const ValueKey('practice-0')));
      await tester.pumpAndSettle();
      // ignore: avoid_print
      print('$phone duel: scroll extent ${extent('duel-list')}');
      await shot('duel');
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      // NFC and QR code (fourteenth phone test: pages of their own again).
      await tester.tap(find.byKey(const ValueKey('versus-nfc')));
      await settle(tester);
      await shot('nfc');
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('versus-qr')));
      await settle(tester);
      // ignore: avoid_print
      print('$phone friends: scroll extent ${extent('robot-code-list')}');
      await shot('friends');
      await tester.enterText(
        find.byKey(const ValueKey('robot-code-field')),
        encodeRobot(practiceBots[3]),
      );
      await tester.tap(find.byKey(const ValueKey('robot-code-fight')));
      await settle(tester);
      // ignore: avoid_print
      print('$phone opponent: scroll extent ${extent('opponent-list')}');
      await shot('opponent');
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      // Combat modules from the shop and an upgrade (fourteenth phone
      // test).
      await tester.runAsync(() async {
        final r = (await db.robotDao.get())!;
        await db.robotDao.write(
          r.copyWith(
            unlockedModules: const [
              RobotModule.repairDrone,
              RobotModule.energyShield,
              RobotModule.overcharge,
            ],
            passiveSlots: const [RobotModule.repairDrone],
            program: () => const [
              RobotAction.tornadoKick,
              RobotAction.hydraulicPress,
              RobotAction.winch,
              RobotAction.rocketFist,
              RobotAction.shoulderCannon,
              RobotAction.sixpackBattery,
            ],
            mods: const {
              RobotRegion.legs: AttackMod.overcharge,
              RobotRegion.chest: AttackMod.energyShield,
              RobotRegion.core: AttackMod.recuperation,
              RobotRegion.back: AttackMod.precise,
            },
          ),
        );
      });
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('robot-program')));
      await settle(tester);
      await shot('program');
      await tester.tap(find.byKey(const ValueKey('robot-mod-3')));
      await tester.pumpAndSettle();
      await shot('modpicker');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      await shot('tab_mods');
      await tester.tap(find.byKey(const ValueKey('robot-upgrades')));
      await settle(tester);
      await shot('shop');
      await tester.tap(find.byKey(const ValueKey('upgrades-tab-combat')));
      await tester.pumpAndSettle();
      await shot('shop_combat');
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      // The upgrade picker like the combat modules (fifteenth phone test).
      await tester.runAsync(() async {
        final r = (await db.robotDao.get())!;
        await db.robotDao.write(
          r.copyWith(
            unlockedModules: const [
              RobotModule.repairDrone,
              RobotModule.armorPlates,
              RobotModule.turboFan,
              RobotModule.energyShield,
              RobotModule.overcharge,
            ],
            passiveSlots: const [RobotModule.repairDrone],
          ),
        );
      });
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('robot-slot-card-1')));
      await tester.pumpAndSettle();
      await shot('slotpicker');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
      // An open challenger on "Kämpfen" and a log with every kind.
      final repo = RobotRepository(db, newTestClock());
      // One by one: the app reacts to each change in the fake time.
      await tester.runAsync(
        () => repo.setChallenge(encodeRobot(practiceBots[2]), 1),
      );
      await settle(tester);
      await tester.runAsync(() async {
        for (final (i, kind) in BattleKind.values.indexed) {
          await repo.addBattle(
            kind: kind,
            opponentName: practiceBots[i % practiceBots.length].name,
            opponentCode: encodeRobot(practiceBots[i % practiceBots.length]),
            ownCode: encodeRobot(practiceBots[0]),
            seed: i,
            outcome: BattleOutcome.values[i % BattleOutcome.values.length],
            rulesVersion: 11,
          );
        }
      });
      await settle(tester);
      await shot('tab_badge');
      await tester.tap(find.byKey(const ValueKey('robot-fight')));
      await settle(tester);
      await shot('fight_record');
      await tester.tap(find.byKey(const ValueKey('robot-log')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('log-filter-practice')));
      // The idle challenger below keeps animating: no pumpAndSettle.
      await settle(tester);
      await shot('log');
      await disposeApp(tester, db);
    });
  }
}
