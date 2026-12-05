import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/statistics.dart';

/// Tiny builders for domain tests on [StatsData] (like those in
/// test/domain/statistics_test.dart).
int _ids = 0;

Exercise exercise(
  int id, {
  ExerciseType type = ExerciseType.weightReps,
  ExerciseCategory? category,
}) => Exercise(
  id: id,
  name: 'E$id',
  type: type,
  category: category,
  incrementKg: 2.5,
  restSec: null,
  includeInStrengthIndex: true,
  notes: '',
  archived: false,
  createdAt: DateTime.utc(2026),
);

SetEntry workSet({double? w, int? r, int? d, bool warmup = false}) => SetEntry(
  id: ++_ids,
  sessionExerciseId: 0,
  setIndex: 1,
  weightKg: w,
  reps: r,
  durationSec: d,
  isWarmup: warmup,
  completedAt: DateTime.utc(2026),
);

/// [n] working sets of 50 kg × 10.
List<SetEntry> sets(int n, {double w = 50, int r = 10}) => [
  for (var i = 0; i < n; i++) workSet(w: w, r: r),
];

/// A training on [day] (local noon, [minutes] long) with {exercise: sets}.
Training training(
  String day,
  Map<Exercise, List<SetEntry>> sets, {
  int minutes = 60,
}) {
  final d = LocalDate.parse(day);
  final start = DateTime(d.year, d.month, d.day, 12).toUtc();
  final id = ++_ids;
  return Training(
    session: Session(
      id: id,
      planId: null,
      planNameSnapshot: null,
      startedAt: start,
      endedAt: start.add(Duration(minutes: minutes)),
      notes: '',
    ),
    exercises: [
      for (final MapEntry(key: e, value: list) in sets.entries)
        SessionExerciseDetail(
          sessionExercise: SessionExercise(
            id: ++_ids,
            sessionId: id,
            exerciseId: e.id,
            position: 0,
            targetSets: 3,
            targetReps: null,
            targetDurationSec: null,
            restSec: null,
            status: SessionExerciseStatus.done,
            completedAt: null,
          ),
          exercise: e,
          sets: list,
        ),
    ],
  );
}

/// [trainings] sorted oldest first, as the repository delivers them.
StatsData statsOf(List<Training> trainings) => StatsData(
  trainings: [...trainings]
    ..sort((a, b) => a.session.startedAt.compareTo(b.session.startedAt)),
  bodyWeights: const [],
  exercises: const [],
);
