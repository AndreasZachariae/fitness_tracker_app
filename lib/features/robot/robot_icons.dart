import 'package:flutter/material.dart';

import '../../core/theme/gym_colors.dart';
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
};

IconData moduleIcon(RobotModule module) => switch (module) {
  RobotModule.armorPlates => Icons.security,
  RobotModule.extraBattery => Icons.battery_full,
  RobotModule.targetSensor => Icons.track_changes,
  RobotModule.turboFan => Icons.wind_power,
  RobotModule.emergencyReserve => Icons.health_and_safety,
  RobotModule.jammer => Icons.wifi_tethering_off,
  RobotModule.repairDrone => Icons.healing,
  RobotModule.moduleRack => Icons.dashboard_customize,
  RobotModule.energyShield ||
  RobotModule.overcharge ||
  RobotModule.targetLock ||
  RobotModule.corrosion ||
  RobotModule.sparks => modIcon(AttackMod.of(module)),
};

/// Symbols of the combat modules (twelfth phone test).
IconData modIcon(AttackMod mod) => switch (mod) {
  AttackMod.risk => Icons.warning_amber,
  AttackMod.pierce => Icons.keyboard_double_arrow_right,
  AttackMod.precise => Icons.my_location,
  AttackMod.recuperation => Icons.autorenew,
  AttackMod.energyShield => Icons.shield,
  AttackMod.overcharge => Icons.bolt,
  AttackMod.targetLock => Icons.center_focus_strong,
  AttackMod.corrosion => Icons.science,
  AttackMod.sparks => Icons.auto_awesome,
};

/// One colour set: frame and symbols, background, text on the background.
typedef ModulePalette = ({Color accent, Color background, Color foreground});

/// Colours of modules (twelfth phone test, after the orange was too loud):
/// upgrades in the supersets' orange, combat modules in the rotations'
/// green – both from the training page, calm in light and dark mode.
abstract final class ModuleColors {
  static ModulePalette upgrade(BuildContext context) {
    final g = GymColors.of(context);
    return (
      accent: g.superset,
      background: g.supersetContainer,
      foreground: Theme.of(context).colorScheme.onSurface,
    );
  }

  static ModulePalette combat(BuildContext context) {
    final g = GymColors.of(context);
    return (
      accent: g.rotation,
      background: g.rotationContainer,
      foreground: Theme.of(context).colorScheme.onSurface,
    );
  }
}
