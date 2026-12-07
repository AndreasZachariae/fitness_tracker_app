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
  /// Kinds shown (thirteenth phone test): each filter on or off, QR code
  /// and text code together; practice off at first.
  final Set<_LogFilter> _on = {
    _LogFilter.challenge,
    _LogFilter.nfc,
    _LogFilter.code,
  };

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
            for (final b in list)
              Card(
                key: ValueKey('battle-${b.id}'),
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        leading: Icon(switch (b.outcome) {
                          BattleOutcome.win => Icons.emoji_events,
                          BattleOutcome.loss => Icons.close,
                          BattleOutcome.draw => Icons.drag_handle,
                        }),
                        title: Text(b.opponentName),
                        subtitle: Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(formatDateTime(b.foughtAt)),
                            // Where it came from, as a small tag.
                            Container(
                              key: ValueKey('battle-tag-${b.id}'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: countsForRecord(b)
                                    ? theme.colorScheme.primaryContainer
                                    : theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                S.robotBattleKind(b.kind),
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                        trailing: Text(
                          S.robotOutcome(b.outcome),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: b.outcome == BattleOutcome.win
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: ValueKey('replay-${b.id}'),
                              style: OutlinedButton.styleFrom(
                                textStyle: theme.textTheme.labelLarge,
                                minimumSize: const Size(0, 40),
                              ),
                              icon: const Icon(Icons.replay),
                              label: const Text(
                                S.logReplay,
                                textAlign: TextAlign.center,
                              ),
                              onPressed: () => _replay(context, b),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              key: ValueKey('rematch-${b.id}'),
                              style: FilledButton.styleFrom(
                                textStyle: theme.textTheme.labelLarge,
                                minimumSize: const Size(0, 40),
                              ),
                              icon: const Icon(Icons.fitness_center),
                              label: const Text(
                                S.logRematch,
                                textAlign: TextAlign.center,
                              ),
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
              ),
          ],
        ),
      },
    );
  }
}

/// The filters of the log: QR code and text code are one.
enum _LogFilter {
  challenge([BattleKind.challenge]),
  nfc([BattleKind.nfc]),
  code([BattleKind.qr, BattleKind.textCode]),
  practice([BattleKind.practice]);

  const _LogFilter(this.kinds);

  final List<BattleKind> kinds;

  static _LogFilter of(BattleKind kind) =>
      values.firstWhere((f) => f.kinds.contains(kind));
}
