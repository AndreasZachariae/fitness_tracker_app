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
  final chest = exercise(4, category: ExerciseCategory.chest);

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
    // Strength from the rank: legs and arms the two biggest → 3; 0 % → 0
    // (drawn thin).
    expect(r.strengths[RobotRegion.legs], 3);
    expect(r.strengths[RobotRegion.arms], 3);
    expect(r.strengths[RobotRegion.chest], 0);
    expect(r.stages[RobotRegion.legs], 3);
    expect(r.stages[RobotRegion.arms], 3);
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
    // Capped at 1; untrained regions stay 0.
    expect(r.strengths[RobotRegion.legs], 1);
    expect(r.strengths[RobotRegion.arms], 1);
    expect(r.strengths[RobotRegion.chest], 0);
    expect(r.stages.values.toSet(), {1});
    // ¼ charged: −20 % and −2 hit points (2.1.1, also while charging).
    expect(r.precision, 56);
    expect(r.hitPoints, 4);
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
    // The battery does not bridge the streak (as in the statistics): 75 %;
    // the first missing quarter costs nothing (eleventh phone test).
    expect(r.streak, 0);
    expect(r.precision, 75);
    expect(r.precisionPenalty, 0);
    // No training in the real last 7 days: no bonus from the frozen window.
    expect(r.hitPoints, 5);
    expect(r.shares.percent(RobotRegion.legs), 100);
    expect(r.shareStrength(RobotRegion.legs), 3);
    expect(r.strengths[RobotRegion.legs], 3);
    expect(r.stages[RobotRegion.legs], 3);
  });

  test('half a battery: −10 % and −1 from the second week without', () {
    final data = statsOf([
      for (var w = 0; w < 8; w++)
        training(LocalDate(2026, 9, 21).addDays(7 * w).toIsoString(), {
          legs: sets(4),
        }),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.battery, const BatteryStatus(Battery.draining, 2));
    expect(r.precisionPenalty, 10);
    expect(r.precision, 65);
    expect(r.hitPoints, 4);
  });

  test('three trainings in the frozen window give no hit points (bug of '
      'the eleventh phone test)', () {
    final data = statsOf([
      for (var w = 0; w < 7; w++)
        training(LocalDate(2026, 9, 28).addDays(7 * w).toIsoString(), {
          legs: sets(4),
        }),
      training('2026-11-17', {arms: sets(4)}),
      training('2026-11-18', {chest: sets(4)}),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.windowFrozen, isTrue);
    expect(r.trainingsInWindow, 0);
    expect(r.hitPoints, 5);
    // The look still comes from the frozen window.
    expect(r.shares.percent(RobotRegion.arms), 50);
  });

  test('battery empty: rusted, weakest, thin', () {
    final data = statsOf([
      training('2026-10-05', {legs: sets(4)}),
    ]);
    final r = robotStatus(data, today: LocalDate(2026, 12, 5));
    expect(r.battery, const BatteryStatus(Battery.rusted, 0));
    // Three quarters count: −30 %, −3.
    expect(r.precision, 75 - 30);
    expect(r.hitPoints, 5 - 3);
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
