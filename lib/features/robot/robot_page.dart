import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/stats.dart';
import '../../widgets/tab_page.dart';
import 'module_choice.dart';
import 'robot_details.dart';
import 'robot_icons.dart';
import 'robot_stage.dart';
import 'stat_icons.dart';

/// Tab "Roboter" (2.0.0, docs/ROBOTER.md §7; one screen after the phone
/// tests): the values above the robot, the robot with its regions, then the
/// battle program with the upgrade slots in one frame (fourteenth phone
/// test) and "Kämpfen" / "Upgrades".
class RobotPage extends ConsumerWidget {
  const RobotPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotStatusProvider);
    final state = ref.watch(robotStateProvider).value;
    final loadout = ref.watch(loadoutProvider);
    return TabPage(
      title: state?.name ?? S.tabRobot,
      actions: [
        IconButton(
          key: const ValueKey('robot-customize'),
          icon: const Icon(Icons.build),
          tooltip: S.robotCustomize,
          onPressed: () => context.go(AppRoutes.robotCustomize),
        ),
      ],
      body: robot == null || state == null || loadout == null
          ? const SizedBox.shrink()
          : _RobotView(robot: robot, state: state, loadout: loadout),
    );
  }
}

/// The highest hit points the bar has room for.
int maxHitPointsOf(Loadout loadout) =>
    baseHitPoints +
    maxEnduranceBonus +
    (loadout.has(RobotModule.extraBattery) ? extraBatteryHitPoints : 0);

class _RobotView extends ConsumerWidget {
  const _RobotView({
    required this.robot,
    required this.state,
    required this.loadout,
  });

  final RobotStatus robot;
  final RobotState state;
  final Loadout loadout;

  /// Height of everything but the robot (values, program, slots, buttons,
  /// gaps): the robot gets the rest, so the tab fits on one screen.
  static const _fixed = 320.0;

