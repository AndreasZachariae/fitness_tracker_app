import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/practice_bots.dart';
import '../../domain/robot/robot_code.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/snackbars.dart';
import 'battle_page.dart';
import 'robot_fight.dart';

/// "Kampf-Tagebuch" (2.0.0, docs/ROBOTER.md §7.2): every battle, newest
/// first; tapping one plays it again.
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
    final battles = ref.watch(robotBattlesProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotBattleLog)),
      body: switch (battles) {
        null => const SizedBox.shrink(),
        [] => const EmptyState(icon: Icons.menu_book, message: S.robotLogEmpty),
        final list => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.robotPracticeProgress(
                      defeatedPracticeBots(list).length,
                      practiceBots.length,
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
                  // The record counts challengers and friends only.
                  Text(
                    '${S.robotRecordLabel}: ${S.robotRecord(list.where((b) => countsForRecord(b) && b.outcome == BattleOutcome.win).length, list.where((b) => countsForRecord(b) && b.outcome == BattleOutcome.loss).length, list.where((b) => countsForRecord(b) && b.outcome == BattleOutcome.draw).length)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            for (final b in list)
              ListTile(
                key: ValueKey('battle-${b.id}'),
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
                onTap: () => _replay(context, b),
              ),
          ],
        ),
      },
    );
  }
}
