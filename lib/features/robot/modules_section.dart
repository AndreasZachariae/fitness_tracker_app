import 'package:flutter/material.dart';

import '../../core/l10n/strings_de.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/stats.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/info_button.dart';
import 'robot_icons.dart';
import 'sprites/robot_painter.dart';

/// "Module" (2.0.0, docs/ROBOTER.md §3.2): unlock with skill points, put
/// passive ones into the two slots.
class ModulesSection extends StatelessWidget {
  const ModulesSection({
    required this.loadout,
    required this.onUnlock,
    required this.onEquip,
    super.key,
  });

  final Loadout loadout;
  final ValueChanged<RobotModule> onUnlock;
  final void Function(RobotModule module, bool equipped) onEquip;

  Future<void> _confirmUnlock(BuildContext context, RobotModule m) async {
    final ok = await showConfirmDialog(
      context,
      title: S.robotUnlockTitle(S.robotModule(m)),
      body: S.robotUnlockBody(m.cost),
      confirmLabel: S.robotUnlockConfirm,
    );
    if (ok) onUnlock(m);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final full = loadout.passives.length >= passiveSlots;
    return Card(
      key: const ValueKey('robot-modules'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.robotModules,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Container(
                  key: const ValueKey('robot-points'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    S.robotPointsFree(loadout.availablePoints),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const InfoButton(
                  title: S.robotModules,
                  text: S.robotModulesInfo,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // The two passive slots.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < passiveSlots; i++)
                  Chip(
                    avatar: Icon(
                      i < loadout.passives.length
                          ? moduleIcon(loadout.passives[i])
                          : Icons.add,
                      size: 18,
                    ),
                    label: Text(
                      i < loadout.passives.length
                          ? S.robotModule(loadout.passives[i])
                          : S.robotSlotFree(i + 1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (final m in RobotModule.values)
              _ModuleTile(
                module: m,
                unlocked: loadout.unlocked.contains(m),
                equipped: loadout.passives.contains(m),
                canUnlock: loadout.availablePoints >= m.cost,
                slotsFull: full,
                muted: muted,
                onUnlock: () => _confirmUnlock(context, m),
                onEquip: (v) => onEquip(m, v),
              ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.module,
    required this.unlocked,
    required this.equipped,
    required this.canUnlock,
    required this.slotsFull,
    required this.muted,
    required this.onUnlock,
    required this.onEquip,
  });

  final RobotModule module;
  final bool unlocked;
  final bool equipped;
  final bool canUnlock;
  final bool slotsFull;
  final TextStyle? muted;
  final VoidCallback onUnlock;
  final ValueChanged<bool> onEquip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kind = module.passive ? S.robotPassive : S.robotActive;
    final Widget action;
    if (!unlocked) {
      action = OutlinedButton.icon(
        key: ValueKey('robot-unlock-${module.code}'),
        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
        icon: const Icon(Icons.lock_open, size: 18),
        onPressed: canUnlock ? onUnlock : null,
        label: Text(S.robotUnlock(module.cost)),
      );
    } else if (module.passive) {
      action = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(S.robotEquipped, style: theme.textTheme.labelLarge),
          Switch(
            key: ValueKey('robot-equip-${module.code}'),
            value: equipped,
            onChanged: equipped || !slotsFull ? onEquip : null,
          ),
        ],
      );
    } else {
      action = Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Text(
          S.robotInProgram,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      );
    }
    return Padding(
      key: ValueKey('robot-module-${module.code}'),
      padding: const EdgeInsets.only(top: 12, right: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 16),
            child: Icon(unlocked ? moduleIcon(module) : Icons.lock_outline),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${S.robotModule(module)} · $kind',
                  style: theme.textTheme.bodyLarge,
                ),
                Text(S.robotModuleEffect(module), style: muted),
                if (unlocked && module.passive && !equipped && slotsFull)
                  Text(S.robotSlotsFull, style: muted),
                Align(alignment: Alignment.centerRight, child: action),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Lackierung" (2.0.0, docs/ROBOTER.md §6.5): looks only, unlocked by
/// the number of trainings.
class PaintSection extends StatelessWidget {
  const PaintSection({
    required this.selected,
    required this.trainings,
    required this.onSelect,
    super.key,
  });

  final PaintJob selected;
  final int trainings;
  final ValueChanged<PaintJob> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('robot-paint'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.robotPaint, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in PaintJob.values)
                  ChoiceChip(
                    key: ValueKey('robot-paint-${p.code}'),
                    avatar: CircleAvatar(
                      backgroundColor: RobotColors.of(p, Battery.full).body,
                    ),
                    label: Text(
                      p.unlockedWith(trainings)
                          ? S.robotPaintName(p)
                          : '${S.robotPaintName(p)} · '
                                '${S.robotPaintFrom(p.trainings)}',
                    ),
                    selected: p == selected,
                    onSelected: p.unlockedWith(trainings)
                        ? (_) => onSelect(p)
                        : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
