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
/// program and modules as symbols. Only what the robot code holds, plus
/// the [streak] of the own robot.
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
    final battery = BatteryStatus(robot.battery, robot.batteryLevel);
    final style = text.labelLarge?.copyWith(fontWeight: FontWeight.w600);
    Widget stat(StatSymbol symbol, String value) =>
        StatLabel(symbol, value, style: style, battery: battery);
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
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            stat(StatSymbol.hitPoints, '${robot.hitPoints}'),
                            stat(
                              StatSymbol.precision,
                              formatPercent(robot.precision),
                            ),
                            stat(StatSymbol.luck, formatPercent(robot.luck)),
                            stat(
                              StatSymbol.initiative,
                              formatPercent(baseStartChance + robot.startBonus),
                            ),
                            stat(
                              StatSymbol.battery,
                              S.batteryQuarters(robot.batteryLevel),
                            ),
                            if (streak case final weeks?)
                              stat(StatSymbol.streak, S.statStreakShort(weeks)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LoadoutIcons(
                          program: robot.program,
                          passives: robot.passives,
                          size: 18,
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
