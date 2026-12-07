/// Challengers after every training (2.0.0, fifth phone test): a robot with
/// exactly as many stages of body areas and skill points as the user's, but
/// spread differently, with other modules and another program. Pure Dart.
library;

import 'dart:math' show Random;

import 'actions.dart';
import 'paint_jobs.dart';
import 'prng.dart';
import 'regions.dart';
import 'snapshot.dart';
import 'stats.dart';

/// Names of challengers (at most 20 characters).
const challengerNames = [
  'Bolzen-Bernd',
  'Kolbenkönig',
  'Drehmoment',
  'Schraubstock',
  'Zahnrad-Zora',
  'Volt-Vroni',
  'Hebel-Horst',
  'Nietenknacker',
  'Turbo-Tilda',
  'Ölkännchen',
  'Mutter-Max',
  'Platinen-Paula',
  'Kabelsalat',
  'Servo-Sepp',
  'Blechlawine',
  'Funkenflug',
];

/// A challenger for [own] (the user's robot as it goes into battles) with
/// [skillPoints] in all (spent and free) and [seed] (from the training):
/// the user's strengths on other body regions (eleventh phone test: the
/// strengths come from ranks, so a shuffle keeps them fair), random modules
/// for the same points, the user's other values. The user sees program and
/// modules beforehand and can prepare. The same input gives the same
/// challenger.
RobotSnapshot makeChallenger({
  required RobotSnapshot own,
  required int skillPoints,
  required int seed,
}) => challengerCandidate(own: own, skillPoints: skillPoints, seed: seed);

/// One candidate: strengths, modules and program from [seed].
RobotSnapshot challengerCandidate({
  required RobotSnapshot own,
  required int skillPoints,
  required int seed,
}) {
  final rng = BattleRandom(seed);
  int pick(int n) => rng.nextUint32() % n;
  final values = [for (final r in RobotRegion.values) own.strengths[r]!]
    ..shuffle(_Shuffle(rng));
  final strengths = {
    for (final (i, r) in RobotRegion.values.indexed) r: values[i],
  };

  // Modules for the same skill points.
  var points = skillPoints;
  final unlocked = <RobotModule>[];
  final catalog = [...RobotModule.values]..shuffle(_Shuffle(rng));
  for (final m in catalog) {
    if (m.cost > points) continue;
    if (pick(3) == 0) continue; // not every affordable one
    unlocked.add(m);
    points -= m.cost;
  }
  final slots = passiveSlotsFor(unlocked);
  final passives = [
    for (final m in unlocked)
      if (m.passive) m,
  ].take(slots).toList();
  final actives = [
    for (final m in unlocked)
      if (m.isActive) m,
  ];

  // The user's values without their modules, then the challenger's.
  bool ownHas(RobotModule m) => own.passives.contains(m);
  var hitPoints =
      own.hitPoints -
      (ownHas(RobotModule.extraBattery) ? extraBatteryHitPoints : 0);
  var precision =
      own.precision -
      (ownHas(RobotModule.targetSensor) ? targetSensorPrecision : 0);
  if (passives.contains(RobotModule.extraBattery)) {
    hitPoints += extraBatteryHitPoints;
  }
  if (passives.contains(RobotModule.targetSensor)) {
    precision += targetSensorPrecision;
  }

  final program = challengerProgram(
    strengths,
    actives,
    hotswapsFor(unlocked),
    rng,
  );
  return RobotSnapshot(
    name: challengerNames[pick(challengerNames.length)],
    paint: PaintJob.values[pick(PaintJob.values.length)],
    stages: {
      for (final MapEntry(key: r, value: s) in strengths.entries)
        r: s < 1 ? 1 : s,
    },
    strengths: strengths,
    percents: {
      for (final MapEntry(key: r, value: s) in strengths.entries)
        r: const {0: 0, 1: 8, 2: 16, 3: 25}[s]!,
    },
    hitPoints: hitPoints,
    precision: precision.clamp(minPrecision, maxCodePrecision),
    cardioMinutes: own.cardioMinutes,
    luck: own.luck,
    battery: Battery.charged,
    batteryLevel: batteryQuarters,
    passives: passives,
    program: program,
    mods: challengerMods(
      program,
      AttackMod.owned(unlocked),
      rng,
      strengths: strengths,
    ),
  );
}

/// Highest precision a robot code can carry.
const maxCodePrecision = 95.0;

/// A sensible program: all six regions, the strongest attacks a little
/// shuffled up front, the weakest ones swapped for active modules (as many
/// as [hotswaps] allow).
List<RobotAction?> challengerProgram(
  Map<RobotRegion, int> strengths,
  List<RobotModule> actives,
  int hotswaps,
  BattleRandom rng,
) {
  int value(RobotAction a) => a.baseValue(strengths[a.region]!)!;
  final attacks = [for (final r in RobotRegion.values) RobotAction.attackOf(r)]
    ..shuffle(_Shuffle(rng));
  // Stable sort by value: equal ones stay shuffled.
  final ranked = [...attacks]
    ..sort((a, b) {
      final c = value(b).compareTo(value(a));
      return c != 0 ? c : attacks.indexOf(a).compareTo(attacks.indexOf(b));
    });
  final modules = [...actives]..shuffle(_Shuffle(rng));
  final swaps = modules.length < hotswaps ? modules.length : hotswaps;
  final program = <RobotAction?>[...ranked];
  for (var k = 0; k < swaps; k++) {
    final module = RobotAction.values.firstWhere((a) => a.module == modules[k]);
    program[program.length - 1 - k] = module;
  }
  // Modules a little earlier: shields and drones help before the end.
  if (swaps > 0) {
    final first = program.removeAt(program.length - 1);
    program.insert(2 + rng.nextUint32() % 3, first);
  }
  return program;
}

/// Two or three of the [owned] combat modules on the strongest attacks of
/// [program] (twelfth phone test; thirteenth: sensibly placed, no
/// recuperation, so challengers stay a match).
Map<RobotRegion, AttackMod> challengerMods(
  List<RobotAction?> program,
  List<AttackMod> owned,
  BattleRandom rng, {
  Map<RobotRegion, int> strengths = const {},
}) {
  final attacks = [
    for (final a in program)
      if (a != null && a.isAttack && (strengths[a.region] ?? 1) > 0) a.region!,
  ]..sort((a, b) => (strengths[b] ?? 1).compareTo(strengths[a] ?? 1));
  final mods = [
    for (final m in owned)
      if (m != AttackMod.recuperation) m,
  ]..shuffle(_Shuffle(rng));
  final count = 2 + rng.nextUint32() % 2;
  return {
    for (var k = 0; k < count && k < attacks.length && k < mods.length; k++)
      attacks[k]: mods[k],
  };
}

/// Shuffling with the battle dice, so it is the same everywhere.
final class _Shuffle implements Random {
  _Shuffle(this.rng);

  final BattleRandom rng;

  @override
  int nextInt(int max) => rng.nextUint32() % max;

  @override
  bool nextBool() => rng.nextUint32().isOdd;

  @override
  double nextDouble() => rng.nextUint32() / 4294967296;
}
