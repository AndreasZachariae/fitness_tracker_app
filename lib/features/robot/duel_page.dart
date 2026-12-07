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
import '../../domain/robot/regions.dart';
import '../../domain/robot/snapshot.dart';
import 'loadout_icons.dart';
import 'robot_card.dart' show RobotValues;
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

/// The other robot with its values, passive modules and its program with
/// damage (its strength).
class OpponentCard extends StatelessWidget {
  const OpponentCard({required this.robot, super.key});

  final RobotSnapshot robot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('opponent-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              robot.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RobotSpriteView(robot: robot, width: 84),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RobotValues(robot: robot, spacing: 10),
                      if (robot.passives.isNotEmpty) ...[
                        const SizedBox(height: 10),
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
          child: ProgramTile(action: a, value: values[i], mod: mods[a?.region]),
        ),
      ],
    ],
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
                  Text(S.robotYourProgram, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  ProgramRow(
                    program: own.program,
                    values: own.values,
                    mods: own.mods,
                  ),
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
                  Row(
                    children: [
                      // Only who does not start may adjust (twelfth phone
                      // test: the first attack is strong).
                      if (!flip.ownStarts) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('duel-program'),
                            icon: const Icon(Icons.tune),
                            label: const Text(S.robotAdjustProgram),
                            onPressed: () =>
                                context.push(AppRoutes.robotProgram),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('duel-fight'),
                          icon: const SwordsIcon(),
                          label: const Text(S.robotFight),
                          onPressed: _fight,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
    );
  }
}
