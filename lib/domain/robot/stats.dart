/// Extra values and battery of the robot (2.0.0, docs/ROBOTER.md §2.2,
/// §2.3). Pure Dart; all numbers are starting values the balancing
/// simulator may tune.
library;

import '../calendar.dart';
import '../metrics.dart';
import '../models/models.dart';
import '../statistics.dart';

// ---------------------------------------------------------------------------
// Precision (streak)

const precisionBase = 72.0;
const precisionPerWeek = 1.0;
const precisionMax = 78.0;

/// Hit chance in percent from the streak in weeks: 65 % + 2,5 % per week,
/// at most 85 % (after 8 weeks).
double precisionFor(int streakWeeks) {
  final p = precisionBase + precisionPerWeek * streakWeeks;
  return p > precisionMax ? precisionMax : p;
}

// ---------------------------------------------------------------------------
// Tempo (density)

/// Only trainings with at least this many working sets count: fast AND a
/// lot of work.
const tempoMinSets = 12;
const tempoMax = 10;
const _tempoZeroRate = 0.2; // sets per minute → 0
const _tempoFullRate = 0.5; // sets per minute → 10

/// Tempo 0–10 from the working sets per minute of the [trainings] (of the
/// window) with at least [tempoMinSets] working sets; 0 without one.
int tempoFor(Iterable<Training> trainings) {
  var sets = 0;
  var minutes = 0.0;
  for (final t in trainings) {
    final n = t.exercises.fold(0, (a, d) => a + workingSets(d.sets).length);
    final end = t.session.endedAt;
    if (n < tempoMinSets || end == null) continue;
    final m = end.difference(t.session.startedAt).inSeconds / 60;
    if (m <= 0) continue;
    sets += n;
    minutes += m;
  }
  if (minutes <= 0) return 0;
  final rate = sets / minutes;
  final tempo =
      ((rate - _tempoZeroRate) / (_tempoFullRate - _tempoZeroRate) * tempoMax)
          .round();
  return tempo.clamp(0, tempoMax);
}

// ---------------------------------------------------------------------------
// Endurance (frequency) → hit points

const baseHitPoints = 10;
const maxEnduranceBonus = 2;

/// Hit points from the number of trainings in the window (cardio-only ones
/// count too): +1 per training after the first, at most +3.
int hitPointsFor(int trainings) =>
    baseHitPoints + (trainings - 1).clamp(0, maxEnduranceBonus);

// ---------------------------------------------------------------------------
// Luck (records) → critical hits

const luckBase = 5.0;
const luckPerRecord = 1.0;
const luckMax = 15.0;

/// Chance of a critical hit (double damage) in percent: 5 % + 1 % per skill
/// record in the window, at most 15 %.
double luckFor(int records) {
  final l = luckBase + luckPerRecord * records;
  return l > luckMax ? luckMax : l;
}

// ---------------------------------------------------------------------------
// Battery

/// Condition of the robot, following the weekly streak (Mo–Su with at least
/// one training).
enum Battery {
  /// Never trained.
  fresh,

  /// Trained this week.
  full,

  /// Not trained this week yet, Monday to Friday.
  half,

  /// Saturday or Sunday without training this week while a streak runs:
  /// the streak is in danger (as the reminder on Saturday).
  low,

  /// The streak broke: rusty, asleep, weaker in battles.
  emergency,

  /// The first training after an emergency; normal again after the second.
  charging,
}

/// Penalties while on emergency power.
const emergencyPrecisionPenalty = 15.0;
const emergencyHitPointPenalty = 3;

/// Trainings after a break until the robot is fully charged again.
const rechargeTrainings = 2;

/// The battery on [today].
Battery batteryState(StatsData data, LocalDate today) {
  if (data.trainings.isEmpty) return Battery.fresh;
  final days = [
    for (final t in data.trainings)
      if (!t.day.isAfter(today)) t.day,
  ];
  if (days.isEmpty) return Battery.fresh;
  final weeks = {for (final d in days) mondayOf(d)};
  final monday = mondayOf(today);
  final trainedThisWeek = weeks.contains(monday);
  // First week of the running streak (the empty current week does not
  // break it, see currentStreak).
  var first = trainedThisWeek ? monday : monday.addDays(-7);
  if (!weeks.contains(first)) return Battery.emergency;
  while (weeks.contains(first.addDays(-7))) {
    first = first.addDays(-7);
  }
  final hadBreak = days.any((d) => d.isBefore(first));
  if (hadBreak) {
    final sinceBreak = days.where((d) => !d.isBefore(first)).length;
    if (sinceBreak < rechargeTrainings) return Battery.charging;
  }
  if (trainedThisWeek) return Battery.full;
  return today.weekday >= DateTime.saturday ? Battery.low : Battery.half;
}
