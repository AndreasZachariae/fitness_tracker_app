import 'package:flutter/material.dart';

import '../../domain/robot/paint_jobs.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// The robot tab symbol (2.0.0, chosen by the human): the robot's real
/// pixel face. In colour when the tab is selected, grey otherwise, like the
/// other symbols that are only coloured when selected.
///
/// Antenna included, it is as tall as the other tab symbols (24 dp box;
/// second phone test): the biggest whole number of device pixels per sprite
/// pixel that fits.
class RobotIcon extends StatelessWidget {
  const RobotIcon({this.selected = false, super.key});

  final bool selected;

  static final _head = robotHead();

  /// Height of the other tab symbols.
  static const _box = 24.0;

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
    final rows = _head.length;
    // Whole device pixels per sprite pixel keep it crisp.
    final unit = (_box / rows * ratio).floorToDouble().clamp(1.0, 8.0) / ratio;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final face = CustomPaint(
      size: Size(cols * unit, rows * unit),
      painter: RolePainter(
        _head,
        RobotColors.of(PaintJob.steel),
        rim: dark ? RobotColors.darkRim : null,
      ),
    );
    return SizedBox(
      width: cols * unit,
      height: _box,
      child: Center(
        child: selected ? face : ColorFiltered(colorFilter: _grey, child: face),
      ),
    );
  }
}
