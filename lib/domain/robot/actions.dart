/// Attacks and modules of the robot (2.0.0, docs/ROBOTER.md §3). Pure Dart:
/// the catalog with codes, costs and numbers; the battle rules use it in
/// stage 5.
library;

import '../models/enums.dart';
import 'regions.dart';

/// Modules unlocked with skill points (fourteenth phone test: no more
/// hotswaps). Upgrades ([passive]) go into the upgrade slots on the robot
/// tab, the memory expansion ([isExtension]) adds one of them; combat
/// modules ([isCombat]) go into the slot of an attack. The passive ones
/// come first: robot codes keep them as bits of one byte.
enum RobotModule implements Coded {
  armorPlates('armor_plates', cost: 2, passive: true),
  extraBattery('extra_battery', cost: 2, passive: true),
  targetSensor('target_sensor', cost: 2, passive: true),
  turboFan('turbo_fan', cost: 1, passive: true),
  emergencyReserve('emergency_reserve', cost: 3, passive: true),

  /// Passive since the fourth phone test: the opponent always hits worse.
  jammer('jammer', cost: 2, passive: true),

  /// An upgrade since the fourteenth phone test (before an action): heals
  /// once when the robot drops below half its hit points.
  repairDrone('repair_drone', cost: 2, passive: true),

  /// "Speichererweiterung" (before "Modulerweiterung"): one more upgrade
  /// slot, bought again and again up to [maxModuleRacks] times.
  moduleRack('module_rack', cost: 3, passive: false),

  /// Combat modules since the fourteenth phone test (before actions that
  /// replaced an attack by hotswap): same price as before.
  /// 3 points since 2.1.1 (before 2): strong, so dearer (decision of the
  /// human; its effect stays).
  energyShield('energy_shield', cost: 3, passive: false),

  /// 3 points since 2.1.1 (before 2).
  overcharge('overcharge', cost: 3, passive: false),
  targetLock('target_lock', cost: 1, passive: false),

  /// Combat modules for an attack's slot that are bought (twelfth phone
  /// test; the others are free, see [AttackMod]).
  corrosion('corrosion', cost: 2, passive: false),
  sparks('sparks', cost: 1, passive: false);

  const RobotModule(this.code, {required this.cost, required this.passive});

  @override
  final String code;
  final int cost;
  final bool passive;

  /// Bought up to [maxExtensions] times; not in a slot itself.
  bool get isExtension => this == moduleRack;

  /// An upgrade: in an upgrade slot, or the memory expansion that adds one.
  bool get isUpgrade => passive || isExtension;

  /// A combat module that goes into the slot of an attack.
  bool get isCombat => !isUpgrade;

  static RobotModule fromCode(String code) => byCode(values, code);

  /// Codes of modules that no longer exist (fourteenth phone test: the
  /// hotswap, before the memory expansion of 2.0.0, and the lucky strike):
  /// stored lists drop them, so their skill points come back.
  static const removedCodes = {'memory_expansion', 'lucky_strike'};

  /// [codes] as modules, without [removedCodes].
  static List<RobotModule> fromCodes(Iterable<String> codes) => [
    for (final c in codes)
      if (!removedCodes.contains(c)) fromCode(c),
  ];
}

/// How often an extension can be bought.
const maxExtensions = 2;

/// How often [module] was bought (at most [maxExtensions] counts).
int boughtCount(Iterable<RobotModule> unlocked, RobotModule module) {
  final n = unlocked.where((m) => m == module).length;
  return n > maxExtensions ? maxExtensions : n;
}

/// Upgrade slots of every robot.
const passiveSlots = 2;

/// How often [RobotModule.moduleRack] can be bought.
const maxModuleRacks = maxExtensions;

/// Upgrade slots at most (two memory expansions).
const passiveSlotsExpanded = passiveSlots + maxModuleRacks;

/// Upgrade slots with the [unlocked] modules: one more per memory
/// expansion.
int passiveSlotsFor(Iterable<RobotModule> unlocked) =>
    passiveSlots + boughtCount(unlocked, RobotModule.moduleRack);

/// Unlocking [module] once more is possible (extensions up to twice).
bool canUnlockAgain(Iterable<RobotModule> unlocked, RobotModule module) =>
    module.isExtension
    ? unlocked.where((m) => m == module).length < maxExtensions
    : !unlocked.contains(module);

/// Actions of a battle program (eleventh phone test): one per body region,
/// played in a loop until a knockout; always these six (fourteenth phone
/// test: no hotswaps).
const programLength = 6;

// Module numbers.
const armorReduction = 1;
const extraBatteryHitPoints = 2;

