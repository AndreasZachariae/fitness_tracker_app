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

/// Details of a battle value, all built the same way (2.0.0; short and with
/// symbols since the twelfth phone test): what it is in one line, the value
/// in bold, how it is made up line by line, the effects, then the rules,
/// each on its own line with its symbol.
Future<void> showValueSheet(
  BuildContext context, {
  required Widget icon,
  required String title,
  required String what,
  required String value,
  StatSymbol? valueSymbol,
  List<EffectLine> parts = const [],
  List<EffectLine> effects = const [],
  List<EffectLine> rules = const [],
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
            const SizedBox(height: 4),
            Text(what, style: muted),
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
                ],
              ),
            ),
            for (final p in parts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: EffectRow(p, style: theme.textTheme.bodyLarge),
              ),
            for (final e in effects)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: EffectRow(e, style: theme.textTheme.bodyLarge),
              ),
            if (rules.isNotEmpty || extra != null) const Divider(height: 24),
            ?extra,
            for (final r in rules)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: EffectRow(r, style: muted),
              ),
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

EffectLine _line(String text, [StatSymbol? symbol]) =>
    (symbol: symbol, text: text);

void showHitPointsSheet(BuildContext context, RobotStatus robot, Loadout l) {
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.hitPoints, size: 24),
    title: S.statHitPoints,
    what: S.infoHitPoints,
    value: '${l.hitPoints}',
    valueSymbol: StatSymbol.hitPoints,
    parts: [
      _line(S.infoBase('$baseHitPoints')),
      if (robot.trainingsInWindow > 0)
        _line(
          S.infoPart(
            '+${robot.baseHitPoints - baseHitPoints}',
            S.infoTrainings(robot.trainingsInWindow),
          ),
        ),
      if (l.has(RobotModule.extraBattery))
        _line(
          S.infoPart(
            '+$extraBatteryHitPoints',
            S.robotModule(RobotModule.extraBattery),
          ),
        ),
      if (robot.hitPointPenalty > 0)
        _line(
          S.infoPart('−${robot.hitPointPenalty}', S.infoBatteryPenalty),
          StatSymbol.battery,
        ),
    ],
    rules: [
      _line(S.infoHitPointsRule, StatSymbol.hitPoints),
      _line(S.infoBatteryHitPoints, StatSymbol.battery),
    ],
  );
}

void showBatterySheet(BuildContext context, RobotStatus robot) {
  final b = robot.battery;
  showValueSheet(
    context,
    icon: StatIcon(StatSymbol.battery, size: 24, battery: b),
    title: S.statBattery,
    what: S.infoBattery,
    value: S.batteryQuarters(b.level),
    parts: [_line(S.robotBatteryState(b.phase))],
    extra: _BatteryTable(current: b),
    rules: [
      _line(S.infoBatteryCharge, StatSymbol.streak),
      _line(S.infoBatteryDrain),
    ],
  );
}

/// What every charge of the battery does: the highest stage, the penalties
/// (twelfth phone test: pictures instead of text; 2.1.1: always by the
/// charge, also while it charges). The current charge is marked.
class _BatteryTable extends StatelessWidget {
  const _BatteryTable({required this.current});

  final BatteryStatus current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodyMedium;
    return Column(
      key: const ValueKey('battery-table'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.infoBatteryTable, style: theme.textTheme.titleSmall),
        const SizedBox(height: 6),
        for (var level = batteryQuarters; level >= 0; level--)
          Builder(
            builder: (context) {
              final status = BatteryStatus(
                level == 0 ? Battery.rusted : Battery.draining,
                level,
              );
              final here = level == current.level;
              final penalty = status.drained;
              return Container(
                key: ValueKey('battery-row-$level'),
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: here ? scheme.primaryContainer : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    StatIcon(StatSymbol.battery, size: 20, battery: status),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 40,
                      child: Text(
                        S.infoBatteryLevel(level),
                        style: style?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        children: [
                          StatLabel(
                            StatSymbol.damage,
                            S.infoStageMax(status.strengthCap),
                            style: style,
                          ),
                          if (penalty == 0)
                            Text(S.infoNoPenalty, style: style)
                          else ...[
                            StatLabel(
                              StatSymbol.precision,
                              '−${formatPercent(penalty * drainPrecisionPenalty)}',
                              style: style,
                            ),
                            StatLabel(
                              StatSymbol.hitPoints,
                              '−${penalty * drainHitPointPenalty}',
                              style: style,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 4),
      ],
    );
  }
}

void showPrecisionSheet(BuildContext context, RobotStatus robot, Loadout l) {
  final weeks = robot.basePrecision - precisionBase;
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.precision, size: 24),
    title: S.statPrecision,
    what: S.infoPrecision,
    value: formatPercent(l.precision),
    valueSymbol: StatSymbol.precision,
    parts: [
      _line(S.infoBase(formatPercent(precisionBase))),
      if (weeks > 0)
        _line(
          S.infoPart(
            '+${formatPercent(weeks)}',
            S.infoStreakWeeks(robot.streak),
          ),
          StatSymbol.streak,
        ),
      if (l.has(RobotModule.targetSensor))
        _line(
          S.infoPart(
            '+${formatPercent(targetSensorPrecision)}',
            S.robotModule(RobotModule.targetSensor),
          ),
        ),
      if (robot.precisionPenalty > 0)
        _line(
          S.infoPart(
            '−${formatPercent(robot.precisionPenalty)}',
            S.infoBatteryPenalty,
          ),
          StatSymbol.battery,
        ),
    ],
    rules: [
      _line(S.infoPrecisionRule, StatSymbol.streak),
      _line(S.infoBatteryPrecision, StatSymbol.battery),
    ],
  );
}

void showLuckSheet(BuildContext context, RobotStatus robot) {
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.luck, size: 24),
    title: S.statLuck,
    what: S.infoLuck,
    value: formatPercent(robot.luck),
    valueSymbol: StatSymbol.luck,
    parts: [
      _line(S.infoBase(formatPercent(luckBase))),
      if (robot.recordsInWindow > 0)
        _line(
          S.infoPart(
            '+${formatPercent(robot.luck - luckBase)}',
            S.infoRecords(robot.recordsInWindow),
          ),
        ),
    ],
    rules: [_line(S.infoLuckRule, StatSymbol.luck), _line(S.infoLuckRecord)],
  );
}

