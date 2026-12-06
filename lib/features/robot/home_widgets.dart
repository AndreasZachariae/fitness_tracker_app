import 'dart:math' as math;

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
import 'sprites/robot_sprite.dart' show spriteHeight, spriteWidth;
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

/// Size of a widget picture in dp: the size the launcher reported for it
/// (eighth phone test: the picture fills its cells), otherwise about the
/// cells of a phone.
Size homeWidgetCanvas(HomeWidgetSize size, [Size? reported]) {
  if (reported != null && reported.width >= 60 && reported.height >= 40) {
    return Size(
      reported.width.clamp(60, 640).roundToDouble(),
      reported.height.clamp(40, 640).roundToDouble(),
    );
  }
  return switch (size) {
    HomeWidgetSize.small => const Size(180, 90),
    HomeWidgetSize.medium => const Size(180, 190),
    HomeWidgetSize.large => const Size(370, 190),
  };
}

/// The picture of one widget; the layout follows the size it gets.
class HomeWidgetView extends StatelessWidget {
  const HomeWidgetView({required this.size, required this.data, super.key});

  final HomeWidgetSize size;
  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainer],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, box) => switch (size) {
            HomeWidgetSize.small => _Small(data, box),
            HomeWidgetSize.medium => _Medium(data, box),
            HomeWidgetSize.large => _Large(data, box),
          },
        ),
      ),
    );
  }
}

/// "Do, 18:30"
String _nextText(DateTime at) =>
    '${formatWeekdayShort(at)}, ${formatClockTime(at)}';

/// Width of a robot sprite that fits [height] and [maxWidth].
double _spriteWidth(double height, double maxWidth) =>
    (height * spriteWidth / spriteHeight).clamp(24.0, maxWidth);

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

/// The values as a column, as many as fit into [height].
Widget _stats(
  BuildContext context,
  HomeWidgetData data,
  double height, {
  double size = 16,
  bool hitPointsFirst = true,
}) {
  const gap = 6.0;
  final rowHeight = size * 1.4;
  final all = [
    if (hitPointsFirst)
      _stat(
        context,
        StatSymbol.hitPoints,
        '${data.hitPoints}/${data.maxHitPoints}',
        size: size,
      ),
    _stat(
      context,
      StatSymbol.battery,
      S.batteryQuarters(data.battery.level),
      battery: data.battery,
      size: size,
    ),
    _stat(
      context,
      StatSymbol.streak,
      S.statStreakShort(data.streak),
      size: size,
    ),
    if (!hitPointsFirst)
      _stat(
        context,
        StatSymbol.hitPoints,
        '${data.hitPoints}/${data.maxHitPoints}',
        size: size,
      ),
  ];
  final fit = ((height + gap) / (rowHeight + gap)).floor().clamp(1, all.length);
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, row) in all.take(fit).indexed) ...[
        if (i > 0) const SizedBox(height: gap),
        row,
      ],
    ],
  );
}

/// The name, never cut: a long one (up to 20 characters) gets smaller.
Widget _name(BuildContext context, HomeWidgetData data, {double size = 16}) =>
    FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        data.robot.name,
        maxLines: 1,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontSize: size, fontWeight: FontWeight.w700),
      ),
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

/// The next training in one line with a calendar symbol.
Widget _nextLine(BuildContext context, HomeWidgetData data) {
  final theme = Theme.of(context);
  final next = data.next;
  return Row(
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
  );
}

/// Small (2 × 1): the face, battery, streak and – if there is room – hit
/// points.
class _Small extends StatelessWidget {
  const _Small(this.data, this.box);

  final HomeWidgetData data;
  final BoxConstraints box;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      // The face (40 × 25 sprite pixels) takes at most 40 % of the width.
      RobotFaceView(
        robot: data.robot,
        height: math.min(box.maxHeight * 0.8, box.maxWidth * 0.4 / 1.6),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _stats(
          context,
          data,
          box.maxHeight,
          size: 15,
          hitPointsFirst: false,
        ),
      ),
      if (data.challenger != null)
        const Align(alignment: Alignment.topRight, child: _ChallengeDot()),
    ],
  );
}

/// Medium (2 × 2): name, robot, values and the next training.
class _Medium extends StatelessWidget {
  const _Medium(this.data, this.box);

  final HomeWidgetData data;
  final BoxConstraints box;

  @override
  Widget build(BuildContext context) => Column(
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
        child: LayoutBuilder(
          builder: (context, inner) => Row(
            children: [
              RobotSpriteView(
                robot: data.robot,
                width: _spriteWidth(inner.maxHeight, inner.maxWidth * 0.55),
              ),
              const SizedBox(width: 12),
              Expanded(child: _stats(context, data, inner.maxHeight)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 6),
      _nextLine(context, data),
    ],
  );
}

/// Large (4 × 2): robot, name over the whole width, values, next training
/// with the plan, challenger or record, free skill points.
class _Large extends StatelessWidget {
  const _Large(this.data, this.box);

  final HomeWidgetData data;
  final BoxConstraints box;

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
            Text(title, style: label, maxLines: 1),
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
        RobotSpriteView(
          robot: data.robot,
          width: _spriteWidth(box.maxHeight, box.maxWidth * 0.3),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _name(context, data, size: 18),
              const SizedBox(height: 6),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: LayoutBuilder(
                        builder: (context, inner) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _stats(
                                context,
                                data,
                                inner.maxHeight - 20,
                              ),
                            ),
                            if (data.skillPoints > 0)
                              Text(
                                S.widgetSkillPoints(data.skillPoints),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      // Low widgets: one line less per block.
                      child: LayoutBuilder(
                        builder: (context, inner) {
                          final roomy = inner.maxHeight >= 110;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              block(
                                S.widgetNextTraining,
                                next == null
                                    ? S.widgetNoTrainingShort
                                    : _nextText(next.at),
                                roomy ? next?.plan : null,
                              ),
                              if (data.challenger case final name?)
                                block(
                                  S.challengeHeading,
                                  name,
                                  roomy ? S.challengeOpen : null,
                                  color: scheme.primary,
                                )
                              else
                                block(
                                  S.robotRecordLabel,
                                  S.widgetRecord(
                                    data.wins,
                                    data.losses,
                                    data.draws,
                                  ),
                                  null,
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
