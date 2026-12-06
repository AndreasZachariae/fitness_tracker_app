import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../widgets/info_button.dart';
import 'robot_details.dart';
import 'robot_icons.dart';
import 'stat_icons.dart';

/// "Kampfprogramm" as its own page (2.0.0, opened from the program tiles of
/// the robot tab).
class ProgramPage extends ConsumerWidget {
  const ProgramPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loadout = ref.watch(loadoutProvider);
    final repo = ref.read(robotRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.robotProgram),
        actions: [
          if (loadout != null && !loadout.usesDefaultProgram)
            TextButton(
              key: const ValueKey('program-reset'),
              onPressed: () => repo.setProgram(null),
              child: const Text(S.robotProgramReset),
            ),
          const InfoButton(title: S.robotProgram, text: S.robotProgramInfo),
        ],
      ),
      body: loadout == null
          ? const SizedBox.shrink()
          : ProgramEditor(loadout: loadout, onChanged: repo.setProgram),
    );
  }
}

/// 5 (6) actions in a fixed order, sortable by dragging; tapping a slot
/// picks its action (docs/ROBOTER.md §3.4).
class ProgramEditor extends StatelessWidget {
  const ProgramEditor({
    required this.loadout,
    required this.onChanged,
    super.key,
  });

  final Loadout loadout;
  final ValueChanged<List<RobotAction?>> onChanged;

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
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final values = loadout.values;
    return ReorderableListView.builder(
      key: const ValueKey('program-list'),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      buildDefaultDragHandles: false,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Text(
          loadout.usesDefaultProgram
              ? S.robotProgramDefault
              : S.robotProgramIntro,
          style: muted,
        ),
      ),
      itemCount: loadout.slots,
      onReorderItem: _reorder,
      itemBuilder: (context, i) => _SlotTile(
        key: ValueKey('robot-slot-$i'),
        index: i,
        action: loadout.program[i],
        value: values[i],
        loadout: loadout,
        onTap: () => _pick(context, i),
      ),
    );
  }
}

/// The numbers of an action with their symbols: damage or healing, hit
/// chance, overheating.
class ActionNumbers extends StatelessWidget {
  const ActionNumbers({
    required this.action,
    required this.value,
    required this.loadout,
    this.overheat = 0,
    super.key,
  });

  final RobotAction? action;
  final int? value;
  final Loadout loadout;
  final int overheat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final a = action;
    if (a == null) return Text(S.robotWaitEffect, style: style);
    final chance = loadout.hitChance(a);
    return Wrap(
      spacing: 12,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (value case final v?)
          StatLabel(
            a.heals ? StatSymbol.heal : StatSymbol.damage,
            a.heals ? S.robotHealing(v) : S.robotDamage(v),
            style: style,
          ),
        StatLabel(
          StatSymbol.precision,
          chance == null ? S.robotAlwaysHits : formatPercent(chance),
          style: style,
        ),
        if (overheat > 0)
          Text(
            S.robotOverheated(overheat),
            style: style?.copyWith(color: theme.colorScheme.error),
          ),
      ],
    );
  }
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
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        onTap: onTap,
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(
            actionIcon(a),
            size: 22,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(
          '${index + 1}. ${a == null ? S.robotWait : S.robotAction(a)}',
        ),
        subtitle: ActionNumbers(
          action: a,
          value: value,
          loadout: loadout,
          overheat: overheat,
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
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget tile(RobotAction? a) {
      // Value as it would be in this slot (overheating with the neighbours).
      final program = [...loadout.program]..[slot] = a;
      final value = programValues(program, loadout.strengths)[slot];
      final selected = a == current;
      final scheme = theme.colorScheme;
      // Outlined cards like the upgrades; the current action in colour.
      return Card(
        key: ValueKey('robot-pick-${a?.code ?? 'wait'}'),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        clipBehavior: Clip.antiAlias,
        color: selected ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: ListTile(
          selected: selected,
          selectedColor: scheme.onPrimaryContainer,
          leading: Icon(actionIcon(a)),
          trailing: selected
              ? Icon(Icons.check_circle, color: scheme.primary)
              : null,
          title: Text(a == null ? S.robotWait : S.robotAction(a)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ActionNumbers(action: a, value: value, loadout: loadout),
              if (a != null)
                for (final e in S.robotActionEffects(a))
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: EffectRow(e, style: muted),
                  ),
            ],
          ),
          onTap: () => Navigator.of(context).pop((action: a)),
        ),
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