void showInitiativeSheet(BuildContext context, RobotStatus robot, Loadout l) {
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.initiative, size: 24),
    title: S.statInitiative,
    what: S.infoInitiative,
    value: formatPercent(baseStartChance + l.initiative),
    valueSymbol: StatSymbol.initiative,
    parts: [
      _line(S.infoBase(formatPercent(baseStartChance))),
      if (robot.cardioMinutes > 0)
        _line(
          S.infoPart(
            '+${formatPercent(initiativeBonus(robot.cardioMinutes))}',
            S.infoCardio(robot.cardioMinutes),
          ),
        ),
      if (l.has(RobotModule.turboFan))
        _line(
          S.infoPart(
            '+${formatPercent(turboFanStartChance)}',
            S.robotModule(RobotModule.turboFan),
          ),
        ),
    ],
    rules: [
      _line(S.infoInitiativeRule, StatSymbol.initiative),
      _line(S.infoInitiativeBattle),
    ],
  );
}

void showStreakSheet(BuildContext context, RobotStatus robot) {
  final bonus = robot.basePrecision - precisionBase;
  showValueSheet(
    context,
    icon: const StatIcon(StatSymbol.streak, size: 24),
    title: S.statStreakName,
    what: S.infoStreak,
    value: S.statStreakWeeks(robot.streak),
    valueSymbol: StatSymbol.streak,
    effects: [
      if (bonus > 0)
        _line(
          S.statStreakPrecision(formatPercent(bonus)),
          StatSymbol.precision,
        ),
    ],
    rules: [
      _line(S.infoPrecisionRule, StatSymbol.precision),
      _line(S.infoBatteryCharge, StatSymbol.battery),
      _line(S.infoStreakRule),
    ],
  );
}

/// A body region with its attack: the damage in bold, then where it comes
/// from line by line – share, place, stage, battery – and the rule.
void showRegionSheet(
  BuildContext context,
  RobotStatus robot,
  RobotRegion region, {
  AttackMod? mod,
}) {
  final action = RobotAction.attackOf(region);
  final strength = robot.strengths[region]!;
  final fromShares = robot.shareStrength(region);
  final value = action.baseValue(strength);
  final name = S.category(region.category);
  final percent = robot.shares.percent(region);
  final window = robot.window;
  String day(LocalDate d) => formatShortDate(d.toLocalDateTime());
  showValueSheet(
    context,
    icon: Icon(actionIcon(action)),
    title: S.robotRegionSheetTitle(name, S.robotAction(action)),
    what: S.infoDamage,
    value: S.robotDamage(value),
    valueSymbol: StatSymbol.damage,
    parts: [
      _line(S.infoRegionShare(name, percent)),
      _line(
        fromShares == 0
            ? S.infoRegionNone
            : S.infoRegionRank(robot.shares.rank(region), fromShares),
      ),
      if (fromShares > strength)
        _line(
          S.infoRegionCap(robot.battery.level, robot.battery.strengthCap),
          StatSymbol.battery,
        ),
      _line(S.infoRegionDamage(strength, value), StatSymbol.damage),
      if (mod != null) _line(S.infoRegionMod(S.attackMod(mod))),
    ],
    rules: [
      _line(S.infoRegionRanks),
      if (window != null)
        _line(
          (robot.windowFrozen ? S.infoWindowFrozen : S.infoWindow)(
            day(window.from),
            day(window.to),
          ),
        ),
      if (robot.uncategorized > 0)
        _line(S.robotUncategorized(robot.uncategorized)),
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
