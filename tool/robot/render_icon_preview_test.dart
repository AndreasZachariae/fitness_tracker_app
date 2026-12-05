// Preview of the robot tab symbol and the app icon (2.0.0):
//
//   flutter test tool/robot/render_icon_preview_test.dart
//
// Writes build/robot/tab_preview.png and build/robot/icon_preview.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/theme/app_theme.dart';
import 'package:gymlog/core/theme/palette.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/robot_icon.dart';
import 'package:gymlog/features/robot/sprites/robot_painter.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';
import 'package:gymlog/features/robot/sprites/sprite_fit.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
    );
  }
  await loader.load();
}

Widget _bar({required bool robot}) => NavigationBar(
  selectedIndex: robot ? 1 : 0,
  destinations: const [
    NavigationDestination(
      icon: Icon(Icons.fitness_center_outlined),
      selectedIcon: Icon(Icons.fitness_center),
      label: 'Training',
    ),
    NavigationDestination(
      icon: RobotIcon(),
      selectedIcon: RobotIcon(selected: true),
      label: 'Roboter',
    ),
    NavigationDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights),
      label: 'Statistik',
    ),
    NavigationDestination(
      icon: Icon(Icons.monitor_weight_outlined),
      selectedIcon: Icon(Icons.monitor_weight),
      label: 'Körper',
    ),
  ],
);

Widget _column(ThemeData theme) => Theme(
  data: theme,
  child: SizedBox(
    width: 393,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [_bar(robot: true), _bar(robot: false)],
    ),
  ),
);

/// The icon's visible circle with the robot as large as possible inside,
/// [margin] away from the edge; DEV with the label below.
void paintIcon(
  Canvas c,
  Offset at,
  double size,
  Color background, {
  String? label,
}) {
  final rows = iconLifter();
  c.save();
  c.translate(at.dx, at.dy);
  final circle = Offset.zero & Size.square(size);
  c.clipPath(Path()..addOval(circle));
  c.drawRect(circle, Paint()..color = background);
  final fit = fitInCircle(
    rows,
    diameter: size,
    margin: size * 0.04,
    anchor: iconFaceCenter,
  );
  var unit = fit.unit;
  var left = fit.left;
  var top = fit.top;
  if (label != null) {
    // Room for the label below: a bit smaller, the face stays in the middle.
    unit *= 0.86;
    left = size / 2 - iconFaceCenter.$1 * unit;
    top = size / 2 - iconFaceCenter.$2 * unit;
  }
  final w = rows.first.length * unit;
  final h = rows.length * unit;
  c.save();
  c.translate(left, top);
  RolePainter(
    rows,
    RobotColors.of(PaintJob.steel, Battery.full),
  ).paint(c, Size(w, h));
  c.restore();
  if (label != null) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: Fonts.ui,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.13,
          color: Palette.iron,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset((size - tp.width) / 2, top + h + size * 0.005));
  }
  c.restore();
}

void main() {
  setUpAll(() async {
    await _loadFont(Fonts.ui, [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/Barlow-$w.ttf',
    ]);
    await _loadFont('MaterialIcons', [
      '/home/flutter/sdks/flutter/bin/cache/artifacts/material_fonts/'
          'MaterialIcons-Regular.otf',
    ]);
  });

  testWidgets('tab symbol', (tester) async {
    tester.view.physicalSize = const Size(786 * 2.75, 160 * 2.75);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: const ValueKey('shot'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_column(AppTheme.light), _column(AppTheme.dark)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('shot')),
    );
    final image = await tester.runAsync(
      () => boundary.toImage(pixelRatio: 2.75),
    );
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.png),
    );
    File('build/robot/tab_preview.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });

  test('app icon', () async {
    const size = Size(700, 420);
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder);
    c.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF6F7F9));
    c.drawRect(
      const Rect.fromLTWH(0, 280, 700, 140),
      Paint()..color = const Color(0xFF2A2F33),
    );
    paintIcon(c, const Offset(20, 20), 240, Palette.plateBlue);
    paintIcon(c, const Offset(290, 20), 240, Palette.plateYellow, label: 'DEV');
    paintIcon(c, const Offset(560, 60), 120, Palette.plateBlue);
    paintIcon(c, const Offset(60, 300), 96, Palette.plateBlue);
    paintIcon(c, const Offset(200, 300), 96, Palette.plateYellow, label: 'DEV');
    final image = await recorder.endRecording().toImage(700, 420);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/robot/icon_preview.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
