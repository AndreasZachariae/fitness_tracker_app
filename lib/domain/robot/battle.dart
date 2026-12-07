/// The battle rules (2.0.0, docs/ROBOTER.md §4): two programmed robots take
/// turns, the dice come from a seed, so every phone shows the same battle.
/// Pure Dart.
library;

import 'actions.dart';
import 'loadout.dart' show maxHitChance, minHitChance;
import 'prng.dart';
import 'snapshot.dart';

/// Changes whenever the rules change; carried in robot codes.
const battleRulesVersion = 7;

/// Rounds a battle lasts at most (eleventh phone test: until a knockout,
/// the programs run in a loop); then the share of hit points decides.
const maxBattleRounds = 30;

/// From this round on the arena heats up: every attack does one more
/// damage per round, so healing loops cannot go on forever.
const heatFromRound = 12;

/// Extra damage of attacks in [round] (0-based).
int heatOf(int round) => round < heatFromRound ? 0 : round - heatFromRound + 1;

/// Start chance of the first robot: 50 % ± initiative (cardio, turbo fan),
/// 30–70 %.
const minStartChance = 30.0;
const maxStartChance = 70.0;

/// What happened in one turn.
final class BattleEvent {
  const BattleEvent({
    required this.actor,
    required this.slot,
    required this.action,
    this.hit = false,
    this.critical = false,
    this.blocked = false,
    this.damage = 0,
    this.healing = 0,
    this.selfDamage = 0,
    this.pushed = false,
    this.pulled = false,
    this.saved = false,
    this.knockout = false,
    this.value,
    this.round = 0,
    this.heat = 0,
    required this.hitPoints,
  });

  /// 0 or 1: index of the acting robot.
  final int actor;

  /// The action's damage or healing (null without a number); 0 for an
  /// untrained region.
  final int? value;

  /// Position in the program (0-based).
  final int slot;

  /// How often the robot has acted before (0-based); the program loops.
  final int round;

  /// Extra damage of the heated arena in this round.
  final int heat;

  /// null: the robot waits.
  final RobotAction? action;
  final bool hit;
  final bool critical;

  /// An energy shield took the hit.
  final bool blocked;

  /// Damage done to the other robot.
  final int damage;
  final int healing;

  /// Overcharge costs the robot itself.
  final int selfDamage;

  /// Hydraulic press: the other robot hits worse next.
  final bool pushed;

  /// Winch: the next own attack does more.
  final bool pulled;

  /// The emergency reserve kept the other robot alive.
  final bool saved;
  final bool knockout;

  /// Hit points of both robots after the turn.
  final List<int> hitPoints;

  int get target => 1 - actor;
}

final class BattleResult {
  const BattleResult({
    required this.first,
    required this.maxHitPoints,
    required this.events,
    required this.winner,
    required this.knockout,
  });

  /// Index of the robot that started.
  final int first;
  final List<int> maxHitPoints;
  final List<BattleEvent> events;

  /// 0, 1 or null for a draw.
  final int? winner;
  final bool knockout;

  List<int> get finalHitPoints =>
      events.isEmpty ? maxHitPoints : events.last.hitPoints;
}

final class _Fighter {
  _Fighter(this.robot)
    : hp = robot.hitPoints,
      values = programValues(robot.program, robot.strengths);

  final RobotSnapshot robot;
  final List<int?> values;
  int hp;
  bool shield = false;
  bool overcharged = false;
  bool targetLocked = false;
  bool pullBonus = false;
  bool reserveUsed = false;

  /// Hit chance taken off this robot's next action (press).
  double penalty = 0;
}

/// Plays the battle of [a] (index 0) against [b] (index 1) with [seed].
BattleResult simulateBattle(RobotSnapshot a, RobotSnapshot b, int seed) {
  final rng = BattleRandom(seed);
  final fighters = [_Fighter(a), _Fighter(b)];
  final startChance = (50 + a.startBonus - b.startBonus).clamp(
    minStartChance,
    maxStartChance,
  );
  final first = rng.chance(startChance) ? 0 : 1;
  final order = [first, 1 - first];
  final events = <BattleEvent>[];
  var knockout = false;
  outer:
  for (var round = 0; round < maxBattleRounds; round++) {
    for (final actor in order) {
      final me = fighters[actor];
      if (me.robot.program.isEmpty) continue;
      final slot = round % me.robot.program.length;
      final event = _turn(rng, actor, slot, round, me, fighters[1 - actor]);
      events.add(event);
      if (event.knockout) {
        knockout = true;
        break outer;
      }
    }
  }
  int? winner;
  if (knockout) {
    winner = events.last.actor;
  } else {
    final share = [for (final f in fighters) f.hp / f.robot.hitPoints];
    if (share[0] != share[1]) winner = share[0] > share[1] ? 0 : 1;
  }
  return BattleResult(
    first: first,
    maxHitPoints: [a.hitPoints, b.hitPoints],
    events: events,
    winner: winner,
    knockout: knockout,
  );
}

