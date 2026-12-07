import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/snapshot.dart';
import 'duel_page.dart' show DuelSetup;
import 'loadout_icons.dart';
import 'robot_sprite_view.dart';
import 'sprites/robot_sprite.dart';
import 'stat_icons.dart';

/// Everything a battle needs (2.0.0). [ownCode]/[opponentCode] decide who
/// is robot 0, so both phones of a duel play the same battle.
final class BattleRequest {
  const BattleRequest({
    required this.own,
    required this.ownCode,
    required this.opponent,
    required this.opponentCode,
    required this.seed,
    required this.kind,
    this.replay = false,
    this.first,
    this.retry,
    this.otherRules = false,
  });

  final RobotSnapshot own;
  final String ownCode;
  final RobotSnapshot opponent;
  final String opponentCode;
  final int seed;
  final BattleKind kind;

  /// From the battle log: shown again, not saved again.
  final bool replay;

  /// Practice robots: the next attempt (new dice).
  /// Who starts (index as in `simulateBattle`) when a coin flip decided
  /// it (twelfth phone test); null: the dice decide.
  final int? first;

  /// "Nochmal" (practice): back to the coin flip with new dice.
  final DuelSetup? retry;

  /// The other robot was made with other battle rules.
  final bool otherRules;
}

/// The battle screen (2.0.0, docs/ROBOTER.md §4.4): opponent top right,
/// own robot bottom left, a text box below; tap for the next turn.
class BattlePage extends ConsumerStatefulWidget {
  const BattlePage({required this.request, super.key});

  final BattleRequest request;

  @override
  ConsumerState<BattlePage> createState() => _BattlePageState();
}

class _BattlePageState extends ConsumerState<BattlePage> {
  late final _duel = simulateDuel(
    own: widget.request.own,
    ownCode: widget.request.ownCode,
    other: widget.request.opponent,
    otherCode: widget.request.opponentCode,
    seed: widget.request.seed,
    first: widget.request.first,
  );
  late final int _own = _duel.own;
  late final BattleResult _result = _duel.result;

  /// −1: the challenge; 0 … n − 1: the turns; n: the result.
  int _step = -1;
  bool _auto = false;
  Timer? _autoTimer;
  Timer? _flashTimer;
  int? _flashing;

  @override
  void initState() {
    super.initState();
    if (!widget.request.replay) unawaited(_save());
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _flashTimer?.cancel();
    super.dispose();
  }

  BattleOutcome get _outcome => switch (_result.winner) {
    null => BattleOutcome.draw,
    final w when w == _own => BattleOutcome.win,
    _ => BattleOutcome.loss,
  };

  Future<void> _save() async {
    final repo = ref.read(robotRepositoryProvider);
    await repo.addBattle(
      kind: widget.request.kind,
      opponentName: widget.request.opponent.name,
      opponentCode: widget.request.opponentCode,
      ownCode: widget.request.ownCode,
      seed: widget.request.seed,
      outcome: _outcome,
      rulesVersion: battleRulesVersion,
    );
    // One battle per challenger: decided, whatever the outcome.
    if (widget.request.kind == BattleKind.challenge) {
      await repo.challengeFought(widget.request.opponentCode);
    }
  }

  /// The slot [index] plays right now (highlighted in its overview).
  int? _activeSlot(int index) {
    if (_step < 0 || _finished) return null;
    final e = _result.events[_step];
    return e.actor == index ? e.slot : null;
  }

  bool get _finished => _step >= _result.events.length;

  void _again() {
    final next = widget.request.retry;
    if (next == null) return;
    // Through the router: mixing in plain routes broke later pushes.
    unawaited(
      GoRouter.of(context).pushReplacement(AppRoutes.robotDuel, extra: next),
    );
  }

  void _next() {
    if (_finished) return;
    setState(() => _step++);
    if (_step < _result.events.length) {
      final e = _result.events[_step];
      if (e.damage > 0 || e.selfDamage > 0) {
        _flashTimer?.cancel();
        setState(() => _flashing = e.damage > 0 ? e.target : e.actor);
        _flashTimer = Timer(const Duration(milliseconds: 260), () {
          if (mounted) setState(() => _flashing = null);
        });
      }
    }
    if (_finished) _setAuto(false);
  }

