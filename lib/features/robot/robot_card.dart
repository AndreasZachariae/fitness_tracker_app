import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'loadout_icons.dart';
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// Size of the shared robot card in logical pixels (2.0.0): landscape and
/// small, like a message preview. Shared with three times as many pixels.
const robotCardSize = Size(340, 204);

/// The robot as a picture for messengers (2.0.0, eighth phone test: compact
/// like the opponent's box in a battle): name, robot, values as symbols,
/// program and modules as symbols, where the code goes. Only what the
/// robot code holds, plus the [streak] of the own robot.
class RobotCard extends StatelessWidget {
  const RobotCard({
    required this.robot,
    required this.appName,
    this.streak,
    super.key,
  });

  final RobotSnapshot robot;
  final String appName;

  /// Weeks in a row with training; not part of the robot code.
  final int? streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final hint = text.labelMedium?.copyWith(color: scheme.onSurfaceVariant);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainerLow],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  appName,
                  style: text.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const SwordsIcon(size: 14),
                const SizedBox(width: 4),
                Text(S.robotCardChallenge, style: text.labelMedium),
              ],
            ),
            Text(
              robot.name,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RobotSpriteView(robot: robot, width: 96),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RobotValues(robot: robot, streak: streak),
                        const SizedBox(height: 10),
                        LoadoutIcons(
                          program: robot.program,
                          passives: robot.passives,
                          mods: robot.mods,
                          size: 18,
                        ),
                        const Spacer(),
                        // Where the code from the message goes.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(S.robotCardPaste, style: hint),
                              Icon(
                                Icons.arrow_forward,
                                size: 14,
                                color: hint?.color,
                              ),
                              Text(S.robotCardPasteWhere, style: hint),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The battle values of [robot] as symbols with numbers (2.0.0): the shared
/// card and the large home screen widget.
class RobotValues extends StatelessWidget {
  const RobotValues({
    required this.robot,
    this.streak,
    this.hitPoints,
    this.spacing = 12,
    super.key,
  });

  final RobotSnapshot robot;

  /// Weeks in a row with training; not part of the robot code.
  final int? streak;

  /// Instead of the plain number, e.g. "11/13".
  final String? hitPoints;

  final double spacing;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w600);
    final battery = BatteryStatus(robot.battery, robot.batteryLevel);
    Widget stat(StatSymbol symbol, String value) =>
        StatLabel(symbol, value, style: style, battery: battery);
    return Wrap(
      spacing: spacing,
      runSpacing: 4,
      children: [
        stat(StatSymbol.hitPoints, hitPoints ?? '${robot.hitPoints}'),
        stat(StatSymbol.precision, formatPercent(robot.precision)),
        stat(StatSymbol.luck, formatPercent(robot.luck)),
        stat(
          StatSymbol.initiative,
          formatPercent(baseStartChance + robot.startBonus),
        ),
        stat(StatSymbol.battery, S.batteryQuarters(robot.batteryLevel)),
        if (streak case final weeks?)
          stat(StatSymbol.streak, S.statStreakShort(weeks)),
      ],
    );
  }
}
