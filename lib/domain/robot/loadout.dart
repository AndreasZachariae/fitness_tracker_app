/// What the robot takes into a battle (2.0.0, docs/ROBOTER.md §3): the
/// history values plus the user's choices – passive modules and the battle
/// program. Pure Dart.
library;

import '../models/models.dart';
import 'actions.dart';
import 'regions.dart';
import 'robot.dart';
import 'skill_points.dart';

/// Points spent on [unlocked] modules.
int spentSkillPoints(Iterable<RobotModule> unlocked) =>
    unlocked.fold(0, (sum, m) => sum + m.cost);

final class Loadout {
  const Loadout({
    required this.program,
    required this.usesDefaultProgram,
    required this.passives,
    required this.strengths,
    required this.hitPoints,
    required this.precision,
    required this.startBonus,
    required this.armor,
    required this.luck,
    required this.tempo,
    required this.availablePoints,
    required this.unlocked,
  });

  /// Exactly [slots] actions; null = wait.
  final List<RobotAction?> program;

  /// No own program yet: the strongest attacks (follow the training).
  final bool usesDefaultProgram;

  /// Passive modules in effect (unlocked, at most [passiveSlots]).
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
  final int tempo;
  final int availablePoints;
  final List<RobotModule> unlocked;

  int get slots => program.length;

  bool has(RobotModule module) => passives.contains(module);

  /// Overheated values of [program] (damage or healing; null for actions
  /// without a number and empty slots).
  List<int?> get values => programValues(program, strengths);

  /// Hit chance of [action] in percent; null when it always hits.
  double? hitChance(RobotAction action) => action.alwaysHits
      ? null
      : (precision + action.hitModifier).clamp(minHitChance, maxHitChance);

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
  final passives = <RobotModule>[
    for (final m in state.passiveSlots)
      if (m.passive && state.unlockedModules.contains(m)) m,
  ].take(passiveSlots).toList();
  final slots = passives.contains(RobotModule.memoryExpansion)
      ? programLengthExpanded
      : programLength;
  final strengths = robot.strengths;
  final stored = state.program;
  final source = stored ?? defaultProgram(strengths);
  final program = <RobotAction?>[
    for (var i = 0; i < slots; i++)
      if (i < source.length && _usable(source[i], state)) source[i] else null,
  ];
  return Loadout(
    program: program,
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
    tempo: robot.tempo,
    availablePoints: availableSkillPoints(
      earned: robot.earnedSkillPoints,
      spent: spentSkillPoints(state.unlockedModules),
    ),
    unlocked: state.unlockedModules,
  );
}

bool _usable(RobotAction? action, RobotState state) =>
    action != null &&
    (action.isAttack || state.unlockedModules.contains(action.module));

/// [state] with [module] unlocked, or null when the [available] points do
/// not suffice or it is unlocked already.
RobotState? unlockModule(RobotState state, RobotModule module, int available) {
  if (state.unlockedModules.contains(module) || available < module.cost) {
    return null;
  }
  return state.copyWith(unlockedModules: [...state.unlockedModules, module]);
}

/// [state] with the passive [module] put into or taken out of a slot; null
/// when it cannot go in (locked, not passive, no slot free).
RobotState? setPassive(RobotState state, RobotModule module, bool equipped) {
  final slots = [...state.passiveSlots];
  if (!equipped) {
    slots.remove(module);
    return state.copyWith(passiveSlots: slots);
  }
  if (!module.passive ||
      !state.unlockedModules.contains(module) ||
      slots.contains(module) ||
      slots.length >= passiveSlots) {
    return null;
  }
  return state.copyWith(passiveSlots: [...slots, module]);
}
