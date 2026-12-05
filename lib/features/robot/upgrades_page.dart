import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/skill_points.dart';
import '../../widgets/confirm_dialog.dart';
import 'robot_details.dart';
import 'robot_icons.dart';

/// "Upgrades" (2.0.0, docs/ROBOTER.md §3.2): unlock modules with skill
/// points. Passive ones go into the slots on the robot tab, active ones are
/// chosen in the battle program.
class UpgradesPage extends ConsumerWidget {
  const UpgradesPage({super.key});

  Future<void> _unlock(
    BuildContext context,
    WidgetRef ref,
    RobotModule m,
    int available,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: S.robotUnlockTitle(S.robotModule(m)),
      body: S.robotUnlockBody(m.cost),
      confirmLabel: S.robotUnlockConfirm,
    );
    if (ok) await ref.read(robotRepositoryProvider).unlock(m, available);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loadout = ref.watch(loadoutProvider);
    final robot = ref.watch(robotStatusProvider);
    final state = ref.watch(robotStateProvider).value;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotUpgrades)),
      body: loadout == null || robot == null || state == null
          ? const SizedBox.shrink()
          : ListView(
              key: const ValueKey('upgrades-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Card(
                  color: theme.colorScheme.primaryContainer,
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.robotPointsFree(loadout.availablePoints),
                          key: const ValueKey('upgrades-points'),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          S.robotSkillEarned(
                            startSkillPoints,
                            robot.earnedSkillPoints,
                            formatShortDate(state.builtAt),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          S.robotSkillPointsInfo,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(S.robotUpgradesIntro, style: muted),
                const SizedBox(height: 8),
                for (final m in RobotModule.values)
                  _ModuleCard(
                    module: m,
                    owned: loadout.unlocked.contains(m),
                    canUnlock: loadout.availablePoints >= m.cost,
                    onUnlock: () =>
                        _unlock(context, ref, m, loadout.availablePoints),
                  ),
              ],
            ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.owned,
    required this.canUnlock,
    required this.onUnlock,
  });

  final RobotModule module;
  final bool owned;
  final bool canUnlock;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final kind = module.passive ? S.robotPassive : S.robotActive;
    return Card(
      key: ValueKey('robot-module-${module.code}'),
      margin: const EdgeInsets.only(top: 8),
      color: owned ? theme.colorScheme.secondaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 16),
              child: Icon(owned ? moduleIcon(module) : Icons.lock_outline),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${S.robotModule(module)} · $kind',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  for (final e in S.robotModuleEffects(module))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: EffectRow(e, style: muted),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: owned
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  S.robotOwned,
                                  key: ValueKey('robot-owned-${module.code}'),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : OutlinedButton.icon(
                            key: ValueKey('robot-unlock-${module.code}'),
                            icon: const Icon(Icons.lock_open, size: 18),
                            onPressed: canUnlock ? onUnlock : null,
                            label: Text(S.robotUnlock(module.cost)),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
