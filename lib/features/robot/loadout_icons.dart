import 'package:flutter/material.dart';

import '../../domain/robot/actions.dart';
import '../../domain/robot/regions.dart';
import 'robot_icons.dart';

/// A small overview of a robot's battle program and passive modules as
/// symbols (2.0.0, fifth phone test): in the battle and on the challenge.
/// [active] marks the action that is being played. Hotswapped and passive
/// modules in the modules' orange; a combat module ([mods]) as a small
/// badge on its attack (twelfth phone test).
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
              ? ModuleColors.background(context)
              : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(4),
          border: module && !on
              ? Border.all(color: ModuleColors.accent, width: 1)
              : null,
        ),
        child: Icon(
          icon,
          size: size,
          color: on
              ? scheme.onPrimary
              : module
              ? ModuleColors.foreground(context)
              : scheme.onSecondaryContainer,
        ),
      );
      if (mod == null) return box;
      final badge = size * 0.55;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          box,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: const BoxDecoration(
                color: ModuleColors.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(modIcon(mod), size: badge, color: Colors.white),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          children: [
            for (final (i, a) in program.indexed)
              cell(
                actionIcon(a),
                on: i == active,
                module: a?.module != null,
                mod: a?.region == null ? null : mods[a!.region],
              ),
          ],
        ),
        if (passives.isNotEmpty)
          Wrap(
            children: [
              for (final m in passives) cell(moduleIcon(m), module: true),
            ],
          ),
      ],
    );
  }
}
