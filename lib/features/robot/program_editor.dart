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

/// Six actions, every body region once (eleventh phone test), sortable by
/// dragging. Twelfth phone test: the attacks themselves are fixed; each has
/// a slot for a combat module below it and a small orange hotswap button
/// that puts an active module in its place.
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
    final region = action.region!;
    final picked = await showModalBottomSheet<({AttackMod? mod})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ModPicker(loadout: loadout, action: action),
    );
    if (picked == null) return;
    final mods = {...loadout.mods};
    if (picked.mod == null) {
      mods.remove(region);
    } else {
      mods[region] = picked.mod!;
    }
    onChanged(_program, mods);
  }

  Future<void> _hotswap(BuildContext context, int slot) async {
    final picked = await showModalBottomSheet<({RobotAction action})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _HotswapPicker(loadout: loadout, slot: slot),
    );
    if (picked == null) return;
    final program = pickAction(
      loadout.program,
      slot,
      picked.action,
      hotswaps: loadout.hotswaps,
    );
    if (program == null) return;
    // A swapped attack loses its combat module.
    onChanged(program, normalizeMods(loadout.mods, program));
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loadout.usesDefaultProgram
                  ? S.robotProgramDefault
                  : S.robotProgramIntro,
              style: muted,
            ),
            const SizedBox(height: 4),
            Text(
              S.robotHotswaps(loadout.swapped, loadout.hotswaps),
              key: const ValueKey('program-hotswaps'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: ModuleColors.hotswap(context).accent,
              ),
            ),
          ],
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
        onMod: () => _pickMod(context, i),
        onHotswap: () => _hotswap(context, i),
      ),
    );
  }
}

/// The numbers of an action with their symbols: damage or healing, hit
/// chance (with the combat module on it).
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
    return Wrap(
      spacing: 12,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (value case final v?)
          StatLabel(
            heals ? StatSymbol.heal : StatSymbol.damage,
            heals ? S.robotHealing(v) : S.robotDamage(v),
            style: style,
          ),
        StatLabel(
          StatSymbol.precision,
          chance == null ? S.robotAlwaysHits : formatPercent(chance),
          style: style,
        ),
      ],
    );
  }
}

