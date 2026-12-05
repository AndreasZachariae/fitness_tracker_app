import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/stages.dart';

RegionShares _shares(Map<RobotRegion, double> sets) => RegionShares(sets);

void main() {
  test('the streak caps the stage', () {
    final cases = {0: 1, 1: 1, 2: 2, 5: 2, 6: 3, 20: 3};
    for (final MapEntry(key: weeks, value: cap) in cases.entries) {
      expect(stageCap(weeks), cap, reason: '$weeks weeks');
    }
  });

  test('two strongest 3, middle two 2, weakest two 1', () {
    final stages = regionStages(
      _shares({
        RobotRegion.legs: 40,
        RobotRegion.arms: 30,
        RobotRegion.chest: 15,
        RobotRegion.back: 10,
        RobotRegion.shoulders: 5,
      }),
      6,
    );
    expect(stages, {
      RobotRegion.legs: 3,
      RobotRegion.arms: 3,
      RobotRegion.chest: 2,
      RobotRegion.back: 2,
      RobotRegion.shoulders: 1,
      RobotRegion.core: 1,
    });
  });

  test('equal shares get the same, higher stage', () {
    final even = regionStages(
      _shares({for (final r in RobotRegion.values) r: 4}),
      10,
    );
    expect(even.values.toSet(), {3});

    final three = regionStages(
      _shares({
        RobotRegion.legs: 5,
        RobotRegion.arms: 5,
        RobotRegion.chest: 5,
        RobotRegion.back: 2,
        RobotRegion.shoulders: 1,
        RobotRegion.core: 1,
      }),
      10,
    );
    expect(three[RobotRegion.chest], 3);
    expect(three[RobotRegion.back], 2); // rank 3
    expect(three[RobotRegion.shoulders], 1); // rank 4, tied
    expect(three[RobotRegion.core], 1);
  });

  test('0 % is always thin; only one region trained', () {
    final stages = regionStages(_shares({RobotRegion.legs: 8}), 10);
    expect(stages[RobotRegion.legs], 3);
    for (final r in RobotRegion.values.where((r) => r != RobotRegion.legs)) {
      expect(stages[r], 1);
    }
  });

  test('a short or broken streak keeps the robot thin', () {
    final shares = _shares({RobotRegion.legs: 8, RobotRegion.arms: 4});
    expect(regionStages(shares, 0).values.toSet(), {1});
    expect(regionStages(shares, 1).values.toSet(), {1});
    final three = regionStages(shares, 3);
    expect(three[RobotRegion.legs], 2);
    expect(three[RobotRegion.arms], 2);
  });
}
