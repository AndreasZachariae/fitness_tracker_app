import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/home_bridge.dart';
import 'package:gymlog/core/offscreen.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/snapshot.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/home_widgets.dart';
import 'package:gymlog/features/robot/robot_card.dart';

/// Width and height from the header of a PNG.
(int, int) _pngSize(Uint8List png) {
  final data = ByteData.sublistView(png);
  return (data.getUint32(16), data.getUint32(20));
}

/// The longest robot: 20 characters, seven actions, four modules.
RobotSnapshot _bigRobot() {
  final last = practiceBots.last;
  return RobotSnapshot(
    name: 'Maximilian der Große',
    paint: last.paint,
    stages: last.stages,
    strengths: last.strengths,
    percents: last.percents,
    hitPoints: 16,
    precision: 95,
    cardioMinutes: last.cardioMinutes,
    luck: 45,
    battery: last.battery,
    batteryLevel: 4,
    passives: const [
      RobotModule.emergencyReserve,
      RobotModule.armorPlates,
      RobotModule.repairDrone,
      RobotModule.turboFan,
    ],
    // Six attacks, four upgrades, combat modules (fourteenth phone test).
    program: const [
      RobotAction.shoulderCannon,
      RobotAction.tornadoKick,
      RobotAction.winch,
      RobotAction.hydraulicPress,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
    ],
    mods: const {
      RobotRegion.shoulders: AttackMod.overcharge,
      RobotRegion.legs: AttackMod.risk,
      RobotRegion.chest: AttackMod.energyShield,
    },
  );
}

/// Pictures without showing them (2.0.0): the shared robot card and the
/// home screen widgets.
void main() {
  // The real fonts: the test font is wider and would not fit.
  setUpAll(() async {
    for (final (family, files) in [
      (
        Fonts.ui,
        ['Regular', 'Medium', 'SemiBold', 'Bold'].map((w) => 'Barlow-$w'),
      ),
      (
        Fonts.numbers,
        ['Medium', 'SemiBold', 'Bold'].map((w) => 'BarlowSemiCondensed-$w'),
      ),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }
  });

  testWidgets('renders a widget into a PNG of the asked size', (tester) async {
    final png = await tester.runAsync(
      () => renderToPng(
        const ColoredBox(color: Colors.red),
        size: const Size(40, 20),
        pixelRatio: 2,
      ),
    );
    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
    expect(_pngSize(png), (80, 40));
  });

  testWidgets('the robot card fits seven actions, four modules and a long '
      'name', (tester) async {
    final big = _bigRobot();
    for (final bot in [...practiceBots, big]) {
      for (final b in Brightness.values) {
        final png = await tester.runAsync(
          () => renderToPng(
            RobotCard(robot: bot, appName: 'body.fit()', streak: 104),
            size: robotCardSize,
            pixelRatio: 3,
            brightness: b,
          ),
        );
        expect(_pngSize(png!), (1020, 612));
      }
    }
    // An overflow would have been reported as an error.
    expect(tester.takeException(), isNull);
  });

  testWidgets('the home screen widgets fit long names and big numbers', (
    tester,
  ) async {
    final data = HomeWidgetData(
      robot: _bigRobot(),
      hitPoints: 13,
      maxHitPoints: 13,
      battery: const BatteryStatus(Battery.charged, 4),
      streak: 104,
      next: (
        at: DateTime(2026, 12, 9, 18, 30),
        plan: 'Ganzkörper mit sehr langem Namen',
      ),
      challenger: 'Platinen-Paula',
      wins: 120,
      losses: 99,
      draws: 15,
      skillPoints: 12,
    );
    // The usual sizes and what launchers report for 2 × 1, 2 × 2, 4 × 2
    // on small and big phones.
    const reported = {
      HomeWidgetSize.small: [
        null,
        Size(150, 70),
        Size(136, 107),
        Size(200, 110),
        Size(260, 90),
      ],
      HomeWidgetSize.medium: [
        null,
        Size(150, 150),
        Size(136, 230),
        Size(200, 230),
      ],
      HomeWidgetSize.large: [
        null,
        Size(300, 140),
        Size(290, 230),
        Size(410, 230),
      ],
    };
    for (final MapEntry(key: size, value: sizes) in reported.entries) {
      for (final (canvas, b) in [
        for (final c in sizes)
          for (final b in Brightness.values) (homeWidgetCanvas(size, c), b),
      ]) {
        final png = await tester.runAsync(
          () => renderToPng(
            HomeWidgetView(size: size, data: data),
            size: canvas,
            pixelRatio: 2.75,
            brightness: b,
          ),
        );
        expect(png, isNotNull);
      }
    }
    expect(tester.takeException(), isNull);
  });
}
