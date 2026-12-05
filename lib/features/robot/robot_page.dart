import 'package:flutter/material.dart';

import '../../core/l10n/strings_de.dart';
import '../../widgets/tab_page.dart';
import 'robot_icon.dart';

/// Tab "Roboter" (2.0.0, docs/ROBOTER.md). Stage 1 is only the place in the
/// navigation; the robot itself follows in the next stages.
class RobotPage extends StatelessWidget {
  const RobotPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TabPage(
      title: S.tabRobot,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RobotIcon(
                filled: true,
                size: 96,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                S.robotSoon,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
