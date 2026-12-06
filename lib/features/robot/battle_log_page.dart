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

/// "Kampflog" (2.0.0, docs/ROBOTER.md §7.2): the battles that count
/// (challengers, friends), newest first; each can be watched again or
/// fought once more for practice with the current program.
class BattleLogPage extends ConsumerWidget {
  const BattleLogPage({super.key});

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
          kind: b.kind,
          replay: true,
        ),
      );
    } on RobotCodeException {
      showMessage(context, S.robotCannotReplay);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Only battles that count: challengers and friends (practice is not
    // logged, seventh phone test).
    final battles = ref
        .watch(robotBattlesProvider)
        .value
        ?.where(countsForRecord)
        .toList();
    int count(List<RobotBattle> l, BattleOutcome o) =>
        l.where((b) => b.outcome == o).length;
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotBattleLog)),
      body: switch (battles) {
        null => const SizedBox.shrink(),
        [] => const EmptyState(icon: Icons.history, message: S.robotLogEmpty),
        final list => ListView(
          key: const ValueKey('log-list'),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                '${S.robotRecordLabel}: ${S.robotRecord(count(list, BattleOutcome.win), count(list, BattleOutcome.loss), count(list, BattleOutcome.draw))}',
                style: theme.textTheme.titleMedium,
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
                        subtitle: Text(
                          '${formatDateTime(b.foughtAt)} · '
                          '${S.robotBattleKind(b.kind)}',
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
                                final request = rematchRequest(ref, b);
                                if (request == null) {
                                  showMessage(context, S.robotCannotReplay);
                                  return;
                                }
                                context.push(AppRoutes.battle, extra: request);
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
