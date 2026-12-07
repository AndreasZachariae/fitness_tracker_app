import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/regions.dart';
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
          : ProgramEditor(loadout: loadout, onChanged: repo.setProgramAndMods),
    );
  }
}

/// Six attacks, every body region once (eleventh phone test), sortable by
/// dragging; each has a slot for a combat module (twelfth phone test).
/// Fourteenth phone test: no hotswaps, no text above (the info button
/// explains it), the module slot in the back third of every attack, so the
/// six fit on one screen.
class ProgramEditor extends StatelessWidget {
  const ProgramEditor({
    required this.loadout,
    required this.onChanged,
    super.key,
  });

  final Loadout loadout;
  final void Function(
    List<RobotAction?> program,
    Map<RobotRegion, AttackMod> mods,
  )
  onChanged;

  List<RobotAction> get _program => [for (final a in loadout.program) a!];

  void _reorder(int from, int to) {
    final program = _program;
    final moved = program.removeAt(from);
    program.insert(to, moved);
    onChanged(program, loadout.mods);
  }

  Future<void> _pickMod(BuildContext context, int slot) async {
    final action = _program[slot];
    final picked = await showModalBottomSheet<({AttackMod? mod})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ModPicker(loadout: loadout, action: action),
    );
    if (picked == null) return;
    final mods = {...loadout.mods};
    if (picked.mod == null) {
      mods.remove(action.region);
    } else {
      mods[action.region] = picked.mod!;
    }
    onChanged(_program, mods);
  }

  @override
  Widget build(BuildContext context) {
    final values = loadout.values;
    return ReorderableListView.builder(
      key: const ValueKey('program-list'),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
      buildDefaultDragHandles: false,
      itemCount: loadout.slots,
      onReorderItem: _reorder,
      itemBuilder: (context, i) => _SlotTile(
        key: ValueKey('robot-slot-$i'),
        index: i,
        action: loadout.program[i]!,
        value: values[i],
        loadout: loadout,
        onMod: () => _pickMod(context, i),
      ),
    );
  }
}

/// The numbers of an action with their symbols: damage or healing, hit
/// chance (with the combat module on it) – always two lines, one below the
/// other, so every attack is equally high (fourteenth phone test).
class ActionNumbers extends StatelessWidget {
  const ActionNumbers({
    required this.action,
    required this.value,
    required this.loadout,
    this.mod,
    super.key,
  });

  final RobotAction? action;
  final int? value;
  final Loadout loadout;
  final AttackMod? mod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final a = action;
    if (a == null) return const SizedBox.shrink();
    final chance = loadout.hitChance(a, mod);
    final heals = actionHeals(a, mod);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Each fits the narrow column (big fonts scale it down).
        if (value case final v?)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: StatLabel(
              heals ? StatSymbol.heal : StatSymbol.damage,
              heals ? S.robotHealing(v) : S.robotDamage(v),
              style: style,
            ),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: StatLabel(
            StatSymbol.precision,
            chance == null ? S.robotAlwaysHits : formatPercent(chance),
            style: style,
          ),
        ),
      ],
    );
  }
}

