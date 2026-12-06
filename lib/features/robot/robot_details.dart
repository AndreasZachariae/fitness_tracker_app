import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/regions.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/stats.dart';
import 'robot_icons.dart';
import 'stat_icons.dart';

/// Details of a battle value, all built the same way (2.0.0, wish of the
/// human): a short sentence what it is, the current value in bold with how
/// it is made up, then the rule.
Future<void> showValueSheet(
  BuildContext context, {
  required Widget icon,
  required String title,
  required String what,
  required String value,
  StatSymbol? valueSymbol,
  String? basis,
  List<EffectLine> effects = const [],
  List<String> rules = const [],
  Widget? extra,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          key: const ValueKey('value-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                icon,
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 8),
            Text(what, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  if (valueSymbol != null) ...[
                    statSpan(
                      valueSymbol,
                      size:
                          (theme.textTheme.headlineSmall?.fontSize ?? 24) * 0.9,
                    ),
                    const TextSpan(text: ' '),
                  ],
                  TextSpan(
                    text: value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (basis != null)
                    TextSpan(
                      text: '  $basis',
                      style: theme.textTheme.bodyLarge,
                    ),
                ],
              ),
            ),
            for (final e in effects)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: EffectRow(e, style: theme.textTheme.bodyLarge),
              ),
            const SizedBox(height: 12),
            for (final r in rules)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(r, style: muted),
              ),
            ?extra,
          ],
        ),
      ),
    );
  },
);

/// "🎯 −15 % Trefferchance".
class EffectRow extends StatelessWidget {
  const EffectRow(this.effect, {this.style, super.key});

  final EffectLine effect;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final symbol = effect.symbol;
    // Without a symbol the text starts at the left edge (no bullet).
    if (symbol == null) return Text(effect.text, style: style);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2, right: 8),
          child: StatIcon(symbol, size: 16),
        ),
        Expanded(child: Text(effect.text, style: style)),
      ],
    );
  }
}

void showHitPointsSheet(BuildContext context, RobotStatus robot, Loadout l) {
  final parts = <String>[
    if (robot.trainingsInWindow > 0)
      S.statPlus(
        '${robot.baseHitPoints - baseHitPoints}',
        S.statTrainingsInWindow(robot.trainingsInWindow),
      ),
    if (l.has(RobotModule.extraBattery))
      S.statPlus(
        '$extraBatteryHitPoints',
        S.robotModule(RobotModule.extraBattery),
      ),
    if (robot.hitPointPenalty > 0)
      S.statMinus('${robot.hitPointPenalty}', S.statBattery),
  ];
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.hitPoints, size: 24),
    title: S.statHitPoints,
    what: S.statHitPointsWhat,
    value: '${l.hitPoints}',
    basis: S.statBasis('$baseHitPoints', parts),
    rules: const [S.statHitPointsRule],
  );
}

void showBatterySheet(BuildContext context, RobotStatus robot) {
  final b = robot.battery;
  showValueSheet(
    context,
    icon: StatIcon(StatSymbol.battery, size: 24, battery: b),
    title: S.statBattery,
    what: S.statBatteryWhat,
    value: S.batteryQuarters(b.level),
    basis: '(${S.robotBatteryState(b.phase)})',
    effects: [
      (symbol: StatSymbol.damage, text: S.statBatteryCap(b.strengthCap)),
      if (robot.precisionPenalty > 0)
        (
          symbol: StatSymbol.precision,
          text: S.statBatteryPrecision(formatPercent(robot.precisionPenalty)),
        ),
      if (robot.hitPointPenalty > 0)
        (
          symbol: StatSymbol.hitPoints,
          text: S.statBatteryHitPoints(robot.hitPointPenalty),
        ),
    ],
    rules: const [
      S.statBatteryRule,
      S.statBatteryCapRule,
      S.statBatteryDrainRule,
    ],
  );
}