/// One place of the program: the attack (or the hotswapped module), the
/// orange hotswap button, the drag handle; below, for attacks, the slot of
/// the combat module.
class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.index,
    required this.action,
    required this.value,
    required this.loadout,
    required this.onMod,
    required this.onHotswap,
    super.key,
  });

  final int index;
  final RobotAction? action;
  final int? value;
  final Loadout loadout;
  final VoidCallback onMod;
  final VoidCallback onHotswap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = action!;
    final module = a.module != null;
    final mod = loadout.modOf(a);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: module ? ModuleColors.hotswap(context).background : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: module
            ? BorderSide(color: ModuleColors.hotswap(context).accent)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: module
                      ? ModuleColors.hotswap(context).accent
                      : scheme.secondaryContainer,
                  child: Icon(
                    actionIcon(a),
                    size: 22,
                    color: module
                        ? ModuleColors.hotswap(context).background
                        : scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1}. ${S.robotAction(a)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: module
                              ? ModuleColors.hotswap(context).foreground
                              : null,
                        ),
                      ),
                      ActionNumbers(
                        action: a,
                        value: value,
                        loadout: loadout,
                        mod: mod,
                      ),
                    ],
                  ),
                ),
                // Hotswap: a small orange button on the chip.
                IconButton(
                  key: ValueKey('robot-hotswap-$index'),
                  tooltip: S.robotHotswapButton,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: ModuleColors.hotswap(context).background,
                    side: BorderSide(
                      color: ModuleColors.hotswap(context).accent,
                    ),
                  ),
                  icon: Icon(
                    Icons.swap_horiz,
                    size: 18,
                    color: ModuleColors.hotswap(context).accent,
                  ),
                  onPressed: onHotswap,
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              ],
            ),
            if (!module) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 52, right: 8),
                child: ModSlot(
                  key: ValueKey('robot-mod-$index'),
                  mod: mod,
                  onTap: onMod,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The slot of a combat module: empty ("+ Modul") or the module with its
/// symbol, name and effects – wide enough for them.
class ModSlot extends StatelessWidget {
  const ModSlot({required this.mod, this.onTap, super.key});

  final AttackMod? mod;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = mod;
    final fg = ModuleColors.combat(context).foreground;
    final style = theme.textTheme.bodySmall?.copyWith(color: fg);
    return Material(
      color: m == null
          ? Colors.transparent
          : ModuleColors.combat(context).background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: m == null
              ? theme.colorScheme.outlineVariant
              : ModuleColors.combat(context).accent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: m == null
              ? Row(
                  children: [
                    Icon(
                      Icons.add,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      S.robotModSlotEmpty,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      modIcon(m),
                      size: 20,
                      color: ModuleColors.combat(context).accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.attackMod(m),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          for (final e in S.attackModEffects(m))
                            EffectRow(e, style: style),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The combat modules for the attack [action]: owned ones, each once; one
/// in another attack is shown with its place.
class _ModPicker extends StatelessWidget {
  const _ModPicker({required this.loadout, required this.action});

  final Loadout loadout;
  final RobotAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final current = loadout.modOf(action);
    int? placeOf(AttackMod m) {
      for (final (i, a) in loadout.program.indexed) {
        if (a != action && loadout.modOf(a) == m) return i;
      }
      return null;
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
            for (final m in loadout.ownedMods)
              Builder(
                builder: (context) {
                  final selected = m == current;
                  final elsewhere = placeOf(m);
                  final enabled = elsewhere == null;
                  return Card(
                    key: ValueKey('robot-pick-mod-${m.code}'),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    color: selected
                        ? ModuleColors.combat(context).background
                        : scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: selected
                            ? ModuleColors.combat(context).accent
                            : scheme.outlineVariant,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      enabled: enabled,
                      leading: Icon(
                        modIcon(m),
                        color: ModuleColors.combat(context).accent,
                      ),
                      trailing: selected
                          ? Icon(
                              Icons.check_circle,
                              color: ModuleColors.combat(context).accent,
                            )
                          : null,
                      title: Text(S.attackMod(m)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final e in S.attackModEffects(m))
                            EffectRow(e, style: muted),
                          if (elsewhere != null)
                            Text(
                              S.robotModUsedAt(elsewhere + 1),
                              style: muted?.copyWith(color: scheme.primary),
                            ),
                        ],
                      ),
                      onTap: selected || !enabled
                          ? null
                          : () => Navigator.of(context).pop((mod: m)),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Hotswap for one place: the owned active modules, and the attack back
/// when a module sits there.
class _HotswapPicker extends StatelessWidget {
  const _HotswapPicker({required this.loadout, required this.slot});

  final Loadout loadout;
  final int slot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final current = loadout.program[slot]!;
    // The attack a module replaced: the one missing from the program.
    final missing = [
      for (final r in RobotRegion.values)
        if (!loadout.program.contains(RobotAction.attackOf(r)))
          RobotAction.attackOf(r),
    ];
    final modules = [
      for (final a in loadout.choices)
        if (a.module != null) a,
    ];
    Widget tile(RobotAction a, {String? note}) {
      final result = pickAction(
        loadout.program,
        slot,
        a,
        hotswaps: loadout.hotswaps,
      );
      final at = loadout.program.indexOf(a);
      final enabled = result != null && (at < 0 || a.isAttack);
      return Card(
        key: ValueKey('robot-pick-${a.code}'),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: ListTile(
          enabled: enabled,
          leading: Icon(
            actionIcon(a),
            color: a.module != null
                ? ModuleColors.hotswap(context).accent
                : null,
          ),
          title: Text(note ?? S.robotAction(a)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in S.robotActionEffects(a))
                EffectRow(e, style: muted),
              if (a.module != null && at >= 0)
                Text(
                  S.robotModUsedAt(at + 1),
                  style: muted?.copyWith(color: scheme.primary),
                )
              else if (!enabled)
                Text(
                  S.robotNoHotswap,
                  style: muted?.copyWith(color: scheme.error),
                ),
            ],
          ),
          onTap: enabled ? () => Navigator.of(context).pop((action: a)) : null,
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
                S.robotHotswapTitle(slot + 1),
                style: theme.textTheme.titleLarge,
              ),
            ),
            if (current.module != null)
              for (final a in missing)
                tile(a, note: S.robotHotswapBack(S.robotAction(a))),
            for (final a in modules)
              if (a != current) tile(a),
            if (modules.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Text(S.robotNoActiveModules, style: muted),
              ),
          ],
        ),
      ),
    );
  }
}
