/// What the robot says in its speech bubble (2.0.0, docs/ROBOTER.md §7.1):
/// the occasion follows the battery (or a fresh record), the line goes
/// through the list one day after the other – not random, like the
/// reminders since 1.8.1. Pure Dart; the texts are in `strings_de.dart`.
library;

import '../models/models.dart';
import 'robot.dart';
import 'stats.dart';

enum SpeechOccasion { fresh, full, half, low, emergency, charging, record }

/// A record today or yesterday beats the battery – unless the robot sleeps
/// on emergency power.
SpeechOccasion speechOccasion(RobotStatus robot, LocalDate today) {
  if (robot.battery != Battery.emergency &&
      robot.skillRecords.any(
        (r) => !r.day.isBefore(today.addDays(-1)) && !r.day.isAfter(today),
      )) {
    return SpeechOccasion.record;
  }
  return switch (robot.battery) {
    Battery.fresh => SpeechOccasion.fresh,
    Battery.full => SpeechOccasion.full,
    Battery.half => SpeechOccasion.half,
    Battery.low => SpeechOccasion.low,
    Battery.emergency => SpeechOccasion.emergency,
    Battery.charging => SpeechOccasion.charging,
  };
}

final _epoch = LocalDate(2026, 1, 5);

/// Index of today's line among [count] lines: the next one every day.
int speechLine(LocalDate today, int count) {
  if (count <= 0) return 0;
  final days = today.differenceInDays(_epoch);
  return days % count;
}
