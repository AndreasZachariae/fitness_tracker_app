// Variants of the notification icons to choose from (2.0.0, eighth phone
// test), drawn into a mock notification: build/robot/notification_*.png.
//
//   flutter test tool/icons/render_notification_variants_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/offscreen.dart';
import 'package:gymlog/core/theme/palette.dart';
import 'package:gymlog/core/theme/typography.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/features/robot/sprites/robot_painter.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';

/// Small icons (status bar, one colour – Android tints them): `#` opaque.
const smallVariants = <String, List<String>>{
  // B: the real head at half size, screen open, eyes and smile drawn.
  'B': [
    '........####........',
    '........####........',
    '.........##.........',
    '..################..',
    '..################..',
    '..##............##..',
    '####..##....##..####',
    '####.#..#..#..#.####',
    '####............####',
    '####...#....#...####',
    '..##....####....##..',
    '..##............##..',
    '..################..',
    '..################..',
  ],
  // C: the same head filled, eyes and smile cut out.
  'C': [
    '........####........',
    '........####........',
    '.........##.........',
    '..################..',
    '..################..',
    '..################..',
    '########.##.########',
    '#####.##.##.##.#####',
    '####################',
    '#######.####.#######',
    '..#######..#######..',
    '..################..',
    '..################..',
    '..################..',
  ],
  // D: only the screen with the face (no antenna, no ears), rounder.
  'D': [
    '...##############...',
    '..################..',
    '.##..............##.',
    '.##..##......##..##.',
    '.##.#..#....#..#.##.',
    '.##..............##.',
    '.##..............##.',
    '.##....#....#....##.',
    '.##.....####.....##.',
    '.##..............##.',
    '..################..',
    '...##############...',
  ],
};

class _MaskPainter extends CustomPainter {
  _MaskPainter(this.rows, this.color);

  final List<String> rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Whole device pixels per raster pixel (rendered three times).
    final unit =
        (size.width / rows.first.length * 3).floorToDouble() / 3;
    final w = rows.first.length * unit;
    final h = rows.length * unit;
    final dx = ((size.width - w) / 2).roundToDouble();
    final dy = ((size.height - h) / 2).roundToDouble();
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] == '#') {
          canvas.drawRect(
            Rect.fromLTWH(dx + x * unit, dy + y * unit, unit, unit),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MaskPainter old) => false;
}

/// A small icon: a raster or the current PNG, tinted like Android does.
Widget _small(String variant, ui.Image current, Color color, double size) =>
    SizedBox.square(
      dimension: size,
      child: variant == 'A'
          ? RawImage(
              image: current,
              color: color,
              colorBlendMode: BlendMode.srcIn,
            )
          : CustomPaint(painter: _MaskPainter(smallVariants[variant]!, color)),
    );

/// Large icons (in colour, right of the text).
Widget _large(String variant, ui.Image current) {
  final face = CustomPaint(
    size: const Size(40, 27),
    painter: RolePainter(robotHead(), RobotColors.of(PaintJob.steel)),
  );
  return SizedBox.square(
    dimension: 40,
    child: switch (variant) {
      '1' => RawImage(image: current),
      '2' => DecoratedBox(
        decoration: const BoxDecoration(
          color: Palette.plateBlue,
          shape: BoxShape.circle,
        ),
        child: Padding(padding: const EdgeInsets.all(5), child: face),
      ),
      '3' => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFE8EEF6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(padding: const EdgeInsets.all(4), child: face),
      ),
      _ => FittedBox(
        child: CustomPaint(
          size: const Size(28, 18),
          painter: RolePainter([
            for (final r in robotHead().sublist(8, 26)) r.substring(6, 34),
          ], RobotColors.of(PaintJob.steel)),
        ),
      ),
    },
  );
}

Widget _mock({
  required String small,
  required String large,
  required ui.Image currentSmall,
  required ui.Image currentLarge,
  required bool dark,
}) {
  final bg = dark ? const Color(0xFF1F2328) : const Color(0xFFF1F4F8);
  final fg = dark ? Colors.white : const Color(0xFF1B1F24);
  final muted = dark ? const Color(0xFFB0B6BD) : const Color(0xFF5C636B);
  final accent = dark ? const Color(0xFF9EC2FF) : Palette.plateBlue;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Status bar.
      Container(
        height: 28,
        color: dark ? Colors.black : const Color(0xFFDDE3EA),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Text('12:30', style: TextStyle(color: fg, fontSize: 13)),
            const SizedBox(width: 8),
            _small(small, currentSmall, fg, 20),
            const SizedBox(width: 6),
            Icon(Icons.chat_bubble, size: 15, color: fg),
            const Spacer(),
            Icon(Icons.wifi, size: 15, color: fg),
            Icon(Icons.battery_full, size: 15, color: fg),
          ],
        ),
      ),
      // The notification.
      Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: _small(
                small,
                currentSmall,
                dark ? Colors.black : Colors.white,
                21,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'body.fit() · jetzt',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ein Herausforderer wartet',
                    style: TextStyle(
                      color: fg,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Volt-Vroni will gegen deinen Roboter antreten.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _large(large, currentLarge),
          ],
        ),
      ),
    ],
  );
}

Future<ui.Image> _load(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

void main() {
  setUpAll(() async {
    final loader = FontLoader(Fonts.ui);
    for (final w in ['Regular', 'Medium', 'Bold']) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/Barlow-$w.ttf').readAsBytesSync(),
          ),
        ),
      );
    }
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File(
              '${Platform.environment['FLUTTER_ROOT'] ?? '/home/flutter/sdks/flutter'}'
              '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await icons.load();
  });

  testWidgets('notification icon variants', (tester) async {
    const res = 'android/app/src/main/res/drawable-xxhdpi';
    final images = await tester.runAsync(
      () async => (
        await _load('$res/ic_notification.png'),
        await _load('$res/ic_notification_large.png'),
      ),
    );
    final (currentSmall, currentLarge) = images!;
    for (final dark in [false, true]) {
      final png = await tester.runAsync(
        () => renderToPng(
          ColoredBox(
            color: dark ? const Color(0xFF101418) : Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (small, large, label) in [
                    ('A', '1', 'A1 – heute'),
                    ('B', '2', 'B2 – Mini-Kopf, großes Bild im blauen Kreis'),
                    (
                      'C',
                      '3',
                      'C3 – Kopf gefüllt, großes Bild auf heller Kachel',
                    ),
                    (
                      'D',
                      '4',
                      'D4 – nur Bildschirm-Gesicht, großes Bild ohne Antenne',
                    ),
                  ]) ...[
                    Text(
                      label,
                      style: TextStyle(
                        color: dark ? Colors.white : Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    _mock(
                      small: small,
                      large: large,
                      currentSmall: currentSmall,
                      currentLarge: currentLarge,
                      dark: dark,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
          size: const Size(380, 640),
          pixelRatio: 3,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
      );
      File('build/robot/notification_${dark ? 'dark' : 'light'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!);
    }
  });
}
