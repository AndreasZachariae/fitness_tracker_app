import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/battle.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/snapshot.dart';
import 'package:gymlog/domain/robot/stats.dart';

/// Archetypes of the balancing simulator (docs/ROBOTER.md §4.5), built with
/// the real formulas of the game values.
Map<RobotRegion, int> _all(int v) => {for (final r in RobotRegion.values) r: v};

RobotSnapshot archetype({
  required String name,
  required int series,
  required int trainings,
  required Map<RobotRegion, int> strengths,
  required List<RobotAction?> program,
  Map<RobotRegion, AttackMod> mods = const {},
  int battery = batteryQuarters,
  bool onBattery = false,
  List<RobotModule> passives = const [],
  int cardio = 15,
  int records = 1,
}) {
  final status = BatteryStatus(
    !onBattery
        ? Battery.charged
        : battery == 0
        ? Battery.rusted
        : Battery.draining,
    battery,
  );
  final drained = status.drained;
  var hp = hitPointsFor(trainings) - drained * drainHitPointPenalty;
  var precision = precisionFor(series) - drained * drainPrecisionPenalty;
  if (precision < minPrecision) precision = minPrecision;
  if (passives.contains(RobotModule.extraBattery)) hp += extraBatteryHitPoints;
  if (passives.contains(RobotModule.targetSensor)) {
    precision += targetSensorPrecision;
  }
  final cap = status.strengthCap;
  return RobotSnapshot(
    name: name,
    paint: PaintJob.steel,
    stages: _all(1),
    // The battery caps the strength: up to ¼ → 1, ½ → 2, from ¾ → 3.
    strengths: {
      for (final e in strengths.entries) e.key: e.value.clamp(0, cap),
    },
    percents: _all(16),
    hitPoints: hp,
    precision: precision,
    cardioMinutes: cardio,
    luck: luckFor(records),
    battery: status.phase,
    batteryLevel: battery,
    passives: passives,
    program: program,
    mods: mods,
  );
}

const _t = RobotAction.tornadoKick;
const _r = RobotAction.rocketFist;
const _p = RobotAction.hydraulicPress;
const _w = RobotAction.winch;
const _c = RobotAction.shoulderCannon;
const _s = RobotAction.sixpackBattery;

/// All six regions trained (eleventh phone test: strength from the rank):
/// legs and chest 3, back and shoulders 2, arms and core 1.
final even = rankStrengths(const {
  RobotRegion.legs: 22,
  RobotRegion.chest: 20,
  RobotRegion.back: 18,
  RobotRegion.shoulders: 15,
  RobotRegion.arms: 14,
  RobotRegion.core: 11,
});

/// Only three regions trained: legs and back 3, core 2, the rest 0.
final legsHeavy = rankStrengths(const {
  RobotRegion.legs: 60,
  RobotRegion.back: 25,
  RobotRegion.core: 15,
  RobotRegion.chest: 0,
  RobotRegion.shoulders: 0,
  RobotRegion.arms: 0,
});

/// The strongest attacks first, the Sixpack-Akku third.
const _strongFirst = [_t, _p, _s, _w, _c, _r];

/// A new robot after its first week: the battery holds a quarter, so every
/// strength is at most 1 (wish of the human: the battery charges week by
/// week).
final newcomer = archetype(
  name: 'Neuling',
  series: 1,
  battery: 1,
  trainings: 3,
  strengths: even,
  cardio: 15,
  records: 0,
  // Four start points: both passive slots filled.
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _strongFirst,
);

/// The newcomer after four weeks in a row: full battery.
final newcomerFull = archetype(
  name: 'Neuling (4 Wochen)',
  series: 4,
  trainings: 3,
  strengths: even,
  cardio: 15,
  records: 1,
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _strongFirst,
  // A free combat module on the strongest attack.
  mods: const {RobotRegion.legs: AttackMod.risk},
);

final veteran = archetype(
  name: 'Veteran',
  series: 12,
  trainings: 4,
  strengths: even,
  cardio: 30,
  records: 1,
  // Fourteenth phone test: the drone is an upgrade, combat modules from
  // the shop on the strong attacks.
  passives: const [RobotModule.armorPlates, RobotModule.repairDrone],
  program: _strongFirst,
  mods: const {
    RobotRegion.legs: AttackMod.risk,
    RobotRegion.chest: AttackMod.targetLock,
  },
);

