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

/// Lowest precision, even with an empty battery (the lowest hit chance).
const minPrecision = 30.0;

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
/// working sets of exercises in the category "cardio" (treadmill, rowing,
/// skipping rope …; "other" before the category existed).
int cardioMinutes(Iterable<Training> trainings) {
  var seconds = 0;
  for (final t in trainings) {
    for (final d in t.exercises) {
      if (d.exercise.category != ExerciseCategory.cardio) continue;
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
    (minutes.clamp(0, initiativeFullMinutes) ~/ _minutesPerPercent).toDouble();

/// Cardio minutes for each percent of start chance.
const _minutesPerPercent = initiativeFullMinutes ~/ initiativeMaxBonus;

// ---------------------------------------------------------------------------
// Endurance (frequency) → hit points

const baseHitPoints = 5;
const maxEnduranceBonus = 3;

/// Hit points from the number of trainings in the window: +1 per training,
/// at most 8 (three trainings in the last 7 days; 10 with the extra
/// battery). Fewer since the third phone test, so battles end by knockout
/// more often.
int hitPointsFor(int trainings) =>
    baseHitPoints + trainings.clamp(0, maxEnduranceBonus);

// ---------------------------------------------------------------------------
// Luck (records) → critical hits

const luckBase = 5.0;
const luckPerRecord = 10.0;
const luckMax = 45.0;

/// Chance of a critical hit (double damage) in percent: 5 % + 10 % per
/// skill record in the window, at most 45 % (four records).
double luckFor(int records) {
  final l = luckBase + luckPerRecord * records;
  return l > luckMax ? luckMax : l;
}

// ---------------------------------------------------------------------------
// Battery

/// Phase of the battery (2.0.0, after the second phone test): it charges a
/// quarter with every week of training and runs down a quarter with every
/// week without (like a streak freeze); empty, the robot rusts.
enum Battery {
  /// Never trained.
  fresh,

  /// Trained this week: charging.
  charged,

  /// Not trained this week yet, Monday to Friday.
  waiting,

  /// Saturday or Sunday without training this week: a quarter is about to
  /// go (as the reminder on Saturday).
  atRisk,

  /// A whole week without training: the robot runs on its battery and is
  /// weaker for every missing quarter.
  draining,

  /// The battery is empty: rusty, asleep, weakest.
  rusted,
}

/// Quarters of a full battery.
const batteryQuarters = 4;

/// Start chance of a battle without any advantage on either side.
const baseStartChance = 50.0;

/// Penalties per missing quarter, counted from ½ down (eleventh phone
/// test: ¾ costs nothing). Since 2.1.1 always by the charge, also while
/// the battery charges up (decision of the human).
const drainPrecisionPenalty = 10.0;
const drainHitPointPenalty = 1;

/// Quarters a battery may miss without a penalty.
const freeQuarters = 1;

/// The battery on a day: its phase and the charged quarters 0–4. It only
/// concerns the robot: the streak of the app (statistics, precision) stays
/// as it is; the battery lets the strength cap fall step by step (3, 2, 1)
/// instead of at once.
final class BatteryStatus {
  const BatteryStatus(this.phase, this.level);

  static const fresh = BatteryStatus(Battery.fresh, 0);

  final Battery phase;

  /// Charged quarters, 0–[batteryQuarters].
  final int level;

  /// Running on the battery: the penalties count.
  bool get onBattery => phase == Battery.draining || phase == Battery.rusted;

  /// Quarters the penalties count for: the missing ones beyond the first,
  /// so ¾ costs nothing, ½ one step, empty three – whether the battery
  /// charges or runs down (2.1.1: before only while running on it).
  /// A robot that never trained ([Battery.fresh]) has no penalty, so a new
  /// user can try a battle at once.
  int get drained {
    if (phase == Battery.fresh) return 0;
    final missing = batteryQuarters - freeQuarters - level;
    return missing < 0 ? 0 : missing;
  }

  /// The highest strength the battery allows: up to ¼ → 1, ½ → 2, from ¾
  /// → 3 (the same as [stageCap]).
  int get strengthCap => stageCap;

  /// The highest look stage: up to ¼ thin, ½ sturdy, from ¾ massive.
  int get stageCap => level <= 1
      ? 1
      : level == 2
      ? 2
      : 3;

  @override
  bool operator ==(Object other) =>
      other is BatteryStatus && other.phase == phase && other.level == level;

  @override
  int get hashCode => Object.hash(phase, level);

  @override
  String toString() => 'BatteryStatus($phase, $level/4)';
}

/// The battery on [today], week by week from the first training: +¼ for a
/// week with training (at most full), −¼ for one without. The running week
/// counts once it has a training.
BatteryStatus batteryStatus(StatsData data, LocalDate today) {
  final weeks = {
    for (final t in data.trainings)
      if (!t.day.isAfter(today)) mondayOf(t.day),
  };
  if (weeks.isEmpty) return BatteryStatus.fresh;
  final monday = mondayOf(today);
  var week = weeks.reduce((a, b) => a.isBefore(b) ? a : b);
  var level = 0;
  var lastTrained = false;
  for (; week.isBefore(monday); week = week.addDays(7)) {
    lastTrained = weeks.contains(week);
    if (lastTrained) {
      level = level < batteryQuarters ? level + 1 : level;
    } else {
      level = level > 0 ? level - 1 : 0;
    }
  }
  if (weeks.contains(monday)) {
    return BatteryStatus(
      Battery.charged,
      level < batteryQuarters ? level + 1 : level,
    );
  }
  if (!lastTrained) {
    return BatteryStatus(level == 0 ? Battery.rusted : Battery.draining, level);
  }
  return BatteryStatus(
    today.weekday >= DateTime.saturday ? Battery.atRisk : Battery.waiting,
    level,
  );
}
