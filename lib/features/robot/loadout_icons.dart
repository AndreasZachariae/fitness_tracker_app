import 'package:flutter/material.dart';

import '../../domain/robot/actions.dart';
import 'robot_icons.dart';

/// A small overview of a robot's battle program and passive modules as
/// symbols (2.0.0, fifth phone test): in the battle and on the challenge.
/// [active] marks the action that is being played.
class LoadoutIcons extends StatelessWidget {
  const LoadoutIcons({
    required this.program,
    required this.passives,
    this.active,
    this.size = 18,
    super.key,
  });

  final List<RobotAction?> program;
  final List<RobotModule> passives;
  final int? active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget cell(IconData icon, {bool on = false, bool module = false}) =>
        Container(
          margin: const EdgeInsets.only(right: 3, bottom: 3),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: on
                ? scheme.primary
                : module
                ? scheme.tertiaryContainer
                : scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            size: size,
            color: on
                ? scheme.onPrimary
                : module
                ? scheme.onTertiaryContainer
                : scheme.onSecondaryContainer,
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          children: [
            // Active modules (hotswap) in the colour of the modules.
            for (final (i, a) in program.indexed)
              cell(actionIcon(a), on: i == active, module: a?.module != null),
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
