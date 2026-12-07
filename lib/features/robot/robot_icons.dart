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
  RobotModule.hotswap => Icons.swap_horiz,
  RobotModule.jammer => Icons.wifi_tethering_off,
  RobotModule.moduleRack => Icons.dashboard_customize,
  RobotModule.corrosion => modIcon(AttackMod.corrosion),
  RobotModule.sparks => modIcon(AttackMod.sparks),
  RobotModule.luckyStrike => modIcon(AttackMod.luckyStrike),
  _ => actionIcon(RobotAction.values.firstWhere((a) => a.module == module)),
};

/// Symbols of the combat modules (twelfth phone test).
IconData modIcon(AttackMod mod) => switch (mod) {
  AttackMod.risk => Icons.warning_amber,
  AttackMod.pull => Icons.link,
  AttackMod.push => Icons.back_hand,
  AttackMod.pierce => Icons.keyboard_double_arrow_right,
  AttackMod.precise => Icons.my_location,
  AttackMod.recuperation => Icons.autorenew,
  AttackMod.corrosion => Icons.science,
  AttackMod.sparks => Icons.auto_awesome,
  AttackMod.luckyStrike => Icons.casino,
};

/// Colours of modules in the program (hotswap, combat modules): a calm
/// orange, readable in light and dark mode (twelfth phone test: the yellow
/// was too loud in dark mode).
abstract final class ModuleColors {
  static const accent = Color(0xFFE8892B);

  /// Background of a hotswapped action or a filled module slot.
  static Color background(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF4A2F17)
      : const Color(0xFFFFE9D2);

  /// Text and symbols on [background].
  static Color foreground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFFFD9B3)
      : const Color(0xFF5C3208);
}
