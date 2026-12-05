/// How massive each body part of the pixel robot is drawn (2.0.0,
/// docs/ROBOTER.md §6.4; capped by the battery since the second phone
/// test). Pure Dart.
library;

import 'regions.dart';

/// Stages of a body part: 1 thin, 2 sturdy, 3 massive.
const minStage = 1;
const maxStage = 3;

/// Stage per region: the two strongest regions of the week get stage 3,
/// the middle two stage 2, the weakest two stage 1 – equal shares the same,
/// higher stage, 0 % always stage 1 – capped by [cap], which the battery
/// sets (BatteryStatus.stageCap): a new robot starts thin and grows as the
/// battery charges; when it runs down the robot shrinks again.
Map<RobotRegion, int> regionStages(RegionShares shares, int cap) => {
  for (final r in RobotRegion.values) r: _stage(shares, r).clamp(minStage, cap),
};

int _stage(RegionShares shares, RobotRegion region) {
  final share = shares.share(region);
  if (share <= 0) return minStage;
  // Competition rank: regions with a strictly bigger share before it.
  final rank = RobotRegion.values.where((r) => shares.share(r) > share).length;
  if (rank < 2) return 3;
  if (rank < 4) return 2;
  return 1;
}
