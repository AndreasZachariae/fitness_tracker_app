import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'robot_stage.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// A robot of a battle or the log, [width] wide (2.0.0). The pixel size is
/// a whole number of device pixels, so the art stays crisp. With [idle] it
/// moves in two frames like on the robot tab (antenna blinks, one pixel
/// bob), unless animations are off.
class RobotSpriteView extends StatefulWidget {
  const RobotSpriteView({
    required this.robot,
    required this.width,
    this.mood = RobotMood.happy,
    this.flash = false,
    this.idle = false,
    this.exact = false,
    super.key,
  });

  final RobotSnapshot robot;
  final double width;

  /// Exactly [width] instead of whole device pixels per sprite pixel (home
  /// screen widgets: as big as the space allows; at their density the
  /// small unevenness does not show).
  final bool exact;
  final RobotMood mood;
  final bool flash;
  final bool idle;

  @override
  State<RobotSpriteView> createState() => _RobotSpriteViewState();
}

class _RobotSpriteViewState extends State<RobotSpriteView> {
  Timer? _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(RobotSpriteView old) {
    super.didUpdateWidget(old);
    if (old.idle != widget.idle) _sync();
  }

  void _sync() {
    _timer?.cancel();
    _timer = widget.idle
        ? Timer.periodic(const Duration(milliseconds: 700), (_) {
            if (mounted) setState(() => _frame++);
          })
        : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final unit = widget.exact
        ? widget.width / spriteWidth
        : ((widget.width / spriteWidth) * ratio).floorToDouble().clamp(
                1.0,
                32.0,
              ) /
              ratio;
    final robot = widget.robot;
    final asleep = robot.battery == Battery.rusted;
    final animate =
        widget.idle &&
        !MediaQuery.disableAnimationsOf(context) &&
        widget.mood != RobotMood.damaged;
    final look = RobotLook(
      stages: robot.stages,
      mood: asleep && widget.mood == RobotMood.happy
          ? RobotMood.sleeping
          : widget.mood,
      rust: rustFor(robot.battery),
      powered: !asleep,
      bob: animate && (asleep ? _frame % 4 >= 2 : _frame.isOdd),
      antennaOn: !animate || _frame % 4 != 3,
    );
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: spriteWidth * unit,
      height: spriteHeight * unit,
      child: CustomPaint(
        painter: RolePainter(
          composeRobot(look),
          RobotColors.of(
            robot.paint,
            level: robot.batteryLevel,
            phase: robot.battery,
          ),
          flash: widget.flash,
          rim: dark ? RobotColors.darkRim : null,
        ),
      ),
    );
  }
}

/// Only the head of [robot] (2.0.0, the small home screen widget), as tall
/// as possible within [height].
class RobotFaceView extends StatelessWidget {
  const RobotFaceView({
    required this.robot,
    required this.height,
    this.exact = false,
    super.key,
  });

  final RobotSnapshot robot;
  final double height;

  /// Exactly [height] (see [RobotSpriteView.exact]).
  final bool exact;

  @override
  Widget build(BuildContext context) {
    final asleep = robot.battery == Battery.rusted;
    final rows = composeRobot(
      RobotLook(
        stages: robot.stages,
        mood: asleep ? RobotMood.sleeping : RobotMood.happy,
        rust: rustFor(robot.battery),
        powered: !asleep,
      ),
    ).sublist(0, 25).map((r) => r.substring(16, 56)).toList();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final unit = exact
        ? height / rows.length
        : (height / rows.length * ratio).floorToDouble().clamp(1.0, 32.0) /
              ratio;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: Size(rows.first.length * unit, rows.length * unit),
      painter: RolePainter(
        rows,
        RobotColors.of(
          robot.paint,
          level: robot.batteryLevel,
          phase: robot.battery,
        ),
        rim: dark ? RobotColors.darkRim : null,
      ),
    );
  }
}
