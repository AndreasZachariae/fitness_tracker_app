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
                const SizedBox(height: 8),
                // Three kinds, each under its own heading.
                for (final (title, explain, modules) in [
                  (
                    S.upgradesPassive,
                    S.upgradesPassiveExplain,
                    [
                      for (final m in RobotModule.values)
                        if (m.passive) m,
                    ],
                  ),
                  (
                    S.upgradesActive,
                    S.upgradesActiveExplain,
                    [
                      for (final m in RobotModule.values)
                        if (m.isActive) m,
                    ],
                  ),
                  (
                    S.upgradesCombat,
                    S.upgradesCombatExplain,
                    [
                      for (final m in RobotModule.values)
                        if (m.isCombat) m,
                    ],
                  ),
                  (
                    S.upgradesExtensions,
                    S.upgradesExtensionsExplain,
                    [
                      for (final m in RobotModule.values)
                        if (m.isExtension) m,
                    ],
                  ),
                ]) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 2),
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(explain, style: theme.textTheme.bodySmall),
                  // Combat modules: the six standard ones are free.
                  if (title == S.upgradesCombat)
                    for (final m in AttackMod.values)
                      if (m.free) _StandardModCard(mod: m),
                  for (final m in modules)
                    _ModuleCard(
                      module: m,
                      // Extensions can be bought twice.
                      owned: !canUnlockAgain(loadout.unlocked, m),
                      bought: loadout.unlocked.where((u) => u == m).length,
                      canUnlock: loadout.availablePoints >= m.cost,
                      onUnlock: () =>
                          _unlock(context, ref, m, loadout.availablePoints),
                    ),
                ],
              ],
            ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.owned,
    required this.bought,
    required this.canUnlock,
    required this.onUnlock,
  });

  final RobotModule module;
  final bool owned;

  /// How often it was bought (the module rack: up to twice).
  final int bought;
  final bool canUnlock;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final kind = module.isExtension
        ? S.robotUpgradeKind
        : module.isCombat
        ? S.robotCombatKind
        : module.passive
        ? S.robotPassive
        : S.robotActive;
    // Owned: a tick; otherwise a small button with the lock and the cost,
    // right next to the name (wish of the human: smaller entries).
    final Widget trailing = owned
        ? Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.check_circle,
              key: ValueKey('robot-owned-${module.code}'),
              color: theme.colorScheme.primary,
              semanticLabel: S.robotOwned,
            ),
          )
        : OutlinedButton.icon(
            key: ValueKey('robot-unlock-${module.code}'),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 36),
            ),
            icon: const Icon(Icons.lock_open, size: 18),
            onPressed: canUnlock ? onUnlock : null,
            label: Text(
              '${module.cost}',
              semanticsLabel: S.robotUnlock(module.cost),
            ),
          );
    return Card(
      key: ValueKey('robot-module-${module.code}'),
      margin: const EdgeInsets.only(top: 8),
      color: owned ? theme.colorScheme.secondaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 16),
              child: Icon(bought > 0 ? moduleIcon(module) : Icons.lock_outline),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 4),
                    child: Text(
                      module.isExtension
                          ? S.robotModuleBought(
                              S.robotModule(module),
                              bought,
                              maxModuleRacks,
                            )
                          : S.robotModule(module),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  for (final e in S.robotModuleEffects(module))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: EffectRow(e, style: muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // The button (or tick) and below it whether the module is
            // passive or active, as a small tag.
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                trailing,
                const SizedBox(height: 4),
                Container(
                  key: ValueKey('robot-kind-${module.code}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(kind, style: theme.textTheme.labelSmall),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A combat module everybody has from the start (twelfth phone test).
class _StandardModCard extends StatelessWidget {
  const _StandardModCard({required this.mod});

  final AttackMod mod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      key: ValueKey('robot-mod-card-${mod.code}'),
      margin: const EdgeInsets.only(top: 8),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 16),
              child: Icon(
                modIcon(mod),
                color: ModuleColors.combat(context).accent,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 4),
                    child: Text(
                      S.attackMod(mod),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  for (final e in S.attackModEffects(mod))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: EffectRow(e, style: muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                S.upgradesStandard,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
