// Renders a contact sheet of the pixel robot (2.0.0) to check the art:
//
//   flutter test tool/robot/render_sheet_test.dart
//
// Writes build/robot/sheet.png: every stage, mixed builds, faces, paint
// jobs and rust, on a light and a dark background. Not part of
// `flutter test` (lives outside test/).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/stats.dart';
import 'package:gymlog/features/robot/sprites/robot_painter.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';

const _scale = 3.0;
const _cell = Size(spriteWidth * _scale + 16, spriteHeight * _scale + 16);

Map<RobotRegion, int> _all(int s) => {for (final r in RobotRegion.values) r: s};

void main() {
  test('render contact sheet', () async {
    final looks = <(RobotLook, PaintJob, Battery)>[
      for (final s in [1, 2, 3])
        (RobotLook(stages: _all(s)), PaintJob.steel, Battery.full),
      (
        RobotLook(stages: {..._all(1), RobotRegion.legs: 3}),
        PaintJob.steel,
        Battery.full,
      ),
      (
        RobotLook(
          stages: {..._all(1), RobotRegion.arms: 3, RobotRegion.shoulders: 3},
        ),
        PaintJob.steel,
        Battery.full,
      ),
      (
        RobotLook(
          stages: {
            ..._all(2),
            RobotRegion.chest: 3,
            RobotRegion.core: 3,
            RobotRegion.back: 3,
          },
        ),
        PaintJob.steel,
        Battery.full,
      ),
      for (final m in RobotMood.values)
        (RobotLook(stages: _all(2), mood: m), PaintJob.steel, Battery.half),
      (
        RobotLook(stages: _all(2), bob: true, antennaOn: false),
        PaintJob.steel,
        Battery.half,
      ),
      for (final p in PaintJob.values)
        (RobotLook(stages: _all(3), mood: RobotMood.happy), p, Battery.full),
      (
        RobotLook(stages: _all(3), rust: 1, mood: RobotMood.tired),
        PaintJob.blue,
        Battery.charging,
      ),
      (
        RobotLook(
          stages: _all(1),
          rust: 2,
          mood: RobotMood.sleeping,
          powered: false,
        ),
        PaintJob.steel,
        Battery.emergency,
      ),
      (
        RobotLook(
          stages: _all(3),
          rust: 2,
          mood: RobotMood.sleeping,
          powered: false,
        ),
        PaintJob.red,
        Battery.emergency,
      ),
      (
        RobotLook(stages: _all(3), mood: RobotMood.tired),
        PaintJob.gold,
        Battery.low,
      ),
      (
        RobotLook(stages: _all(3), mood: RobotMood.damaged),
        PaintJob.carbon,
        Battery.half,
      ),
    ];
    const cols = 6;
    final rowsPerBg = (looks.length / cols).ceil();
    final size = Size(_cell.width * cols, _cell.height * rowsPerBg * 2);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (bg, offsetRows) in [
      (const Color(0xFFF6F7F9), 0),
      (const Color(0xFF15171A), rowsPerBg),
    ]) {
      canvas.drawRect(
        Rect.fromLTWH(
          0,
          offsetRows * _cell.height,
          size.width,
          rowsPerBg * _cell.height,
        ),
        Paint()..color = bg,
      );
      for (final (i, (look, paint, battery)) in looks.indexed) {
        final origin = Offset(
          (i % cols) * _cell.width + 8,
          (offsetRows + i ~/ cols) * _cell.height + 8,
        );
        canvas.save();
        canvas.translate(origin.dx, origin.dy);
        RolePainter(composeRobot(look), RobotColors.of(paint, battery)).paint(
          canvas,
          const Size(spriteWidth * _scale, spriteHeight * _scale),
        );
        canvas.restore();
      }
    }
    final image = await recorder.endRecording().toImage(
      size.width.round(),
      size.height.round(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/robot/sheet.png')..createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