/// 15 % since 2.1.1 (before 10 %).
const targetSensorPrecision = 15.0;
const turboFanStartChance = 20.0;

/// The repair drone (an upgrade since the fourteenth phone test): heals
/// this much once, as soon as the robot is below half its hit points.
const repairDroneHealing = 3;

/// Overcharge costs the robot this much each time its attack runs (2.1.1:
/// 2, before 1) and aims worse.
const overchargeSelfDamage = 2;
const overchargeHitPenalty = 10.0;

/// Taken off every hit chance of the opponent (passive jammer).
const jammerPenalty = 15.0;

// Attack numbers.

/// Every attack does its strength, the same for all six (thirteenth phone
/// test, before strength + 1): strength 1 → 1 damage, 3 → 3; 0 → nothing.
const attackBonus = 0;

// Combat module numbers.
const riskDamage = 1;
const riskHitPenalty = 20.0;

/// "Präzise" is the opposite of "Risiko" (thirteenth phone test): +20 %
/// hit chance, −1 damage (2.1.1: down to 0, before never below 1).
const preciseHitBonus = 20.0;
const preciseDamage = 1;
const sparksDamage = 1;
const corrosionArmor = 1;

/// Combat modules (twelfth phone test): one per attack, each module once.
/// Four are free; the others are bought in the shop ([module]). Fourteenth
/// phone test: "Ranziehen", "Wegdrücken" and "Glückstreffer" are gone, the
/// former active modules are combat modules now.
enum AttackMod implements Coded {
  /// +1 damage, −20 % hit chance (before: Tornado-Kick).
  risk('risk'),

  /// Ignores armour and energy shield (before: Schulterkanone).
  pierce('pierce'),

  /// +20 % hit chance, −1 damage (thirteenth phone test).
  precise('precise'),

  /// No damage: heals half of what the attack would do (rounded up),
  /// always works (thirteenth phone test: before the full value).
  recuperation('recuperation'),

  /// After the attack a shield blocks the next hit of the opponent.
  energyShield('energy_shield', module: RobotModule.energyShield),

  /// Double damage, costs the robot 2 hit points, −10 % hit chance
  /// (2.1.1).
  overcharge('overcharge', module: RobotModule.overcharge),

  /// Always hits.
  targetLock('target_lock', module: RobotModule.targetLock),

  /// On a hit: the opponent's armour −1 for the rest of the battle.
  corrosion('corrosion', module: RobotModule.corrosion),

  /// A miss still does 1 damage.
  sparks('sparks', module: RobotModule.sparks);

  const AttackMod(this.code, {this.module});

  @override
  final String code;

  /// Bought in the shop; null: free from the start.
  final RobotModule? module;

  bool get free => module == null;

  static AttackMod fromCode(String code) => byCode(values, code);

  /// Codes of combat modules that no longer exist (fourteenth phone test):
  /// stored ones are dropped.
  static const removedCodes = {'pull', 'push', 'lucky_strike'};

  /// The combat module of [module] (bought in the shop).
  static AttackMod of(RobotModule module) =>
      values.firstWhere((m) => m.module == module);

  /// The combat modules the user can put in with [unlocked] modules.
  static List<AttackMod> owned(Iterable<RobotModule> unlocked) => [
    for (final m in values)
      if (m.free || unlocked.contains(m.module)) m,
  ];

  /// Change of the hit chance in percentage points.
  double get hitModifier => switch (this) {
    risk => -riskHitPenalty,
    precise => preciseHitBonus,
    overcharge => -overchargeHitPenalty,
    _ => 0,
  };
}

/// One action of a battle program: the attack of a [region] (fourteenth
/// phone test: only attacks, the modules are combat modules or upgrades).
enum RobotAction implements Coded {
  tornadoKick('tornado_kick', region: RobotRegion.legs),
  rocketFist('rocket_fist', region: RobotRegion.arms),
  hydraulicPress('hydraulic_press', region: RobotRegion.chest),
  winch('winch', region: RobotRegion.back),
  shoulderCannon('shoulder_cannon', region: RobotRegion.shoulders),
  sixpackBattery('sixpack_battery', region: RobotRegion.core);

  const RobotAction(this.code, {required this.region});

  @override
  final String code;

  /// The region of the attack.
  final RobotRegion region;

  static RobotAction fromCode(String code) => byCode(values, code);

  /// Codes of actions that no longer exist (the jammer became passive, the
  /// active modules became combat modules and an upgrade): stored programs
  /// read them as an empty place, which the attacks fill again.
  static const removedCodes = {
    'jammer',
    'energy_shield',
    'repair_drone',
    'overcharge',
    'target_lock',
  };

