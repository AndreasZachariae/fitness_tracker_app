/// The battle rules (2.0.0, docs/ROBOTER.md §4): two programmed robots take
/// turns, the dice come from a seed, so every phone shows the same battle.
/// Pure Dart.
library;

import '../models/models.dart' show BattleKind;
import 'actions.dart';
import 'loadout.dart' show maxHitChance, minHitChance;
import 'prng.dart';
import 'snapshot.dart';

/// Changes whenever the rules change; carried in robot codes.
const battleRulesVersion = 10;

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
    this.mod,
    this.corroded = false,
    this.sparked = false,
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

  /// The combat module on the attack (twelfth phone test).
  final AttackMod? mod;

  /// Corrosion took 1 armour off the other robot.
  final bool corroded;

  /// A miss that still did damage (sparks).
  final bool sparked;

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

  /// "Wegdrücken": the other robot hits worse next.
  final bool pushed;

  /// "Ranziehen": the next own attack does more.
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
      armor = robot.armor,
      values = programValues(robot.program, robot.strengths, robot.mods);

  final RobotSnapshot robot;
  final List<int?> values;
  int hp;

  /// Armour now (corrosion takes it off).
  int armor;
  bool shield = false;
  bool overcharged = false;
  bool targetLocked = false;
  bool pullBonus = false;
  bool reserveUsed = false;

  /// Hit chance taken off this robot's next action (press).
  double penalty = 0;
}

/// Plays the battle of [a] (index 0) against [b] (index 1) with [seed].
/// [first] when the coin flip before the battle decided who starts
/// (twelfth phone test); otherwise the dice decide by initiative.
BattleResult simulateBattle(
  RobotSnapshot a,
  RobotSnapshot b,
  int seed, {
  int? first,
}) {
  final rng = BattleRandom(seed);
  final fighters = [_Fighter(a), _Fighter(b)];
  // Always rolled, so the dice after it do not depend on [first].
  final rolled = rng.chance(startChance(a, b)) ? 0 : 1;
  final starter = first ?? rolled;
  final order = [starter, 1 - starter];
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
    first: starter,
    maxHitPoints: [a.hitPoints, b.hitPoints],
    events: events,
    winner: winner,
    knockout: knockout,
  );
}

/// Chance in percent that [a] starts against [b]: 50 % ± initiative
/// (cardio, turbo fan), 30–70 %.
double startChance(RobotSnapshot a, RobotSnapshot b) =>
    (50 + a.startBonus - b.startBonus).clamp(minStartChance, maxStartChance);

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
  final mod = me.robot.modOf(action);
  // "Wegdrücken" weakens exactly the next action, whatever it is.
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
    bool corroded = false,
    bool sparked = false,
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
    mod: mod,
    corroded: corroded,
    sparked: sparked,
    hitPoints: hp(),
  );

  switch (action) {
    case null:
      return event();
    case RobotAction.repairDrone:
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
        RobotAction.shoulderCannon ||
        RobotAction.sixpackBattery:
      break;
  }

  // Recuperation: the energy of the attack becomes healing; always works.
  if (mod == AttackMod.recuperation) {
    final healed = _heal(me, value ?? 0);
    return event(hit: true, healing: healed);
  }

  // An attack: both dice are always rolled, so the sequence of numbers
  // does not depend on the outcome.
  // A passive jammer of the other robot: always 15 % worse.
  final jammed = other.robot.has(RobotModule.jammer) ? jammerPenalty : 0;
  final chance =
      (me.robot.precision + (mod?.hitModifier ?? 0) - penalty - jammed).clamp(
        minHitChance,
        maxHitChance,
      );
  final hitRoll = rng.chance(chance);
  final luck =
      me.robot.luck + (mod == AttackMod.luckyStrike ? luckyStrikeLuck : 0);
  final critRoll = rng.chance(luck);
  final hit = me.targetLocked || hitRoll;
  me.targetLocked = false;
  final bonus = me.pullBonus ? pullNextBonus : 0;
  me.pullBonus = false;
  final overcharged = me.overcharged;
  me.overcharged = false;
  if (!hit) {
    // Sparks: a miss still does 1 (and the heat).
    if (mod != AttackMod.sparks) return event();
    final damage = sparksDamage + heat;
    other.hp -= damage;
    final saved = _reserve(other);
    return event(
      damage: damage,
      sparked: true,
      saved: saved,
      knockout: other.hp <= 0,
    );
  }

  final piercing = mod == AttackMod.pierce;
  if (other.shield && !piercing) {
    other.shield = false;
    return event(hit: true, blocked: true);
  }
  // Critical hit and overcharge add 100 % each; the heated arena adds on
  // top.
  final base = (value ?? 1) + bonus;
  var damage = base * (1 + (critRoll ? 1 : 0) + (overcharged ? 1 : 0)) + heat;
  if (!piercing) damage -= other.armor;
  // Armour leaves at least 1; an untrained region does nothing.
  if (damage < 1) damage = base + heat > 0 ? 1 : 0;
  other.hp -= damage;
  final saved = _reserve(other);
  final pushed = mod == AttackMod.push;
  if (pushed) other.penalty += pushHitPenalty;
  final pulled = mod == AttackMod.pull;
  if (pulled) me.pullBonus = true;
  final corroded = mod == AttackMod.corrosion && other.armor > 0;
  if (corroded) other.armor -= corrosionArmor;
  return event(
    hit: true,
    critical: critRoll,
    damage: damage,
    pushed: pushed,
    pulled: pulled,
    saved: saved,
    corroded: corroded,
    knockout: other.hp <= 0,
  );
}

