// Renders the shared robot card and the home screen widgets with demo data
// to build/robot/, to check them without a phone, and the previews of the
// widgets for Android's widget list (res/drawable-nodpi) (2.0.0):
//
//   flutter test tool/robot/render_share_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/home_bridge.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/core/offscreen.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/snapshot.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/home_widgets.dart';
import 'package:gymlog/features/robot/robot_card.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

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
    Intl.defaultLocale = 'de_DE';
    await initializeDateFormatting('de_DE');
    await _loadFont(Fonts.ui, [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'Barlow-$w.ttf',
    ]);
    await _loadFont('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT'] ?? '/home/flutter/sdks/flutter'}'
          '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    await _loadFont(Fonts.numbers, [
      for (final w in ['Medium', 'SemiBold', 'Bold'])
        'BarlowSemiCondensed-$w.ttf',
    ]);
  });

  testWidgets('robot card', (tester) async {
    final last = practiceBots.last;
    // The longest card: seven actions and four modules.
    final big = RobotSnapshot(
      name: 'Zwanzig Zeichen lang!',
      paint: last.paint,
      stages: last.stages,
      strengths: last.strengths,
      percents: last.percents,
      hitPoints: last.hitPoints,
      precision: last.precision,
      cardioMinutes: last.cardioMinutes,
      luck: last.luck,
      battery: last.battery,
      batteryLevel: 2,
      passives: const [
        RobotModule.emergencyReserve,
        RobotModule.armorPlates,
        RobotModule.repairDrone,
        RobotModule.turboFan,
      ],
      // Six attacks with combat modules, four upgrades (fourteenth phone
      // test).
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
        RobotRegion.back: AttackMod.targetLock,
        RobotRegion.chest: AttackMod.energyShield,
      },
    );
    for (final b in Brightness.values) {
      for (final (i, bot) in [practiceBots[1], last, big].indexed) {
        final png = await tester.runAsync(
          () => renderToPng(
            RobotCard(robot: bot, appName: S.appName, streak: 7),
            size: robotCardSize,
            pixelRatio: 3,
            brightness: b,
          ),
        );
        File('build/robot/card_${i}_${b.name}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!);
      }
    }
  });

  testWidgets('home screen widgets', (tester) async {
    final bot = practiceBots[3];
    final variants = {
      'open': HomeWidgetData(
        robot: bot,
        hitPoints: 11,
        maxHitPoints: 13,
        battery: const BatteryStatus(Battery.charged, 3),
        streak: 7,
        next: (at: DateTime(2026, 12, 10, 18, 30), plan: 'Oberkörper Push'),
        challenger: 'Platinen-Paula',
        wins: 3,
        losses: 1,
        draws: 0,
        skillPoints: 2,
      ),
      'quiet': HomeWidgetData(
        robot: practiceBots.first,
        hitPoints: 6,
        maxHitPoints: 13,
        battery: const BatteryStatus(Battery.charged, 1),
        streak: 0,
        next: null,
        challenger: null,
        wins: 12,
        losses: 10,
        draws: 3,
        skillPoints: 0,
      ),
    };
    for (final MapEntry(key: name, value: data) in variants.entries) {
      for (final b in Brightness.values) {
        for (final size in HomeWidgetSize.values) {
          final png = await tester.runAsync(
            () => renderToPng(
              HomeWidgetView(size: size, data: data),
              size: homeWidgetCanvas(size),
              pixelRatio: 2.5,
              brightness: b,
            ),
          );
          File('build/robot/widget_${size.name}_${name}_${b.name}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!);
        }
      }
    }
  });

  testWidgets('home screen widgets on one sheet', (tester) async {
    final data = HomeWidgetData(
      robot: practiceBots[3],
      hitPoints: 11,
      maxHitPoints: 13,
      battery: const BatteryStatus(Battery.charged, 3),
      streak: 7,
      next: (at: DateTime(2026, 12, 10, 18, 30), plan: 'Oberkörper Push'),
      challenger: 'Platinen-Paula',
      wins: 3,
      losses: 1,
      draws: 0,
      skillPoints: 2,
    );
    // Previews in Android's widget list.
    for (final size in HomeWidgetSize.values) {
      final png = await tester.runAsync(
        () => renderToPng(
          HomeWidgetView(size: size, data: data),
          size: homeWidgetCanvas(size),
          pixelRatio: 2.5,
        ),
      );
      File(
        'android/app/src/main/res/drawable-nodpi/'
        'widget_preview_${size.name}.png',
      ).writeAsBytesSync(png!);
    }
    for (final b in Brightness.values) {
      // What the launcher of the human's phone reports (ninth phone test).
      const phone = {
        HomeWidgetSize.small: Size(136, 107),
        HomeWidgetSize.medium: Size(136, 230),
        HomeWidgetSize.large: Size(290, 230),
      };
      Widget one(HomeWidgetSize s) => SizedBox.fromSize(
        size: homeWidgetCanvas(s, phone[s]),
        child: HomeWidgetView(size: s, data: data),
      );
      final png = await tester.runAsync(
        () => renderToPng(
          ColoredBox(
            color: b == Brightness.dark
                ? const Color(0xFF101418)
                : const Color(0xFF8FA9C4),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      one(HomeWidgetSize.small),
                      const SizedBox(width: 12),
                      one(HomeWidgetSize.small),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      one(HomeWidgetSize.medium),
                      const SizedBox(width: 12),
                      one(HomeWidgetSize.medium),
                    ],
                  ),
                  const SizedBox(height: 16),
                  one(HomeWidgetSize.large),
                ],
              ),
            ),
          ),
          size: const Size(436, 640),
          pixelRatio: 2.5,
          brightness: b,
        ),
      );
      File('build/robot/widgets_${b.name}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!);
    }
  });
}
