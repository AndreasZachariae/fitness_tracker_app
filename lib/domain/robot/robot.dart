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

  /// Weeks in a row with training.
  final int streak;
  final Battery battery;

  /// Before the emergency penalty.
  final double basePrecision;
  final int baseHitPoints;

  /// Minutes of cardio in the window (initiative).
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

  bool get onEmergencyPower => battery == Battery.emergency;

  /// Hit chance in percent, with the emergency penalty.
  double get precision => onEmergencyPower
      ? basePrecision - emergencyPrecisionPenalty
      : basePrecision;

  /// Hit points, with the emergency penalty.
  int get hitPoints => onEmergencyPower
      ? baseHitPoints - emergencyHitPointPenalty
      : baseHitPoints;

  /// Strength 1–4 per region.
  Map<RobotRegion, int> get strengths => {
    for (final r in RobotRegion.values) r: shares.strength(r),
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
  final streak = currentStreak(data, today);
  final records = skillRecords(data);
  final recordsInWindow = window == null
      ? 0
      : records.where((r) => window.contains(r.day)).length;
  return RobotStatus(
    window: window,
    windowFrozen: window != null && window.to != today,
    shares: shares,
    stages: regionStages(shares, streak),
    streak: streak,
    battery: batteryState(data, today),
    basePrecision: precisionFor(streak),
    cardioMinutes: cardioMinutes(inWindow),
    baseHitPoints: hitPointsFor(inWindow.length),
    luck: luckFor(recordsInWindow),
    trainingsInWindow: inWindow.length,
    recordsInWindow: recordsInWindow,
    skillRecords: records,
    earnedSkillPoints: earnedSkillPoints(records, builtOn),
    uncategorized: uncategorizedExercises(inWindow).length,
    totalTrainings: data.trainings.length,
  );
}
