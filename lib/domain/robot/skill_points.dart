/// Skill points from exercise records (2.0.0, docs/ROBOTER.md §2.4). Pure
/// Dart, computed from the history – nothing is counted or stored.
library;

import '../models/models.dart';
import '../records.dart';
import '../statistics.dart';

/// Points every robot starts with, so modules can be tried right away.
const startSkillPoints = 2;

/// A record only gives a point when the exercise was trained in at least
/// this many earlier trainings: adding new exercises gives no free points.
const skillRecordMinEarlier = 3;

/// One exercise record that is worth a skill point.
typedef SkillRecord = ({int sessionId, int exerciseId, LocalDate day});

/// All exercise records (volume, reps or duration of an exercise in one
/// training, see [exerciseRecordEvents]) after at least
/// [skillRecordMinEarlier] earlier trainings of that exercise, oldest first.
List<SkillRecord> skillRecords(StatsData data) {
  final sets = <int, List<HistorySet>>{};
  final types = <int, ExerciseType>{};
  final days = <int, LocalDate>{};
  for (final t in data.trainings) {
    days[t.session.id] = t.day;
    for (final d in t.exercises) {
      types[d.exercise.id] = d.exercise.type;
      final list = sets.putIfAbsent(d.exercise.id, () => []);
      for (final s in d.sets) {
        list.add((set: s, sessionId: t.session.id));
      }
    }
  }
  final result = <SkillRecord>[];
  for (final MapEntry(key: exerciseId, value: list) in sets.entries) {
    for (final e in exerciseRecordEvents(types[exerciseId]!, list)) {
      if (e.earlier < skillRecordMinEarlier) continue;
      result.add((
        sessionId: e.sessionId,
        exerciseId: exerciseId,
        day: days[e.sessionId]!,
      ));
    }
  }
  result.sort((a, b) => a.day.compareTo(b.day));
  return result;
}

/// Points earned by records from [since] (the day the robot was built) on;
/// 0 while the robot is not built yet ([since] null).
int earnedSkillPoints(List<SkillRecord> records, LocalDate? since) =>
    since == null ? 0 : records.where((r) => !r.day.isBefore(since)).length;

/// Points left: start points + earned − spent, never below 0 (when a
/// training is deleted later, unlocked modules stay).
int availableSkillPoints({required int earned, required int spent}) {
  final left = startSkillPoints + earned - spent;
  return left < 0 ? 0 : left;
}
