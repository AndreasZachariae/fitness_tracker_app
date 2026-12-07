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
        expect(isValidProgram(c.program), isTrue);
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

  test('the program: the six attacks, the strongest first', () {
    final program = challengerProgram(specialist.strengths, BattleRandom(3));
    expect(isValidProgram(program), isTrue);
    int value(RobotAction? a) => a!.baseValue(specialist.strengths[a.region]!);
    for (var k = 1; k < program.length; k++) {
      expect(value(program[k - 1]), greaterThanOrEqualTo(value(program[k])));
    }
  });

  test('challengers own combat modules from the shop too', () {
    final mods = {
      for (var seed = 1; seed <= 40; seed++)
        ...makeChallenger(
          own: allrounder,
          skillPoints: 9,
          seed: seed,
        ).mods.values,
    };
    expect(mods.where((m) => !m.free), isNotEmpty);
    expect(mods, isNot(contains(AttackMod.recuperation)));
  });
}
