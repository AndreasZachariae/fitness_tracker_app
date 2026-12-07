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

  test('the stage is the strength from the rank, at least thin', () {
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
      RobotRegion.back: 2,
      RobotRegion.shoulders: 1,
      RobotRegion.core: 1, // 0 %: strength 0, drawn thin
    });
    expect(shares.strength(RobotRegion.core), 0);
  });

  test('even training: two each of 3, 2 and 1', () {
    final even = regionStages(
      _shares({for (final r in RobotRegion.values) r: 4}),
      3,
    );
    expect(even.values.toList()..sort(), [1, 1, 2, 2, 3, 3]);
  });

  test('only one region trained: it is massive, the rest thin', () {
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
