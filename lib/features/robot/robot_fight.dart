import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/clock.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/practice_bots.dart';
import '../../domain/robot/robot_code.dart';
import '../../domain/robot/snapshot.dart';
import 'battle_page.dart';
import 'robot_sprite_view.dart';

/// The user's robot ready for a battle, with its code; null while loading.
({RobotSnapshot robot, String code})? ownFighter(WidgetRef ref) {
  final robot = ref.read(robotStatusProvider);
  final loadout = ref.read(loadoutProvider);
  final state = ref.read(robotStateProvider).value;
  if (robot == null || loadout == null || state == null) return null;
  final snapshot = snapshotOf(robot, loadout, state);
  return (robot: snapshot, code: encodeRobot(snapshot));
}

/// Names of the practice robots beaten at least once.
Set<String> defeatedPracticeBots(List<RobotBattle> battles) => {
  for (final b in battles)
    if (b.kind == BattleKind.practice && b.outcome == BattleOutcome.win)
      b.opponentName,
};

/// A battle against practice robot [index]; every retry on the same day
/// gets new dice ([attempt]: counted from the log unless given).
BattleRequest? practiceRequest(WidgetRef ref, int index, {int? attempt}) {
  final own = ownFighter(ref);
  if (own == null) return null;
  final bot = practiceBots[index];
  final botCode = encodeRobot(bot);
  final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
  final battles = ref.read(robotBattlesProvider).value ?? const [];
  final tries =
      attempt ??
      battles
          .where(
            (b) =>
                b.kind == BattleKind.practice &&
                b.opponentName == bot.name &&
                LocalDate.fromDateTime(b.foughtAt) == today,
          )
          .length;
  return BattleRequest(
    own: own.robot,
    ownCode: own.code,
    opponent: bot,
    opponentCode: botCode,
    seed: battleSeed(own.code, botCode, today.toIsoString(), attempt: tries),
    kind: BattleKind.practice,
    again: () => practiceRequest(ref, index, attempt: tries + 1),
  );
}

/// "Kämpfen": choose an opponent (2.0.0). Stage 6 adds the other phone.
Future<void> showFightSheet(BuildContext context, WidgetRef ref) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => Consumer(
        builder: (sheet, ref, _) {
          final theme = Theme.of(sheet);
          final battles = ref.watch(robotBattlesProvider).value ?? const [];
          final defeated = defeatedPracticeBots(battles);
          final open = unlockedPracticeBots(defeated);
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheet).height * 0.85,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text(
                      S.robotChooseOpponent,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
                    child: Text(
                      S.robotPractice,
                      style: theme.textTheme.titleSmall?.copyWith(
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
                        Navigator.of(sheet).pop();
                        if (request != null) {
                          context.push(AppRoutes.battle, extra: request);
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
