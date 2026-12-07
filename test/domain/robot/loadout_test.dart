import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/loadout.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/robot.dart';

import '../../helpers/trainings.dart';

void main() {
  final legs = exercise(1, category: ExerciseCategory.legs);
  final arms = exercise(2, category: ExerciseCategory.arms);
  final today = LocalDate(2026, 12, 5);
  // Legs 60 %, arms 40 % in the last 7 days, one week of streak.
  final robot = robotStatus(
    statsOf([
      training('2026-12-01', {legs: sets(6), arms: sets(4)}),
    ]),
    today: today,
    builtOn: today,
  );
  final fresh = RobotState(builtAt: DateTime.utc(2026, 12, 5));

  test('without choices: default program, 6 places, no modules', () {
    final l = loadoutOf(robot, fresh);
    expect(l.usesDefaultProgram, isTrue);
    expect(l.slots, 6);
    expect(l.hotswaps, 1);
    expect(l.swapped, 0);
    // First week: a quarter of battery caps legs and arms at 1, the others
    // were not trained (0): Tornado-Kick does most, then Raketenfaust, the
    // Sixpack-Akku third, the rest by body order.
    expect(l.program, [
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.hydraulicPress,
      RobotAction.winch,
      RobotAction.shoulderCannon,
    ]);
    expect(l.passives, isEmpty);
    expect(l.hitPoints, 6);
    expect(l.precision, 76);
    expect(l.armor, 0);
    expect(l.availablePoints, 4);
    expect(l.choices.where((a) => !a.isAttack), isEmpty);
  });

  test('own program: locked modules left out, missing regions added', () {
    final l = loadoutOf(
      robot,
      fresh.copyWith(
        program: () => const [RobotAction.targetLock, RobotAction.winch],
      ),
    );
    expect(l.usesDefaultProgram, isFalse);
    expect(l.program, [
      RobotAction.winch,
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.hydraulicPress,
      RobotAction.shoulderCannon,
    ]);
  });

  test('passive modules change the values; each hotswap lets one more '
      'module replace an attack (extension, no slot)', () {
    final state = fresh.copyWith(
      unlockedModules: const [
        RobotModule.extraBattery,
        RobotModule.hotswap,
        RobotModule.targetSensor,
        RobotModule.targetLock,
        RobotModule.repairDrone,
        RobotModule.energyShield,
      ],
      // An old DEV state had it in a slot: ignored there.
      passiveSlots: const [RobotModule.extraBattery, RobotModule.hotswap],
      program: () => const [
        RobotAction.targetLock,
        RobotAction.repairDrone,
        RobotAction.energyShield,
        RobotAction.tornadoKick,
      ],
    );
    final l = loadoutOf(robot, state);
    expect(l.slots, 6);
    expect(l.hotswaps, 2);
    expect(l.passives, [RobotModule.extraBattery]);
    expect(l.hitPoints, 8);
    expect(l.precision, 76); // sensor unlocked but not in a slot
    // Two hotswaps: the shield does not fit any more.
    expect(l.program.take(3), [
      RobotAction.targetLock,
      RobotAction.repairDrone,
      RobotAction.tornadoKick,
    ]);
    expect(l.swapped, 2);
    // Bought twice: three hotswaps; a third time is not possible.
    final twice = unlockModule(state, RobotModule.hotswap, 9)!;
    expect(loadoutOf(robot, twice).hotswaps, 3);
    expect(unlockModule(twice, RobotModule.hotswap, 9), isNull);
    expect(l.choices, contains(RobotAction.targetLock));
    // Never negative.
    expect(l.availablePoints, 0);

    final sensor = loadoutOf(
      robot,
      state.copyWith(
        passiveSlots: const [RobotModule.targetSensor, RobotModule.hotswap],
      ),
    );
    expect(sensor.precision, 86); // +10 %
    expect(sensor.hitPoints, 6);
  });

  test('picking: an action in the program swaps, a module needs a hotswap', () {
    final program = loadoutOf(robot, fresh).program;
    // Swap places with the Raketenfaust.
    expect(
      pickAction(program, 0, RobotAction.rocketFist, hotswaps: 1)!.take(2),
      [RobotAction.rocketFist, RobotAction.tornadoKick],
    );
    // A module replaces the attack in place …
    final drone = pickAction(program, 5, RobotAction.repairDrone, hotswaps: 1)!;
    expect(drone[5], RobotAction.repairDrone);
    expect(drone, isNot(contains(RobotAction.shoulderCannon)));
    // … but not a second one without another hotswap.
    expect(pickAction(drone, 4, RobotAction.targetLock, hotswaps: 1), isNull);
    // Back to the missing attack, or one module for another.
    expect(
      pickAction(drone, 5, RobotAction.shoulderCannon, hotswaps: 1)![5],
      RobotAction.shoulderCannon,
    );
    expect(
      pickAction(drone, 5, RobotAction.targetLock, hotswaps: 1)![5],
      RobotAction.targetLock,
    );
  });

  test('hit chance with the combat module, between 30 and 95 %', () {
    final l = loadoutOf(robot, fresh);
    expect(l.hitChance(RobotAction.tornadoKick), 76);
    expect(l.hitChance(RobotAction.tornadoKick, AttackMod.risk), 56);
    expect(l.hitChance(RobotAction.rocketFist, AttackMod.precise), 95);
    expect(l.hitChance(RobotAction.rocketFist, AttackMod.recuperation), isNull);
    expect(l.hitChance(RobotAction.energyShield), isNull);
    // Attacks do their strength; untrained regions nothing.
    expect(l.values, [1, 1, 0, 0, 0, 0]);
    // Legs would be 3, the battery (¼) allows 1.
    expect(robot.shareStrength(RobotRegion.legs), 3);
    expect(l.strengths[RobotRegion.legs], 1);
  });

  test('combat modules: kept on attacks, dropped with a hotswap, only owned '
      'ones', () {
    final state = fresh.copyWith(
      unlockedModules: const [RobotModule.repairDrone],
      mods: const {
        RobotRegion.legs: AttackMod.risk,
        RobotRegion.arms: AttackMod.sparks, // not bought
        RobotRegion.back: AttackMod.pull,
      },
      program: () => const [
        RobotAction.tornadoKick,
        RobotAction.rocketFist,
        RobotAction.repairDrone, // instead of the Seilwinde
        RobotAction.hydraulicPress,
        RobotAction.shoulderCannon,
        RobotAction.sixpackBattery,
      ],
    );
    final l = loadoutOf(robot, state);
    expect(l.mods, {RobotRegion.legs: AttackMod.risk});
    expect(l.modOf(RobotAction.tornadoKick), AttackMod.risk);
    expect(l.values.first, 2); // 1 + risk
    expect(l.ownedMods, hasLength(6));
  });

  test('unlock needs enough points and happens once', () {
    expect(unlockModule(fresh, RobotModule.emergencyReserve, 2), isNull);
    final once = unlockModule(fresh, RobotModule.armorPlates, 2)!;
    expect(once.unlockedModules, [RobotModule.armorPlates]);
    expect(unlockModule(once, RobotModule.armorPlates, 5), isNull);
  });

  test('passive slots: only unlocked passive modules, two without gaps', () {
    final state = fresh.copyWith(
      unlockedModules: const [
        RobotModule.armorPlates,
        RobotModule.turboFan,
        RobotModule.extraBattery,
        RobotModule.targetLock,
      ],
    );
    // Locked, active or a slot that does not exist.
    expect(setPassiveSlot(state, 0, RobotModule.targetSensor), isNull);
    expect(setPassiveSlot(state, 0, RobotModule.targetLock), isNull);
    expect(setPassiveSlot(state, 2, RobotModule.armorPlates), isNull);
    // The second slot while the first is empty: goes after the filled ones.
    final one = setPassiveSlot(state, 1, RobotModule.armorPlates)!;
    expect(one.passiveSlots, [RobotModule.armorPlates]);
    final two = setPassiveSlot(one, 1, RobotModule.turboFan)!;
    expect(two.passiveSlots, [RobotModule.armorPlates, RobotModule.turboFan]);
    // The same module in both slots: no.
    expect(setPassiveSlot(two, 0, RobotModule.turboFan), isNull);
    // Replacing one; putting it in its own slot again changes nothing.
    final swapped = setPassiveSlot(two, 0, RobotModule.extraBattery)!;
    expect(swapped.passiveSlots, [
      RobotModule.extraBattery,
      RobotModule.turboFan,
    ]);
    expect(
      setPassiveSlot(two, 1, RobotModule.turboFan)!.passiveSlots,
      two.passiveSlots,
    );
    // Emptying the first moves the second up.
    final out = setPassiveSlot(two, 0, null)!;
    expect(out.passiveSlots, [RobotModule.turboFan]);
    final l = loadoutOf(robot, two);
    expect(l.armor, 1);
    expect(l.startBonus, 20);
    expect(l.initiative, 20);
  });

  test('the module rack can be bought twice; each adds a slot', () {
    var state = fresh.copyWith(
      unlockedModules: const [
        RobotModule.armorPlates,
        RobotModule.turboFan,
        RobotModule.jammer,
        RobotModule.extraBattery,
      ],
    );
    expect(loadoutOf(robot, state).slotCount, 2);
    expect(setPassiveSlot(state, 2, RobotModule.jammer), isNull);
    // Never into a slot itself.
    final racked = unlockModule(state, RobotModule.moduleRack, 9)!;
    expect(setPassiveSlot(racked, 0, RobotModule.moduleRack), isNull);
    expect(loadoutOf(robot, racked).slotCount, 3);
    state = unlockModule(racked, RobotModule.moduleRack, 9)!;
    expect(loadoutOf(robot, state).slotCount, 4);
    // A third time: no.
    expect(unlockModule(state, RobotModule.moduleRack, 9), isNull);
    expect(spentSkillPoints(state.unlockedModules), 2 + 1 + 2 + 2 + 3 + 3);
    final full = [
      RobotModule.armorPlates,
      RobotModule.turboFan,
      RobotModule.jammer,
      RobotModule.extraBattery,
    ].indexed.fold(state, (s, e) => setPassiveSlot(s, e.$1, e.$2)!);
    final l = loadoutOf(robot, full);
    expect(l.passives, hasLength(4));
    expect((l.armor, l.startBonus, l.hitPoints), (1, 20, 6 + 2));
  });
}
