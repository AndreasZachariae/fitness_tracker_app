import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/home_bridge.dart';
import 'package:gymlog/core/offscreen.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/home_widgets.dart';
import 'package:gymlog/features/robot/robot_card.dart';

/// Width and height from the header of a PNG.
(int, int) _pngSize(Uint8List png) {
  final data = ByteData.sublistView(png);
  return (data.getUint32(16), data.getUint32(20));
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

  testWidgets('the robot card fits every program length', (tester) async {
    for (final bot in practiceBots) {
      final size = robotCardSizeFor(bot);
      final png = await tester.runAsync(
        () => renderToPng(
          RobotCard(robot: bot, appName: 'body.fit()'),
          size: size,
          pixelRatio: 1,
          brightness: Brightness.dark,
        ),
      );
      expect(_pngSize(png!), (size.width.round(), size.height.round()));
    }
    // An overflow would have been reported as an error.
    expect(tester.takeException(), isNull);
  });

  testWidgets('the home screen widgets fit long names and big numbers', (
    tester,
  ) async {
    final data = HomeWidgetData(
      robot: practiceBots.last,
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
    for (final size in HomeWidgetSize.values) {
      for (final b in Brightness.values) {
        final png = await tester.runAsync(
          () => renderToPng(
            HomeWidgetView(size: size, data: data),
            size: homeWidgetSize(size),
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
