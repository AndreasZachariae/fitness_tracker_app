import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/home_bridge.dart';
import '../../core/l10n/strings_de.dart';
import '../../domain/models/models.dart';
import '../../domain/reminders.dart';
import '../../domain/robot/actions.dart' show programLength;
import '../../domain/robot/loadout.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'loadout_icons.dart';
import 'robot_card.dart' show RobotValues;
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
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Stack(
          children: [
            Positioned.fill(
              child: switch (size) {
                HomeWidgetSize.small => _Small(data),
                HomeWidgetSize.medium => _Medium(data),
                HomeWidgetSize.large => _Large(data),
              },
            ),
            // A waiting challenger: crossed swords in the corner.
            // (The small widget shows it in its bottom line.)
            if (data.challenger != null && size != HomeWidgetSize.small)
              const Positioned(top: 0, right: 0, child: _ChallengeDot()),
          ],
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
    math.min(height * spriteWidth / spriteHeight, maxWidth).clamp(16.0, 400.0);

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

/// [symbols] as a column of values, as many as fit into [height].
Widget _stats(
  BuildContext context,
  HomeWidgetData data,
  double height,
  List<StatSymbol> symbols, {
  double size = 16,
}) {
  const gap = 6.0;
  final rowHeight = size * 1.4;
  final fit = ((height + gap) / (rowHeight + gap)).floor().clamp(
    1,
    symbols.length,
  );
  Widget row(StatSymbol symbol) => switch (symbol) {
    StatSymbol.hitPoints => _stat(
      context,
      symbol,
      '${data.hitPoints}/${data.maxHitPoints}',
      size: size,
    ),
    StatSymbol.battery => _stat(
      context,
      symbol,
      S.batteryQuarters(data.battery.level),
      battery: data.battery,
      size: size,
    ),
    StatSymbol.streak => _stat(
      context,
      symbol,
      S.statStreakShort(data.streak),
      size: size,
    ),
    StatSymbol.precision => _stat(
      context,
      symbol,
      formatPercent(data.robot.precision),
      size: size,
    ),
    _ => _stat(context, symbol, formatPercent(data.robot.luck), size: size),
  };
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, symbol) in symbols.take(fit).indexed) ...[
        if (i > 0) const SizedBox(height: gap),
        row(symbol),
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

/// Height of the line with the next training.
const _nextHeight = 20.0;

/// The next training over the whole width: calendar, day and time, with
/// [plan] the plan's name; [trailing] at the right end (the record).
Widget _nextLine(
  BuildContext context,
  HomeWidgetData data, {
  bool plan = false,
  Widget? trailing,
}) {
  final theme = Theme.of(context);
  final next = data.next;
  final text = next == null
      ? S.widgetNoTraining
      : plan
      ? '${_nextText(next.at)} · ${next.plan}'
      : _nextText(next.at);
  return SizedBox(
    height: _nextHeight,
    child: Row(
      children: [
        Icon(Icons.event, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge,
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Small (2 × 1): a big face, battery and streak; below the next training.
class _Small extends StatelessWidget {
  const _Small(this.data);

  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              // The face (40 × 25 sprite pixels) takes up to 55 % of the
              // width.
              RobotFaceView(
                robot: data.robot,
                height: math.min(box.maxHeight, box.maxWidth * 0.55 / 1.6),
                exact: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _stats(context, data, box.maxHeight, const [
                  StatSymbol.battery,
                  StatSymbol.streak,
                ], size: 15),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 4),
      _nextLine(
        context,
        data,
        trailing: data.challenger == null
            ? null
            : const SizedBox(
                height: _nextHeight,
                child: FittedBox(child: _ChallengeDot()),
              ),
      ),
    ],
  );
}

/// Medium (2 × 2): name, a big robot with its values, the next training.
class _Medium extends StatelessWidget {
  const _Medium(this.data);

  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        // Room for the challenger dot.
        padding: EdgeInsets.only(right: data.challenger == null ? 0 : 30),
        child: _name(context, data),
      ),
      const SizedBox(height: 4),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) {
            const symbols = [
              StatSymbol.hitPoints,
              StatSymbol.battery,
              StatSymbol.streak,
              StatSymbol.precision,
            ];
            // Narrow and tall (ninth phone test: many launchers): the robot
            // big in the middle, the values in two rows below it.
            if (box.maxWidth < 170) {
              const gridHeight = 44.0;
              Widget cell(StatSymbol symbol) => Expanded(
                child: _stats(context, data, 20, [symbol], size: 14),
              );
              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: RobotSpriteView(
                        robot: data.robot,
                        width: _spriteWidth(
                          box.maxHeight - gridHeight - 6,
                          box.maxWidth,
                        ),
                        exact: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: gridHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [cell(symbols[0]), cell(symbols[1])]),
                        Row(children: [cell(symbols[2]), cell(symbols[3])]),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Row(
              children: [
                RobotSpriteView(
                  robot: data.robot,
                  // The values need about 72 dp next to it.
                  width: _spriteWidth(box.maxHeight, box.maxWidth - 80),
                  exact: true,
                ),
                const SizedBox(width: 10),
                Expanded(child: _stats(context, data, box.maxHeight, symbols)),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: 6),
      _nextLine(context, data),
    ],
  );
}

/// Large (4 × 2): a big robot; name, all values, program and modules as on
/// the shared card, the record; below the next training with the plan.
class _Large extends StatelessWidget {
  const _Large(this.data);

  final HomeWidgetData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final sprite = _spriteWidth(box.maxHeight, box.maxWidth * 0.42);
              final right = box.maxWidth - sprite - 14;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RobotSpriteView(
                    robot: data.robot,
                    width: sprite,
                    exact: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _LargeDetails(
                      data: data,
                      width: right,
                      height: box.maxHeight,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        _nextLine(context, data, plan: true),
      ],
    );
  }
}

/// Right of the robot in the large widget: what fits of name, values,
/// program and modules.
class _LargeDetails extends StatelessWidget {
  const _LargeDetails({
    required this.data,
    required this.width,
    required this.height,
  });

  final HomeWidgetData data;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final robot = data.robot;
    // Symbols of program and modules: the six actions in one row (size
    // from the width; a cell is the symbol + 7), modules in a second.
    // One pixel spare per symbol, or the row wraps on rounding.
    final iconSize = (width / programLength - 8).clamp(12.0, 18.0);
    final cell = iconSize + 7;
    final perRow = math.max(1, (width / cell).floor());
    final loadoutHeight =
        cell *
        ((robot.program.length / perRow).ceil() +
            (robot.passives.length / perRow).ceil());
    // Six values, two or three per row (about 62 dp each), 24 dp per row.
    final valuesHeight =
        24.0 * (6 / math.max(1, (width / 62).floor())).ceil() - 4;
    const nameHeight = 30.0;
    const recordHeight = 24.0;
    final showValues = height >= nameHeight + valuesHeight;
    // Text is a little taller than its size: a margin, so nothing is cut.
    final showLoadout =
        height >= nameHeight + valuesHeight + loadoutHeight + 8 + 6;
    final showRecord =
        height >=
        nameHeight +
            valuesHeight +
            (showLoadout ? loadoutHeight + 8 : 0) +
            recordHeight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(right: data.challenger == null ? 0 : 30),
          child: _name(context, data, size: 18),
        ),
        const SizedBox(height: 6),
        if (showValues)
          RobotValues(
            robot: robot,
            streak: data.streak,
            hitPoints: '${data.hitPoints}/${data.maxHitPoints}',
            spacing: 10,
          )
        else
          _stats(context, data, height - nameHeight, const [
            StatSymbol.hitPoints,
            StatSymbol.battery,
            StatSymbol.streak,
          ]),
        if (showLoadout) ...[
          const SizedBox(height: 8),
          LoadoutIcons(
            program: robot.program,
            passives: robot.passives,
            mods: robot.mods,
            size: iconSize,
          ),
        ],
        // The record above the next training (ninth phone test).
        if (showRecord) ...[
          const Spacer(),
          Row(
            children: [
              Icon(
                Icons.emoji_events,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  S.widgetRecord(data.wins, data.losses, data.draws),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
