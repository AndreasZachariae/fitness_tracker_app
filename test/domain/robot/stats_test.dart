import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/stats.dart';

import '../../helpers/trainings.dart';

void main() {
  final legs = exercise(1, category: ExerciseCategory.legs);

  test('precision: 65 % + 2,5 % per week of streak, at most 85 %', () {
    expect(precisionFor(0), 65);
    expect(precisionFor(1), 67.5);
    expect(precisionFor(8), 85);
    expect(precisionFor(12), 85);
  });

  group('tempo', () {
    test('sets per minute of trainings with at least 12 sets', () {
      // 12 sets in 40 min = 0,3/min → 3.
      expect(
        tempoFor([
          training('2026-12-01', {legs: sets(12)}, minutes: 40),
        ]),
        3,
      );
      // 24 sets in 48 min = 0,5/min → 10.
      expect(
        tempoFor([
          training('2026-12-01', {legs: sets(24)}, minutes: 48),
        ]),
        10,
      );
      // Together: 36 sets in 88 min ≈ 0,41/min → 7.
      expect(
        tempoFor([
          training('2026-12-01', {legs: sets(12)}, minutes: 40),
          training('2026-12-03', {legs: sets(24)}, minutes: 48),
        ]),
        7,
      );
    });

    test('short trainings do not count, slow ones give 0', () {
      expect(
        tempoFor([
          training('2026-12-01', {legs: sets(11)}, minutes: 5),
        ]),
        0,
      );
      expect(tempoFor(const []), 0);
      expect(
        tempoFor([
          training('2026-12-01', {legs: sets(12)}, minutes: 120),
        ]),
        0,
      );
      // Warm-up sets are no work.
      expect(
        tempoFor([
          training('2026-12-01', {
            legs: [...sets(11), workSet(w: 20, r: 10, warmup: true)],
          }, minutes: 10),
        ]),
        0,
      );
    });
  });

  test('hit points: +1 per training after the first, at most +3', () {
    expect(hitPointsFor(0), 10);
    expect(hitPointsFor(1), 10);
    expect(hitPointsFor(2), 11);
    expect(hitPointsFor(4), 13);
    expect(hitPointsFor(7), 13);
  });

  test('luck: 5 % + 1 % per record, at most 15 %', () {
    expect(luckFor(0), 5);
    expect(luckFor(3), 8);
    expect(luckFor(10), 15);
    expect(luckFor(20), 15);
  });

  group('battery', () {
    Battery at(String today, List<String> days) => batteryState(
      statsOf([
        for (final d in days) training(d, {legs: sets(1)}),
      ]),
      LocalDate.parse(today),
    );

    test('fresh before the first training', () {
      expect(at('2026-12-05', const []), Battery.fresh);
    });

    test('full after a training this week (also the very first one)', () {
      expect(at('2026-12-05', ['2026-12-01']), Battery.full);
      expect(at('2026-12-06', ['2026-11-24', '2026-11-30']), Battery.full);
    });

    test('half on weekdays without training this week, low at the weekend', () {
      final days = ['2026-11-18', '2026-11-25'];
      expect(at('2026-11-30', days), Battery.half); // Monday
      expect(at('2026-12-04', days), Battery.half); // Friday
      expect(at('2026-12-05', days), Battery.low); // Saturday
      expect(at('2026-12-06', days), Battery.low); // Sunday
    });

    test('emergency once a whole week passed without training', () {
      expect(at('2026-12-02', ['2026-11-18']), Battery.emergency);
    });

    test('charging after the first training back, full after the second', () {
      final back = ['2026-11-04', '2026-12-01'];
      expect(at('2026-12-02', back), Battery.charging);
      expect(at('2026-12-03', [...back, '2026-12-03']), Battery.full);
      // Still charging in the next week when only one training came.
      expect(at('2026-12-09', back), Battery.charging);
    });
  });
}
