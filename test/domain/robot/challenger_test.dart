import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/challenger.dart';
import 'package:gymlog/domain/robot/loadout.dart';
import 'package:gymlog/domain/robot/prng.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/robot_code.dart';

import 'balance_archetypes.dart';

void main() {
  test('a challenger has the same strengths on other regions, at most the '
      'same skill points, other modules, and fits into a robot code', () {
    for (final own in [newcomerFull, veteran, specialist, allrounder]) {
      for (var seed = 1; seed <= 5; seed++) {
        final c = makeChallenger(own: own, skillPoints: 7, seed: seed);
        expect(
          c.strengths.values.toList()..sort(),
          own.strengths.values.toList()..sort(),
        );
        for (final r in RobotRegion.values) {
          expect(c.stages[r], c.strengths[r]! < 1 ? 1 : c.strengths[r]);
        }
        expect(isValidProgram(c.program, maxHotswaps), isTrue);
        expect(c.passives.length, lessThanOrEqualTo(passiveSlotsExpanded));
        expect(spentSkillPoints(c.passives), lessThanOrEqualTo(7));
        expect(c.luck, own.luck);
        expect(c.cardioMinutes, own.cardioMinutes);
        // Survives the code it is stored in.
        expect(decodeRobot(encodeRobot(c)).robot, c);
      }
    }
  });

  test('the same training gives the same challenger, another one another', () {
    final a = makeChallenger(own: allrounder, skillPoints: 4, seed: 42);
    expect(makeChallenger(own: allrounder, skillPoints: 4, seed: 42), a);
    final others = {
      for (var s = 1; s <= 6; s++)
        makeChallenger(own: allrounder, skillPoints: 4, seed: s).hashCode,
    };
    expect(others.length, greaterThan(3));
  });

  test('the program: every region once, the weakest swapped for modules', () {
    final program = challengerProgram(
      specialist.strengths,
      const [RobotModule.energyShield, RobotModule.repairDrone],
      2,
      BattleRandom(3),
    );
    expect(isValidProgram(program, 2), isTrue);
    expect(program, contains(RobotAction.energyShield));
    expect(program, contains(RobotAction.repairDrone));
    // The strongest attacks stay.
    expect(program, contains(RobotAction.tornadoKick));
    expect(program, contains(RobotAction.winch));
    // One hotswap: only one module.
    final one = challengerProgram(
      specialist.strengths,
      const [RobotModule.energyShield, RobotModule.repairDrone],
      1,
      BattleRandom(3),
    );
    expect(one.where((a) => a!.module != null), hasLength(1));
  });
}