  Future<void> _pickSlot(BuildContext context, WidgetRef ref, int index) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) {
          final current = index < loadout.passives.length
              ? loadout.passives[index]
              : null;
          // The same cards as the combat modules (fifteenth phone test):
          // the one in this slot first, then the free ones, then those in
          // other slots, greyed out and locked.
          int? placeOf(RobotModule m) {
            final at = loadout.passives.indexOf(m);
            return at < 0 || at == index ? null : at;
          }

          // Cheapest first within each group (2.1.1).
          final owned = [
            for (final m in RobotModule.values)
              if (m.passive && loadout.unlocked.contains(m)) m,
          ]..sort((a, b) => a.cost.compareTo(b.cost));
          final choices = [
            ...owned.where((m) => m == current),
            ...owned.where((m) => m != current && placeOf(m) == null),
            ...owned.where((m) => m != current && placeOf(m) != null),
          ];
          final repo = ref.read(robotRepositoryProvider);
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheet).height * 0.85,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text(
                      S.robotSlotTitle,
                      style: Theme.of(sheet).textTheme.titleLarge,
                    ),
                  ),
                  if (choices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
                      child: Text(S.robotNoPassive),
                    ),
                  if (current != null)
                    ListTile(
                      key: const ValueKey('slot-clear'),
                      leading: const Icon(Icons.remove_circle_outline),
                      title: const Text(S.robotSlotClear),
                      onTap: () {
                        Navigator.of(sheet).pop();
                        repo.setSlot(index, null);
                      },
                    ),
                  for (final m in choices)
                    ModuleChoiceCard(
                      key: ValueKey('slot-pick-${m.code}'),
                      statusKey: ValueKey('slot-status-${m.code}'),
                      icon: moduleIcon(m),
                      name: S.robotModule(m),
                      effects: S.robotModuleEffects(m),
                      palette: ModuleColors.upgrade(sheet),
                      state: m == current
                          ? const ChoiceHere()
                          : placeOf(m) != null
                          ? ChoiceUsed(placeOf(m)! + 1)
                          : const ChoiceFree(),
                      onTap: () {
                        Navigator.of(sheet).pop();
                        repo.setSlot(index, m);
                      },
                    ),
                  // No button to the shop any more (2.1.1): it is one tap
                  // away; a hint while upgrades are left to buy.
                  if (owned.length <
                      RobotModule.values.where((m) => m.passive).length)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: Text(
                        S.robotUpgradeMore,
                        key: const ValueKey('slot-more'),
                        style: Theme.of(sheet).textTheme.bodySmall?.copyWith(
                          color: Theme.of(sheet).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stage = (constraints.maxHeight - _fixed).clamp(180.0, 1000.0);
        // Scrolls only when nothing else helps (tiny screen, huge font).
        return SingleChildScrollView(
          key: const ValueKey('robot-list'),
          // The robot and its labels reach close to the edges (fourteenth
          // phone test: room for a big robot with full-size labels); the
          // rest keeps its margin of 16.
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
          child: ConstrainedBox(
            // Space left over goes around the robot, so it stands in the
            // middle between the values and the controls.
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 16).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _ValuesHeader(robot: robot, loadout: loadout),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: RobotStage(
                    robot: robot,
                    paint:
                        state.paint ?? PaintJob.bestFor(robot.totalTrainings),
                    maxHeight: stage,
                    onRegion: (r) => showRegionSheet(
                      context,
                      robot,
                      r,
                      mod: loadout.mods[r],
                    ),
                  ),
                ),
                // The margin of 16 the page padding no longer gives.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      // Program and upgrades in one frame (fourteenth phone
                      // test), so they read as one unit and the buttons
                      // below stand apart.
                      Card(
                        key: const ValueKey('robot-loadout-box'),
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _ProgramStrip(
                              loadout: loadout,
                              onTap: () => context.go(AppRoutes.robotProgram),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                              child: Row(
                                children: [
                                  for (
                                    var i = 0;
                                    i < loadout.slotCount;
                                    i++
                                  ) ...[
                                    if (i > 0)
                                      SizedBox(
                                        width: loadout.slotCount > 2 ? 6 : 8,
                                      ),
                                    Expanded(
                                      child: _SlotCard(
                                        index: i,
                                        compact: loadout.slotCount > 2,
                                        module: i < loadout.passives.length
                                            ? loadout.passives[i]
                                            : null,
                                        onTap: () => _pickSlot(context, ref, i),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              key: const ValueKey('robot-fight'),
                              icon: const SwordsIcon(),
                              // An open challenger: a badge behind the word,
                              // like the points on "Upgrades" (fifteenth
                              // phone test).
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      S.robotFight,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (state.challengeCode != null &&
                                      !state.challengeFought) ...[
                                    const SizedBox(width: 8),
                                    const ChallengeBadge(),
                                  ],
                                ],
                              ),
                              onPressed: () => context.go(AppRoutes.robotFight),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              key: const ValueKey('robot-upgrades'),
                              style: FilledButton.styleFrom(
                                backgroundColor: scheme.secondaryContainer,
                                foregroundColor: scheme.onSecondaryContainer,
                              ),
                              onPressed: () =>
                                  context.go(AppRoutes.robotUpgrades),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      S.robotUpgrades,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PointsBadge(points: loadout.availablePoints),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Above the robot: hit points and battery as bars on the left, precision,
/// luck and initiative on the right; tapping one explains it.
class _ValuesHeader extends StatelessWidget {
  const _ValuesHeader({required this.robot, required this.loadout});

  final RobotStatus robot;
  final Loadout loadout;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    final maxHp = maxHitPointsOf(loadout);
    Widget tap(String key, VoidCallback onTap, Widget child) => InkWell(
      key: ValueKey(key),
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: child,
      ),
    );
    Widget value(Widget icon, Widget bar, String text) => Row(
      children: [
        icon,
        const SizedBox(width: 6),
        Expanded(child: bar),
        const SizedBox(width: 6),
        SizedBox(
          width: 52,
          child: Text(text, style: style, maxLines: 1, softWrap: false),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              tap(
                'value-hp',
                () => showHitPointsSheet(context, robot, loadout),
                value(
                  const StatIcon(StatSymbol.hitPoints, size: 18),
                  SegmentBar(
                    value: loadout.hitPoints,
                    max: maxHp,
                    color: statColor(StatSymbol.hitPoints),
                  ),
                  '${loadout.hitPoints}/$maxHp',
                ),
              ),
              tap(
                'value-battery',
                () => showBatterySheet(context, robot),
                value(
                  StatIcon(
                    StatSymbol.battery,
                    size: 18,
                    battery: robot.battery,
                  ),
                  // Four quarters, like the hit points one cell each.
                  SegmentBar(
                    value: robot.battery.level,
                    max: batteryQuarters,
                    color: batteryColor(robot.battery),
                  ),
                  S.batteryQuarters(robot.battery.level),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            tap(
              'value-precision',
              () => showPrecisionSheet(context, robot, loadout),
              StatLabel(
                StatSymbol.precision,
                formatPercent(loadout.precision),
                style: style,
              ),
            ),
            tap(
              'value-luck',
              () => showLuckSheet(context, robot),
              StatLabel(
                StatSymbol.luck,
                formatPercent(loadout.luck),
                style: style,
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            tap(
              'value-initiative',
              () => showInitiativeSheet(context, robot, loadout),
              StatLabel(
                StatSymbol.initiative,
                formatPercent(baseStartChance + loadout.initiative),
                style: style,
              ),
            ),
            tap(
              'value-streak',
              () => showStreakSheet(context, robot),
              StatLabel(
                StatSymbol.streak,
                S.statStreakShort(robot.streak),
                style: style,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// [max] cells, [value] of them filled (hit points).
class SegmentBar extends StatelessWidget {
  const SegmentBar({
    required this.value,
    required this.max,
    required this.color,
    this.height = 12,
    super.key,
  });

  final int value;
  final int max;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final empty = Theme.of(context).colorScheme.surfaceContainerHighest;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < max; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(child: ColoredBox(color: i < value ? color : empty)),
          ],
        ],
      ),
    );
  }
}

/// The battle program as small tiles; tapping opens the programming page.
class _ProgramStrip extends StatelessWidget {
  const _ProgramStrip({required this.loadout, required this.onTap});

  final Loadout loadout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = loadout.values;
    return InkWell(
      key: const ValueKey('robot-program'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.robotProgram,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final (i, a) in loadout.program.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: ProgramTile(
                      key: ValueKey('program-tile-$i'),
                      action: a,
                      value: values[i],
                      mod: loadout.modOf(a),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One attack as a small tile: its symbol and its final damage or healing
/// (with the combat module); the combat module as a small green badge in
/// the top right corner of the tile (twelfth phone test).
class ProgramTile extends StatelessWidget {
  const ProgramTile({
    required this.action,
    required this.value,
    this.mod,
    super.key,
  });

  final RobotAction? action;
  final int? value;
  final AttackMod? mod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = action;
    final scheme = theme.colorScheme;
    final combat = ModuleColors.combat(context);
    final color = scheme.onSecondaryContainer;
    final heals = actionHeals(a, mod);
    final m = mod;
    return Semantics(
      label: a == null
          ? S.robotWait
          : m == null
          ? S.robotAction(a)
          : '${S.robotAction(a)}, ${S.attackMod(m)}',
      excludeSemantics: true,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: a == null
              ? scheme.surfaceContainerHighest
              : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(actionIcon(a), size: 20, color: color),
                      if (value case final v?)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$v',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            StatIcon(
                              heals ? StatSymbol.heal : StatSymbol.damage,
                              size: 9,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (m != null)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  key: const ValueKey('tile-mod'),
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    color: combat.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(modIcon(m), size: 9, color: combat.background),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.index,
    required this.module,
    required this.onTap,
    this.compact = false,
  });

  final int index;
  final RobotModule? module;
  final VoidCallback onTap;

  /// Four slots in a row (memory expansion): symbol above a short name.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = module;
    // Upgrades in the modules' orange (fourteenth phone test), so they do
    // not look like the buttons below.
    final upgrade = ModuleColors.upgrade(context);
    final color = m == null
        ? theme.colorScheme.onSurfaceVariant
        : upgrade.foreground;
    final iconColor = m == null ? color : upgrade.accent;
    return Card(
      key: ValueKey('robot-slot-card-$index'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: m == null ? Colors.transparent : upgrade.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: m == null ? theme.colorScheme.outlineVariant : upgrade.accent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: compact
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        m == null ? Icons.add : moduleIcon(m),
                        color: iconColor,
                        size: 20,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          m == null ? S.robotSlotEmptyShort : S.robotModule(m),
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Icon(
                        m == null ? Icons.add : moduleIcon(m),
                        color: iconColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          m == null ? S.robotSlotEmpty : S.robotModule(m),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// The free skill points, prominent next to "Upgrades".
class PointsBadge extends StatelessWidget {
  const PointsBadge({required this.points, super.key});

  final int points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: const ValueKey('robot-points'),
      constraints: const BoxConstraints(minWidth: 24),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$points',
        textAlign: TextAlign.center,
        semanticsLabel: S.robotPointsFree(points),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// An open challenger on "Kämpfen": a small amber "1" that stands out on
/// the blue button and suits it (fifteenth phone test).
class ChallengeBadge extends StatelessWidget {
  const ChallengeBadge({super.key});

  static const _amber = Color(0xFFFFC53D);
  static const _ink = Color(0xFF3D2C00);

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('challenge-badge'),
    constraints: const BoxConstraints(minWidth: 24),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: _amber,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      '1',
      textAlign: TextAlign.center,
      semanticsLabel: S.challengeNotificationTitle,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
    ),
  );
}
