// Renders the fight sheet and a battle to build/robot/battle_*.png (2.0.0):
//
//   flutter test tool/robot/render_battle_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/data/demo/demo_data.dart';
import 'package:gymlog/data/notifications/challenge_service.dart';
import 'package:gymlog/data/repositories/maintenance_repository.dart';
import 'package:gymlog/data/repositories/robot_repository.dart';
import 'package:gymlog/data/repositories/settings_repository.dart';
import 'package:gymlog/data/repositories/stats_repository.dart';

import '../../test/helpers/fake_device.dart';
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
    await _loadFont('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT'] ?? '/home/flutter/sdks/flutter'}'
          '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    await _loadFont(Fonts.numbers, [
      for (final w in ['Medium', 'SemiBold', 'Bold'])
        'BarlowSemiCondensed-$w.ttf',
    ]);
  });

  testWidgets('fight page and a battle against the challenger', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final db = newTestDatabase();
    final clock = FixedClock(testNow);
    await tester.runAsync(() async {
      await MaintenanceRepository(db)
          .replaceAll(generateDemoData(now: testNow));
      final last =
          await (db.select(db.sessions)
                ..orderBy([(s) => OrderingTerm.desc(s.id)])
                ..limit(1))
              .getSingle();
      await ChallengeService(
        StatsRepository(db),
        RobotRepository(db, clock),
        FakeNotifications(),
        clock,
        SettingsRepository(db),
      ).afterTraining(last.id);
    });
    await pumpApp(tester, db: db, clock: clock);
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
    File('build/robot/fight_tab.png').writeAsBytesSync(await _shot(tester));
    await tester.tap(find.byKey(const ValueKey('robot-fight')));
    await settle(tester);
    File('build/robot/fight_page.png').writeAsBytesSync(await _shot(tester));
    await tester.tap(find.byKey(const ValueKey('challenge-fight')));
    await settle(tester);
    // The coin flip first (twelfth phone test).
    await tester.pumpAndSettle();
    File('build/robot/duel_challenge.png')
        .writeAsBytesSync(await _shot(tester));
    await tester.tap(find.byKey(const ValueKey('duel-fight')));
    await settle(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const ValueKey('battle-text')));
      await tester.pumpAndSettle();
      if (find.text(S.robotDone).evaluate().isNotEmpty) break;
      File('build/robot/battle_step_$i.png')
          .writeAsBytesSync(await _shot(tester));
    }
    if (find.text(S.robotSkip).evaluate().isNotEmpty) {
      await tester.tap(find.text(S.robotSkip));
      await tester.pumpAndSettle();
    }
    File('build/robot/battle_end.png').writeAsBytesSync(await _shot(tester));
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    File('build/robot/fight_after.png').writeAsBytesSync(await _shot(tester));
    await tester.tap(find.byKey(const ValueKey('robot-log')));
    await settle(tester);
    File('build/robot/log.png').writeAsBytesSync(await _shot(tester));
    await disposeApp(tester, db);
  });
}

Future<List<int>> _shot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  return bytes!.buffer.asUint8List();
}
