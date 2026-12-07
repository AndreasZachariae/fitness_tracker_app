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

/// Strength and look 1–3 from the shares, as for the user's robot.
Map<RobotRegion, int> _levels(Map<RobotRegion, int> percents) =>
    rankStrengths(percents);

/// The look of [strengths]: at least thin.
Map<RobotRegion, int> _look(Map<RobotRegion, int> strengths) => {
  for (final MapEntry(key: r, value: s) in strengths.entries) r: s < 1 ? 1 : s,
};

// Shares of the practice robots (fourth phone test: strength and look
// follow them, 1–3).
const _crank = {
  RobotRegion.chest: 15,
  RobotRegion.back: 12,
  RobotRegion.legs: 13,
  RobotRegion.shoulders: 15,
  RobotRegion.arms: 35,
  RobotRegion.core: 10,
};
const _squat = {
  RobotRegion.chest: 8,
  RobotRegion.back: 18,
  RobotRegion.legs: 55,
  RobotRegion.shoulders: 7,
  RobotRegion.arms: 6,
  RobotRegion.core: 6,
};
const _box = {
  RobotRegion.chest: 30,
  RobotRegion.back: 14,
  RobotRegion.legs: 14,
  RobotRegion.shoulders: 14,
  RobotRegion.arms: 14,
  RobotRegion.core: 14,
};
const _colossus = {
  RobotRegion.chest: 30,
  RobotRegion.back: 5,
  RobotRegion.legs: 30,
  RobotRegion.shoulders: 10,
  RobotRegion.arms: 15,
  RobotRegion.core: 10,
};

/// In order of difficulty.
final practiceBots = <RobotSnapshot>[
  RobotSnapshot(
    name: 'Rostlaube',
    paint: PaintJob.steel,
    stages: _all(1),
    strengths: _all(1),
    percents: _even,
    hitPoints: 5,
    precision: 68,
    cardioMinutes: 0,
    luck: 5,
    battery: Battery.draining,
    batteryLevel: 2,
    passives: const [],
    program: const [
      RobotAction.rocketFist,
      RobotAction.tornadoKick,
      RobotAction.sixpackBattery,
      RobotAction.hydraulicPress,
      RobotAction.shoulderCannon,
      RobotAction.winch,
    ],
  ),
  RobotSnapshot(
    name: 'Kurbelwelle',
    paint: PaintJob.blue,
    stages: _look(_levels(_crank)),
    strengths: _levels(_crank),
    percents: _crank,
    hitPoints: 6,
    precision: 75,
    cardioMinutes: 10,
    luck: 5,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [],
    program: const [
      RobotAction.rocketFist,
      RobotAction.hydraulicPress,
      RobotAction.shoulderCannon,
      RobotAction.sixpackBattery,
      RobotAction.tornadoKick,
      RobotAction.winch,
    ],
    mods: const {RobotRegion.arms: AttackMod.precise},
  ),
  RobotSnapshot(
    name: 'Kniebeuge-K9',
    paint: PaintJob.red,
    stages: _look(_levels(_squat)),
    strengths: _levels(_squat),
    percents: _squat,
    hitPoints: 7,
    precision: 78,
    cardioMinutes: 20,
    luck: 25,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [],
    program: const [
      RobotAction.winch,
      RobotAction.tornadoKick,
      RobotAction.hydraulicPress,
      RobotAction.sixpackBattery,
      RobotAction.shoulderCannon,
      RobotAction.rocketFist,
    ],
    mods: const {
      RobotRegion.legs: AttackMod.risk,
      RobotRegion.back: AttackMod.precise,
    },
  ),
  RobotSnapshot(
    name: 'Panzerkiste',
    paint: PaintJob.gold,
    stages: _look(_levels(_box)),
    strengths: _levels(_box),
    percents: _box,
    hitPoints: 8,
    precision: 80,
    cardioMinutes: 15,
    luck: 5,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [RobotModule.armorPlates, RobotModule.repairDrone],
    program: const [
      RobotAction.hydraulicPress,
      RobotAction.winch,
      RobotAction.rocketFist,
      RobotAction.tornadoKick,
      RobotAction.shoulderCannon,
      RobotAction.sixpackBattery,
    ],
    mods: const {
      RobotRegion.core: AttackMod.recuperation,
      RobotRegion.chest: AttackMod.precise,
    },
  ),
  RobotSnapshot(
    name: 'Stahlkoloss',
    paint: PaintJob.carbon,
    stages: _look(_levels(_colossus)),
    strengths: _levels(_colossus),
    percents: _colossus,
    hitPoints: 9,
    precision: 90,
    cardioMinutes: 40,
    luck: 25,
    battery: Battery.charged,
    batteryLevel: 4,
    passives: const [RobotModule.armorPlates, RobotModule.targetSensor],
    program: const [
      RobotAction.tornadoKick,
      RobotAction.hydraulicPress,
      RobotAction.rocketFist,
      RobotAction.shoulderCannon,
      RobotAction.winch,
      RobotAction.sixpackBattery,
    ],
    mods: const {
      RobotRegion.legs: AttackMod.overcharge,
      RobotRegion.shoulders: AttackMod.pierce,
      RobotRegion.chest: AttackMod.targetLock,
    },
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
