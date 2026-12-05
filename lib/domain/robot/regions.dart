/// Body regions of the robot (2.0.0, docs/ROBOTER.md §2.1): the six
/// exercise categories, their share of the working sets of the last 7 days
/// and the strength 1–4 that follows from it. Pure Dart.
library;

import '../metrics.dart';
import '../models/models.dart';
import '../statistics.dart';

/// The six regions; [category] is the exercise category behind each.
enum RobotRegion implements Coded {
  chest('chest', ExerciseCategory.chest),
  back('back', ExerciseCategory.back),
  legs('legs', ExerciseCategory.legs),
  shoulders('shoulders', ExerciseCategory.shoulders),
  arms('arms', ExerciseCategory.arms),
  core('core', ExerciseCategory.core);

  const RobotRegion(this.code, this.category);

  @override
  final String code;
  final ExerciseCategory category;

  static RobotRegion fromCode(String code) => byCode(values, code);

  /// The region of an exercise category; `null` for full body (counts for
  /// all, see [regionShares]), other (cardio) and no category.
  static RobotRegion? of(ExerciseCategory? category) {
    for (final r in values) {
      if (r.category == category) return r;
    }
    return null;
  }
}

/// Days whose trainings shape the robot.
const robotWindowDays = 7;

/// A range of local days, both ends included.
typedef DayRange = ({LocalDate from, LocalDate to});

extension DayRangeX on DayRange {
  bool contains(LocalDate day) => !day.isBefore(from) && !day.isAfter(to);
}

/// The last 7 days up to [today]. Without a training in them: the 7 days up
/// to the last training ("frozen"), so the robot keeps its look while the
/// battery runs down. `null` without any training.
DayRange? robotWindow(StatsData data, LocalDate today) {
  if (data.trainings.isEmpty) return null;
  DayRange window(LocalDate end) =>
      (from: end.addDays(1 - robotWindowDays), to: end);
  final current = window(today);
  if (data.trainings.any((t) => current.contains(t.day))) return current;
  LocalDate? last;
  for (final t in data.trainings) {
    if (t.day.isAfter(today)) continue;
    if (last == null || t.day.isAfter(last)) last = t.day;
  }
  return last == null ? current : window(last);
}

/// The trainings of [data] in [window].
List<Training> trainingsIn(StatsData data, DayRange? window) => window == null
    ? const []
    : [
        for (final t in data.trainings)
          if (window.contains(t.day)) t,
      ];

/// Working sets per region. A full-body set counts 1/6 for every region;
/// other (cardio) and exercises without a category count for none.
final class RegionShares {
  RegionShares(Map<RobotRegion, double> sets)
    : sets = Map.unmodifiable({
        for (final r in RobotRegion.values) r: sets[r] ?? 0,
      }),
      total = sets.values.fold(0.0, (a, b) => a + b);

  final Map<RobotRegion, double> sets;
  final double total;

  /// Share of [region], 0–1; 0 without sets.
  double share(RobotRegion region) => total <= 0 ? 0 : sets[region]! / total;

  /// Share in whole percent for the labels ("Beine 32 %").
  int percent(RobotRegion region) => (share(region) * 100).round();

  /// Strength 1–4 of the region's attack.
  int strength(RobotRegion region) => strengthOfShare(share(region));
}

RegionShares regionShares(Iterable<Training> trainings) {
  final sets = <RobotRegion, double>{};
  for (final t in trainings) {
    for (final d in t.exercises) {
      final n = workingSets(d.sets).length;
      if (n == 0) continue;
      final category = d.exercise.category;
      if (category == ExerciseCategory.fullBody) {
        for (final r in RobotRegion.values) {
          sets[r] = (sets[r] ?? 0) + n / RobotRegion.values.length;
        }
      } else if (RobotRegion.of(category) case final r?) {
        sets[r] = (sets[r] ?? 0) + n;
      }
    }
  }
  return RegionShares(sets);
}

/// Strength of an attack from the share of its region: under 5 % → 1,
/// 5–14 % → 2, 15–29 % → 3, from 30 % → 4. Even training (16,7 %) gives
/// 3, a region trained a little gives 2 (tuned with the balancing
/// simulator: specialists stay stronger, all-rounders keep a chance).
int strengthOfShare(double share) {
  // Whole percent as shown, so label and strength never disagree.
  final percent = (share * 100).round();
  if (percent >= 30) return 4;
  if (percent >= 15) return 3;
  if (percent >= 5) return 2;
  return 1;
}

/// Exercises without a category that were trained in [trainings]: they do
/// not count for the robot (hint in the tab).
Set<int> uncategorizedExercises(Iterable<Training> trainings) => {
  for (final t in trainings)
    for (final d in t.exercises)
      if (d.exercise.category == null && workingSets(d.sets).isNotEmpty)
        d.exercise.id,
};
