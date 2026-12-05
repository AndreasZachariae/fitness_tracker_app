import 'package:flutter/material.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../widgets/info_button.dart';
import 'robot_icons.dart';

/// "Kampfprogramm" (2.0.0, docs/ROBOTER.md §3.4): 5 (6) actions in a fixed
/// order, sortable by dragging; tapping a slot picks its action.
class ProgramEditor extends StatelessWidget {
  const ProgramEditor({
    required this.loadout,
    required this.onChanged,
    required this.onReset,
    super.key,
  });

  final Loadout loadout;
  final ValueChanged<List<RobotAction?>> onChanged;
  final VoidCallback onReset;

  Future<void> _pick(BuildContext context, int slot) async {
    final picked = await showModalBottomSheet<_Pick>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ActionPicker(loadout: loadout, slot: slot),
    );
    if (picked == null) return;
    final program = [...loadout.program]..[slot] = picked.action;
    onChanged(program);
  }

  void _reorder(int from, int to) {
    final program = [...loadout.program];
    final moved = program.removeAt(from);
    program.insert(to, moved);
    onChanged(program);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final values = loadout.values;
    return Card(
      key: const ValueKey('robot-program'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.robotProgram,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (!loadout.usesDefaultProgram)
                  TextButton(
                    onPressed: onReset,
                    child: const Text(S.robotProgramReset),
                  ),
                const InfoButton(
                  title: S.robotProgram,
                  text: S.robotProgramInfo,
                ),
              ],
            ),
            if (loadout.usesDefaultProgram)
              Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 4),
                child: Text(S.robotProgramDefault, style: muted),
              ),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: loadout.slots,
              onReorderItem: _reorder,
              itemBuilder: (context, i) {
                final action = loadout.program[i];
                return _SlotTile(
                  key: ValueKey('robot-slot-$i'),
                  index: i,
                  action: action,
                  value: values[i],
                  loadout: loadout,
                  onTap: () => _pick(context, i),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Short description of an action with its numbers ("Schaden 5 · Treffer
/// 70 %").
String actionSummary(RobotAction? action, int? value, Loadout loadout) {
  if (action == null) return S.robotWaitEffect;
  final parts = <String>[
    if (value != null)
      action == RobotAction.sixpackBattery || action == RobotAction.repairDrone
          ? S.robotHealing(value)
          : S.robotDamage(value),
    switch (loadout.hitChance(action)) {
      null => S.robotAlwaysHits,
      final p => S.robotHit(formatPercent(p)),
    },
  ];
  return parts.join(' · ');
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.index,
    required this.action,
    required this.value,
    required this.loadout,
    required this.onTap,
    super.key,
  });

  final int index;
  final RobotAction? action;
  final int? value;
  final Loadout loadout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = action;
    final base = a?.baseValue(
      a.region == null ? 1 : loadout.strengths[a.region]!,
    );
    final overheat = base != null && value != null ? base - value! : 0;
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsets.only(right: 4),
        onTap: onTap,
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(actionIcon(a), size: 20),
        ),
        title: Text(
          '${index + 1}. ${a == null ? S.robotWait : S.robotAction(a)}',
        ),
        subtitle: Text.rich(
          TextSpan(
            text: actionSummary(a, value, loadout),
            children: [
              if (overheat > 0)
                TextSpan(
                  text: ' · ${S.robotOverheated(overheat)}',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        ),
        trailing: ReorderableDragStartListener(
          index: index,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.drag_handle),
          ),
        ),
      ),
    );
  }
}

/// The picked action; [action] null = wait.
typedef _Pick = ({RobotAction? action});

class _ActionPicker extends StatelessWidget {
  const _ActionPicker({required this.loadout, required this.slot});

  final Loadout loadout;
  final int slot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = loadout.program[slot];
    Widget tile(RobotAction? a) {
      // Value as it would be in this slot (overheating with the neighbours).
      final program = [...loadout.program]..[slot] = a;
      final value = programValues(program, loadout.strengths)[slot];
      return ListTile(
        key: ValueKey('robot-pick-${a?.code ?? 'wait'}'),
        selected: a == current,
        leading: Icon(actionIcon(a)),
        title: Text(a == null ? S.robotWait : S.robotAction(a)),
        subtitle: Text(
          a == null
              ? S.robotWaitEffect
              : '${actionSummary(a, value, loadout)}\n'
                    '${S.robotActionEffect(a)}',
        ),
        isThreeLine: a != null,
        onTap: () => Navigator.of(context).pop((action: a)),
      );
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                S.robotChooseAction(slot + 1),
                style: theme.textTheme.titleLarge,
              ),
            ),
            for (final a in loadout.choices) tile(a),
            tile(null),
          ],
        ),
      ),
    );
  }
}
