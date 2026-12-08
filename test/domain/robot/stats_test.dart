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
    final treadmill = exercise(2, category: ExerciseCategory.cardio);
    final unsorted = exercise(3);
    final other = exercise(4, category: ExerciseCategory.other);

    test('minutes of working sets in the category "cardio"', () {
      expect(
        cardioMinutes([
          training('2026-12-01', {
            treadmill: [workSet(d: 20 * 60), workSet(d: 5 * 60 + 59)],
            // Strength sets, "other" (until 2.0.0 the cardio category) and
            // exercises without category do not count.
            legs: [workSet(w: 50, r: 10, d: 600)],
            unsorted: [workSet(d: 600)],
            other: [workSet(d: 600)],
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
      expect(initiativeBonus(29), 9); // whole percent
      expect(initiativeBonus(30), 10);
      expect(initiativeBonus(60), 20);
      expect(initiativeBonus(200), 20);
    });
  });

  test('hit points: 5 + 1 per training in the window, at most 8', () {
    expect(hitPointsFor(0), 5);
    expect(hitPointsFor(1), 6);
    expect(hitPointsFor(3), 8);
    expect(hitPointsFor(7), 8);
  });

  test('luck: 5 % + 10 % per record, at most 45 %', () {
    expect(luckFor(0), 5);
    expect(luckFor(1), 15);
    expect(luckFor(2), 25);
    expect(luckFor(4), 45);
    expect(luckFor(9), 45);
  });

  group('battery (quarters)', () {
    BatteryStatus at(String today, List<String> days) => batteryStatus(
      statsOf([
        for (final d in days) training(d, {legs: sets(1)}),
      ]),
      LocalDate.parse(today),
    );

    // Four weeks in a row: Mondays 2, 9, 16 and 23 November 2026.
    const fourWeeks = ['2026-11-02', '2026-11-09', '2026-11-16', '2026-11-23'];

    test('fresh before the first training', () {
      expect(at('2026-12-05', const []), BatteryStatus.fresh);
    });

    test('a quarter per week with training, full after four', () {
      expect(
        at('2026-12-02', ['2026-11-18', '2026-11-25', '2026-12-01']),
        const BatteryStatus(Battery.charged, 3),
      );
      expect(
        at('2026-12-02', [...fourWeeks, '2026-11-24', '2026-12-01']),
        const BatteryStatus(Battery.charged, 4),
      );
      // The very first training charges the first quarter.
      expect(
        at('2026-12-05', ['2026-12-01']),
        const BatteryStatus(Battery.charged, 1),
      );
    });

    test('waiting on weekdays without training this week, at risk at the '
        'weekend', () {
      final days = ['2026-11-18', '2026-11-25'];
      expect(at('2026-11-30', days).phase, Battery.waiting); // Monday
      expect(at('2026-12-04', days).phase, Battery.waiting); // Friday
      expect(at('2026-12-05', days), const BatteryStatus(Battery.atRisk, 2));
      expect(at('2026-12-06', days).phase, Battery.atRisk); // Sunday
      // 2.1.1: the penalty follows the charge, also before it runs down:
      // ½ costs one step, ¾ and full nothing.
      expect(at('2026-12-06', days).drained, 1);
      expect(const BatteryStatus(Battery.charged, 1).drained, 2);
      expect(const BatteryStatus(Battery.charged, 3).drained, 0);
      // Never trained: no penalty yet.
      expect(BatteryStatus.fresh.drained, 0);
    });

    test('a week without training runs the battery down a quarter each', () {
      final one = at('2026-12-08', fourWeeks);
      expect(one, const BatteryStatus(Battery.draining, 3));
      expect(one.onBattery, isTrue);
      // The first missing quarter is free (eleventh phone test).
      expect(one.drained, 0);
      final two = at('2026-12-15', fourWeeks);
      expect(two, const BatteryStatus(Battery.draining, 2));
      expect(two.drained, 1);
    });

    test('empty: rusted; training charges again from 0', () {
      final rusted = at('2026-12-02', ['2026-11-04']);
      expect(rusted, const BatteryStatus(Battery.rusted, 0));
      expect(rusted.drained, 3);
      expect(
        at('2026-12-03', ['2026-11-04', '2026-12-02']),
        const BatteryStatus(Battery.charged, 1),
      );
    });

    test('training again charges on from where the battery is', () {
      expect(
        at('2026-12-16', [...fourWeeks, '2026-12-15']),
        const BatteryStatus(Battery.charged, 3),
      );
    });

    test('the battery caps strength and look', () {
      const cases = {0: (1, 1), 1: (1, 1), 2: (2, 2), 3: (3, 3), 4: (3, 3)};
      for (final MapEntry(key: level, value: (strength, stage))
          in cases.entries) {
        final b = BatteryStatus(Battery.charged, level);
        expect(b.strengthCap, strength, reason: '$level/4');
        expect(b.stageCap, stage, reason: '$level/4');
      }
    });
  });
}