  void _skip() {
    _setAuto(false);
    setState(() => _step = _result.events.length);
  }

  void _setAuto(bool on) {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (on && !_finished) {
      _autoTimer = Timer.periodic(
        const Duration(milliseconds: 1400),
        (_) => _next(),
      );
    }
    if (mounted && _auto != on) setState(() => _auto = on);
  }

  RobotSnapshot _robot(int index) =>
      index == _own ? widget.request.own : widget.request.opponent;

  String _name(int index) => _robot(index).name;

  List<int> get _hp => _step < 0
      ? _result.maxHitPoints
      : _result.events[_step.clamp(0, _result.events.length - 1)].hitPoints;

  List<MessageLine> _message() {
    if (_step < 0) {
      return [
        [_part(S.robotChallenge(widget.request.opponent.name))],
        [_part(S.robotStarts(_name(_result.first)))],
      ];
    }
    if (_finished) {
      final hp = _result.finalHitPoints[_own];
      final max = _result.maxHitPoints[_own];
      return [
        [_part(S.robotOutcome(_outcome))],
        [
          _part(
            S.robotRemaining(widget.request.own.name, hp, max),
            StatSymbol.hitPoints,
          ),
        ],
      ];
    }
    return battleLines(
      _result.events[_step],
      _name(_result.events[_step].actor),
      _name(_result.events[_step].target),
    );
  }

