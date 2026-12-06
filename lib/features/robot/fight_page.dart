import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/practice_bots.dart';
import 'loadout_icons.dart';
import 'robot_fight.dart';
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// "Kämpfen" as its own page (2.0.0): the record against challengers and
/// friends with the log, the challenger of the last training, friends and
/// the practice robots, each under its own heading.
class FightPage extends ConsumerWidget {
  const FightPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(robotStateProvider).value;
    final battles = ref.watch(robotBattlesProvider).value ?? const [];
    final defeated = defeatedPracticeBots(battles);
    final open = unlockedPracticeBots(defeated);
    final counted = battles.where(countsForRecord).toList();
    int count(BattleOutcome o) => counted.where((b) => b.outcome == o).length;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotFight)),
      body: ListView(
        key: const ValueKey('fight-list'),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // The record (challengers and friends only) and the log.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
            child: Row(
              key: const ValueKey('fight-record'),
              children: [
                Icon(Icons.emoji_events, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    counted.isEmpty
                        ? S.recordNone
                        : S.robotRecord(
                            count(BattleOutcome.win),
                            count(BattleOutcome.loss),
                            count(BattleOutcome.draw),
                          ),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: const ValueKey('robot-log'),
                  icon: const Icon(Icons.history),
                  tooltip: S.robotBattleLog,
                  onPressed: () => context.push(AppRoutes.battleLog),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 0, 16, 0),
            child: Text(
              S.recordExplain,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          heading(S.challengeHeading),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ChallengeCard(state: state, battles: battles),
          ),
          heading(S.robotVersus),
          ListTile(
            key: const ValueKey('versus-nfc'),
            leading: const Icon(Icons.nfc),
            title: const Text(S.robotNfc),
            subtitle: const Text(S.robotNfcHint),
            onTap: () => context.push(AppRoutes.robotNfc),
          ),
          ListTile(
            key: const ValueKey('versus-qr'),
            leading: const Icon(Icons.qr_code_2),
            title: const Text(S.robotQr),
            subtitle: const Text(S.robotQrHint),
            onTap: () => context.push(AppRoutes.robotCode),
          ),
          heading(S.robotPractice),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              S.practiceNoRecord,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (i, bot) in practiceBots.indexed)
            ListTile(
              key: ValueKey('practice-$i'),
              enabled: i < open,
              leading: i < open
                  ? RobotSpriteView(robot: bot, width: 36)
                  : const Icon(Icons.lock_outline),
              title: Text('${i + 1}. ${bot.name}'),
              subtitle: Text(
                i < open
                    ? S.robotPracticeProfile(i)
                    : S.robotPracticeLocked(practiceBots[i - 1].name),
              ),
              trailing: defeated.contains(bot.name)
                  ? Icon(
                      Icons.emoji_events,
                      color: theme.colorScheme.primary,
                      semanticLabel: S.robotDefeated,
                    )
                  : null,
              onTap: () {
                final request = practiceRequest(ref, i);
                if (request != null) {
                  context.push(AppRoutes.battle, extra: request);
                }
              },
            ),
        ],
      ),
    );
  }
}

/// The challenger of the last training: open (one battle, prepare your
/// program for it) or decided (grey, with the outcome; a new one comes with
/// the next training).
class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard({required this.state, required this.battles});

  final RobotState? state;
  final List<RobotBattle> battles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = state;
    final challenger = s == null ? null : currentChallenger(s);
    if (s == null || challenger == null) {
      return Card(
        key: const ValueKey('challenge-none'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(S.challengeNone, style: theme.textTheme.bodyMedium),
        ),
      );
    }
    final done = s.challengeFought;
    final outcome = challengeBattle(s, battles)?.outcome;
    final (label, key) = !done
        ? (S.challengeOpen, 'challenge-open')
        : switch (outcome) {
            BattleOutcome.win => (S.robotWin, 'challenge-won'),
            BattleOutcome.loss => (S.robotLoss, 'challenge-lost'),
            _ => (S.robotDraw, 'challenge-draw'),
          };
    final card = Card(
      key: const ValueKey('challenge-card'),
      margin: EdgeInsets.zero,
      color: done ? scheme.surfaceContainerHighest : scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RobotSpriteView(robot: challenger, width: 96, idle: !done),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              challenger.name,
                              style: theme.textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            key: ValueKey(key),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: done
                                  ? scheme.outlineVariant
                                  : scheme.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: done
                                    ? scheme.onSurfaceVariant
                                    : scheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        done ? S.challengeDoneHint : S.challengeOpenHint,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      LoadoutIcons(
                        program: challenger.program,
                        passives: challenger.passives,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!done) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('challenge-prepare'),
                      icon: const Icon(Icons.tune),
                      label: const Text(S.challengePrepare),
                      onPressed: () => context.push(AppRoutes.robotProgram),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('challenge-fight'),
                      icon: const SwordsIcon(),
                      label: const Text(S.robotFight),
                      onPressed: () {
                        final request = challengeRequest(ref);
                        if (request != null) {
                          context.push(AppRoutes.battle, extra: request);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
    return done ? Opacity(opacity: 0.75, child: card) : card;
  }
}
