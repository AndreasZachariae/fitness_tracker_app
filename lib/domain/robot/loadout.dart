/// What the robot takes into a battle (2.0.0, docs/ROBOTER.md §3): the
/// history values plus the user's choices – passive modules and the battle
/// program. Pure Dart.
library;

import '../models/models.dart';
import 'actions.dart';
import 'regions.dart';
import 'robot.dart';
import 'skill_points.dart';
import 'stats.dart';

/// Points spent on [unlocked] modules.
int spentSkillPoints(Iterable<RobotModule> unlocked) =>
    unlocked.fold(0, (sum, m) => sum + m.cost);

final class Loadout {
  const Loadout({
    required this.program,
    this.mods = const {},
    required this.usesDefaultProgram,
    required this.passives,
    required this.strengths,
    required this.hitPoints,
    required this.precision,
    required this.startBonus,
    required this.armor,
    required this.luck,
    required this.cardioMinutes,
    required this.availablePoints,
    required this.unlocked,
  });

  /// Exactly [programLength] different actions: every region once, up to
  /// [hotswaps] of them replaced by active modules (eleventh phone test).
  final List<RobotAction?> program;

  /// The combat module in the slot of each attack (twelfth phone test).
  final Map<RobotRegion, AttackMod> mods;

  /// The combat module of [action].
  AttackMod? modOf(RobotAction? action) =>
      action?.region == null ? null : mods[action!.region];

  /// Combat modules the user owns (the free ones and the bought ones).
  List<AttackMod> get ownedMods => AttackMod.owned(unlocked);

  /// No own program yet: the strongest attacks (follow the training).
  final bool usesDefaultProgram;

  /// Passive modules in effect (unlocked, at most [slotCount]).
  final List<RobotModule> passives;
  final Map<RobotRegion, int> strengths;
  final int hitPoints;

  /// Hit chance in percent before the action's own modifier.
  final double precision;

  /// Extra chance in percentage points to act first.
  final double startBonus;

  /// Damage taken off every enemy hit.
  final int armor;
  final double luck;
  final int cardioMinutes;

  /// Extra start chance in percentage points (cardio, turbo fan).
  double get initiative =>
      initiativeBonus(cardioMinutes) +
      (has(RobotModule.turboFan) ? turboFanStartChance : 0);
  final int availablePoints;
  final List<RobotModule> unlocked;

  int get slots => program.length;

  /// Places where an active module may replace an attack.
  int get hotswaps => hotswapsFor(unlocked);

  /// Active modules in the program.
  int get swapped => program.where((a) => a?.module != null).length;

  /// Passive slots: 2, one more per module rack bought.
  int get slotCount => passiveSlotsFor(unlocked);

  bool has(RobotModule module) => passives.contains(module);

  /// Values of [program] (damage or healing; null for actions without a
  /// number).
  List<int?> get values => programValues(program, strengths, mods);

  /// Hit chance of [action] (with the combat module on it) in percent; null
  /// when it always hits.
  double? hitChance(RobotAction action, [AttackMod? mod]) =>
      actionAlwaysHits(action, mod)
      ? null
      : (precision + (mod?.hitModifier ?? 0)).clamp(minHitChance, maxHitChance);

  /// Actions the program can use: all attacks and unlocked active modules.
  List<RobotAction> get choices => [
    for (final a in RobotAction.values)
      if (a.isAttack || unlocked.contains(a.module)) a,
  ];
}

const minHitChance = 30.0;
const maxHitChance = 95.0;

/// The loadout of [robot] with the choices in [state].
Loadout loadoutOf(RobotStatus robot, RobotState state) {
  final usable = <RobotModule>[
    for (final m in state.passiveSlots)
      if (m.passive && state.unlockedModules.contains(m)) m,
  ];
  final passives = usable.take(passiveSlotsFor(state.unlockedModules)).toList();
  final strengths = robot.strengths;
  final stored = state.program;
  final program = normalizeProgram(
    stored,
    strengths,
    unlocked: state.unlockedModules,
  );
  return Loadout(
    program: program,
    mods: normalizeMods(state.mods, program, unlocked: state.unlockedModules),
    usesDefaultProgram: stored == null,
    passives: passives,
    strengths: strengths,
    hitPoints:
        robot.hitPoints +
        (passives.contains(RobotModule.extraBattery)
            ? extraBatteryHitPoints
            : 0),
    precision:
        robot.precision +
        (passives.contains(RobotModule.targetSensor)
            ? targetSensorPrecision
            : 0),
    startBonus: passives.contains(RobotModule.turboFan)
        ? turboFanStartChance
        : 0,
    armor: passives.contains(RobotModule.armorPlates) ? armorReduction : 0,
    luck: robot.luck,
    cardioMinutes: robot.cardioMinutes,
    availablePoints: availableSkillPoints(
      earned: robot.earnedSkillPoints,
      spent: spentSkillPoints(state.unlockedModules),
    ),
    unlocked: state.unlockedModules,
  );
}

/// [state] with [module] unlocked, or null when the [available] points do
/// not suffice or it is unlocked already.
RobotState? unlockModule(RobotState state, RobotModule module, int available) {
  if (!canUnlockAgain(state.unlockedModules, module) ||
      available < module.cost) {
    return null;
  }
  return state.copyWith(unlockedModules: [...state.unlockedModules, module]);
}

/// [state] with slot [index] holding the passive [module] (null: empty).
/// Slots have no gaps: emptying one moves the next one up, and a module put
/// into an empty slot goes after the filled ones. Null when it cannot go in
/// (locked, not passive, already in the other slot).
RobotState? setPassiveSlot(RobotState state, int index, RobotModule? module) {
  final usable = [
    for (final m in state.passiveSlots)
      if (m.passive && state.unlockedModules.contains(m)) m,
  ];
  final count = passiveSlotsFor(state.unlockedModules);
  final slots = usable.take(count).toList();
  if (index < 0 || index >= count) return null;
  List<RobotModule> fit(List<RobotModule> s) => s.take(count).toList();
  if (module == null) {
    if (index < slots.length) slots.removeAt(index);
    return state.copyWith(passiveSlots: fit(slots));
  }
  if (!module.passive || !state.unlockedModules.contains(module)) return null;
  final other = [
    for (final (i, m) in slots.indexed)
      if (i != index) m,
  ];
  if (other.contains(module)) return null;
  if (index < slots.length) {
    slots[index] = module;
  } else {
    slots.add(module);
  }
  return state.copyWith(passiveSlots: fit(slots));
}

/// What putting [picked] into [slot] of [program] does (eleventh phone
/// test): an action already in the program swaps places with the one in
/// [slot]; another one replaces it. Null when that breaks the rules (a
/// module for an attack without a free hotswap).
List<RobotAction>? pickAction(
  List<RobotAction?> program,
  int slot,
  RobotAction picked, {
  required int hotswaps,
}) {
  final result = [for (final a in program) a!];
  final other = result.indexOf(picked);
  if (other >= 0) {
    result[other] = result[slot];
    result[slot] = picked;
    return result;
  }
  result[slot] = picked;
  return isValidProgram(result, hotswaps) ? result : null;
}
