import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/home_bridge.dart';
import '../../core/l10n/strings_de.dart';
import '../../domain/models/models.dart';
import '../../domain/reminders.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'robot_fight.dart';
import 'robot_page.dart' show maxHitPointsOf;
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// What the home screen widgets show (2.0.0, wish of the human: the robot,
/// battery, hit points, streak and the next training; plus the challenger,
/// the record and free skill points).
final class HomeWidgetData {
  const HomeWidgetData({
    required this.robot,
    required this.hitPoints,
    required this.maxHitPoints,
    required this.battery,
    required this.streak,
    required this.next,
    required this.challenger,
    required this.wins,
    required this.losses,
    required this.draws,
    required this.skillPoints,
  });

  final RobotSnapshot robot;
  final int hitPoints;
  final int maxHitPoints;
  final BatteryStatus battery;

  /// Weeks in a row with training.
  final int streak;

  /// The next planned training of an active plan, if any.
  final ({DateTime at, String plan})? next;

  /// Name of a challenger that waits for its battle, if any.
  final String? challenger;

  final int wins;
  final int losses;
  final int draws;

  /// Free skill points.
  final int skillPoints;
}

/// The data of the widgets at [now].
HomeWidgetData homeWidgetDataOf({
  required RobotStatus status,
  required Loadout loadout,
  required RobotState state,
  required List<RobotBattle> battles,
  required List<Plan> plans,
  required List<PlanScheduleEntry> schedules,
  required DateTime now,
}) {
  final next = nextPlannedTraining(
    now: now,
    plans: [
      for (final p in plans)
        (
          p,
          [
            for (final e in schedules)
              if (e.planId == p.id) e,
          ],
        ),
    ],
  );
  final counted = battles.where(countsForRecord).toList();
  int count(BattleOutcome o) => counted.where((b) => b.outcome == o).length;
  final challenger = currentChallenger(state);
  return HomeWidgetData(
    robot: snapshotOf(status, loadout, state),
    hitPoints: loadout.hitPoints,
    maxHitPoints: maxHitPointsOf(loadout),
    battery: status.battery,
    streak: status.streak,
    next: next == null ? null : (at: next.at, plan: next.plan.name),
    challenger: challenger != null && !state.challengeFought
        ? challenger.name
        : null,
    wins: count(BattleOutcome.win),
    losses: count(BattleOutcome.loss),
    draws: count(BattleOutcome.draw),
    skillPoints: loadout.availablePoints,
  );
}

/// Size of each widget picture in logical pixels: about the size of the
/// cells on a phone, so that the text keeps its size.
Size homeWidgetSize(HomeWidgetSize size) => switch (size) {
  HomeWidgetSize.small => const Size(180, 84),
  HomeWidgetSize.medium => const Size(180, 180),
  HomeWidgetSize.large => const Size(368, 180),
};

/// The picture of one widget.
class HomeWidgetView extends StatelessWidget {
  const HomeWidgetView({required this.size, required this.data, super.key});

  final HomeWidgetSize size;
  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainer],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: switch (size) {
          HomeWidgetSize.small => _Small(data),
          HomeWidgetSize.medium => _Medium(data),
          HomeWidgetSize.large => _Large(data),
        },
      ),
    );
  }
}

/// "Do, 18:30"
String _nextText(DateTime at) =>
    '${formatWeekdayShort(at)}, ${formatClockTime(at)}';

Widget _stat(
  BuildContext context,
  StatSymbol symbol,
  String text, {
  BatteryStatus? battery,
  double size = 16,
}) {
  final style = Theme.of(context).textTheme.titleSmall
      ?.copyWith(fontSize: size, fontWeight: FontWeight.w600);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      StatIcon(symbol, size: size, battery: battery),
      const SizedBox(width: 6),
      // Big numbers (a long streak) get smaller instead of cut off.
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(text, style: style, maxLines: 1),
        ),
      ),
    ],
  );
}

Widget _name(BuildContext context, HomeWidgetData data, {double size = 15}) =>
    Text(
      data.robot.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontSize: size, fontWeight: FontWeight.w700),
    );

/// A waiting challenger: crossed swords in a dot.
class _ChallengeDot extends StatelessWidget {
  const _ChallengeDot();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
      child: IconTheme(
        data: IconThemeData(color: scheme.onPrimary),
        child: const SwordsIcon(size: 14),
      ),
    );
  }
}

/// 2 × 1: the robot, battery and streak.
class _Small extends StatelessWidget {
  const _Small(this.data);

  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      RobotFaceView(robot: data.robot, height: 44),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stat(
              context,
              StatSymbol.battery,
              S.batteryQuarters(data.battery.level),
              battery: data.battery,
            ),
            const SizedBox(height: 6),
            _stat(context, StatSymbol.streak, S.statStreakShort(data.streak)),
          ],
        ),
      ),
      if (data.challenger != null)
        const Align(alignment: Alignment.topRight, child: _ChallengeDot()),
    ],
  );
}

/// 2 × 2: name, robot, hit points, battery, streak and the next training.
class _Medium extends StatelessWidget {
  const _Medium(this.data);

  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = data.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _name(context, data)),
            if (data.challenger != null) const _ChallengeDot(),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Row(
            children: [
              RobotSpriteView(robot: data.robot, width: 62),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _stat(
                      context,
                      StatSymbol.hitPoints,
                      '${data.hitPoints}/${data.maxHitPoints}',
                    ),
                    const SizedBox(height: 6),
                    _stat(
                      context,
                      StatSymbol.battery,
                      S.batteryQuarters(data.battery.level),
                      battery: data.battery,
                    ),
                    const SizedBox(height: 6),
                    _stat(
                      context,
                      StatSymbol.streak,
                      S.statStreakShort(data.streak),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.event, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                next == null ? S.widgetNoTraining : _nextText(next.at),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 4 × 2: everything – robot, values, next training, challenger or record.
class _Large extends StatelessWidget {
  const _Large(this.data);

  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final value = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final next = data.next;
    Widget block(String title, String line1, String? line2, {Color? color}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: label),
            Text(
              line1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: value?.copyWith(color: color),
            ),
            if (line2 != null)
              Text(
                line2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
          ],
        );
    return Row(
      children: [
        RobotSpriteView(robot: data.robot, width: 100),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _name(context, data, size: 16),
              const Spacer(),
              _stat(
                context,
                StatSymbol.hitPoints,
                '${data.hitPoints}/${data.maxHitPoints}',
              ),
              const SizedBox(height: 6),
              _stat(
                context,
                StatSymbol.battery,
                S.batteryQuarters(data.battery.level),
                battery: data.battery,
              ),
              const SizedBox(height: 6),
              _stat(context, StatSymbol.streak, S.statStreakShort(data.streak)),
              const Spacer(),
              if (data.skillPoints > 0)
                Text(
                  S.widgetSkillPoints(data.skillPoints),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 128,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              block(
                S.widgetNextTraining,
                next == null ? S.widgetNoTrainingShort : _nextText(next.at),
                next?.plan,
              ),
              if (data.challenger case final name?)
                block(
                  S.challengeHeading,
                  name,
                  S.challengeOpen,
                  color: scheme.primary,
                )
              else
                block(
                  S.robotRecordLabel,
                  S.widgetRecord(data.wins, data.losses, data.draws),
                  null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
