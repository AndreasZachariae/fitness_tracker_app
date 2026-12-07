/// How massive each body part of the pixel robot is drawn (2.0.0,
/// docs/ROBOTER.md §6.4; capped by the battery since the second phone
/// test). Pure Dart.
library;

import 'regions.dart';

/// Stages of a body part: 1 thin, 2 sturdy, 3 massive.
const minStage = 1;
const maxStage = 3;

/// Stage per region (fourth phone test): the strength of the region from
/// its rank (eleventh phone test), at least thin (an untrained region with
/// strength 0 is drawn thin), capped by [cap], which the battery sets
/// (BatteryStatus.stageCap). So the look matches the damage.
Map<RobotRegion, int> regionStages(RegionShares shares, int cap) => {
  for (final r in RobotRegion.values)
    r: shares.strength(r).clamp(minStage, cap),
};
