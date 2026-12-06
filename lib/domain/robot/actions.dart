/// Attacks and modules of the robot (2.0.0, docs/ROBOTER.md §3). Pure Dart:
/// the catalog with codes, costs and numbers; the battle rules use it in
/// stage 5.
library;

import '../models/enums.dart';
import 'regions.dart';

/// Modules unlocked with skill points. [passive] ones go into one of the
/// passive slots; active ones are an action in the battle program. The
/// passive ones come first: robot codes keep them as bits of one byte.
enum RobotModule implements Coded {
  armorPlates('armor_plates', cost: 2, passive: true),
  extraBattery('extra_battery', cost: 2, passive: true),
  targetSensor('target_sensor', cost: 2, passive: true),
  turboFan('turbo_fan', cost: 1, passive: true),
  emergencyReserve('emergency_reserve', cost: 3, passive: true),

  /// Extension since the seventh phone test: one more action, twice.
  memoryExpansion('memory_expansion', cost: 3, passive: false),

  /// Passive since the fourth phone test: the opponent always hits worse.
  jammer('jammer', cost: 2, passive: true),

  /// One more passive slot, bought again and again up to [maxModuleRacks]
  /// times (fifth phone test); neither passive nor an action.
  moduleRack('module_rack', cost: 3, passive: false),
  energyShield('energy_shield', cost: 2, passive: false),
  repairDrone('repair_drone', cost: 2, passive: false),
  overcharge('overcharge', cost: 2, passive: false),
  targetLock('target_lock', cost: 1, passive: false);

  const RobotModule(this.code, {required this.cost, required this.passive});

  @override
  final String code;
  final int cost;
  final bool passive;

  /// Bought up to [maxExtensions] times; neither in a slot nor an action.
  bool get isExtension => this == moduleRack || this == memoryExpansion;

  /// An action in the battle program.
  bool get isActive => !passive && !isExtension;

  static RobotModule fromCode(String code) => byCode(values, code);
}

/// How often an extension can be bought.
const maxExtensions = 2;

/// How often [module] was bought (at most [maxExtensions] counts).
int boughtCount(Iterable<RobotModule> unlocked, RobotModule module) {
  final n = unlocked.where((m) => m == module).length;
  return n > maxExtensions ? maxExtensions : n;
}

/// Passive slots of every robot.
const passiveSlots = 2;

/// How often [RobotModule.moduleRack] can be bought.
const maxModuleRacks = maxExtensions;

/// Passive slots at most (two module racks).
const passiveSlotsExpanded = passiveSlots + maxModuleRacks;

/// Passive slots with the [unlocked] modules: one more per module rack.
int passiveSlotsFor(Iterable<RobotModule> unlocked) =>
    passiveSlots + boughtCount(unlocked, RobotModule.moduleRack);

/// Unlocking [module] once more is possible (extensions up to twice).
bool canUnlockAgain(Iterable<RobotModule> unlocked, RobotModule module) =>
    module.isExtension
    ? unlocked.where((m) => m == module).length < maxExtensions
    : !unlocked.contains(module);

/// Actions of a battle program; each [RobotModule.memoryExpansion] adds
/// one (up to two).
const programLength = 5;
const programLengthExpanded = programLength + maxExtensions;

/// Actions of the program with the [unlocked] modules.
int programLengthFor(Iterable<RobotModule> unlocked) =>
    programLength + boughtCount(unlocked, RobotModule.memoryExpansion);

// Module numbers.
const armorReduction = 1;
const extraBatteryHitPoints = 2;
const targetSensorPrecision = 10.0;
const turboFanStartChance = 20.0;
const repairDroneHealing = 3;
const overchargeSelfDamage = 1;

/// Taken off every hit chance of the opponent (passive jammer).
const jammerPenalty = 15.0;

// Attack numbers.

/// Every attack does its stage + 1 (fifth phone test: stage 1 → 2 damage,
/// stage 3 → 4); healing stays at the stage.
const attackBonus = 1;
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

  /// Codes of actions that no longer exist (the jammer became passive):
  /// stored programs read them as "wait".
  static const removedCodes = {'jammer'};

  /// The attack of [region].
  static RobotAction attackOf(RobotRegion region) =>
      values.firstWhere((a) => a.region == region);

  /// Damage (attacks) or healing (Sixpack-Akku, Reparaturdrohne) before
  /// overheating, from the [strength] 1–3 of the region; null for modules
  /// without a number.
  int? baseValue(int strength) => switch (this) {
    tornadoKick => strength + attackBonus + tornadoBonus,
    rocketFist || hydraulicPress || shoulderCannon => strength + attackBonus,
    sixpackBattery => strength,
    winch => strength + attackBonus - winchDamagePenalty,
    repairDrone => repairDroneHealing,
    energyShield || overcharge || targetLock => null,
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

/// Kind of action for overheating: damage, healing or something else.
enum ActionKind { damage, healing, other }

ActionKind kindOf(RobotAction? action) => switch (action) {
  null => ActionKind.other,
  final a when a.heals => ActionKind.healing,
  final a when a.isAttack => ActionKind.damage,
  _ => ActionKind.other,
};

/// The value of every action of [program] with overheating (second phone
/// test): damage attacks right after each other lose 1 per attack before
/// them in the run, healings the same; another kind of action in between
/// (or waiting) resets it. Values go down to 0. Null for actions without a
/// number. [strengths] are the region strengths 1–3.
List<int?> programValues(
  List<RobotAction?> program,
  Map<RobotRegion, int> strengths,
) {
  final result = <int?>[];
  ActionKind? previous;
  var run = 0;
  for (final action in program) {
    final kind = kindOf(action);
    run = kind != ActionKind.other && kind == previous ? run + 1 : 0;
    previous = kind;
    final base = action?.baseValue(
      action.region == null ? 1 : strengths[action.region]!,
    );
    if (base == null) {
      result.add(null);
      continue;
    }
    final value = base - run;
    result.add(value < 0 ? 0 : value);
  }
  return result;
}

/// The program of a new robot: the two attacks with the most damage, the
/// Sixpack-Akku in between to cool down, then both again (docs/ROBOTER.md
/// §3.4).
List<RobotAction> defaultProgram(Map<RobotRegion, int> strengths) {
  int damage(RobotRegion r) =>
      RobotAction.attackOf(r).baseValue(strengths[r]!)!;
  final ranked =
      [
        for (final r in RobotRegion.values)
          if (r != RobotRegion.core) r,
      ]..sort((a, b) {
        final byDamage = damage(b).compareTo(damage(a));
        return byDamage != 0 ? byDamage : a.index.compareTo(b.index);
      });
  final first = RobotAction.attackOf(ranked[0]);
  final second = RobotAction.attackOf(ranked[1]);
  return [first, second, RobotAction.sixpackBattery, first, second];
}
