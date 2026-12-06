/// Challengers after every training (2.0.0, fifth phone test): a robot with
/// exactly as many stages of body areas and skill points as the user's, but
/// spread differently, with other modules and another program – picked so
/// that the user wins about half of the battles. Pure Dart.
library;

import 'dart:math' show Random;

import 'actions.dart';
import 'battle.dart';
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

/// How the challenger spreads its stages.
enum ChallengerStyle {
  /// Stage by stage on random body areas.
  random,

  /// Two or three areas as strong as possible.
  specialist,

  /// As even as possible.
  allrounder,
}

/// Candidates tried; the one closest to a fair battle wins.
const challengerCandidates = 8;

/// Battles simulated per candidate.
const challengerTrials = 60;

/// A challenger for [own] (the user's robot as it goes into battles) with
/// [skillPoints] in all (spent and free) and [seed] (e.g. from the
/// training). The same input gives the same challenger.
RobotSnapshot makeChallenger({
  required RobotSnapshot own,
  required int skillPoints,
  required int seed,
}) {
  RobotSnapshot? best;
  var bestGap = double.infinity;
  for (var k = 0; k < challengerCandidates; k++) {
    final candidate = challengerCandidate(
      own: own,
      skillPoints: skillPoints,
      seed: seed * 31 + k,
    );
    final gap = (winRate(own, candidate, seed: seed + k) - 0.5).abs();
    if (gap < bestGap) {
      bestGap = gap;
      best = candidate;
    }
  }
  return best!;
}

/// Share of battles [a] wins against [b] (draws half), both seats.
double winRate(RobotSnapshot a, RobotSnapshot b, {int seed = 0}) {
  var score = 0.0;
  for (var i = 0; i < challengerTrials; i++) {
    final aFirst = i.isEven;
    final s = seed * 7919 + i * 104729 + 1;
    final r = aFirst ? simulateBattle(a, b, s) : simulateBattle(b, a, s);
    final mine = aFirst ? 0 : 1;
    if (r.winner == null) {
      score += 0.5;
    } else if (r.winner == mine) {
      score += 1;
    }
  }
  return score / challengerTrials;
}

/// One candidate: stages, modules and program from [seed].
RobotSnapshot challengerCandidate({
  required RobotSnapshot own,
  required int skillPoints,
  required int seed,
}) {
  final rng = BattleRandom(seed);
  int pick(int n) => rng.nextUint32() % n;
  final style = ChallengerStyle.values[pick(ChallengerStyle.values.length)];
  final strengths = spreadStages(
    own.strengths.values.fold(0, (a, b) => a + b),
    style,
    rng,
  );

  // Modules for the same skill points; the module rack first if it fits
  // and the dice want it.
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
      if (!m.passive && m != RobotModule.moduleRack) m,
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

  final length = passives.contains(RobotModule.memoryExpansion)
      ? programLengthExpanded
      : programLength;
  return RobotSnapshot(
    name: challengerNames[pick(challengerNames.length)],
    paint: PaintJob.values[pick(PaintJob.values.length)],
    stages: strengths,
    strengths: strengths,
    percents: {
      for (final MapEntry(key: r, value: s) in strengths.entries)
        r: const {1: 5, 2: 18, 3: 35}[s]!,
    },
    hitPoints: hitPoints,
    precision: precision.clamp(minPrecision, maxCodePrecision),
    cardioMinutes: own.cardioMinutes,
    luck: own.luck,
    battery: Battery.charged,
    batteryLevel: batteryQuarters,
    passives: passives,
    program: challengerProgram(strengths, actives, length, rng),
  );
}

/// Highest precision a robot code can carry.
const maxCodePrecision = 95.0;

/// [total] stages (6–18) over the six body areas, each 1–3, in [style].
Map<RobotRegion, int> spreadStages(
  int total,
  ChallengerStyle style,
  BattleRandom rng,
) {
  final regions = [...RobotRegion.values]..shuffle(_Shuffle(rng));
  final stages = {for (final r in RobotRegion.values) r: 1};
  var left = (total - regions.length).clamp(0, regions.length * 2);
  var i = 0;
  while (left > 0) {
    final RobotRegion r;
    switch (style) {
      case ChallengerStyle.random:
        final open = regions.where((r) => stages[r]! < maxStrength).toList();
        r = open[rng.nextUint32() % open.length];
      case ChallengerStyle.specialist:
        r = regions.firstWhere((r) => stages[r]! < maxStrength);
      case ChallengerStyle.allrounder:
        r = regions[i % regions.length];
        i++;
        if (stages[r]! >= maxStrength) continue;
    }
    stages[r] = stages[r]! + 1;
    left--;
  }
  return stages;
}

/// A sensible program: the strongest attacks, cooled down by healing or an
/// active module in between, so that nothing overheats much.
List<RobotAction?> challengerProgram(
  Map<RobotRegion, int> strengths,
  List<RobotModule> actives,
  int length,
  BattleRandom rng,
) {
  int damage(RobotAction a) => a.baseValue(strengths[a.region]!)!;
  final attacks = [
    for (final r in RobotRegion.values)
      if (r != RobotRegion.core) RobotAction.attackOf(r),
  ]..sort((a, b) => damage(b).compareTo(damage(a)));
  // Three good attacks to choose from; some randomness keeps it lively.
  final top = attacks.take(3).toList()..shuffle(_Shuffle(rng));
  final fillers = [
    RobotAction.sixpackBattery,
    for (final m in actives)
      RobotAction.values.firstWhere((a) => a.module == m),
  ]..shuffle(_Shuffle(rng));
  final program = <RobotAction?>[];
  var a = 0;
  var f = 0;
  for (var slot = 0; slot < length; slot++) {
    // Attack, attack, filler … (an attack pair overheats by 1 only).
    if (slot % 3 == 2) {
      program.add(fillers[f % fillers.length]);
      f++;
    } else {
      program.add(top[a % top.length]);
      a++;
    }
  }
  return program;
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
