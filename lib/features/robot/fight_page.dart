import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/strings_de.dart';
import '../../core/platform.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/practice_bots.dart';
import 'loadout_icons.dart';
import 'robot_fight.dart';
import 'robot_sprite_view.dart';
import 'stat_icons.dart';

/// "Kämpfen" as its own page (2.0.0; one screen since the eleventh phone
/// test): the record in its own box with the log, the challenger of the
/// last training, QR code and NFC (fourteenth phone test: two pages again)
/// and the practice robots (a sheet).
class FightPage extends ConsumerWidget {
  const FightPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(robotStateProvider).value;
    final battles = ref.watch(robotBattlesProvider).value ?? const [];
    final defeated = defeatedPracticeBots(battles);
    final counted = battles.where(countsForRecord).toList();
    int count(BattleOutcome o) => counted.where((b) => b.outcome == o).length;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
    Widget entry({
      required String key,
      required Widget icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        key: ValueKey(key),
        leading: icon,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotFight)),
      body: ListView(
        key: const ValueKey('fight-list'),
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        children: [
          // The record (challengers and friends only) and the log.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              key: const ValueKey('fight-record'),
              padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.emoji_events, color: scheme.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.robotRecordLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          counted.isEmpty
                              ? S.recordNone
                              : S.robotRecord(
                                  count(BattleOutcome.win),
                                  count(BattleOutcome.loss),
                                  count(BattleOutcome.draw),
                                ),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('robot-log'),
                    icon: Icon(Icons.history, color: scheme.onPrimaryContainer),
                    tooltip: S.robotBattleLog,
                    onPressed: () => context.push(AppRoutes.battleLog),
                  ),
                ],
              ),
            ),
          ),
          heading(S.challengeHeading),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ChallengeCard(state: state, battles: battles),
          ),
          heading(S.robotMoreBattles),
          // QR code and NFC on pages of their own again (fourteenth phone
          // test).
          entry(
            key: 'versus-qr',
            icon: const Icon(Icons.qr_code_2),
            title: S.robotQr,
            subtitle: S.robotQrHint,
            onTap: () => context.push(AppRoutes.robotCode),
          ),
          // Safari has no NFC (2.2.0, web app).
          if (ref.watch(platformFeaturesProvider).nfc) ...[
            const SizedBox(height: 8),
            entry(
              key: 'versus-nfc',
              icon: const Icon(Icons.nfc),
              title: S.robotNfcEntry,
              subtitle: S.robotNfcHint,
              onTap: () => context.push(AppRoutes.robotNfc),
            ),
          ],
          const SizedBox(height: 8),
          entry(
            key: 'practice-open',
            icon: const Icon(Icons.fitness_center),
            title: S.robotPractice,
            subtitle: S.robotPracticeProgress(
              defeated.length,
              practiceBots.length,
            ),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (_) => const _PracticeSheet(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The practice robots in a sheet: unlocked one after the other, beaten
/// ones with a trophy; a battle never counts for the record.
class _PracticeSheet extends ConsumerWidget {
  const _PracticeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final battles = ref.watch(robotBattlesProvider).value ?? const [];
    final defeated = defeatedPracticeBots(battles);
    final open = unlockedPracticeBots(defeated);
    return SafeArea(
      child: ListView(
        key: const ValueKey('practice-list'),
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
            child: Text(S.robotPractice, style: theme.textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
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
                // Through the coin flip (twelfth phone test).
                final setup = practiceSetup(ref, i);
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                unawaited(router.push(AppRoutes.robotDuel, extra: setup));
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
                        mods: challenger.mods,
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
                  // No "Programm" any more (twelfth phone test): who does
                  // not start may adjust after the coin flip.
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('challenge-fight'),
                      icon: const SwordsIcon(),
                      label: const Text(S.robotFight),
                      onPressed: () {
                        final setup = challengeSetup(ref);
                        if (setup != null) {
                          context.push(AppRoutes.robotDuel, extra: setup);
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
