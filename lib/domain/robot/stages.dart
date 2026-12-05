/// How massive each body part of the pixel robot is drawn (2.0.0,
/// docs/ROBOTER.md §6.4, "Serie + Drittel"). Pure Dart.
library;

import 'regions.dart';

/// Stages of a body part: 1 thin, 2 sturdy, 3 massive.
const minStage = 1;
const maxStage = 3;

/// The highest stage the streak allows: under 2 weeks 1, 2–5 weeks 2, from
/// 6 weeks 3. A new robot starts thin and grows with the streak; when the
/// streak breaks it shrinks again.
int stageCap(int streakWeeks) => streakWeeks < 2
    ? 1
    : streakWeeks < 6
    ? 2
    : 3;

/// Stage per region: the two strongest regions of the week get stage 3,
/// the middle two stage 2, the weakest two stage 1 – equal shares the same,
/// higher stage, 0 % always stage 1 – capped by [stageCap].
Map<RobotRegion, int> regionStages(RegionShares shares, int streakWeeks) {
  final cap = stageCap(streakWeeks);
  return {
    for (final r in RobotRegion.values) r: _stage(shares, r).clamp(1, cap),
  };
}

int _stage(RegionShares shares, RobotRegion region) {
  final share = shares.share(region);
  if (share <= 0) return minStage;
  // Competition rank: regions with a strictly bigger share before it.
  final rank = RobotRegion.values.where((r) => shares.share(r) > share).length;
  if (rank < 2) return 3;
  if (rank < 4) return 2;
  return 1;
}
