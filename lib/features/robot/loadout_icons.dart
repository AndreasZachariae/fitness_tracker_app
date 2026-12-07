import 'package:flutter/material.dart';

import '../../domain/robot/actions.dart';
import '../../domain/robot/regions.dart';
import 'robot_icons.dart';

/// A small overview of a robot's battle program and upgrades as symbols
/// (2.0.0, fifth phone test): in the battle, on the challenge, the shared
/// card and the widgets. [active] marks the action that is being played.
/// Fourteenth phone test: always the six attacks in one row that never
/// wraps (it scales down instead), a combat module ([mods]) as a small
/// badge on its attack, the upgrades in the modules' orange in a row of
/// their own.
class LoadoutIcons extends StatelessWidget {
  const LoadoutIcons({
    required this.program,
    required this.passives,
    this.mods = const {},
    this.active,
    this.size = 18,
    super.key,
  });

  final List<RobotAction?> program;
  final List<RobotModule> passives;
  final Map<RobotRegion, AttackMod> mods;
  final int? active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final upgrade = ModuleColors.upgrade(context);
    final combat = ModuleColors.combat(context);
    Widget cell(
      IconData icon, {
      bool on = false,
      bool module = false,
      AttackMod? mod,
    }) {
      final box = Container(
        margin: const EdgeInsets.only(right: 3, bottom: 3),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: on
              ? scheme.primary
              : module
              ? upgrade.background
              : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(4),
          border: module && !on ? Border.all(color: upgrade.accent) : null,
        ),
        child: Icon(
          icon,
          size: size,
          color: on
              ? scheme.onPrimary
              : module
              ? upgrade.accent
              : scheme.onSecondaryContainer,
        ),
      );
      if (mod == null) return box;
      // The combat module as a small badge inside the top right corner.
      final badge = size * 0.42;
      return Stack(
        children: [
          box,
          Positioned(
            top: 1,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: combat.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(modIcon(mod), size: badge, color: combat.background),
            ),
          ),
        ],
      );
    }

    Widget row(List<Widget> cells) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(mainAxisSize: MainAxisSize.min, children: cells),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (program.isNotEmpty)
          row([
            for (final (i, a) in program.indexed)
              cell(
                actionIcon(a),
                on: i == active,
                mod: a == null ? null : mods[a.region],
              ),
          ]),
        if (passives.isNotEmpty)
          row([for (final m in passives) cell(moduleIcon(m), module: true)]),
      ],
    );
  }
}