void showPrecisionSheet(BuildContext context, RobotStatus robot, Loadout l) {
  final weeks = robot.basePrecision - precisionBase;
  final parts = <String>[
    if (weeks > 0) S.statPlus(formatPercent(weeks), S.statStreak(robot.streak)),
    if (l.has(RobotModule.targetSensor))
      S.statPlus(
        formatPercent(targetSensorPrecision),
        S.robotModule(RobotModule.targetSensor),
      ),
    if (robot.precisionPenalty > 0)
      S.statMinus(formatPercent(robot.precisionPenalty), S.statBattery),
  ];
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.precision, size: 24),
    title: S.statPrecision,
    what: S.statPrecisionWhat,
    value: formatPercent(l.precision),
    basis: S.statBasis(formatPercent(precisionBase), parts),
    rules: const [S.statPrecisionRule],
  );
}

void showLuckSheet(BuildContext context, RobotStatus robot) {
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.luck, size: 24),
    title: S.statLuck,
    what: S.statLuckWhat,
    value: formatPercent(robot.luck),
    basis: S.statBasis(formatPercent(luckBase), [
      if (robot.recordsInWindow > 0)
        S.statPlus(
          formatPercent(robot.luck - luckBase),
          S.statRecords(robot.recordsInWindow),
        ),
    ]),
    rules: const [S.statLuckRule],
  );
}

void showInitiativeSheet(BuildContext context, RobotStatus robot, Loadout l) {
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.initiative, size: 24),
    title: S.statInitiative,
    what: S.statInitiativeWhat,
    value: formatPercent(baseStartChance + l.initiative),
    basis: S.statBasis(formatPercent(baseStartChance), [
      if (robot.cardioMinutes > 0)
        S.statPlus(
          formatPercent(initiativeBonus(robot.cardioMinutes)),
          S.statCardio(robot.cardioMinutes),
        ),
      if (l.has(RobotModule.turboFan))
        S.statPlus(
          formatPercent(turboFanStartChance),
          S.robotModule(RobotModule.turboFan),
        ),
    ]),
    rules: const [S.statInitiativeRule, S.statInitiativeBattleRule],
  );
}

void showStreakSheet(BuildContext context, RobotStatus robot) {
  final bonus = robot.basePrecision - precisionBase;
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.streak, size: 24),
    title: S.statStreakName,
    what: S.statStreakWhat,
    value: S.statStreakWeeks(robot.streak),
    effects: [
      if (bonus > 0)
        (
          symbol: StatSymbol.precision,
          text: S.statStreakPrecision(formatPercent(bonus)),
        ),
    ],
    rules: const [S.statStreakRule],
  );
}

/// A body region with its attack: damage (or healing) in bold, the extra
/// effects, then where the value comes from.
void showRegionSheet(
  BuildContext context,
  RobotStatus robot,
  RobotRegion region,
) {
  final action = RobotAction.attackOf(region);
  final strength = robot.strengths[region]!;
  final fromShares = robot.shareStrength(region);
  final value = action.baseValue(strength)!;
  final name = S.category(region.category);
  final healing = action == RobotAction.sixpackBattery;
  final window = robot.window;
  String day(LocalDate d) => formatShortDate(d.toLocalDateTime());
  showValueSheet(
    context,
    icon: Icon(actionIcon(action)),
    title: S.robotRegionSheetTitle(name, S.robotAction(action)),
    what: healing ? S.robotHealWhat : S.robotDamageWhat,
    value: healing ? S.robotHealing(value) : S.robotDamage(value),
    valueSymbol: healing ? StatSymbol.heal : StatSymbol.damage,
    effects: S.robotActionEffects(action),
    rules: [
      S.regionBase(fromShares, region.category, robot.shares.percent(region)),
      if (fromShares > strength)
        S.regionCapped(
          robot.battery.level,
          robot.battery.strengthCap,
          fromShares,
        ),
      if (S.regionBonus(action).isNotEmpty) S.regionBonus(action),
      S.regionThresholds,
      if (window != null)
        (robot.windowFrozen ? S.robotWindowFrozen : S.robotWindow)(
          day(window.from),
          day(window.to),
        ),
      if (robot.uncategorized > 0) S.robotUncategorized(robot.uncategorized),
    ],
    extra: robot.uncategorized > 0
        ? Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.exercises);
              },
              child: const Text(S.robotToExercises),
            ),
          )
        : null,
  );
}
