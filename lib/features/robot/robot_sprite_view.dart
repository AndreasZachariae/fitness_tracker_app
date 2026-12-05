import 'package:flutter/material.dart';

import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'robot_stage.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// A robot of a battle or the log, [width] wide (2.0.0). The pixel size is
/// a whole number of device pixels, so the art stays crisp.
class RobotSpriteView extends StatelessWidget {
  const RobotSpriteView({
    required this.robot,
    required this.width,
    this.mood = RobotMood.happy,
    this.flash = false,
    super.key,
  });

  final RobotSnapshot robot;
  final double width;
  final RobotMood mood;
  final bool flash;

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final unit =
        ((width / spriteWidth) * ratio).floorToDouble().clamp(1.0, 32.0) /
        ratio;
    final asleep = robot.battery == Battery.emergency;
    final look = RobotLook(
      stages: robot.stages,
      mood: asleep && mood == RobotMood.happy ? RobotMood.sleeping : mood,
      rust: rustFor(robot.battery),
      powered: !asleep,
    );
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: spriteWidth * unit,
      height: spriteHeight * unit,
      child: CustomPaint(
        painter: RolePainter(
          composeRobot(look),
          RobotColors.of(robot.paint, robot.battery),
          flash: flash,
          rim: dark ? RobotColors.darkRim : null,
        ),
      ),
    );
  }
}
