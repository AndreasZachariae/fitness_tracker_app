import 'package:flutter/material.dart';

import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/stats.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// The robot tab symbol (2.0.0, chosen by the human): the robot's real
/// pixel face. In colour when the tab is selected, grey otherwise, like the
/// other symbols that are only coloured when selected.
class RobotIcon extends StatelessWidget {
  const RobotIcon({this.selected = false, this.width = 30, super.key});

  final bool selected;

  /// The head is wider than tall (40 × 27 pixels).
  final double width;

  static final _head = robotHead();

  /// Luminance only: the greyed out face.
  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 0.75, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final cols = _head.first.length;
    // Whole device pixels per sprite pixel keep it crisp.
    final unit =
        ((width / cols) * ratio).floorToDouble().clamp(1.0, 8.0) / ratio;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final face = SizedBox(
      width: cols * unit,
      height: _head.length * unit,
      child: CustomPaint(
        painter: RolePainter(
          _head,
          RobotColors.of(PaintJob.steel, Battery.full),
          rim: dark ? RobotColors.darkRim : null,
        ),
      ),
    );
    return SizedBox(
      width: width,
      height: 24,
      child: Center(
        child: selected ? face : ColorFiltered(colorFilter: _grey, child: face),
      ),
    );
  }
}
