import 'package:flutter/material.dart';

import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/stats.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// The robot tab symbol (2.0.0, chosen by the human): the robot's real
/// pixel face. In colour when the tab is selected, grey otherwise, like the
/// other symbols that are only coloured when selected.
///
/// The head itself is about as tall as the other tab symbols (24 dp box);
/// the antenna sticks out above it (wish of the human after the phone test)
/// without moving the label.
class RobotIcon extends StatelessWidget {
  const RobotIcon({this.selected = false, super.key});

  final bool selected;

  static final _head = robotHead();

  /// Rows of the antenna above the head.
  static const _antennaRows = 8;

  /// Wanted size of one sprite pixel: the head (19 rows) about 21 dp.
  static const _unit = 21 / 19;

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
    final unit = (_unit * ratio).roundToDouble().clamp(1.0, 8.0) / ratio;
    final headTop =
        (((24 - (rows - _antennaRows) * unit) / 2) * ratio).roundToDouble() /
        ratio;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final face = CustomPaint(
      size: Size(cols * unit, rows * unit),
      painter: RolePainter(
        _head,
        RobotColors.of(PaintJob.steel, Battery.full),
        rim: dark ? RobotColors.darkRim : null,
      ),
    );
    return SizedBox(
      width: cols * unit,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: headTop - _antennaRows * unit,
            child: selected
                ? face
                : ColorFiltered(colorFilter: _grey, child: face),
          ),
        ],
      ),
    );
  }
}
