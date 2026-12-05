import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/regions.dart';

void main() {
  Map<RobotRegion, int> strengths([Map<RobotRegion, int> s = const {}]) => {
    for (final r in RobotRegion.values) r: s[r] ?? 2,
  };

  test('one attack per region, one action per active module', () {
    for (final r in RobotRegion.values) {
      expect(RobotAction.values.where((a) => a.region == r), hasLength(1));
      expect(RobotAction.attackOf(r).region, r);
    }
    for (final m in RobotModule.values) {
      expect(
        RobotAction.values.where((a) => a.module == m),
        hasLength(m.passive ? 0 : 1),
      );
    }
    final codes = [for (final a in RobotAction.values) a.code];
    expect(codes.toSet(), hasLength(codes.length));
    for (final a in RobotAction.values) {
      expect(RobotAction.fromCode(a.code), a);
      expect(a.isAttack, a.region != null);
    }
    for (final m in RobotModule.values) {
      expect(RobotModule.fromCode(m.code), m);
      expect(m.cost, inInclusiveRange(1, 3));
    }
    expect(RobotModule.values.where((m) => m.passive), hasLength(6));
  });

  test('base values from the strength', () {
    expect(RobotAction.tornadoKick.baseValue(4), 5);
    expect(RobotAction.rocketFist.baseValue(2), 2);
    expect(RobotAction.winch.baseValue(1), 1);
    expect(RobotAction.winch.baseValue(3), 2);
    expect(RobotAction.sixpackBattery.baseValue(3), 3);
    expect(RobotAction.repairDrone.baseValue(1), 3);
    expect(RobotAction.energyShield.baseValue(4), isNull);
    expect(RobotAction.tornadoKick.hitModifier, -15);
    expect(RobotAction.rocketFist.hitModifier, 10);
    expect(RobotAction.sixpackBattery.alwaysHits, isTrue);
    expect(RobotAction.targetLock.alwaysHits, isTrue);
    expect(RobotAction.tornadoKick.alwaysHits, isFalse);
  });

  group('overheating', () {
    final legs4 = strengths({RobotRegion.legs: 4, RobotRegion.back: 1});

    test('the same action in a row loses 1 per repeat', () {
      expect(programValues(List.filled(5, RobotAction.tornadoKick), legs4), [
        5,
        4,
        3,
        2,
        1,
      ]);
      expect(
        programValues([
          RobotAction.repairDrone,
          RobotAction.repairDrone,
        ], legs4),
        [3, 2],
      );
    });

    test('never below 1', () {
      expect(programValues(List.filled(3, RobotAction.winch), legs4), [
        1,
        1,
        1,
      ]);
    });

    test('another action or an empty slot in between resets it', () {
      expect(
        programValues([
          RobotAction.tornadoKick,
          RobotAction.rocketFist,
          RobotAction.tornadoKick,
          null,
          RobotAction.tornadoKick,
        ], legs4),
        [5, 2, 5, null, 5],
      );
    });

    test('modules without a number have no value', () {
      expect(programValues([RobotAction.jammer, RobotAction.jammer], legs4), [
        null,
        null,
      ]);
    });
  });

  test('default program: strongest attacks, none twice', () {
    final program = defaultProgram(
      strengths({RobotRegion.legs: 4, RobotRegion.arms: 3}),
    );
    expect(program, [
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.hydraulicPress,
      RobotAction.winch,
      RobotAction.shoulderCannon,
    ]);
    expect(program.toSet(), hasLength(programLength));
  });
}
