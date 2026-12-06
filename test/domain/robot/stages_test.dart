import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/stages.dart';
import 'package:gymlog/domain/robot/stats.dart';

RegionShares _shares(Map<RobotRegion, double> sets) => RegionShares(sets);

void main() {
  test(
    'the battery caps the stage: up to ¼ thin, ½ sturdy, from ¾ massive',
    () {
      final cases = {0: 1, 1: 1, 2: 2, 3: 3, 4: 3};
      for (final MapEntry(key: level, value: cap) in cases.entries) {
        expect(
          BatteryStatus(Battery.charged, level).stageCap,
          cap,
          reason: '$level/4',
        );
      }
    },
  );

  test('the stage is the strength: under 10 % 1, from 10 % 2, from 30 % 3', () {
    final shares = _shares({
      RobotRegion.legs: 40,
      RobotRegion.arms: 30,
      RobotRegion.chest: 15,
      RobotRegion.back: 10,
      RobotRegion.shoulders: 5,
    });
    final stages = regionStages(shares, 3);
    expect(stages, {
      RobotRegion.legs: 3,
      RobotRegion.arms: 3,
      RobotRegion.chest: 2,
      RobotRegion.back: 2, // exactly 10 %
      RobotRegion.shoulders: 1,
      RobotRegion.core: 1,
    });
    for (final r in RobotRegion.values) {
      expect(stages[r], shares.strength(r), reason: r.name);
    }
  });

  test('even training: every stage 2', () {
    final even = regionStages(
      _shares({for (final r in RobotRegion.values) r: 4}),
      3,
    );
    expect(even.values.toSet(), {2});
  });

  test('0 % is always thin; only one region trained', () {
    final stages = regionStages(_shares({RobotRegion.legs: 8}), 3);
    expect(stages[RobotRegion.legs], 3);
    for (final r in RobotRegion.values.where((r) => r != RobotRegion.legs)) {
      expect(stages[r], 1);
    }
  });

  test('a low cap keeps the robot thin', () {
    final shares = _shares({RobotRegion.legs: 8, RobotRegion.arms: 4});
    expect(regionStages(shares, 1).values.toSet(), {1});
    final two = regionStages(shares, 2);
    expect(two[RobotRegion.legs], 2);
    expect(two[RobotRegion.arms], 2);
  });
}
