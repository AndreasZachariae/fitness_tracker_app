import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/regions.dart';

import '../../helpers/trainings.dart';

void main() {
  final legs = exercise(1, category: ExerciseCategory.legs);
  final arms = exercise(2, category: ExerciseCategory.arms);
  final full = exercise(3, category: ExerciseCategory.fullBody);
  final cardio = exercise(4, category: ExerciseCategory.other);
  final none = exercise(5);

  test('the six regions are the exercise categories', () {
    for (final r in RobotRegion.values) {
      expect(RobotRegion.of(r.category), r);
      expect(RobotRegion.fromCode(r.code), r);
    }
    expect(RobotRegion.of(ExerciseCategory.fullBody), isNull);
    expect(RobotRegion.of(ExerciseCategory.other), isNull);
    expect(RobotRegion.of(null), isNull);
  });

  test('shares count working sets; full body for all, cardio and none not', () {
    final shares = regionShares([
      training('2026-12-01', {
        legs: [...sets(6), workSet(w: 20, r: 10, warmup: true)],
        arms: sets(2),
        full: sets(6),
        cardio: sets(4),
        none: sets(3),
      }),
    ]);
    expect(shares.total, 14);
    expect(shares.sets[RobotRegion.legs], 7);
    expect(shares.percent(RobotRegion.legs), 50);
    expect(shares.percent(RobotRegion.arms), 21);
    expect(shares.percent(RobotRegion.chest), 7);
    expect(shares.strength(RobotRegion.legs), 3);
    expect(shares.strength(RobotRegion.arms), 2);
    expect(shares.strength(RobotRegion.chest), 1);
  });

  test('without sets every share is 0 and every strength 1', () {
    final shares = regionShares(const []);
    for (final r in RobotRegion.values) {
      expect(shares.share(r), 0);
      expect(shares.strength(r), 1);
    }
  });

  test('strength 1–3 from the share as shown in whole percent: under 10 %, '
      'from 10 %, from 30 % – as the stages of the look', () {
    final cases = {
      0.0: 1,
      0.094: 1,
      0.095: 2, // shown as 10 %
      0.1667: 2,
      0.294: 2,
      0.295: 3, // shown as 30 %
      1.0: 3,
    };
    for (final MapEntry(key: share, value: strength) in cases.entries) {
      expect(strengthOfShare(share), strength, reason: '$share');
    }
  });

  group('window', () {
    final today = LocalDate(2026, 12, 5);

    test('the last 7 days up to today', () {
      final data = statsOf([
        training('2026-12-01', {legs: sets(1)}),
      ]);
      final w = robotWindow(data, today)!;
      expect(w.from, LocalDate(2026, 11, 29));
      expect(w.to, today);
    });

    test('frozen at the last training when the last 7 days are empty', () {
      final data = statsOf([
        training('2026-11-10', {arms: sets(1)}),
        training('2026-11-20', {legs: sets(1)}),
      ]);
      final w = robotWindow(data, today)!;
      expect(w.from, LocalDate(2026, 11, 14));
      expect(w.to, LocalDate(2026, 11, 20));
      final inside = trainingsIn(data, w);
      expect(inside, hasLength(1));
      expect(inside.single.day, LocalDate(2026, 11, 20));
    });

    test('none without trainings; a training after today is left out', () {
      expect(robotWindow(statsOf(const []), today), isNull);
      final data = statsOf([
        training('2026-11-20', {legs: sets(1)}),
        training('2026-12-20', {legs: sets(1)}),
      ]);
      expect(robotWindow(data, today)!.to, LocalDate(2026, 11, 20));
    });
  });

  test('trained exercises without a category are counted for the hint', () {
    final trainings = [
      training('2026-12-01', {none: sets(2), legs: sets(1)}),
      training('2026-12-02', {
        none: sets(1),
        exercise(6): [workSet(w: 10, r: 5, warmup: true)],
      }),
    ];
    expect(uncategorizedExercises(trainings), {5});
  });
}
