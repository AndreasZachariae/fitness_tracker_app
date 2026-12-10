// Generates the Android launcher icons of body.fit() (2.0.0; GymLog M10
// before):
//
//   flutter test tool/icons/generate_launcher_icons_test.dart
//
// Writes PNGs and XML into android/app/src/{main,debug,profile}/res. The
// motif (chosen by the human): the pixel robot lifting a heavy barbell,
// arms and shoulders of stage 2, cut above the hips, the face in the
// middle of the circle and as large as the margin allows. The release app
// gets plate blue, the DEV app (debug, profile and beta build) plate yellow
// with "DEV". Plus the themed icon (Android 13) and the notification icons
// (the robot's head: white in the status bar, coloured as large icon). Drawn with dart:ui from the sprite code, no extra
// packages. Not part of `flutter test` (lives outside test/).
//
// Web app for the iPhone (2.2.0), only these:
//
//   flutter test tool/icons/generate_launcher_icons_test.dart \
//     --plain-name 'generate web icons'
//
// Writes web/icons/ (release) and web/icons/dev/ (DEV, scripts/build-web.sh
// swaps them in): full squares in the plate colour, iOS rounds the corners.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/theme/palette.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/features/robot/sprites/pixel_grid.dart';
import 'package:gymlog/features/robot/sprites/robot_painter.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';
import 'package:gymlog/features/robot/sprites/sprite_fit.dart';

const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

/// One app variant.
final class _Variant {
  const _Variant(this.dirs, this.background, {this.label});

  final List<String> dirs;
  final Color background;
  final String? label;
}

const _release = _Variant(['main'], Palette.plateBlue);
const _dev = _Variant(['debug', 'profile'], Palette.plateYellow, label: 'DEV');

/// Visible circle of an adaptive icon (dp) and the margin to its edge; the
/// content stays inside the 66 dp safe zone.
const _circle = 72.0;
const _margin = 3.0;

/// The DEV robot is a bit smaller, so "DEV" fits below it.
const _devScale = 0.86;

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// The sprite as an image with one image pixel per sprite pixel; [mask]
/// draws the silhouette in white with the face screen cut out.
Future<ui.Image> _spriteImage(List<String> rows, {bool mask = false}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (mask) {
    final white = Paint()..color = const Color(0xFFFFFFFF);
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final role = rows[y][x];
        if (role == Px.empty || role == Px.screen || role == Px.screenLine) {
          continue;
        }
        canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), white);
      }
    }
  } else {
    RolePainter(
      rows,
      RobotColors.of(PaintJob.steel),
    ).paint(canvas, Size(rows.first.length.toDouble(), rows.length.toDouble()));
  }
  return recorder.endRecording().toImage(rows.first.length, rows.length);
}

/// Draws [sprite] with [unit] dp per sprite pixel at [left]/[top] (dp) on a
/// canvas scaled to device pixels by [scale]: crisp when a sprite pixel is
/// at least two device pixels, smoothly reduced otherwise.
void _drawSprite(
  Canvas c,
  ui.Image sprite,
  double scale, {
  required double unit,
  required double left,
  required double top,
}) {
  final pixels = unit * scale;
  c.drawImageRect(
    sprite,
    Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
    Rect.fromLTWH(left, top, sprite.width * unit, sprite.height * unit),
    Paint()
      ..filterQuality = pixels >= 2 ? FilterQuality.none : FilterQuality.high
      ..isAntiAlias = pixels < 2,
  );
}

/// The motif in the [_circle] centred at ([cx], [cy]) dp.
void _paintMotif(
  Canvas c,
  ui.Image sprite,
  double scale,
  _Variant v, {
  required double cx,
  required double cy,
  required double circle,
  required double margin,
  Color labelColor = Palette.iron,
}) {
  final rows = iconLifter();
  final fit = fitInCircle(
    rows,
    diameter: circle,
    margin: margin,
    anchor: iconFaceCenter,
  );
  final unit = fit.unit * (v.label == null ? 1 : _devScale);
  final (fx, fy) = iconFaceCenter;
  final left = cx - fx * unit;
  final top = cy - fy * unit;
  _drawSprite(c, sprite, scale, unit: unit, left: left, top: top);
  if (v.label case final label?) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Barlow',
          fontWeight: FontWeight.w700,
          fontSize: circle * 0.13,
          letterSpacing: circle * 0.01,
          color: labelColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(c, Offset(cx - text.width / 2, top + rows.length * unit));
    text.dispose();
  }
}

Future<Uint8List> _png(int size, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

void _write(String path, List<int> bytes) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

void _writeText(String path, String text) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
}

