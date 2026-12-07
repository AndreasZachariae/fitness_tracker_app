/// A robot as it goes into a battle (2.0.0): only finished values, no
/// training data – exactly what the robot code carries (§5.1). Pure Dart.
library;

import '../models/models.dart';
import 'actions.dart';
import 'loadout.dart';
import 'paint_jobs.dart';
import 'regions.dart';
import 'robot.dart';
import 'stats.dart';

final class RobotSnapshot {
  RobotSnapshot({
    required this.name,
    required this.paint,
    required Map<RobotRegion, int> stages,
    required Map<RobotRegion, int> strengths,
    required Map<RobotRegion, int> percents,
    required this.hitPoints,
    required this.precision,
    required this.cardioMinutes,
    required this.luck,
    required this.battery,
    required this.batteryLevel,
    required List<RobotModule> passives,
    required List<RobotAction?> program,
    Map<RobotRegion, AttackMod> mods = const {},
  }) : stages = Map.unmodifiable(stages),
       mods = Map.unmodifiable(mods),
       strengths = Map.unmodifiable(strengths),
       percents = Map.unmodifiable(percents),
       // In catalog order, so equal robots compare equal after a code.
       passives = List<RobotModule>.unmodifiable(
         <RobotModule>[...passives]..sort((a, b) => a.index.compareTo(b.index)),
       ),
       program = List.unmodifiable(program);

  final String name;
  final PaintJob paint;

  /// Look of every region, 1–3.
  final Map<RobotRegion, int> stages;

  /// Attack strength of every region, 0–3.
  final Map<RobotRegion, int> strengths;

  /// The combat module in the slot of an attack (twelfth phone test).
  final Map<RobotRegion, AttackMod> mods;

  /// The combat module of [action] (none for active modules).
  AttackMod? modOf(RobotAction? action) =>
      action?.region == null ? null : mods[action!.region];

  /// Share of every region in percent (shown in the battle).
  final Map<RobotRegion, int> percents;

  /// With modules and the battery.
  final int hitPoints;

  /// Hit chance in percent before the action's modifier (with modules and
  /// the battery).
  final double precision;

  /// Minutes of cardio, at most [initiativeFullMinutes] (initiative).
  final int cardioMinutes;
  final double luck;
  final Battery battery;

  /// Charged quarters 0–4 (looks only; the values already contain it).
  final int batteryLevel;
  final List<RobotModule> passives;
  final List<RobotAction?> program;

  bool has(RobotModule module) => passives.contains(module);

  int get armor => has(RobotModule.armorPlates) ? armorReduction : 0;

  /// Extra start chance in percentage points (cardio, turbo fan).
  double get startBonus =>
      initiativeBonus(cardioMinutes) +
      (has(RobotModule.turboFan) ? turboFanStartChance : 0);

  @override
  bool operator ==(Object other) =>
      other is RobotSnapshot &&
      other.name == name &&
      other.paint == paint &&
      _mapEquals(other.stages, stages) &&
      _mapEquals(other.strengths, strengths) &&
      _mapEquals(other.percents, percents) &&
      other.hitPoints == hitPoints &&
      other.precision == precision &&
      other.cardioMinutes == cardioMinutes &&
      other.luck == luck &&
      other.battery == battery &&
      other.batteryLevel == batteryLevel &&
      _listEquals(other.passives, passives) &&
      _listEquals(other.program, program) &&
      _mapEquals(other.mods, mods);

  @override
  int get hashCode => Object.hash(
    name,
    paint,
    hitPoints,
    precision,
    cardioMinutes,
    luck,
    battery,
    batteryLevel,
    Object.hashAll(program),
  );

  @override
  String toString() => 'RobotSnapshot($name)';
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The user's robot ready for a battle.
RobotSnapshot snapshotOf(
  RobotStatus robot,
  Loadout loadout,
  RobotState state,
) => RobotSnapshot(
  name: state.name,
  paint: state.paint ?? PaintJob.bestFor(robot.totalTrainings),
  stages: robot.stages,
  strengths: loadout.strengths,
  percents: {for (final r in RobotRegion.values) r: robot.shares.percent(r)},
  hitPoints: loadout.hitPoints,
  precision: loadout.precision,
  cardioMinutes: loadout.cardioMinutes.clamp(0, initiativeFullMinutes),
  luck: loadout.luck,
  battery: robot.battery.phase,
  batteryLevel: robot.battery.level,
  passives: loadout.passives,
  program: loadout.program,
  mods: loadout.mods,
);
