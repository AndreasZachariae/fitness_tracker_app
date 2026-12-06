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
        // The module rack is neither a slot nor an action.
        hasLength(m.isActive ? 1 : 0),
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
    // Passive first (one bit each in robot codes): six of them; two
    // extensions.
    final passive = RobotModule.values.where((m) => m.passive).toList();
    expect(passive, hasLength(6));
    expect(RobotModule.values.where((m) => m.isExtension), hasLength(2));
    expect(passive.every((m) => m.index < 8), isTrue);
    expect(RobotModule.jammer.passive, isTrue);
  });

  test('base values from the strength', () {
    // Every attack: stage + 1; Tornado +1 more, Seilwinde −1.
    expect(RobotAction.tornadoKick.baseValue(3), 5);
    expect(RobotAction.rocketFist.baseValue(1), 2);
    expect(RobotAction.rocketFist.baseValue(3), 4);
    expect(RobotAction.winch.baseValue(1), 1);
    expect(RobotAction.winch.baseValue(3), 3);
    expect(RobotAction.sixpackBattery.baseValue(3), 3);
    expect(RobotAction.repairDrone.baseValue(1), 3);
    expect(RobotAction.energyShield.baseValue(3), isNull);
    expect(RobotAction.tornadoKick.hitModifier, -15);
    expect(RobotAction.rocketFist.hitModifier, 10);
    expect(RobotAction.sixpackBattery.alwaysHits, isTrue);
    expect(RobotAction.targetLock.alwaysHits, isTrue);
    expect(RobotAction.tornadoKick.alwaysHits, isFalse);
  });

  group('overheating (per kind of action)', () {
    final s = strengths({
      RobotRegion.legs: 4,
      RobotRegion.arms: 3,
      RobotRegion.chest: 2,
      RobotRegion.back: 1,
      RobotRegion.core: 3,
    });

    test('damage attacks in a row lose 1 per attack before them', () {
      expect(
        programValues([
          RobotAction.tornadoKick,
          RobotAction.rocketFist,
          RobotAction.hydraulicPress,
          RobotAction.tornadoKick,
          RobotAction.tornadoKick,
        ], s),
        [6, 3, 1, 3, 2],
      );
    });

    test('healings in a row as well', () {
      expect(
        programValues([
          RobotAction.sixpackBattery,
          RobotAction.repairDrone,
          RobotAction.sixpackBattery,
        ], s),
        [3, 2, 1],
      );
    });

    test('down to 0, never below', () {
      expect(programValues(List.filled(4, RobotAction.winch), s), [1, 0, 0, 0]);
    });

    test('another kind of action or waiting in between resets it', () {
      expect(
        programValues([
          RobotAction.tornadoKick,
          RobotAction.sixpackBattery,
          RobotAction.tornadoKick,
          null,
          RobotAction.tornadoKick,
        ], s),
        [6, 3, 6, null, 6],
      );
      expect(
        programValues([
          RobotAction.rocketFist,
          RobotAction.energyShield,
          RobotAction.rocketFist,
        ], s),
        [4, null, 4],
      );
    });

    test('modules without a number have no value', () {
      expect(
        programValues([RobotAction.targetLock, RobotAction.targetLock], s),
        [null, null],
      );
    });
  });

  test(
    'default program: two strongest attacks, cooled by the Sixpack-Akku',
    () {
      final program = defaultProgram(
        strengths({
          RobotRegion.legs: 4,
          RobotRegion.arms: 3,
          // The core heals: never one of the two attacks.
          RobotRegion.core: 4,
        }),
      );
      expect(program, [
        RobotAction.tornadoKick,
        RobotAction.rocketFist,
        RobotAction.sixpackBattery,
        RobotAction.tornadoKick,
        RobotAction.rocketFist,
      ]);
      expect(program, hasLength(programLength));
    },
  );
}
