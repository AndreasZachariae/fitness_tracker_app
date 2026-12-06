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
  int battery = batteryQuarters,
  bool onBattery = false,
  List<RobotModule> passives = const [],
  int cardio = 15,
  int records = 1,
}) {
  final drained = onBattery ? batteryQuarters - battery : 0;
  var hp = hitPointsFor(trainings) - drained * drainHitPointPenalty;
  var precision = precisionFor(series) - drained * drainPrecisionPenalty;
  if (precision < minPrecision) precision = minPrecision;
  if (passives.contains(RobotModule.extraBattery)) hp += extraBatteryHitPoints;
  if (passives.contains(RobotModule.targetSensor)) {
    precision += targetSensorPrecision;
  }
  final cap = BatteryStatus(Battery.charged, battery).strengthCap;
  return RobotSnapshot(
    name: name,
    paint: PaintJob.steel,
    stages: _all(1),
    // The battery caps the strength: up to ¼ → 1, ½ → 2, from ¾ → 3.
    strengths: {
      for (final e in strengths.entries) e.key: e.value.clamp(1, cap),
    },
    percents: _all(16),
    hitPoints: hp,
    precision: precision,
    cardioMinutes: cardio,
    luck: luckFor(records),
    battery: !onBattery
        ? Battery.charged
        : battery == 0
        ? Battery.rusted
        : Battery.draining,
    batteryLevel: battery,
    passives: passives,
    program: program,
  );
}

const _t = RobotAction.tornadoKick;
const _r = RobotAction.rocketFist;
const _p = RobotAction.hydraulicPress;
const _w = RobotAction.winch;
const _c = RobotAction.shoulderCannon;
const _s = RobotAction.sixpackBattery;

/// Even training (16,7 % each): strength 2 everywhere.
final even = _all(2);

/// Legs 60 %, back 15 %, the rest about 6 %: legs 3, back 2, the rest 1.
final legsHeavy = {..._all(1), RobotRegion.legs: 3, RobotRegion.back: 2};

/// Two attacks, cool down with the Sixpack-Akku, two attacks again.
const _cooling = [_t, _r, _s, _t, _r];

/// A new robot after its first week: the battery holds a quarter, so every
/// strength is 1 (wish of the human: the battery charges week by week).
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
  program: _cooling,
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
  program: _cooling,
);

final veteran = archetype(
  name: 'Veteran',
  series: 12,
  trainings: 4,
  strengths: even,
  cardio: 30,
  records: 1,
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _cooling,
);

final specialist = archetype(
  name: 'Spezialist',
  series: 8,
  trainings: 3,
  strengths: legsHeavy,
  records: 1,
  passives: const [RobotModule.armorPlates, RobotModule.targetSensor],
  program: const [_t, _w, _s, _t, _w],
);

final allrounder = archetype(
  name: 'Allrounder',
  series: 8,
  trainings: 3,
  strengths: even,
  records: 1,
  passives: const [RobotModule.armorPlates, RobotModule.targetSensor],
  program: const [_t, _p, _s, _c, _t],
);

/// The veteran after one week without training: ¾, on the battery.
final skipped = archetype(
  name: 'Auf Akku ¾',
  series: 12,
  battery: 3,
  onBattery: true,
  trainings: 0,
  strengths: even,
  cardio: 0,
  records: 0,
  passives: const [RobotModule.armorPlates, RobotModule.extraBattery],
  program: _cooling,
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
  program: _cooling,
);

/// [r] with another program.
RobotSnapshot withProgram(RobotSnapshot r, List<RobotAction?> program) =>
    RobotSnapshot(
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
    );

/// Programs for the "no dominant strategy" check, all with even strengths.
const programs = <String, List<RobotAction?>>{
  'Kühlen': _cooling,
  'Nur Angriff': [_t, _r, _p, _c, _t],
  'Heiler': [_t, _s, _t, _s, _t],
  'Kanone + Presse': [_c, _s, _p, _s, _c],
  'Seilwinde-Kombo': [_w, _t, _s, _w, _t],
  'Abwarten': [_t, null, _r, null, _t],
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