/// Three regions trained: three attacks do nothing; a shield on one of
/// them still helps (fourteenth phone test: no hotswaps).
final specialist = archetype(
  name: 'Spezialist',
  series: 8,
  trainings: 3,
  strengths: legsHeavy,
  records: 1,
  passives: const [RobotModule.armorPlates, RobotModule.targetSensor],
  program: const [_t, _w, _s, _p, _c, _r],
  mods: const {
    RobotRegion.legs: AttackMod.risk,
    RobotRegion.chest: AttackMod.energyShield,
  },
);

final allrounder = archetype(
  name: 'Allrounder',
  series: 8,
  trainings: 3,
  strengths: even,
  records: 1,
  passives: const [RobotModule.armorPlates, RobotModule.targetSensor],
  program: _strongFirst,
  mods: const {RobotRegion.legs: AttackMod.risk},
);

/// The veteran after one week without training: ¾, on the battery, the
/// streak gone.
final skipped = archetype(
  name: 'Auf Akku ¾',
  series: 0,
  battery: 3,
  onBattery: true,
  trainings: 0,
  strengths: even,
  cardio: 0,
  records: 0,
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _strongFirst,
);

/// Two weeks without training: ½.
final skippedTwo = archetype(
  name: 'Auf Akku ½',
  series: 0,
  battery: 2,
  onBattery: true,
  trainings: 0,
  strengths: even,
  cardio: 0,
  records: 0,
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _strongFirst,
);

/// Battery empty: rusted.
final rusty = archetype(
  name: 'Eingerostet',
  series: 0,
  battery: 0,
  onBattery: true,
  trainings: 0,
  strengths: even,
  cardio: 0,
  records: 0,
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _strongFirst,
);

/// [r] with another program and combat modules.
RobotSnapshot withProgram(
  RobotSnapshot r,
  List<RobotAction?> program, [
  Map<RobotRegion, AttackMod> mods = const {},
]) => RobotSnapshot(
  name: r.name,
  paint: r.paint,
  stages: r.stages,
  strengths: r.strengths,
  percents: r.percents,
  hitPoints: r.hitPoints,
  precision: r.precision,
  cardioMinutes: r.cardioMinutes,
  luck: r.luck,
  battery: r.battery,
  batteryLevel: r.batteryLevel,
  passives: r.passives,
  program: program,
  mods: mods,
);

/// Programs for the "no dominant strategy" check, all with the strengths
/// of [even]: every region once, other orders and combat modules
/// (fourteenth phone test: no hotswaps).
typedef Loadout = ({
  List<RobotAction?> program,
  Map<RobotRegion, AttackMod> mods,
});

const programs = <String, Loadout>{
  'Stärkste zuerst': (program: _strongFirst, mods: {}),
  'Heilung zuerst': (
    program: [_s, _t, _p, _w, _c, _r],
    mods: {RobotRegion.core: AttackMod.recuperation},
  ),
  'Schwächste zuerst': (program: [_r, _c, _w, _s, _p, _t], mods: {}),
  'Mit Risiko': (
    program: _strongFirst,
    mods: {RobotRegion.legs: AttackMod.risk},
  ),
  'Mit Schild': (
    program: _strongFirst,
    mods: {RobotRegion.legs: AttackMod.energyShield},
  ),
  'Überladung': (
    program: _strongFirst,
    mods: {RobotRegion.legs: AttackMod.overcharge},
  ),
  'Zielerfassung': (
    program: _strongFirst,
    mods: {RobotRegion.legs: AttackMod.targetLock},
  ),
};

/// Share of battles [a] wins against [b] (draws count half), with both
/// seats, [n] seeds.
({double winRate, double knockouts}) duel(
  RobotSnapshot a,
  RobotSnapshot b, {
  int n = 2000,
}) {
  var score = 0.0;
  var knockouts = 0;
  for (var i = 0; i < n; i++) {
    final aFirst = i.isEven;
    final result = aFirst
        ? simulateBattle(a, b, 7919 * i + 13)
        : simulateBattle(b, a, 7919 * i + 13);
    final mine = aFirst ? 0 : 1;
    if (result.winner == null) {
      score += 0.5;
    } else if (result.winner == mine) {
      score += 1;
    }
    if (result.knockout) knockouts++;
  }
  return (winRate: score / n, knockouts: knockouts / n);
}
