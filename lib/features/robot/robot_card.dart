import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'robot_icons.dart';
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// Size of the shared card of [robot] in logical pixels (2.0.0, before the
/// release): taller with a longer program or more modules. Shared as a
/// picture with three times as many pixels.
Size robotCardSizeFor(RobotSnapshot robot) => Size(
  360,
  440.0 + 24 * robot.program.length + (robot.passives.length > 2 ? 36 : 0),
);

/// The robot as a picture for messengers (2.0.0, wish of the human: the
/// robot, its values, the battle program and the modules). Only what the
/// robot code holds, no training data.
class RobotCard extends StatelessWidget {
  const RobotCard({required this.robot, required this.appName, super.key});

  final RobotSnapshot robot;
  final String appName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final values = programValues(robot.program, robot.strengths);
    final battery = BatteryStatus(robot.battery, robot.batteryLevel);
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        s,
        style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
    Widget stat(StatSymbol symbol, String value, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          StatIcon(symbol, size: 18, battery: battery),
          const SizedBox(width: 8),
          Text(value, style: text.titleMedium),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [scheme.primaryContainer, scheme.surfaceContainerLow],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  appName,
                  style: text.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const SwordsIcon(size: 16),
                const SizedBox(width: 4),
                Text(S.robotCardChallenge, style: text.labelMedium),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              robot.name,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                RobotSpriteView(robot: robot, width: 132),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      stat(
                        StatSymbol.hitPoints,
                        '${robot.hitPoints}',
                        S.statHitPoints,
                      ),
                      stat(
                        StatSymbol.precision,
                        formatPercent(robot.precision),
                        S.statPrecision,
                      ),
                      stat(
                        StatSymbol.luck,
                        formatPercent(robot.luck),
                        S.statLuck,
                      ),
                      stat(
                        StatSymbol.initiative,
                        formatPercent(baseStartChance + robot.startBonus),
                        S.statInitiative,
                      ),
                      stat(
                        StatSymbol.battery,
                        S.batteryQuarters(robot.batteryLevel),
                        S.statBattery,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            heading(S.robotProgram),
            for (final (i, a) in robot.program.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      child: Text('${i + 1}.', style: text.bodySmall),
                    ),
                    Icon(actionIcon(a), size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        a == null ? S.robotWait : S.robotAction(a),
                        style: text.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (values[i] case final v?) ...[
                      StatIcon(
                        a!.heals ? StatSymbol.heal : StatSymbol.damage,
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text('$v', style: text.labelLarge),
                    ],
                  ],
                ),
              ),
            heading(S.robotCardModules),
            if (robot.passives.isEmpty)
              Text(S.robotCardNoModules, style: text.bodySmall)
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final m in robot.passives)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            moduleIcon(m),
                            size: 16,
                            color: scheme.onTertiaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            S.robotModule(m),
                            style: text.labelMedium?.copyWith(
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            const Spacer(),
            Text(
              S.robotCardHint(appName),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
