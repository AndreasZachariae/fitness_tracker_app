import 'package:flutter/material.dart';

import '../../domain/robot/actions.dart';

/// Symbols of the robot's actions and modules (2.0.0).
IconData actionIcon(RobotAction? action) => switch (action) {
  null => Icons.hourglass_empty,
  RobotAction.tornadoKick => Icons.cyclone,
  RobotAction.rocketFist => Icons.rocket_launch,
  RobotAction.hydraulicPress => Icons.compress,
  RobotAction.winch => Icons.link,
  RobotAction.shoulderCannon => Icons.flare,
  RobotAction.sixpackBattery => Icons.battery_charging_full,
  RobotAction.energyShield => Icons.shield,
  RobotAction.repairDrone => Icons.healing,
  RobotAction.overcharge => Icons.bolt,
  RobotAction.targetLock => Icons.center_focus_strong,
};

IconData moduleIcon(RobotModule module) => switch (module) {
  RobotModule.armorPlates => Icons.security,
  RobotModule.extraBattery => Icons.battery_full,
  RobotModule.targetSensor => Icons.track_changes,
  RobotModule.turboFan => Icons.wind_power,
  RobotModule.emergencyReserve => Icons.health_and_safety,
  RobotModule.memoryExpansion => Icons.memory,
  RobotModule.jammer => Icons.wifi_tethering_off,
  RobotModule.moduleRack => Icons.dashboard_customize,
  _ => actionIcon(RobotAction.values.firstWhere((a) => a.module == module)),
};
