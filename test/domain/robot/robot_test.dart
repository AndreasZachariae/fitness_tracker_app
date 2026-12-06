import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/robot.dart';
import 'package:gymlog/domain/robot/stats.dart';

import '../../helpers/trainings.dart';

void main() {
  final legs = exercise(1, category: ExerciseCategory.legs);
  final arms = exercise(2, category: ExerciseCategory.arms);
  final none = exercise(3);

  test('a new robot: thin, 75 %, 5 hit points', () {
    final r = robotStatus(statsOf(const []), today: LocalDate(2026, 12, 5));
    expect(r.window, isNull);
    expect(r.battery, BatteryStatus.fresh);
    expect(r.stages.values.toSet(), {1});
    expect(r.strengths.values.toSet(), {1});
    expect(r.precision, 75);
    expect(r.hitPoints, 5);
    expect(r.cardioMinutes, 0);
    expect(r.luck, 5);
    expect(r.earnedSkillPoints, 0);
  });

  test('values from the last 7 days and the streak', () {
    // Seven weeks in a row, the last week legs twice and arms once.
    final data = statsOf([
      for (var w = 0; w < 6; w++)
        training(LocalDate(2026, 10, 20).addDays(7 * w).toIsoString(), {
          arms: sets(3),
        }),
      training('2026-12-01', {legs: sets(12)}, minutes: 40),
      training('2026-12-03', {legs: sets(6), arms: sets(6), none: sets(2)}),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.streak, 7);
    expect(r.battery, const BatteryStatus(Battery.charged, 4));
    expect(r.trainingsInWindow, 2);
    expect(r.shares.percent(RobotRegion.legs), 75);
    // Strength and look are the same: 75 % → 3, 25 % → 2, 0 % → 1.
    expect(r.strengths[RobotRegion.legs], 3);
    expect(r.strengths[RobotRegion.arms], 2);
    expect(r.stages[RobotRegion.legs], 3);
    expect(r.stages[RobotRegion.arms], 2);
    expect(r.stages[RobotRegion.chest], 1);
    expect(r.precision, 82);
    expect(r.hitPoints, 7);
    expect(r.cardioMinutes, 0);
    expect(r.uncategorized, 1);
  });

  test('the first week: a quarter of battery, every strength 1', () {
    final data = statsOf([
      training('2026-12-01', {legs: sets(9), arms: sets(3)}),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.battery, const BatteryStatus(Battery.charged, 1));
    expect(r.shareStrength(RobotRegion.legs), 3);
    expect(r.strengths.values.toSet(), {1});
    expect(r.stages.values.toSet(), {1});
    expect(r.precision, 76);
    expect(r.hitPoints, 6);
  });

  test('a week without training: on the battery, weaker, the streak of the '
      'app is gone, the shares frozen', () {
    // Eight weeks in a row until 16 November, nothing since.
    final data = statsOf([
      for (var w = 0; w < 8; w++)
        training(LocalDate(2026, 9, 28).addDays(7 * w).toIsoString(), {
          legs: sets(4),
        }),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.battery, const BatteryStatus(Battery.draining, 3));
    // The battery does not bridge the streak (as in the statistics): 75 %,
    // −15 % for the missing quarter.
    expect(r.streak, 0);
    expect(r.precision, 60);
    expect(r.precisionPenalty, 15);
    // One training in the frozen window: 6, −1.
    expect(r.hitPoints, 5);
    expect(r.shares.percent(RobotRegion.legs), 100);
    expect(r.shareStrength(RobotRegion.legs), 3);
    expect(r.strengths[RobotRegion.legs], 3);
    expect(r.stages[RobotRegion.legs], 3);
  });

  test('battery empty: rusted, weakest, thin', () {
    final data = statsOf([
      training('2026-10-05', {legs: sets(4)}),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.battery, const BatteryStatus(Battery.rusted, 0));
    expect(r.precision, minPrecision);
    expect(r.hitPoints, 6 - 4);
    expect(r.strengths[RobotRegion.legs], 1);
    expect(r.stages[RobotRegion.legs], 1);
  });

  test('skill points from the day the robot was built', () {
    final data = statsOf([
      for (final (i, kg) in [50.0, 55.0, 60.0, 65.0, 70.0].indexed)
        training(LocalDate(2026, 11, 2).addDays(3 * i).toIsoString(), {
          legs: [workSet(w: kg, r: 10)],
        }),
    ]);
    final today = LocalDate(2026, 11, 17);
    expect(robotStatus(data, today: today).skillRecords, hasLength(2));
    expect(robotStatus(data, today: today).earnedSkillPoints, 0);
    expect(
      robotStatus(
        data,
        today: today,
        builtOn: LocalDate(2026, 11, 12),
      ).earnedSkillPoints,
      1,
    );
    // Both records lie in the last 7 days: luck 5 % + 2 × 10 %.
    expect(robotStatus(data, today: today).recordsInWindow, 2);
    expect(robotStatus(data, today: today).luck, 25);
  });
}
