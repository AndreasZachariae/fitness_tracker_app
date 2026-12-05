import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/records.dart';
import 'package:gymlog/domain/robot/skill_points.dart';
import 'package:gymlog/domain/statistics.dart';

import '../../helpers/trainings.dart';

void main() {
  final bench = exercise(1, category: ExerciseCategory.chest);
  final curl = exercise(2, category: ExerciseCategory.arms);

  // Volume per training: 500, 600, 700, 800, 700, 900 (kg × 10 reps).
  final days = ['2026-11-02', '2026-11-05', '2026-11-09', '2026-11-12'];
  List<Training> history() => [
    for (final (i, kg) in [50.0, 60.0, 70.0, 80.0].indexed)
      training(days[i], {
        bench: [workSet(w: kg, r: 10)],
      }),
    training('2026-11-16', {
      bench: [workSet(w: 70, r: 10)],
    }),
    training('2026-11-19', {
      bench: [workSet(w: 90, r: 10)],
      // A new exercise: its second training is a record, but no point.
      curl: [workSet(w: 10, r: 10)],
    }),
    training('2026-11-23', {
      curl: [workSet(w: 12, r: 10)],
    }),
  ];

  test('record events know how many trainings came before', () {
    final list = [
      for (final t in history())
        for (final d in t.exercises)
          if (d.exercise.id == bench.id)
            for (final s in d.sets) (set: s, sessionId: t.session.id),
    ];
    final events = exerciseRecordEvents(bench.type, list);
    expect([for (final e in events) e.earlier], [1, 2, 3, 5]);
    expect(exerciseRecordSessions(bench.type, list), {
      for (final e in events) e.sessionId,
    });
  });

  test('a point only after at least 3 earlier trainings of the exercise', () {
    final records = skillRecords(statsOf(history()));
    expect(
      [for (final r in records) r.day.toIsoString()],
      ['2026-11-12', '2026-11-19'],
    );
    expect(records.every((r) => r.exerciseId == bench.id), isTrue);
  });

  test('warm-up sets set no record', () {
    final records = skillRecords(
      statsOf([
        for (final d in days)
          training(d, {
            bench: [workSet(w: 50, r: 10)],
          }),
        training('2026-11-16', {
          bench: [workSet(w: 50, r: 10), workSet(w: 100, r: 10, warmup: true)],
        }),
      ]),
    );
    expect(records, isEmpty);
  });

  test('earned from the day the robot was built; none before', () {
    final records = skillRecords(statsOf(history()));
    expect(earnedSkillPoints(records, null), 0);
    expect(earnedSkillPoints(records, LocalDate(2026, 11, 1)), 2);
    expect(earnedSkillPoints(records, LocalDate(2026, 11, 13)), 1);
    expect(earnedSkillPoints(records, LocalDate(2026, 11, 19)), 1);
    expect(earnedSkillPoints(records, LocalDate(2026, 11, 20)), 0);
  });

  test('available: 4 start points + earned − spent, never negative', () {
    expect(availableSkillPoints(earned: 0, spent: 0), 4);
    expect(availableSkillPoints(earned: 3, spent: 4), 3);
    expect(availableSkillPoints(earned: 0, spent: 9), 0);
  });
}
