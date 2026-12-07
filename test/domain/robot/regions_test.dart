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
    // Ranks: legs and arms the biggest; the other four equal (body order).
    expect(shares.strength(RobotRegion.legs), 3);
    expect(shares.strength(RobotRegion.arms), 3);
    expect(shares.strength(RobotRegion.chest), 2);
    expect(shares.strength(RobotRegion.core), 1);
  });

  test('without sets every share is 0 and every strength 1', () {
    final shares = regionShares(const []);
    for (final r in RobotRegion.values) {
      expect(shares.share(r), 0);
      expect(shares.strength(r), 1);
    }
  });

  test('strength 0–3 from the rank of the shares (eleventh phone test): '
      'the two biggest 3, the middle two 2, the two smallest 1, 0 % 0', () {
    final all = RegionShares({
      RobotRegion.legs: 40,
      RobotRegion.arms: 25,
      RobotRegion.chest: 15,
      RobotRegion.back: 10,
      RobotRegion.shoulders: 6,
      RobotRegion.core: 4,
    });
    expect(
      {for (final r in RobotRegion.values) r: all.strength(r)},
      {
        RobotRegion.legs: 3,
        RobotRegion.arms: 3,
        RobotRegion.chest: 2,
        RobotRegion.back: 2,
        RobotRegion.shoulders: 1,
        RobotRegion.core: 1,
      },
    );
    // Three regions trained: as strong at the top as six, the rest 0.
    final three = RegionShares({
      RobotRegion.legs: 10,
      RobotRegion.chest: 10,
      RobotRegion.back: 5,
    });
    expect(
      {for (final r in RobotRegion.values) r: three.strength(r)},
      {
        RobotRegion.chest: 3, // equal shares: body order decides
        RobotRegion.legs: 3,
        RobotRegion.back: 2,
        RobotRegion.shoulders: 0,
        RobotRegion.arms: 0,
        RobotRegion.core: 0,
      },
    );
    // Shown as 0 % (under half a percent) is 0 as well.
    final tiny = RegionShares({RobotRegion.legs: 300, RobotRegion.arms: 1});
    expect(tiny.percent(RobotRegion.arms), 0);
    expect(tiny.strength(RobotRegion.arms), 0);
    // Nothing counted yet: every region 1, so a new robot can fight.
    expect(RobotRegion.values.map(RegionShares(const {}).strength).toSet(), {
      1,
    });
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
