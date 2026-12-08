import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/skill_points.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/info_button.dart';
import 'robot_details.dart';
import 'robot_icons.dart';
import 'robot_page.dart' show PointsBadge;

/// "Upgrades" (2.0.0, docs/ROBOTER.md §3.2): unlock modules with skill
/// points. Fourteenth phone test: two tabs – "Upgrades" (in the slots on
/// the robot tab, and the memory expansion that adds one) and
/// "Kampfmodule" (in the attacks of the battle program).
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
    Widget moduleCard(RobotModule m) => _ModuleCard(
      module: m,
      // Extensions can be bought twice.
      owned: !canUnlockAgain(loadout!.unlocked, m),
      bought: loadout.unlocked.where((u) => u == m).length,
      canUnlock: loadout.availablePoints >= m.cost,
      onUnlock: () => _unlock(context, ref, m, loadout.availablePoints),
    );
    Widget explain(String text) => Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
    final scheme = theme.colorScheme;
    // Cheapest first, the dearest at the bottom (2.1.1).
    List<RobotModule> byCost(bool Function(RobotModule) which) => [
      for (final m in RobotModule.values)
        if (which(m)) m,
    ]..sort((a, b) => a.cost.compareTo(b.cost));
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text(S.robotUpgrades)),
        body: loadout == null || robot == null || state == null
            ? const SizedBox.shrink()
            : Column(
                children: [
                  // The points on top, above both tabs (fifteenth phone
                  // test): compact, two lines, the rule behind the i.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Container(
                      key: const ValueKey('upgrades-points-box'),
                      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          PointsBadge(points: loadout.availablePoints),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.robotPointsFree(loadout.availablePoints),
                                  key: const ValueKey('upgrades-points'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  S.robotSkillEarned(
                                    startSkillPoints,
                                    robot.earnedSkillPoints,
                                    formatShortDate(state.builtAt),
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const InfoButton(
                            title: S.robotSkillPoints,
                            text: S.robotSkillPointsInfo,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _FolderTabs(
                    tabs: [
                      (
                        key: 'upgrades-tab-upgrades',
                        label: S.upgradesTab,
                        icon: Icons.memory,
                      ),
                      (
                        key: 'upgrades-tab-combat',
                        label: S.upgradesCombat,
                        icon: Icons.bolt,
                      ),
                    ],
                  ),
                  // A thin frame around the list, joined to the tabs, without
                  // a background of its own (2.1.1: a grey panel hid the
                  // bought cards).
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: CustomPaint(
                        foregroundPainter: _PanelFrame(scheme.outline),
                        child: TabBarView(
                          children: [
                            ListView(
                              key: const ValueKey('upgrades-list'),
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                              children: [
                                explain(S.upgradesExplain),
                                for (final m in byCost((m) => m.isUpgrade))
                                  moduleCard(m),
                              ],
                            ),
                            ListView(
                              key: const ValueKey('upgrades-combat-list'),
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                              children: [
                                explain(S.upgradesCombatExplain),
                                // The four standard ones are free.
                                for (final m in AttackMod.values)
                                  if (m.free) _StandardModCard(mod: m),
                                for (final m in byCost((m) => m.isCombat))
                                  moduleCard(m),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Two tabs like file cards or browser tabs (fifteenth phone test: the
/// plain tabs got lost; 2.1.1: without a grey panel, which hid the bought
/// cards): a line runs below both; the chosen tab is open towards the page
/// with a coloured edge on top, the other one lies behind it, darker.
class _FolderTabs extends StatelessWidget {
  const _FolderTabs({required this.tabs});

  final List<({String key, String label, IconData icon})> tabs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final page = theme.scaffoldBackgroundColor;
    final controller = DefaultTabController.of(context);
    const radius = BorderRadius.vertical(top: Radius.circular(12));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // The position of the pages, not the index: the index changes only
      // when a swipe has settled, which felt sluggish (2.1.1). The tab
      // follows the finger as soon as the page is half across.
      child: AnimatedBuilder(
        animation: controller.animation!,
        builder: (context, _) => Stack(
          children: [
            // The line the open tab breaks through.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(height: 1, color: scheme.outline),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, t) in tabs.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final on = controller.animation!.value.round() == i;
                        final color = on
                            ? scheme.primary
                            : scheme.onSurfaceVariant;
                        // The open tab: framed left, top and right only,
                        // so it runs into the list below without a line
                        // (2.1.1, wish of the human).
                        final tab = Material(
                          color: on ? page : scheme.surfaceContainerHighest,
                          shape: const RoundedRectangleBorder(
                            borderRadius: radius,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: ValueKey(t.key),
                            onTap: () => controller.animateTo(i),
                            child: Container(
                              height: on ? 48 : 42,
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: on
                                        ? scheme.primary
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(t.icon, size: 18, color: color),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      t.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color: color,
                                            fontWeight: on
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                        return on
                            ? CustomPaint(
                                foregroundPainter: _TabFrame(scheme.outline),
                                child: tab,
                              )
                            : tab;
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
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
    final palette = module.isCombat
        ? ModuleColors.combat(context)
        : ModuleColors.upgrade(context);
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
      // Bought: in the colours of its kind with a frame, so it stands
      // apart on the page (2.1.1).
      color: bought > 0 ? palette.background : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: bought > 0 ? palette.accent : theme.colorScheme.outlineVariant,
        ),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 16),
              child: Icon(
                bought > 0 ? moduleIcon(module) : Icons.lock_outline,
                color: bought == 0
                    ? null
                    : module.isCombat
                    ? ModuleColors.combat(context).accent
                    : ModuleColors.upgrade(context).accent,
              ),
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
            // The button (or tick); the tab tells the kind (fourteenth
            // phone test).
            trailing,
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
      elevation: 0,
      color: ModuleColors.combat(context).background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: ModuleColors.combat(context).accent),
      ),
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

/// The frame of the tab panel: left, bottom (rounded) and right; the top
/// is the line of the tabs, which the open tab breaks through.
class _PanelFrame extends CustomPainter {
  const _PanelFrame(this.color);

  final Color color;

  static const _radius = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0.5, 0)
      ..lineTo(0.5, h - _radius)
      ..arcToPoint(
        Offset(_radius, h - 0.5),
        radius: const Radius.circular(_radius - 0.5),
        clockwise: false,
      )
      ..lineTo(w - _radius, h - 0.5)
      ..arcToPoint(
        Offset(w - 0.5, h - _radius),
        radius: const Radius.circular(_radius - 0.5),
        clockwise: false,
      )
      ..lineTo(w - 0.5, 0);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_PanelFrame old) => old.color != color;
}

/// The frame of the open tab: left, top (rounded) and right, open at the
/// bottom towards the list.
class _TabFrame extends CustomPainter {
  const _TabFrame(this.color);

  final Color color;

  static const _radius = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0.5, h)
      ..lineTo(0.5, _radius)
      ..arcToPoint(
        const Offset(_radius, 0.5),
        radius: const Radius.circular(_radius - 0.5),
      )
      ..lineTo(w - _radius, 0.5)
      ..arcToPoint(
        Offset(w - 0.5, _radius),
        radius: const Radius.circular(_radius - 0.5),
      )
      ..lineTo(w - 0.5, h);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_TabFrame old) => old.color != color;
}
