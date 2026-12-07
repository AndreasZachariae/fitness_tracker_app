import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/clock.dart';
import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/regions.dart';
import '../../domain/robot/snapshot.dart';
import '../../domain/robot/stats.dart';
import 'loadout_icons.dart';
import 'robot_fight.dart';
import 'robot_page.dart' show ProgramTile;
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// A battle with a coin flip before it (twelfth phone test): practice,
/// challengers (and NFC, see the NFC page).
final class DuelSetup {
  const DuelSetup({
    required this.opponent,
    required this.opponentCode,
    required this.kind,
    this.attempt = 0,
  });

  final RobotSnapshot opponent;
  final String opponentCode;
  final BattleKind kind;

  /// Retries against the same practice robot on the same day: new dice.
  final int attempt;

  /// The next try (practice "Nochmal").
  DuelSetup next() => DuelSetup(
    opponent: opponent,
    opponentCode: opponentCode,
    kind: kind,
    attempt: attempt + 1,
  );
}

/// The other robot (fourteenth phone test): a big robot on the left; on
/// the right its name, its values in two even rows like a table and its
/// upgrades; below its six attacks with damage and combat modules.
class OpponentCard extends StatelessWidget {
  const OpponentCard({required this.robot, super.key});

  final RobotSnapshot robot;

  /// Inner padding; [OwnProgram] uses it too, so both programs are equally
  /// wide.
  static const padding = 16.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('opponent-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, box) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RobotSpriteView(
                    robot: robot,
                    width: (box.maxWidth * 0.4).clamp(84.0, 160.0),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          robot.name,
                          key: const ValueKey('opponent-name'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        RobotValuesTable(robot: robot),
                        if (robot.passives.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          LoadoutIcons(
                            program: const [],
                            passives: robot.passives,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ProgramRow(
              key: const ValueKey('opponent-program-row'),
              program: robot.program,
              values: programValues(robot.program, robot.strengths, robot.mods),
              mods: robot.mods,
            ),
          ],
        ),
      ),
    );
  }
}

/// The values of [robot] in two rows of three, every column starting at
/// the same place (fourteenth phone test: like a table without lines).
class RobotValuesTable extends StatelessWidget {
  const RobotValuesTable({required this.robot, super.key});

  final RobotSnapshot robot;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w600);
    final battery = BatteryStatus(robot.battery, robot.batteryLevel);
    Widget stat(StatSymbol symbol, String value) => Padding(
      padding: const EdgeInsets.only(right: 12, bottom: 6),
      child: StatLabel(symbol, value, style: style, battery: battery),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Table(
        key: const ValueKey('opponent-values'),
        defaultColumnWidth: const IntrinsicColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              stat(StatSymbol.hitPoints, '${robot.hitPoints}'),
              stat(StatSymbol.precision, formatPercent(robot.precision)),
              stat(StatSymbol.luck, formatPercent(robot.luck)),
            ],
          ),
          TableRow(
            children: [
              stat(
                StatSymbol.initiative,
                formatPercent(baseStartChance + robot.startBonus),
              ),
              stat(StatSymbol.battery, S.batteryQuarters(robot.batteryLevel)),
              const SizedBox.shrink(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Six actions as tiles with their damage or healing and combat modules.
class ProgramRow extends StatelessWidget {
  const ProgramRow({
    required this.program,
    required this.values,
    this.mods = const {},
    super.key,
  });

  final List<RobotAction?> program;
  final List<int?> values;
  final Map<RobotRegion, AttackMod> mods;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, a) in program.indexed) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: ProgramTile(
            action: a,
            value: values[i],
            mod: a == null ? null : mods[a.region],
          ),
        ),
      ],
    ],
  );
}

/// The own program below an [OpponentCard]: indented like the program in
/// the card, so both are equally wide (fourteenth phone test).
class OwnProgram extends StatelessWidget {
  const OwnProgram({required this.loadout, super.key});

  final Loadout loadout;

  @override
  Widget build(BuildContext context) => Padding(
    key: const ValueKey('own-program'),
    padding: const EdgeInsets.symmetric(horizontal: OpponentCard.padding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.robotYourProgram, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ProgramRow(
          program: loadout.program,
          values: loadout.values,
          mods: loadout.mods,
        ),
      ],
    ),
  );
}

/// "Programm anpassen" and the main button next to it, always equally high
/// (fourteenth phone test: the outlined one was smaller).
class AdjustButtons extends StatelessWidget {
  const AdjustButtons({
    required this.adjustKey,
    required this.onAdjust,
    required this.main,
    super.key,
  });

  final Key adjustKey;

