import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/challenger.dart';
import 'package:gymlog/domain/robot/loadout.dart';
import 'package:gymlog/domain/robot/prng.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/robot_code.dart';

import 'balance_archetypes.dart';

int _stages(Map<RobotRegion, int> s) => s.values.fold(0, (a, b) => a + b);

void main() {
  test('stages spread in every style: same sum, each 1–3', () {
    for (final style in ChallengerStyle.values) {
      for (final total in [6, 9, 12, 15, 18]) {
        final s = spreadStages(total, style, BattleRandom(total));
        expect(_stages(s), total, reason: '$style $total');
        expect(s.values.every((v) => v >= 1 && v <= maxStrength), isTrue);
      }
    }
    // A specialist fills areas to 3 first.
    final specialist = spreadStages(
      10,
      ChallengerStyle.specialist,
      BattleRandom(1),
    );
    expect(specialist.values.where((v) => v == 3), hasLength(2));
  });

  test('a challenger has the same stages and at most the same skill points, '
      'other modules, and fits into a robot code', () {
    for (final own in [newcomerFull, veteran, specialist, allrounder]) {
      for (var seed = 1; seed <= 5; seed++) {
        final c = makeChallenger(own: own, skillPoints: 7, seed: seed);
        expect(_stages(c.strengths), _stages(own.strengths));
        expect(c.stages, c.strengths);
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

  test('the user wins about half of the battles', () {
    for (final own in [newcomerFull, veteran, specialist, allrounder]) {
      var sum = 0.0;
      for (var seed = 1; seed <= 6; seed++) {
        final c = makeChallenger(own: own, skillPoints: 6, seed: seed);
        sum += duel(own, c, n: 400).winRate;
      }
      expect(sum / 6, inInclusiveRange(0.38, 0.62), reason: own.name);
    }
  });

  test('the program cools down: never three attacks in a row', () {
    final rng = BattleRandom(3);
    final program = challengerProgram(
      allrounder.strengths,
      const [RobotModule.energyShield],
      programLength,
      rng,
    );
    expect(program, hasLength(programLength));
    var run = 0;
    for (final a in program) {
      run = a != null && a.isAttack && !a.heals ? run + 1 : 0;
      expect(run, lessThan(3));
    }
  });
}
