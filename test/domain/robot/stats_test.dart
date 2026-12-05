import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/stats.dart';

import '../../helpers/trainings.dart';

void main() {
  final legs = exercise(1, category: ExerciseCategory.legs);

  test('precision: 75 % + 1 % per week of streak, at most 90 %', () {
    expect(precisionFor(0), 75);
    expect(precisionFor(1), 76);
    expect(precisionFor(15), 90);
    expect(precisionFor(30), 90);
  });

  group('initiative (cardio)', () {
    final treadmill = exercise(2, category: ExerciseCategory.other);
    final unsorted = exercise(3);

    test('minutes of working sets in the category "other"', () {
      expect(
        cardioMinutes([
          training('2026-12-01', {
            treadmill: [workSet(d: 20 * 60), workSet(d: 5 * 60 + 59)],
            // Strength sets and exercises without category do not count.
            legs: [workSet(w: 50, r: 10, d: 600)],
            unsorted: [workSet(d: 600)],
          }),
          training('2026-12-03', {
            treadmill: [workSet(d: 10 * 60), workSet(d: 300, warmup: true)],
          }),
        ]),
        35,
      );
      expect(cardioMinutes(const []), 0);
    });

    test('+1 % start chance per 3 minutes, at most +20 % from 60 min', () {
      expect(initiativeBonus(0), 0);
      expect(initiativeBonus(15), 5);
      expect(initiativeBonus(30), 10);
      expect(initiativeBonus(60), 20);
      expect(initiativeBonus(200), 20);
    });
  });

  test('hit points: +1 per training in the window, at most 13', () {
    expect(hitPointsFor(0), 10);
    expect(hitPointsFor(1), 11);
    expect(hitPointsFor(2), 12);
    expect(hitPointsFor(3), 13);
    expect(hitPointsFor(7), 13);
  });

  test('luck: 5 % + 20 % per record, at most 45 %', () {
    expect(luckFor(0), 5);
    expect(luckFor(1), 25);
    expect(luckFor(2), 45);
    expect(luckFor(5), 45);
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
