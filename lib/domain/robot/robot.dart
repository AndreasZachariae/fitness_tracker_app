/// Everything the robot tab shows about the robot, computed from the
/// history (2.0.0, docs/ROBOTER.md §2). Pure Dart.
library;

import '../models/models.dart';
import '../statistics.dart';
import 'regions.dart';
import 'skill_points.dart';
import 'stages.dart';
import 'stats.dart';

final class RobotStatus {
  const RobotStatus({
    required this.window,
    required this.windowFrozen,
    required this.shares,
    required this.stages,
    required this.streak,
    required this.battery,
    required this.basePrecision,
    required this.cardioMinutes,
    required this.baseHitPoints,
    required this.luck,
    required this.trainingsInWindow,
    required this.recordsInWindow,
    required this.skillRecords,
    required this.earnedSkillPoints,
    required this.uncategorized,
    required this.totalTrainings,
  });

  /// Days whose trainings count; null without any training.
  final DayRange? window;

  /// No training in the last 7 days: [window] ends at the last training.
  final bool windowFrozen;
  final RegionShares shares;
  final Map<RobotRegion, int> stages;

  /// Weeks in a row with training: the streak of the app (statistics).
  final int streak;

  /// Charge and phase; concerns only the robot.
  final BatteryStatus battery;

  /// Before the battery penalty.
  final double basePrecision;
  final int baseHitPoints;

  /// Minutes of cardio in the last 7 days (initiative).
  final int cardioMinutes;
  final double luck;
  final int trainingsInWindow;
  final int recordsInWindow;

  /// All records worth a skill point, oldest first.
  final List<SkillRecord> skillRecords;
  final int earnedSkillPoints;

  /// Trained exercises without a category in the window (not counted).
  final int uncategorized;

  /// All finished trainings (paint jobs).
  final int totalTrainings;

  /// Precision taken off while running on the battery.
  double get precisionPenalty => battery.drained * drainPrecisionPenalty;

  /// Hit points taken off while running on the battery.
  int get hitPointPenalty => battery.drained * drainHitPointPenalty;

  /// Hit chance in percent, with the battery penalty (never below
  /// [minPrecision]).
  double get precision {
    final p = basePrecision - precisionPenalty;
    return p < minPrecision ? minPrecision : p;
  }

  /// Hit points, with the battery penalty.
  int get hitPoints => baseHitPoints - hitPointPenalty;

  /// Strength 1–3 per region as the shares give it, before the battery.
  int shareStrength(RobotRegion r) => shares.strength(r);

  /// Strength 1–3 per region, capped by the battery.
  Map<RobotRegion, int> get strengths => {
    for (final r in RobotRegion.values)
      r: shares.strength(r).clamp(0, battery.strengthCap),
  };
}

/// The robot on [today]. [builtOn] is the day the robot was built (skill
/// points count from then); null before.
RobotStatus robotStatus(
  StatsData data, {
  required LocalDate today,
  LocalDate? builtOn,
}) {
  final window = robotWindow(data, today);
  final inWindow = trainingsIn(data, window);
  final shares = regionShares(inWindow);
  // Hit points, luck and cardio count only the real last 7 days (eleventh
  // phone test: a frozen window must not keep its trainings' bonus).
  final recentDays = (from: today.addDays(1 - robotWindowDays), to: today);
  final recent = trainingsIn(data, recentDays);
  final battery = batteryStatus(data, today);
  final streak = currentStreak(data, today);
  final records = skillRecords(data);
  final recordsInWindow = records
      .where((r) => recentDays.contains(r.day))
      .length;
  return RobotStatus(
    window: window,
    windowFrozen: window != null && window.to != today,
    shares: shares,
    stages: regionStages(shares, battery.stageCap),
    streak: streak,
    battery: battery,
    basePrecision: precisionFor(streak),
    cardioMinutes: cardioMinutes(recent),
    baseHitPoints: hitPointsFor(recent.length),
    luck: luckFor(recordsInWindow),
    trainingsInWindow: recent.length,
    recordsInWindow: recordsInWindow,
    skillRecords: records,
    earnedSkillPoints: earnedSkillPoints(records, builtOn),
    uncategorized: uncategorizedExercises(inWindow).length,
    totalTrainings: data.trainings.length,
  );
}
