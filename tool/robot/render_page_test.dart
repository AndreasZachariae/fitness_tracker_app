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
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/data/demo/demo_data.dart';
import 'package:gymlog/data/repositories/maintenance_repository.dart';

import '../../test/helpers/pump_app.dart';
import '../../test/helpers/seed.dart';
import '../../test/helpers/test_db.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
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
    await _loadFont(Fonts.numbers, [
      for (final w in ['Medium', 'SemiBold', 'Bold'])
        'BarlowSemiCondensed-$w.ttf',
    ]);
  });

  for (final dark in [false, true]) {
    testWidgets('robot tab ${dark ? 'dark' : 'light'}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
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
      for (final (i, dy) in [0.0, -900.0, -700.0, -700.0].indexed) {
        if (dy != 0) {
          await tester.drag(find.byType(ListView).first, Offset(0, dy));
          await tester.pumpAndSettle();
        }
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final image = await tester.runAsync(
          () => boundary.toImage(pixelRatio: 1),
        );
        final bytes = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.png),
        );
        File('build/robot/page_${dark ? 'dark' : 'light'}_$i.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      }
      await disposeApp(tester, db);
    });
  }
}