BattleEvent _turn(
  BattleRandom rng,
  int actor,
  int slot,
  int round,
  _Fighter me,
  _Fighter other,
) {
  final heat = heatOf(round);
  final action = me.robot.program[slot];
  final value = me.values[slot];
  // The press weakens exactly the next action, whatever it is.
  final penalty = me.penalty;
  me.penalty = 0;
  List<int> hp() => actor == 0 ? [me.hp, other.hp] : [other.hp, me.hp];
  BattleEvent event({
    bool hit = false,
    bool critical = false,
    bool blocked = false,
    int damage = 0,
    int healing = 0,
    int selfDamage = 0,
    bool pushed = false,
    bool pulled = false,
    bool saved = false,
    bool knockout = false,
  }) => BattleEvent(
    actor: actor,
    slot: slot,
    action: action,
    hit: hit,
    critical: critical,
    blocked: blocked,
    damage: damage,
    healing: healing,
    selfDamage: selfDamage,
    pushed: pushed,
    pulled: pulled,
    saved: saved,
    knockout: knockout,
    value: value,
    round: round,
    heat: heat,
    hitPoints: hp(),
  );

  switch (action) {
    case null:
      return event();
    case RobotAction.sixpackBattery || RobotAction.repairDrone:
      final healed = _heal(me, value ?? 0);
      return event(hit: true, healing: healed);
    case RobotAction.energyShield:
      me.shield = true;
      return event(hit: true);
    case RobotAction.overcharge:
      me.overcharged = true;
      // Never knocks itself out.
      final cost = me.hp > overchargeSelfDamage ? overchargeSelfDamage : 0;
      me.hp -= cost;
      return event(hit: true, selfDamage: cost);
    case RobotAction.targetLock:
      me.targetLocked = true;
      return event(hit: true);
    case RobotAction.tornadoKick ||
        RobotAction.rocketFist ||
        RobotAction.hydraulicPress ||
        RobotAction.winch ||
        RobotAction.shoulderCannon:
      break;
  }

  // An attack: both dice are always rolled, so the sequence of numbers
  // does not depend on the outcome.
  // A passive jammer of the other robot: always 15 % worse.
  final jammed = other.robot.has(RobotModule.jammer) ? jammerPenalty : 0;
  final chance = (me.robot.precision + action.hitModifier - penalty - jammed)
      .clamp(minHitChance, maxHitChance);
  final hitRoll = rng.chance(chance);
  final critRoll = rng.chance(me.robot.luck);
  final hit = me.targetLocked || hitRoll;
  me.targetLocked = false;
  final bonus = me.pullBonus ? winchNextBonus : 0;
  me.pullBonus = false;
  final overcharged = me.overcharged;
  me.overcharged = false;
  if (!hit) return event();

  final piercing = action == RobotAction.shoulderCannon;
  if (other.shield && !piercing) {
    other.shield = false;
    return event(hit: true, blocked: true);
  }
  // Critical hit and overcharge add 100 % each; the heated arena adds on
  // top.
  final base = (value ?? 1) + bonus;
  var damage = base * (1 + (critRoll ? 1 : 0) + (overcharged ? 1 : 0)) + heat;
  if (!piercing) damage -= other.robot.armor;
  // Armour leaves at least 1; an untrained region does nothing.
  if (damage < 1) damage = base + heat > 0 ? 1 : 0;
  other.hp -= damage;
  var saved = false;
  if (other.hp <= 0 &&
      other.robot.has(RobotModule.emergencyReserve) &&
      !other.reserveUsed) {
    other.reserveUsed = true;
    other.hp = 1;
    saved = true;
  }
  if (other.hp < 0) other.hp = 0;
  final pushed = action == RobotAction.hydraulicPress;
  if (pushed) other.penalty += pressHitPenalty;
  final pulled = action == RobotAction.winch;
  if (pulled) me.pullBonus = true;
  return event(
    hit: true,
    critical: critRoll,
    damage: damage,
    pushed: pushed,
    pulled: pulled,
    saved: saved,
    knockout: other.hp <= 0,
  );
}

int _heal(_Fighter f, int amount) {
  final healed = f.hp + amount > f.robot.hitPoints
      ? f.robot.hitPoints - f.hp
      : amount;
  f.hp += healed;
  return healed;
}

/// The seed of a battle between two robot codes on [day] (ISO date): the
/// same on both phones, whatever their order. [attempt] counts retries
/// against practice robots.
int battleSeed(String codeA, String codeB, String day, {int attempt = 0}) {
  final codes = [codeA, codeB]..sort();
  return fnv1a('${codes[0]}|${codes[1]}|$day|$attempt');
}

/// Which robot is index 0 in [simulateBattle] for these codes: the one with
/// the smaller code, so both phones play the same battle.
bool isFirstFighter(String ownCode, String otherCode) =>
    ownCode.compareTo(otherCode) <= 0;

/// The battle of the own robot against another one as both phones see it:
/// the same result, [own] tells which index is this phone's robot.
({BattleResult result, int own}) simulateDuel({
  required RobotSnapshot own,
  required String ownCode,
  required RobotSnapshot other,
  required String otherCode,
  required int seed,
}) {
  final first = isFirstFighter(ownCode, otherCode);
  return (
    result: first
        ? simulateBattle(own, other, seed)
        : simulateBattle(other, own, seed),
    own: first ? 0 : 1,
  );
}
