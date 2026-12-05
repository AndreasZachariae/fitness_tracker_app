/// Five built-in practice robots of growing strength (2.0.0,
/// docs/ROBOTER.md §4.3), unlocked one after the other. They are also the
/// reference for balancing and allow battles without a second phone.
/// Pure Dart.
library;

import 'actions.dart';
import 'paint_jobs.dart';
import 'regions.dart';
import 'snapshot.dart';
import 'stats.dart';

const _even = {
  RobotRegion.chest: 17,
  RobotRegion.back: 17,
  RobotRegion.legs: 17,
  RobotRegion.shoulders: 17,
  RobotRegion.arms: 16,
  RobotRegion.core: 16,
};

Map<RobotRegion, int> _all(int value) => {
  for (final r in RobotRegion.values) r: value,
};

/// In order of difficulty.
final practiceBots = <RobotSnapshot>[
  RobotSnapshot(
    name: 'Rostlaube',
    paint: PaintJob.steel,
    stages: _all(1),
    strengths: _all(1),
    percents: _even,
    hitPoints: 10,
    precision: 68,
    cardioMinutes: 0,
    luck: 5,
    battery: Battery.draining,
    batteryLevel: 2,
    passives: const [],
    program: const [
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.tornadoKick,
      RobotAction.hydraulicPress,
      RobotAction.rocketFist,
    ],
  ),
  RobotSnapshot(
    name: 'Kurbelwelle',
    paint: PaintJob.blue,
    stages: {..._all(1), RobotRegion.arms: 2, RobotRegion.shoulders: 2},
    strengths: {..._all(2), RobotRegion.arms: 4, RobotRegion.chest: 3},
    percents: const {
      RobotRegion.chest: 15,
      RobotRegion.back: 12,
      RobotRegion.legs: 13,
      RobotRegion.shoulders: 15,
      RobotRegion.arms: 35,
      RobotRegion.core: 10,
    },
    hitPoints: 11,
    precision: 75,
    cardioMinutes: 10,
    luck: 5,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [],
    program: const [
      RobotAction.rocketFist,
      RobotAction.hydraulicPress,
      RobotAction.sixpackBattery,
      RobotAction.rocketFist,
      RobotAction.shoulderCannon,
    ],
  ),
  RobotSnapshot(
    name: 'Kniebeuge-K9',
    paint: PaintJob.red,
    stages: {..._all(1), RobotRegion.legs: 3, RobotRegion.back: 2},
    strengths: {..._all(2), RobotRegion.legs: 4, RobotRegion.back: 3},
    percents: const {
      RobotRegion.chest: 8,
      RobotRegion.back: 18,
      RobotRegion.legs: 55,
      RobotRegion.shoulders: 7,
      RobotRegion.arms: 6,
      RobotRegion.core: 6,
    },
    hitPoints: 12,
    precision: 78,
    cardioMinutes: 20,
    luck: 25,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [],
    program: const [
      RobotAction.winch,
      RobotAction.tornadoKick,
      RobotAction.sixpackBattery,
      RobotAction.winch,
      RobotAction.tornadoKick,
    ],
  ),
  RobotSnapshot(
    name: 'Panzerkiste',
    paint: PaintJob.gold,
    stages: {..._all(2), RobotRegion.chest: 3, RobotRegion.core: 3},
    strengths: {..._all(3), RobotRegion.chest: 4},
    percents: const {
      RobotRegion.chest: 25,
      RobotRegion.back: 15,
      RobotRegion.legs: 15,
      RobotRegion.shoulders: 15,
      RobotRegion.arms: 15,
      RobotRegion.core: 15,
    },
    hitPoints: 13,
    precision: 80,
    cardioMinutes: 15,
    luck: 5,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [RobotModule.armorPlates],
    program: const [
      RobotAction.hydraulicPress,
      RobotAction.repairDrone,
      RobotAction.shoulderCannon,
      RobotAction.hydraulicPress,
      RobotAction.sixpackBattery,
    ],
  ),
  RobotSnapshot(
    name: 'Stahlkoloss',
    paint: PaintJob.carbon,
    stages: {..._all(3), RobotRegion.back: 2, RobotRegion.core: 2},
    strengths: {
      ..._all(3),
      RobotRegion.chest: 4,
      RobotRegion.legs: 4,
      RobotRegion.arms: 4,
    },
    percents: const {
      RobotRegion.chest: 22,
      RobotRegion.back: 12,
      RobotRegion.legs: 24,
      RobotRegion.shoulders: 10,
      RobotRegion.arms: 22,
      RobotRegion.core: 10,
    },
    hitPoints: 13,
    precision: 90,
    cardioMinutes: 40,
    luck: 25,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [RobotModule.armorPlates, RobotModule.targetSensor],
    program: const [
      RobotAction.overcharge,
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.tornadoKick,
    ],
  ),
];

/// How many practice robots are open after [defeated] (names beaten).
int unlockedPracticeBots(Set<String> defeated) {
  var open = 1;
  for (final bot in practiceBots) {
    if (!defeated.contains(bot.name) || open >= practiceBots.length) break;
    open++;
  }
  return open;
}
