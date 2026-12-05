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

  test('without choices: default program, 5 slots, no modules', () {
    final l = loadoutOf(robot, fresh);
    expect(l.usesDefaultProgram, isTrue);
    expect(l.slots, 5);
    expect(l.program.first, RobotAction.tornadoKick);
    expect(l.program[1], RobotAction.rocketFist);
    expect(l.passives, isEmpty);
    expect(l.hitPoints, 10);
    expect(l.precision, 67.5);
    expect(l.armor, 0);
    expect(l.availablePoints, 2);
    expect(l.choices.where((a) => !a.isAttack), isEmpty);
  });

  test('own program: locked modules become "wait", padded to the slots', () {
    final l = loadoutOf(
      robot,
      fresh.copyWith(
        program: () => const [RobotAction.jammer, RobotAction.tornadoKick],
      ),
    );
    expect(l.usesDefaultProgram, isFalse);
    expect(l.program, [null, RobotAction.tornadoKick, null, null, null]);
  });

  test('passive modules change the values; memory gives a sixth slot', () {
    final state = fresh.copyWith(
      unlockedModules: const [
        RobotModule.extraBattery,
        RobotModule.memoryExpansion,
        RobotModule.targetSensor,
        RobotModule.jammer,
      ],
      passiveSlots: const [
        RobotModule.extraBattery,
        RobotModule.memoryExpansion,
      ],
      program: () => List.filled(6, RobotAction.jammer),
    );
    final l = loadoutOf(robot, state);
    expect(l.slots, 6);
    expect(l.hitPoints, 12);
    expect(l.precision, 67.5); // sensor unlocked but not in a slot
    expect(l.program, List.filled(6, RobotAction.jammer));
    expect(l.choices, contains(RobotAction.jammer));
    // Spent 2 + 3 + 2 + 1 = 8 of 2: never negative.
    expect(spentSkillPoints(state.unlockedModules), 8);
    expect(l.availablePoints, 0);

    final sensor = loadoutOf(
      robot,
      state.copyWith(
        passiveSlots: const [
          RobotModule.targetSensor,
          RobotModule.memoryExpansion,
        ],
      ),
    );
    expect(sensor.precision, 77.5);
    expect(sensor.hitPoints, 10);
  });

  test('hit chance with the action modifier, between 30 and 95 %', () {
    final l = loadoutOf(robot, fresh);
    expect(l.hitChance(RobotAction.tornadoKick), 52.5);
    expect(l.hitChance(RobotAction.rocketFist), 77.5);
    expect(l.hitChance(RobotAction.sixpackBattery), isNull);
    expect(l.values.first, 5); // legs strength 4 + 1
    expect(l.strengths[RobotRegion.legs], 4);
  });

  test('unlock needs enough points and happens once', () {
    expect(unlockModule(fresh, RobotModule.emergencyReserve, 2), isNull);
    final once = unlockModule(fresh, RobotModule.armorPlates, 2)!;
    expect(once.unlockedModules, [RobotModule.armorPlates]);
    expect(unlockModule(once, RobotModule.armorPlates, 5), isNull);
  });

  test('passive slots: only unlocked passive modules, at most two', () {
    final state = fresh.copyWith(
      unlockedModules: const [
        RobotModule.armorPlates,
        RobotModule.turboFan,
        RobotModule.extraBattery,
        RobotModule.jammer,
      ],
    );
    expect(setPassive(state, RobotModule.targetSensor, true), isNull);
    expect(setPassive(state, RobotModule.jammer, true), isNull);
    final one = setPassive(state, RobotModule.armorPlates, true)!;
    final two = setPassive(one, RobotModule.turboFan, true)!;
    expect(setPassive(two, RobotModule.extraBattery, true), isNull);
    expect(setPassive(two, RobotModule.turboFan, true), isNull);
    final out = setPassive(two, RobotModule.armorPlates, false)!;
    expect(out.passiveSlots, [RobotModule.turboFan]);
    final l = loadoutOf(robot, two);
    expect(l.armor, 1);
    expect(l.startBonus, 10);
  });
}