  /// The attack of [region].
  static RobotAction attackOf(RobotRegion region) =>
      values.firstWhere((a) => a.region == region);

  /// Damage of the attack from the [strength] 0–3 of its region, the same
  /// for all six: the strength (thirteenth phone test).
  int baseValue(int strength) => strength == 0 ? 0 : strength + attackBonus;
}

/// Whether [action] with the combat module [mod] heals (recuperation).
bool actionHeals(RobotAction? action, AttackMod? mod) =>
    action != null && mod == AttackMod.recuperation;

/// Whether [action] with [mod] needs no hit roll (recuperation, target
/// lock).
bool actionAlwaysHits(RobotAction action, AttackMod? mod) =>
    mod == AttackMod.recuperation || mod == AttackMod.targetLock;

/// [mods] made valid for [program] (twelfth phone test): only attacks in
/// the program, every module once, only owned ones ([unlocked]); null for
/// no check of ownership (codes).
Map<RobotRegion, AttackMod> normalizeMods(
  Map<RobotRegion, AttackMod> mods,
  List<RobotAction?> program, {
  Iterable<RobotModule>? unlocked,
}) {
  final owned = unlocked == null ? null : AttackMod.owned(unlocked);
  final result = <RobotRegion, AttackMod>{};
  for (final r in RobotRegion.values) {
    final m = mods[r];
    if (m == null) continue;
    if (!program.contains(RobotAction.attackOf(r))) continue;
    if (owned != null && !owned.contains(m)) continue;
    if (result.containsValue(m)) continue;
    result[r] = m;
  }
  return result;
}

/// The value of every action of [program]: damage or healing from the
/// strength of its region (no overheating since the eleventh phone test:
/// every region is in the program exactly once). [strengths] are the
/// region strengths 0–3.
List<int?> programValues(
  List<RobotAction?> program,
  Map<RobotRegion, int> strengths, [
  Map<RobotRegion, AttackMod> mods = const {},
]) => [for (final action in program) actionValue(action, strengths, mods)];

/// The final value of one [action] with the combat module on its attack:
/// damage (+1 with risk, −1 with precise down to 0, ×2 with overcharge)
/// or healing (half with recuperation).
int? actionValue(
  RobotAction? action,
  Map<RobotRegion, int> strengths,
  Map<RobotRegion, AttackMod> mods,
) {
  if (action == null) return null;
  final region = action.region;
  final base = action.baseValue(strengths[region]!);
  if (base == 0) return base;
  return switch (mods[region]) {
    AttackMod.risk => base + riskDamage,
    AttackMod.precise => base - preciseDamage,
    AttackMod.overcharge => base * 2,
    // Half becomes healing, rounded up.
    AttackMod.recuperation => (base + 1) ~/ 2,
    _ => base,
  };
}

/// The attacks in the order of a new robot: the strongest first, the
/// Sixpack-Akku third (eleventh phone test: every region exactly once).
List<RobotAction> defaultProgram(Map<RobotRegion, int> strengths) {
  int damage(RobotRegion r) => RobotAction.attackOf(r).baseValue(strengths[r]!);
  final ranked =
      [
        for (final r in RobotRegion.values)
          if (r != RobotRegion.core) r,
      ]..sort((a, b) {
        final byDamage = damage(b).compareTo(damage(a));
        return byDamage != 0 ? byDamage : a.index.compareTo(b.index);
      });
  final attacks = [for (final r in ranked) RobotAction.attackOf(r)];
  return [...attacks.take(2), RobotAction.sixpackBattery, ...attacks.skip(2)];
}

/// Whether [program] follows the rules: the six attacks, each once, in any
/// order.
bool isValidProgram(List<RobotAction?> program) =>
    program.length == programLength &&
    !program.contains(null) &&
    program.toSet().length == programLength;

/// [stored] made valid (eleventh phone test): in its order, without
/// duplicates and gaps; missing attacks follow in the order of
/// [defaultProgram]. Older programs (5 or 7 actions with repeats, modules
/// by hotswap) become the six attacks this way.
List<RobotAction> normalizeProgram(
  List<RobotAction?>? stored,
  Map<RobotRegion, int> strengths,
) {
  final result = <RobotAction>[];
  for (final a in stored ?? const <RobotAction?>[]) {
    if (a == null || result.contains(a)) continue;
    result.add(a);
  }
  for (final a in defaultProgram(strengths)) {
    if (!result.contains(a)) result.add(a);
  }
  return result;
}
