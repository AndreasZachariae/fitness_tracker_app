/// The battle rules (2.0.0, docs/ROBOTER.md §4): two programmed robots take
/// turns, the dice come from a seed, so every phone shows the same battle.
/// Pure Dart.
library;

import '../models/models.dart' show BattleKind;
import 'actions.dart';
import 'loadout.dart' show maxHitChance, minHitChance;
import 'prng.dart';
import 'snapshot.dart';
import 'stats.dart' show baseStartChance;

/// Changes whenever the rules change; carried in robot codes.
const battleRulesVersion = 12;

/// Rounds a battle lasts at most (eleventh phone test: until a knockout,
/// the programs run in a loop); then the share of hit points decides.
const maxBattleRounds = 30;

/// From this round on the arena heats up: every attack does one more
/// damage per round, so healing loops cannot go on forever.
const heatFromRound = 12;

/// Extra damage of attacks in [round] (0-based).
int heatOf(int round) => round < heatFromRound ? 0 : round - heatFromRound + 1;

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
    this.shielded = false,
    this.repaired = 0,
    this.selfRepaired = 0,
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

  /// null: the robot waits (no longer happens, see [RobotAction]).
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

  /// The energy shield on the attack is up: it blocks the next hit.
  final bool shielded;

  /// The repair drone of the other robot healed it after this turn's
  /// damage (fourteenth phone test: an upgrade, once per battle).
  final int repaired;

  /// The repair drone of the acting robot healed it after the cost of
  /// overcharge.
  final int selfRepaired;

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
  bool reserveUsed = false;
  bool droneUsed = false;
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

/// Chance in percent that [a] starts against [b] (2.1.1): its initiative
/// (50 % + cardio and turbo fan, as on the robot tab) as a share of both,
/// e.g. 80 against 80 → 50 %, 90 against 60 → 60 %.
double startChance(RobotSnapshot a, RobotSnapshot b) {
  final own = initiativeOf(a);
  return 100 * own / (own + initiativeOf(b));
}

/// The initiative of [r] as the robot tab shows it.
double initiativeOf(RobotSnapshot r) => baseStartChance + r.startBonus;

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
  List<int> hp() => actor == 0 ? [me.hp, other.hp] : [other.hp, me.hp];
  var selfDamage = 0;
  var selfRepaired = 0;
  BattleEvent event({
    bool hit = false,
    bool critical = false,
    bool blocked = false,
    int damage = 0,
    int healing = 0,
    bool shielded = false,
    int repaired = 0,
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
    shielded: shielded,
    repaired: repaired,
    selfRepaired: selfRepaired,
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

  if (action == null) return event();

  // Recuperation: the energy of the attack becomes healing; always works.
  if (mod == AttackMod.recuperation) {
    final healed = _heal(me, value ?? 0);
    return event(hit: true, healing: healed);
  }

  // Overcharge: paid whenever the attack runs, never knocks itself out.
  if (mod == AttackMod.overcharge) {
    // Never below 1 hit point.
    selfDamage = me.hp - 1 < overchargeSelfDamage
        ? me.hp - 1
        : overchargeSelfDamage;
    me.hp -= selfDamage;
    selfRepaired = _repair(me);
  }

  // Both dice are always rolled, so the sequence of numbers does not
  // depend on the outcome. A passive jammer of the other robot: always
  // 15 % worse.
  final jammed = other.robot.has(RobotModule.jammer) ? jammerPenalty : 0;
  final chance = (me.robot.precision + (mod?.hitModifier ?? 0) - jammed).clamp(
    minHitChance,
    maxHitChance,
  );
  final hitRoll = rng.chance(chance);
  final critRoll = rng.chance(me.robot.luck);
  final hit = mod == AttackMod.targetLock || hitRoll;
  // Energy shield: up after the attack, hit or miss; blocks the next hit.
  final shielded = mod == AttackMod.energyShield;
  if (shielded) me.shield = true;
  if (!hit) {
    // Sparks: a miss still does 1 (and the heat).
    if (mod != AttackMod.sparks) return event(shielded: shielded);
    final damage = sparksDamage + heat;
    other.hp -= damage;
    final saved = _reserve(other);
    return event(
      damage: damage,
      sparked: true,
      shielded: shielded,
      saved: saved,
      repaired: _repair(other),
      knockout: other.hp <= 0,
    );
  }

  final piercing = mod == AttackMod.pierce;
  if (other.shield && !piercing) {
    other.shield = false;
    return event(hit: true, blocked: true, shielded: shielded);
  }
  // A critical hit adds the attack's damage once more (with overcharge its
  // damage before doubling); the heated arena adds on top.
  final base = value ?? 0;
  final critExtra = !critRoll
      ? 0
      : mod == AttackMod.overcharge
      ? base ~/ 2
      : base;
  var damage = base + critExtra + heat;
  if (!piercing) damage -= other.armor;
  // Armour leaves at least 1; an untrained region does nothing.
  if (damage < 1) damage = base + heat > 0 ? 1 : 0;
  other.hp -= damage;
  final saved = _reserve(other);
  final corroded = mod == AttackMod.corrosion && other.armor > 0;
  if (corroded) other.armor -= corrosionArmor;
  return event(
    hit: true,
    critical: critRoll,
    damage: damage,
    shielded: shielded,
    saved: saved,
    repaired: _repair(other),
    corroded: corroded,
    knockout: other.hp <= 0,
  );
}

/// The repair drone of [f] heals once, as soon as it is below half its
/// hit points (and still standing); returns the healing.
int _repair(_Fighter f) {
  if (f.droneUsed || f.hp <= 0 || !f.robot.has(RobotModule.repairDrone)) {
    return 0;
  }
  if (f.hp * 2 >= f.robot.hitPoints) return 0;
  f.droneUsed = true;
  return _heal(f, repairDroneHealing);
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
