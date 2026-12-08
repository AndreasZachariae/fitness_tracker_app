import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/robot_code.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/snackbars.dart';
import 'battle_page.dart';
import 'robot_fight.dart';

/// "Kampflog" (2.0.0, docs/ROBOTER.md §7.2): since the twelfth phone test
/// all battles, practice too, newest first, each with a tag of where it
/// came from and a filter; each can be watched again or fought once more
/// for practice with the current program. The record counts challengers
/// and friends only.
class BattleLogPage extends ConsumerStatefulWidget {
  const BattleLogPage({super.key});

  @override
  ConsumerState<BattleLogPage> createState() => _BattleLogPageState();
}

class _BattleLogPageState extends ConsumerState<BattleLogPage> {
  /// Kinds shown (thirteenth phone test): each filter on or off; NFC, QR
  /// code and text code together as friends (fifteenth phone test);
  /// practice off at first.
  final Set<_LogFilter> _on = {_LogFilter.challenge, _LogFilter.friends};

  void _replay(BuildContext context, RobotBattle b) {
    try {
      final own = decodeRobot(b.ownCode);
      final opponent = decodeRobot(b.opponentCode);
      if (b.rulesVersion != battleRulesVersion) {
        throw const RobotCodeException(RobotCodeError.newer);
      }
      context.push(
        AppRoutes.battle,
        extra: BattleRequest(
          own: own.robot,
          ownCode: b.ownCode,
          opponent: opponent.robot,
          opponentCode: b.opponentCode,
          seed: b.seed,
          // Who started after the coin flip sits in the seed.
          first: hasCoinFlip(b.kind, b.rulesVersion)
              ? starterOfSeed(b.seed)
              : null,
          kind: b.kind,
          replay: true,
        ),
      );
    } on RobotCodeException {
      showMessage(context, S.robotCannotReplay);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = ref.watch(robotBattlesProvider).value;
    final counted = all?.where(countsForRecord).toList() ?? const [];
    final battles = all
        ?.where((b) => _on.contains(_LogFilter.of(b.kind)))
        .toList();
    int count(List<RobotBattle> l, BattleOutcome o) =>
        l.where((b) => b.outcome == o).length;
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotBattleLog)),
      body: switch ((all, battles)) {
        (null, _) || (_, null) => const SizedBox.shrink(),
        ([], _) => const EmptyState(
          icon: Icons.history,
          message: S.robotLogEmpty,
        ),
        (_, final List<RobotBattle> list) => ListView(
          key: const ValueKey('log-list'),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                '${S.robotRecordLabel}: ${S.robotRecord(count(counted, BattleOutcome.win), count(counted, BattleOutcome.loss), count(counted, BattleOutcome.draw))}',
                style: theme.textTheme.titleMedium,
              ),
            ),
            // Filter by where the battle came from.
            Padding(
              key: const ValueKey('log-filter'),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final f in _LogFilter.values)
                    FilterChip(
                      key: ValueKey('log-filter-${f.name}'),
                      // Three in one row (fifteenth phone test): the
                      // colour shows the choice, no tick.
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      label: Text(S.robotBattleKind(f.kinds.first)),
                      selected: _on.contains(f),
                      onSelected: (on) =>
                          setState(() => on ? _on.add(f) : _on.remove(f)),
                    ),
                ],
              ),
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  S.logFilterEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            for (final b in list) _LogEntry(battle: b, onReplay: _replay),
          ],
        ),
      },
    );
  }
}

/// The filters of the log: friends by NFC, QR code and text code are one.
enum _LogFilter {
  challenge([BattleKind.challenge]),
  friends([BattleKind.nfc, BattleKind.qr, BattleKind.textCode]),
  practice([BattleKind.practice]);

  const _LogFilter(this.kinds);

  final List<BattleKind> kinds;

  static _LogFilter of(BattleKind kind) =>
      values.firstWhere((f) => f.kinds.contains(kind));
}

/// One battle of the log (fifteenth phone test: compact, all equally
/// high): outcome symbol, opponent and date on the left; the outcome and
/// where it came from on the right, the tag always equally wide; below
/// "Replay" and "Üben".
class _LogEntry extends ConsumerWidget {
  const _LogEntry({required this.battle, required this.onReplay});

  final RobotBattle battle;
  final void Function(BuildContext context, RobotBattle b) onReplay;

  /// Wide enough for "Herausforderung".
  static const _tagWidth = 104.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final b = battle;
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
      textStyle: WidgetStatePropertyAll(theme.textTheme.labelLarge),
    );
    return Card(
      key: ValueKey('battle-${b.id}'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  switch (b.outcome) {
                    BattleOutcome.win => Icons.emoji_events,
                    BattleOutcome.loss => Icons.close,
                    BattleOutcome.draw => Icons.drag_handle,
                  },
                  color: b.outcome == BattleOutcome.win ? scheme.primary : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.opponentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        formatDateTime(b.foughtAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      S.robotOutcome(b.outcome),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: b.outcome == BattleOutcome.win
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Where it came from, as a tag of fixed width.
                    Container(
                      key: ValueKey('battle-tag-${b.id}'),
                      width: _tagWidth,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: countsForRecord(b)
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          S.robotBattleKind(b.kind),
                          maxLines: 1,
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: ValueKey('replay-${b.id}'),
                    style: buttonStyle,
                    icon: const Icon(Icons.replay),
                    label: const Text(S.logReplay, maxLines: 1),
                    onPressed: () => onReplay(context, b),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    key: ValueKey('rematch-${b.id}'),
                    style: buttonStyle,
                    icon: const Icon(Icons.fitness_center),
                    label: const Text(S.logRematch, maxLines: 1),
                    onPressed: () {
                      final setup = rematchSetup(ref, b);
                      if (setup == null) {
                        showMessage(context, S.robotCannotReplay);
                        return;
                      }
                      context.push(AppRoutes.robotDuel, extra: setup);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