Future<void> _generate(_Variant v) async {
  final sprite = await _spriteImage(iconLifter());
  final mask = await _spriteImage(iconLifter(), mask: true);
  for (final dir in v.dirs) {
    final res = 'android/app/src/$dir/res';
    for (final MapEntry(key: name, value: scale) in _densities.entries) {
      // Adaptive foreground: 108 dp, the visible circle in the middle.
      final fg = (108 * scale).round();
      _write(
        '$res/mipmap-$name/ic_launcher_foreground.png',
        await _png(fg, (c) {
          c.scale(fg / 108);
          _paintMotif(
            c,
            sprite,
            scale,
            v,
            cx: 54,
            cy: 54,
            circle: _circle,
            margin: _margin,
          );
        }),
      );
      // Themed icon (Android 13): the silhouette, Android colours it.
      _write(
        '$res/mipmap-$name/ic_launcher_monochrome.png',
        await _png(fg, (c) {
          c.scale(fg / 108);
          _paintMotif(
            c,
            mask,
            scale,
            v,
            cx: 54,
            cy: 54,
            circle: _circle,
            margin: _margin,
            labelColor: const Color(0xFFFFFFFF),
          );
        }),
      );
      // Legacy icon (Android 7): 48 dp, rounded square.
      final legacy = (48 * scale).round();
      _write(
        '$res/mipmap-$name/ic_launcher.png',
        await _png(legacy, (c) {
          c.scale(legacy / 48);
          c.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(2, 2, 44, 44),
              const Radius.circular(10),
            ),
            Paint()..color = v.background,
          );
          _paintMotif(
            c,
            sprite,
            scale,
            v,
            cx: 24,
            cy: 24,
            circle: 44,
            margin: 2,
          );
        }),
      );
    }
    _writeText(
      '$res/values/ic_launcher_colors.xml',
      '<?xml version="1.0" encoding="utf-8"?>\n'
          '<!-- Generated by tool/icons/generate_launcher_icons_test.dart -->\n'
          '<resources>\n'
          '    <color name="ic_launcher_background">${_hex(v.background)}'
          '</color>\n'
          '</resources>\n',
    );
  }
}

Future<void> _loadBarlow() async {
  final loader = FontLoader('Barlow')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/Barlow-Bold.ttf').readAsBytesSync(),
        ),
      ),
    );
  await loader.load();
}

/// Icons of the web app: [visible] dp of the 108 dp adaptive canvas fill
/// the square (iOS shows the whole square with rounded corners; a maskable
/// icon keeps all of it, the browser cuts its own shape).
Future<void> _generateWeb(_Variant v, String dir) async {
  final sprite = await _spriteImage(iconLifter());
  Future<Uint8List> square(int size, double visible) => _png(size, (c) {
    c
      ..drawRect(
        Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        Paint()..color = v.background,
      )
      ..scale(size / visible)
      ..translate(-(108 - visible) / 2, -(108 - visible) / 2);
    _paintMotif(
      c,
      sprite,
      size / visible,
      v,
      cx: 54,
      cy: 54,
      circle: _circle,
      margin: _margin,
    );
  });
  // Home screen of the iPhone (apple-touch-icon) and the manifest.
  _write('$dir/Icon-180.png', await square(180, 80));
  _write('$dir/Icon-192.png', await square(192, 80));
  _write('$dir/Icon-512.png', await square(512, 80));
  _write('$dir/Icon-maskable-192.png', await square(192, 108));
  _write('$dir/Icon-maskable-512.png', await square(512, 108));
  // Browser tab: the rounded square of the old Android icon.
  const size = 48;
  _write(
    '$dir/favicon.png',
    await _png(size, (c) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 48, 48),
          const Radius.circular(10),
        ),
        Paint()..color = v.background,
      );
      _paintMotif(c, sprite, 1, v, cx: 24, cy: 24, circle: 48, margin: 1);
    }),
  );
}

void main() {
  test('generate web icons', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBarlow();
    await _generateWeb(_release, 'web/icons');
    await _generateWeb(_dev, 'web/icons/dev');
  });

  test('generate launcher icons', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBarlow();
    await _generate(_release);
    await _generate(_dev);
    // Status bar icon of notifications: the robot's head, white on
    // transparent, 24 dp, the face screen cut out.
    final head = robotHead();
    final headMask = await _spriteImage(head, mask: true);
    for (final MapEntry(key: name, value: scale) in _densities.entries) {
      final size = (24 * scale).round();
      _write(
        'android/app/src/main/res/drawable-$name/ic_notification.png',
        await _png(size, (c) {
          c.scale(size / 24);
          final unit = 22 / head.first.length;
          _drawSprite(
            c,
            headMask,
            scale,
            unit: unit,
            left: 1,
            top: 12 - head.length * unit / 2,
          );
        }),
      );
    }
    // Large icon of notifications (2.0.0, wish of the human): the coloured
    // face of the robot tab, 64 dp, whole device pixels per sprite pixel.
    final face = await _spriteImage(head);
    for (final MapEntry(key: name, value: scale) in _densities.entries) {
      final size = (64 * scale).round();
      final pixels = (size * 0.94 / head.first.length).floorToDouble();
      _write(
        'android/app/src/main/res/drawable-$name/ic_notification_large.png',
        await _png(size, (c) {
          _drawSprite(
            c,
            face,
            1,
            unit: pixels,
            left: ((size - head.first.length * pixels) / 2).roundToDouble(),
            top: ((size - head.length * pixels) / 2).roundToDouble(),
          );
        }),
      );
    }
    // Adaptive icon (Android 8+) and themed icon (Android 13+).
    const adaptive =
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Generated by tool/icons/generate_launcher_icons_test.dart -->\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n';
    _writeText(
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      '$adaptive</adaptive-icon>\n',
    );
    _writeText(
      'android/app/src/main/res/mipmap-anydpi-v33/ic_launcher.xml',
      '$adaptive'
          '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
          '</adaptive-icon>\n',
    );
  });
}