/// One place of the program: the attack with its numbers on the left, the
/// slot of its combat module in the back third, the drag handle.
class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.index,
    required this.action,
    required this.value,
    required this.loadout,
    required this.onMod,
    super.key,
  });

  final int index;
  final RobotAction action;
  final int? value;
  final Loadout loadout;
  final VoidCallback onMod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mod = loadout.modOf(action);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 0, 6),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.secondaryContainer,
                  child: Icon(
                    actionIcon(action),
                    size: 20,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}. ${S.robotAction(action)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    ActionNumbers(
                      action: action,
                      value: value,
                      loadout: loadout,
                      mod: mod,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // The module in the back third (fourteenth phone test).
              Expanded(
                child: ModSlot(
                  key: ValueKey('robot-mod-$index'),
                  mod: mod,
                  onTap: onMod,
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.drag_handle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The slot of a combat module: empty ("+ Modul") or the module with its
/// symbol and name; the effects are in the list behind it.
class ModSlot extends StatelessWidget {
  const ModSlot({required this.mod, this.onTap, super.key});

  final AttackMod? mod;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = mod;
    final combat = ModuleColors.combat(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Material(
      color: m == null ? Colors.transparent : combat.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: m == null ? theme.colorScheme.outlineVariant : combat.accent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // Symbol above the name: the whole width for the name, which
        // never breaks inside a word (fourteenth phone test).
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                m == null ? Icons.add : modIcon(m),
                size: 18,
                color: m == null ? muted : combat.accent,
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  m == null ? S.robotModSlotEmpty : S.attackMod(m),
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: m == null ? muted : combat.foreground,
                    fontWeight: m == null ? null : FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The combat modules for the attack [action] (fourteenth phone test):
/// only owned ones, all cards equally high; the one in this attack first
/// (green, "Hier"), then the free ones ("Frei"), then those in other
/// attacks – greyed out and locked, with their place on the right.
class _ModPicker extends StatelessWidget {
  const _ModPicker({required this.loadout, required this.action});

  final Loadout loadout;
  final RobotAction action;

  /// Room for the name and two lines of effects.
  static const _cardHeight = 76.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final combat = ModuleColors.combat(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final current = loadout.modOf(action);
    int? placeOf(AttackMod m) {
      for (final (i, a) in loadout.program.indexed) {
        if (a != action && loadout.modOf(a) == m) return i;
      }
      return null;
    }

    final owned = loadout.ownedMods;
    final ordered = [
      ...owned.where((m) => m == current),
      ...owned.where((m) => m != current && placeOf(m) == null),
      ...owned.where((m) => m != current && placeOf(m) != null),
    ];
    Widget card(AttackMod m) {
      final selected = m == current;
      final elsewhere = placeOf(m);
      final used = elsewhere != null;
      // The state as a small tag on the right.
      final (status, icon, fill, ink) = selected
          ? (S.robotModHere, Icons.check, combat.accent, combat.background)
          : used
          ? (
              S.robotModUsedAt(elsewhere + 1),
              Icons.lock_outline,
              scheme.surfaceContainerHighest,
              scheme.onSurfaceVariant,
            )
          : (S.robotModFree, null, Colors.transparent, combat.accent);
      final tag = Container(
        key: ValueKey('robot-mod-status-${m.code}'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: used || selected ? null : Border.all(color: combat.accent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: ink),
              const SizedBox(width: 4),
            ],
            Text(
              status,
              style: theme.textTheme.labelMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
      // In use elsewhere: grey and faded, so the free ones stand out.
      final content = Opacity(
        opacity: used ? 0.5 : 1,
        child: Row(
          children: [
            Icon(modIcon(m), color: used ? scheme.onSurface : combat.accent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.attackMod(m),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  for (final e in S.attackModEffects(m))
                    EffectRow(e, style: muted),
                ],
              ),
            ),
          ],
        ),
      );
      return Card(
        key: ValueKey('robot-pick-mod-${m.code}'),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        elevation: 0,
        color: selected
            ? combat.background
            : used
            ? scheme.surfaceContainerHighest
            : scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected
                ? combat.accent
                : used
                ? Colors.transparent
                : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: selected || used
              ? null
              : () => Navigator.of(context).pop((mod: m)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _cardHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(child: content),
                  const SizedBox(width: 8),
                  tag,
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                S.robotChooseMod(S.robotAction(action)),
                style: theme.textTheme.titleLarge,
              ),
            ),
            if (current != null)
              ListTile(
                key: const ValueKey('robot-mod-remove'),
                leading: const Icon(Icons.remove_circle_outline),
                title: const Text(S.robotModRemove),
                onTap: () => Navigator.of(context).pop((mod: null)),
              ),
            for (final m in ordered) card(m),
            if (owned.length < AttackMod.values.length)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Text(S.robotModMore, style: muted),
              ),
          ],
        ),
      ),
    );
  }
}