/// The emergency reserve keeps [f] alive once; hit points never below 0.
bool _reserve(_Fighter f) {
  var saved = false;
  if (f.hp <= 0 &&
      f.robot.has(RobotModule.emergencyReserve) &&
      !f.reserveUsed) {
    f.reserveUsed = true;
    f.hp = 1;
    saved = true;
  }
  if (f.hp < 0) f.hp = 0;
  return saved;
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
/// [first] (index 0/1 as in [simulateBattle]) when a coin flip decided
/// who starts.
({BattleResult result, int own}) simulateDuel({
  required RobotSnapshot own,
  required String ownCode,
  required RobotSnapshot other,
  required String otherCode,
  required int seed,
  int? first,
}) {
  final ownFirst = isFirstFighter(ownCode, otherCode);
  return (
    result: ownFirst
        ? simulateBattle(own, other, seed, first: first)
        : simulateBattle(other, own, seed, first: first),
    own: ownFirst ? 0 : 1,
  );
}

/// The coin flip before a battle (twelfth phone test): who starts, by
/// initiative ([startChance]). The same on both phones: from both codes
/// (as they were before anybody adjusted a program), the [day] and the
/// [attempt]. [ownChance] is the own start chance in percent, [position]
/// where the marker of the animation stops (0–100, own share on the left).
typedef CoinFlip = ({bool ownStarts, double ownChance, double position});

CoinFlip coinFlip({
  required RobotSnapshot own,
  required String ownCode,
  required RobotSnapshot other,
  required String otherCode,
  required String day,
  int attempt = 0,
}) {
  final ownFirst = isFirstFighter(ownCode, otherCode);
  final codes = [ownCode, otherCode]..sort();
  final rng = BattleRandom(fnv1a('flip|${codes[0]}|${codes[1]}|$day|$attempt'));
  final p0 = ownFirst ? startChance(own, other) : startChance(other, own);
  final roll = rng.nextDouble() * 100;
  final index0Starts = roll < p0;
  return (
    ownStarts: index0Starts == ownFirst,
    ownChance: ownFirst ? p0 : 100 - p0,
    position: ownFirst ? roll : 100 - roll,
  );
}

/// The stored seed of a battle after a coin flip: its lowest bit tells
/// whether robot 0 (the smaller code) started, so a replay knows it
/// without another column.
int seedWithStarter(int seed, int first) => (seed & ~1) | (first == 0 ? 1 : 0);

/// Who started a stored battle with a coin flip ([seedWithStarter]).
int starterOfSeed(int seed) => seed & 1 == 1 ? 0 : 1;

/// Battles with a coin flip before them (twelfth phone test, rules 9):
/// practice, challengers and NFC; QR code and text code keep the dice.
bool hasCoinFlip(BattleKind kind, int rulesVersion) =>
    rulesVersion >= 9 &&
    (kind == BattleKind.practice ||
        kind == BattleKind.challenge ||
        kind == BattleKind.nfc);
