import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/practice_bots.dart';
import '../../domain/robot/snapshot.dart';
import 'loadout_icons.dart';
import 'robot_fight.dart';
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// "Kämpfen" as its own page (2.0.0, fifth phone test): the challenger of
/// the last training, battles with friends, the practice robots and the
/// log.
class FightPage extends ConsumerWidget {
  const FightPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(robotStateProvider).value;
    final battles = ref.watch(robotBattlesProvider).value ?? const [];
    final defeated = defeatedPracticeBots(battles);
    final open = unlockedPracticeBots(defeated);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
    int count(BattleOutcome o) => battles.where((b) => b.outcome == o).length;
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotFight)),
      body: ListView(
        key: const ValueKey('fight-list'),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          heading(S.challengeHeading),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ChallengeCard(state: state),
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
          const Divider(height: 24),
          ListTile(
            key: const ValueKey('robot-log'),
            leading: const Icon(Icons.menu_book),
            title: const Text(S.robotBattleLog),
            subtitle: Text(
              battles.isEmpty
                  ? S.robotLogNone
                  : S.robotRecord(
                      count(BattleOutcome.win),
                      count(BattleOutcome.loss),
                      count(BattleOutcome.draw),
                    ),
            ),
            onTap: () => context.push(AppRoutes.battleLog),
          ),
        ],
      ),
    );
  }
}

/// The challenger of the last training: open (fight!) or beaten (grey,
/// a new one comes with the next training).
class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard({required this.state});

  final RobotState? state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = state;
    final RobotSnapshot? challenger = s == null ? null : currentChallenger(s);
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
    final beaten = s.challengeBeaten;
    final card = Card(
      key: const ValueKey('challenge-card'),
      margin: EdgeInsets.zero,
      color: beaten ? scheme.surfaceContainerHighest : scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RobotSpriteView(robot: challenger, width: 72, idle: !beaten),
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
                        key: ValueKey(
                          beaten ? 'challenge-beaten' : 'challenge-open',
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: beaten
                              ? scheme.outlineVariant
                              : scheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          beaten ? S.challengeBeaten : S.challengeOpen,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: beaten
                                ? scheme.onSurfaceVariant
                                : scheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    beaten ? S.challengeBeatenHint : S.challengeOpenHint,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  LoadoutIcons(
                    program: challenger.program,
                    passives: challenger.passives,
                    size: 16,
                  ),
                  if (!beaten)
                    Align(
                      alignment: Alignment.centerRight,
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
            ),
          ],
        ),
      ),
    );
    return beaten ? Opacity(opacity: 0.7, child: card) : card;
  }
}
