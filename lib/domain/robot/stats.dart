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

const precisionBase = 75.0;
const precisionPerWeek = 1.0;
const precisionMax = 90.0;

/// Hit chance in percent from the streak in weeks: 75 % + 1 % per week, at
/// most 90 % (wish of the human after the first phone tests).
double precisionFor(int streakWeeks) {
  final p = precisionBase + precisionPerWeek * streakWeeks;
  return p > precisionMax ? precisionMax : p;
}

// ---------------------------------------------------------------------------
// Initiative (cardio)

/// Minutes of cardio that give the full initiative.
const initiativeFullMinutes = 60;

/// Start chance in percentage points at full initiative.
const initiativeMaxBonus = 20.0;

/// Minutes of cardio in the [trainings] (of the window): the time of the
/// working sets of exercises in the category "other" (treadmill, rowing,
/// warm-up with a heart rate target …).
int cardioMinutes(Iterable<Training> trainings) {
  var seconds = 0;
  for (final t in trainings) {
    for (final d in t.exercises) {
      if (d.exercise.category != ExerciseCategory.other) continue;
      for (final s in workingSets(d.sets)) {
        seconds += s.durationSec ?? 0;
      }
    }
  }
  return seconds ~/ 60;
}

/// Extra start chance in percentage points from [minutes] of cardio:
/// +1 % per 3 minutes, at most +20 % from 60 minutes.
double initiativeBonus(int minutes) =>
    (minutes.clamp(0, initiativeFullMinutes) / initiativeFullMinutes) *
    initiativeMaxBonus;

// ---------------------------------------------------------------------------
// Endurance (frequency) → hit points

const baseHitPoints = 10;
const maxEnduranceBonus = 3;

/// Hit points from the number of trainings in the window: +1 per training,
/// at most 13 (three trainings in the last 7 days).
int hitPointsFor(int trainings) =>
    baseHitPoints + trainings.clamp(0, maxEnduranceBonus);

// ---------------------------------------------------------------------------
// Luck (records) → critical hits

const luckBase = 5.0;
const luckPerRecord = 20.0;
const luckMax = 45.0;

/// Chance of a critical hit (double damage) in percent: 5 % + 20 % per
/// skill record in the window, at most 45 % (two records).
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