  RobotMood _mood(int index) {
    final hp = _hp[index];
    final max = _result.maxHitPoints[index];
    if (hp <= 0 || hp * 5 <= max) return RobotMood.damaged;
    if (hp * 2 <= max) return RobotMood.tired;
    return RobotMood.happy;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final opponent = 1 - _own;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.request.replay
              ? '${S.robotReplay}: ${widget.request.opponent.name}'
              : widget.request.opponent.name,
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _next,
          child: Column(
            children: [
              if (widget.request.otherRules)
                const MaterialBanner(
                  content: Text(S.robotOtherRules),
                  actions: [SizedBox.shrink()],
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final size = c.maxWidth * 0.42;
                    final platform = theme.colorScheme.surfaceContainerHighest;
                    Widget ground(double width) => Container(
                      width: width,
                      height: width * 0.22,
                      decoration: BoxDecoration(
                        color: platform,
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(width / 2, width * 0.11),
                        ),
                      ),
                    );
                    return Stack(
                      children: [
                        // Platforms under the robots, as in classic handheld
                        // battles.
                        Positioned(
                          right: 0,
                          top: 8 + size * 4 / 3 - size * 0.16,
                          child: ground(size + 32),
                        ),
                        Positioned(
                          left: 0,
                          bottom: 0,
                          child: ground(size * 1.1 + 32),
                        ),
                        // Opponent: top right, its box on the left.
                        Positioned(
                          right: 16,
                          top: 8,
                          child: _Fighter(
                            key: const ValueKey('battle-opponent'),
                            robot: _robot(opponent),
                            width: size,
                            mood: _mood(opponent),
                            flash: _flashing == opponent,
                            down: _hp[opponent] <= 0,
                          ),
                        ),
                        Positioned(
                          left: 16,
                          top: 24,
                          width: c.maxWidth - size - 48,
                          child: _HealthBox(
                            key: const ValueKey('battle-opponent-hp'),
                            name: _name(opponent),
                            hp: _hp[opponent],
                            max: _result.maxHitPoints[opponent],
                            robot: _robot(opponent),
                            active: _activeSlot(opponent),
                          ),
                        ),
                        // Own robot: bottom left, its box on the right.
                        Positioned(
                          left: 16,
                          bottom: 8,
                          child: _Fighter(
                            key: const ValueKey('battle-own'),
                            robot: _robot(_own),
                            width: size * 1.1,
                            mood: _mood(_own),
                            flash: _flashing == _own,
                            down: _hp[_own] <= 0,
                          ),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 32,
                          width: c.maxWidth - size * 1.1 - 48,
                          child: _HealthBox(
                            key: const ValueKey('battle-own-hp'),
                            name: _name(_own),
                            hp: _hp[_own],
                            max: _result.maxHitPoints[_own],
                            robot: _robot(_own),
                            active: _activeSlot(_own),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Card(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Container(
                  key: const ValueKey('battle-text'),
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 96),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BattleText(
                        _message(),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (!_finished) ...[
                        const SizedBox(height: 8),
                        Text(
                          S.robotTapToContinue,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _finished
                    ? Row(
                        children: [
                          if (widget.request.retry != null &&
                              !widget.request.replay) ...[
                            Expanded(
                              child: OutlinedButton(
                                key: const ValueKey('battle-again'),
                                onPressed: _again,
                                child: const Text(S.robotAgain),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: FilledButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              child: const Text(S.robotDone),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Switch(
                            key: const ValueKey('battle-auto'),
                            value: _auto,
                            onChanged: _setAuto,
                          ),
                          const Expanded(
                            child: Text(
                              S.robotAuto,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: _skip,
                            child: const Text(S.robotSkip),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A piece of a battle message: [text], then the symbol of the value it
/// changes (e.g. "Rostlaube −3" ❤); an empty [text] puts the symbol first.
typedef MessagePart = ({String text, StatSymbol? symbol});

/// One line of a battle message.
typedef MessageLine = List<MessagePart>;

MessagePart _part(String text, [StatSymbol? symbol]) =>
    (text: text, symbol: symbol);

/// The message of one turn, one line per effect, e.g. "Robo setzt
/// Tornado-Kick ein." / "Treffer! Rostlaube −4 ❤" (2.0.0: every value with
/// its symbol).
List<MessageLine> battleLines(BattleEvent e, String actor, String target) {
  final action = e.action;
  if (action == null) {
    return [
      [_part(S.robotWaits(actor))],
    ];
  }
  final mod = e.mod;
  final lines = <MessageLine>[
    [
      _part(
        mod == null
            ? S.robotUses(actor, S.robotAction(action))
            : S.robotUsesWith(actor, S.robotAction(action), S.attackMod(mod)),
      ),
    ],
  ];
  // Recuperation: the attack heals instead (twelfth phone test).
  if (mod == AttackMod.recuperation) {
    lines.add([
      if (e.value == 0)
        _part(S.robotNoHealing)
      else
        _part('$actor ${S.robotGainsHp(e.healing)}', StatSymbol.hitPoints),
    ]);
    return lines;
  }
  switch (action) {
    case RobotAction.repairDrone:
      lines.add([
        if (e.value == 0)
          _part(S.robotNoHealing)
        else
          _part('$actor ${S.robotGainsHp(e.healing)}', StatSymbol.hitPoints),
      ]);
    case RobotAction.energyShield:
      lines.add([_part(S.robotShieldText)]);
    case RobotAction.overcharge:
      lines.add([_part(S.robotOverchargeText, StatSymbol.damage)]);
      if (e.selfDamage > 0) {
        lines.add([
          _part('$actor ${S.robotLosesHp(e.selfDamage)}', StatSymbol.hitPoints),
        ]);
      }
    case RobotAction.targetLock:
      lines.add([_part(S.robotLockText, StatSymbol.precision)]);
    case RobotAction.tornadoKick ||
        RobotAction.rocketFist ||
        RobotAction.hydraulicPress ||
        RobotAction.winch ||
        RobotAction.shoulderCannon ||
        RobotAction.sixpackBattery:
      if (!e.hit) {
        lines.add([_part(S.robotMissed)]);
        // Sparks: a miss still hurts.
        if (e.sparked) {
          lines.add([
            _part(S.attackMod(AttackMod.sparks)),
            _part('$target ${S.robotLosesHp(e.damage)}', StatSymbol.hitPoints),
          ]);
          if (e.knockout) lines.add([_part(S.robotKnockout(target))]);
        }
      } else if (e.blocked) {
        lines.add([_part(S.robotBlocked)]);
      } else {
        lines.add([
          if (e.critical) ...[
            _part('', StatSymbol.luck),
            _part(S.robotCriticalShort),
          ] else
            _part(S.robotHitShort),
          if (e.damage == 0)
            _part(S.robotNoDamage)
          else
            _part('$target ${S.robotLosesHp(e.damage)}', StatSymbol.hitPoints),
        ]);
        // The heated arena (from round 13 on, eleventh phone test).
        if (e.heat > 0 && e.damage > 0) {
          lines.add([_part(S.robotArenaHeat(e.heat), StatSymbol.damage)]);
        }
        if (e.pushed) {
          lines.add([
            _part(S.robotPushedText(target)),
            _part(
              S.robotNextAction(target, formatPercent(pushHitPenalty)),
              StatSymbol.precision,
            ),
          ]);
        }
        if (e.pulled) {
          lines.add([
            _part(S.robotPulledText(target)),
            _part(S.robotNextAttack(actor), StatSymbol.damage),
          ]);
        }
        if (e.corroded) lines.add([_part(S.robotCorrodedText(target))]);
        if (e.saved) {
          lines.add([
            _part(S.robotSavedText(target), StatSymbol.hitPoints),
            _part(S.robotSavedEnd),
          ]);
        }
        if (e.knockout) lines.add([_part(S.robotKnockout(target))]);
      }
  }
  return lines;
}

String _plain(List<MessageLine> lines) => [
  for (final line in lines)
    for (final p in line)
      if (p.text.isNotEmpty) p.text,
].join(' ');

/// The message of one turn as plain text (screen readers, tests).
String battleMessage(BattleEvent e, String actor, String target) =>
    _plain(battleLines(e, actor, target));

/// [lines] as text with the symbols in it.
class BattleText extends StatelessWidget {
  const BattleText(this.lines, {this.style, super.key});

  final List<MessageLine> lines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final size = (style?.fontSize ?? 16) * 1.05;
    return Text.rich(
      TextSpan(
        children: [
          for (final (l, line) in lines.indexed) ...[
            if (l > 0) const TextSpan(text: '\n'),
            for (final (i, p) in line.indexed) ...[
              if (p.text.isNotEmpty)
                TextSpan(text: i == 0 ? p.text : ' ${p.text}'),
              if (p.symbol case final symbol?) statSpan(symbol, size: size),
            ],
          ],
        ],
      ),
      style: style,
      semanticsLabel: _plain(lines),
    );
  }
}

class _Fighter extends StatelessWidget {
  const _Fighter({
    required this.robot,
    required this.width,
    required this.mood,
    required this.flash,
    required this.down,
    super.key,
  });

  final RobotSnapshot robot;
  final double width;
  final RobotMood mood;
  final bool flash;
  final bool down;

  @override
  Widget build(BuildContext context) {
    final sprite = RobotSpriteView(
      robot: robot,
      width: width,
      mood: mood,
      flash: flash,
      idle: !down,
    );
    return AnimatedRotation(
      turns: down ? -0.25 : 0,
      duration: const Duration(milliseconds: 400),
      child: AnimatedSlide(
        offset: flash ? const Offset(0.04, 0) : Offset.zero,
        duration: const Duration(milliseconds: 60),
        child: sprite,
      ),
    );
  }
}

class _HealthBox extends StatelessWidget {
  const _HealthBox({
    required this.name,
    required this.hp,
    required this.max,
    required this.robot,
    this.active,
    super.key,
  });

  final String name;
  final int hp;
  final int max;

  /// Its program and modules as small symbols (fifth phone test).
  final RobotSnapshot robot;
  final int? active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = max <= 0 ? 0.0 : (hp / max).clamp(0.0, 1.0);
    final color = share > 0.5
        ? const Color(0xFF3FBF6E)
        : share > 0.2
        ? const Color(0xFFF2B705)
        : theme.colorScheme.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: share),
                duration: const Duration(milliseconds: 400),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  color: color,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
            const SizedBox(height: 4),
            StatLabel(
              StatSymbol.hitPoints,
              '$hp/$max',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            LoadoutIcons(
              program: robot.program,
              passives: robot.passives,
              mods: robot.mods,
              active: active,
            ),
          ],
        ),
      ),
    );
  }
}