  /// Null: only the main button (who starts may not adjust).
  final VoidCallback? onAdjust;
  final Widget main;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onAdjust case final adjust?) ...[
          Expanded(
            child: OutlinedButton.icon(
              key: adjustKey,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              icon: const Icon(Icons.tune),
              label: const Text(S.robotAdjustProgram),
              onPressed: adjust,
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(child: main),
      ],
    ),
  );
}

/// The coin flip as an animation (twelfth phone test): a bar split by the
/// start chances of both robots (initiative), a marker swings across it
/// and stops on the side of the robot that starts.
class InitiativeFlip extends StatefulWidget {
  const InitiativeFlip({
    required this.flip,
    required this.otherName,
    required this.onDone,
    super.key,
  });

  final CoinFlip flip;
  final String otherName;
  final VoidCallback onDone;

  @override
  State<InitiativeFlip> createState() => _InitiativeFlipState();
}

class _InitiativeFlipState extends State<InitiativeFlip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
        widget.onDone();
      } else {
        unawaited(_controller.forward());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Where the marker is at [t] (0–1): swings around and settles on the
  /// result.
  double _marker(double t) {
    final target = widget.flip.position / 100;
    final swing = 0.5 * math.pow(1 - t, 2) * math.sin(2 * math.pi * 3 * t);
    return (target + swing).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final own = widget.flip.ownChance / 100;
    final label = theme.textTheme.labelLarge;
    return Column(
      key: const ValueKey('duel-flip'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            StatLabel(
              StatSymbol.initiative,
              '${S.robotYou} ${formatPercent(widget.flip.ownChance)}',
              style: label?.copyWith(color: scheme.primary),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                '${widget.otherName} '
                '${formatPercent(100 - widget.flip.ownChance)}',
                overflow: TextOverflow.ellipsis,
                style: label?.copyWith(color: scheme.error),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 32,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => LayoutBuilder(
              builder: (context, box) {
                final x = _marker(_controller.value) * box.maxWidth;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 8,
                      height: 16,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: math.max(1, (own * 1000).round()),
                              child: ColoredBox(
                                color: scheme.primary,
                                child: const SizedBox.expand(),
                              ),
                            ),
                            Expanded(
                              flex: math.max(1, ((1 - own) * 1000).round()),
                              child: ColoredBox(
                                color: scheme.error,
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: x - 3,
                      top: 0,
                      bottom: 0,
                      width: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.onSurface,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Before a practice or challenger battle (twelfth phone test): the
/// opponent, the coin flip by initiative; who does not start may adjust
/// the own program first (no time limit here).
class DuelPrepPage extends ConsumerStatefulWidget {
  const DuelPrepPage({required this.setup, super.key});

  final DuelSetup setup;

  @override
  ConsumerState<DuelPrepPage> createState() => _DuelPrepPageState();
}

class _DuelPrepPageState extends ConsumerState<DuelPrepPage> {
  CoinFlip? _flip;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final own = ownFighter(ref);
    if (own == null) return;
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    _flip = coinFlip(
      own: own.robot,
      ownCode: own.code,
      other: widget.setup.opponent,
      otherCode: widget.setup.opponentCode,
      day: today.toIsoString(),
      attempt: widget.setup.attempt,
    );
  }

  void _fight() {
    final flip = _flip;
    if (flip == null) return;
    final request = duelRequest(ref, widget.setup, ownStarts: flip.ownStarts);
    if (request == null) return;
    unawaited(
      GoRouter.of(context).pushReplacement(AppRoutes.battle, extra: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final flip = _flip;
    final own = ref.watch(loadoutProvider);
    final other = widget.setup.opponent;
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotOpponent)),
      body: flip == null
          ? const SizedBox.shrink()
          : ListView(
              key: const ValueKey('duel-list'),
              padding: const EdgeInsets.all(16),
              children: [
                OpponentCard(robot: other),
                if (own != null) ...[
                  const SizedBox(height: 16),
                  OwnProgram(loadout: own),
                ],
                const SizedBox(height: 20),
                InitiativeFlip(
                  flip: flip,
                  otherName: other.name,
                  onDone: () => setState(() => _done = true),
                ),
                const SizedBox(height: 12),
                AnimatedOpacity(
                  opacity: _done ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    flip.ownStarts
                        ? S.duelYouStart
                        : S.duelOtherStarts(other.name),
                    key: const ValueKey('duel-result'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_done)
                  // Only who does not start may adjust (twelfth phone
                  // test: the first attack is strong).
                  AdjustButtons(
                    adjustKey: const ValueKey('duel-program'),
                    onAdjust: flip.ownStarts
                        ? null
                        : () => context.push(AppRoutes.robotProgram),
                    main: FilledButton.icon(
                      key: const ValueKey('duel-fight'),
                      icon: const SwordsIcon(),
                      label: const Text(S.robotFight),
                      onPressed: _fight,
                    ),
                  ),
              ],
            ),
    );
  }
}
