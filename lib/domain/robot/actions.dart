/// Attacks and modules of the robot (2.0.0, docs/ROBOTER.md §3). Pure Dart:
/// the catalog with codes, costs and numbers; the battle rules use it in
/// stage 5.
library;

import '../models/enums.dart';
import 'regions.dart';

/// Modules unlocked with skill points. [passive] ones go into one of the
/// [passiveSlots]; active ones are an action in the battle program.
enum RobotModule implements Coded {
  armorPlates('armor_plates', cost: 2, passive: true),
  extraBattery('extra_battery', cost: 2, passive: true),
  targetSensor('target_sensor', cost: 2, passive: true),
  turboFan('turbo_fan', cost: 1, passive: true),
  emergencyReserve('emergency_reserve', cost: 3, passive: true),
  memoryExpansion('memory_expansion', cost: 3, passive: true),
  energyShield('energy_shield', cost: 2, passive: false),
  repairDrone('repair_drone', cost: 2, passive: false),
  overcharge('overcharge', cost: 2, passive: false),
  jammer('jammer', cost: 1, passive: false),
  targetLock('target_lock', cost: 1, passive: false);

  const RobotModule(this.code, {required this.cost, required this.passive});

  @override
  final String code;
  final int cost;
  final bool passive;

  static RobotModule fromCode(String code) => byCode(values, code);
}

/// Passive slots of every robot.
const passiveSlots = 2;

/// Actions of a battle program; [RobotModule.memoryExpansion] adds one.
const programLength = 5;
const programLengthExpanded = 6;

// Module numbers.
const armorReduction = 1;
const extraBatteryHitPoints = 2;
const targetSensorPrecision = 5.0;
const turboFanStartChance = 10.0;
const repairDroneHealing = 3;
const overchargeSelfDamage = 1;
const jammerPenalty = 30.0;

// Attack numbers.
const tornadoBonus = 1;
const tornadoHitPenalty = 15.0;
const rocketFistHitBonus = 10.0;
const pressHitPenalty = 15.0;
const winchDamagePenalty = 1;
const winchNextBonus = 1;

/// One action of a battle program: an attack of a [region] or an active
/// [module].
enum RobotAction implements Coded {
  tornadoKick('tornado_kick', region: RobotRegion.legs),
  rocketFist('rocket_fist', region: RobotRegion.arms),
  hydraulicPress('hydraulic_press', region: RobotRegion.chest),
  winch('winch', region: RobotRegion.back),
  shoulderCannon('shoulder_cannon', region: RobotRegion.shoulders),
  sixpackBattery('sixpack_battery', region: RobotRegion.core),
  energyShield('energy_shield', module: RobotModule.energyShield),
  repairDrone('repair_drone', module: RobotModule.repairDrone),
  overcharge('overcharge', module: RobotModule.overcharge),
  jammer('jammer', module: RobotModule.jammer),
  targetLock('target_lock', module: RobotModule.targetLock);

  const RobotAction(this.code, {this.region, this.module});

  @override
  final String code;

  /// The region of an attack; null for a module.
  final RobotRegion? region;

  /// The active module; null for an attack.
  final RobotModule? module;

  bool get isAttack => region != null;

  static RobotAction fromCode(String code) => byCode(values, code);

  /// The attack of [region].
  static RobotAction attackOf(RobotRegion region) =>
      values.firstWhere((a) => a.region == region);

  /// Damage (attacks) or healing (Sixpack-Akku, Reparaturdrohne) before
  /// overheating, from the [strength] 1–4 of the region; null for modules
  /// without a number.
  int? baseValue(int strength) => switch (this) {
    tornadoKick => strength + tornadoBonus,
    rocketFist ||
    hydraulicPress ||
    shoulderCannon ||
    sixpackBattery => strength,
    winch =>
      strength - winchDamagePenalty < 1 ? 1 : strength - winchDamagePenalty,
    repairDrone => repairDroneHealing,
    energyShield || overcharge || jammer || targetLock => null,
  };

  /// Change of the hit chance in percentage points.
  double get hitModifier => switch (this) {
    tornadoKick => -tornadoHitPenalty,
    rocketFist => rocketFistHitBonus,
    _ => 0,
  };

  /// Always hits (healing and own modules).
  bool get alwaysHits => !isAttack || this == sixpackBattery;

  /// Its number is healing, not damage.
  bool get heals => this == sixpackBattery || this == repairDrone;
}

/// The value of every action of [program] with overheating: the same
/// action right after itself loses 1 per repeat (never below 1); another
/// action in between resets it. Empty slots ("wait") are null and break a
/// run as well. [strengths] are the region strengths 1–4.
List<int?> programValues(
  List<RobotAction?> program,
  Map<RobotRegion, int> strengths,
) {
  final result = <int?>[];
  RobotAction? previous;
  var repeats = 0;
  for (final action in program) {
    repeats = action != null && action == previous ? repeats + 1 : 0;
    previous = action;
    final base = action?.baseValue(
      action.region == null ? 1 : strengths[action.region]!,
    );
    if (base == null) {
      result.add(null);
      continue;
    }
    final value = base - repeats;
    result.add(value < 1 ? 1 : value);
  }
  return result;
}

/// The program of a new robot: the attacks of the strongest regions, so
/// that no attack follows itself (docs/ROBOTER.md §3.4).
List<RobotAction> defaultProgram(Map<RobotRegion, int> strengths) {
  final ranked = [...RobotRegion.values]
    ..sort((a, b) {
      final byStrength = strengths[b]!.compareTo(strengths[a]!);
      return byStrength != 0 ? byStrength : a.index.compareTo(b.index);
    });
  return [
    for (var i = 0; i < programLength; i++) RobotAction.attackOf(ranked[i]),
  ];
}
