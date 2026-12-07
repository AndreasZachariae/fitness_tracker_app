import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/battle.dart';
import '../../domain/robot/practice_bots.dart';
import '../../domain/robot/robot_code.dart';
import '../../domain/robot/robot_share.dart';
import '../../domain/robot/snapshot.dart';
import '../../widgets/snackbars.dart';
import 'battle_page.dart';
import 'duel_page.dart';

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

/// A battle against practice robot [index] (twelfth phone test: through
/// the coin flip); every retry on the same day gets new dice.
DuelSetup practiceSetup(WidgetRef ref, int index) {
  final bot = practiceBots[index];
  final botCode = encodeRobot(bot);
  final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
  final battles = ref.read(robotBattlesProvider).value ?? const [];
  final tries = battles
      .where(
        (b) =>
            b.kind == BattleKind.practice &&
            b.opponentName == bot.name &&
            LocalDate.fromDateTime(b.foughtAt) == today,
      )
      .length;
  return DuelSetup(
    opponent: bot,
    opponentCode: botCode,
    kind: BattleKind.practice,
    attempt: tries,
  );
}

/// The battle after the coin flip of [setup]: with the own robot as it is
/// now (the one who does not start may have adjusted it). The starter is
/// kept in the seed for replays ([seedWithStarter]).
BattleRequest? duelRequest(
  WidgetRef ref,
  DuelSetup setup, {
  required bool ownStarts,
}) {
  final own = ownFighter(ref);
  if (own == null) return null;
  final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
  final base = battleSeed(
    own.code,
    setup.opponentCode,
    today.toIsoString(),
    attempt: setup.attempt,
  );
  final ownIndex = isFirstFighter(own.code, setup.opponentCode) ? 0 : 1;
  final first = ownStarts ? ownIndex : 1 - ownIndex;
  return BattleRequest(
    own: own.robot,
    ownCode: own.code,
    opponent: setup.opponent,
    opponentCode: setup.opponentCode,
    seed: seedWithStarter(base, first),
    first: first,
    kind: setup.kind,
    retry: setup.kind == BattleKind.practice ? setup.next() : null,
  );
}

/// A battle against the robot of [code] from another phone; shows why a
/// code cannot be used. The dice depend on both codes and the day, so the
/// other phone plays the same battle.
BattleRequest? codeRequest(
  BuildContext context,
  WidgetRef ref,
  String code,
  BattleKind kind,
) {
  final own = ownFighter(ref);
  if (own == null) return null;
  // A whole pasted message works too (eighth phone test).
  final clean = findRobotCode(code) ?? code.trim();
  final DecodedRobot other;
  try {
    other = decodeRobot(clean);
  } on RobotCodeException catch (e) {
    showMessage(context, S.robotCodeError(e.error));
    return null;
  }
  final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
  return BattleRequest(
    own: own.robot,
    ownCode: own.code,
    opponent: other.robot,
    opponentCode: clean,
    seed: battleSeed(own.code, clean, today.toIsoString()),
    kind: kind,
    otherRules: other.rulesVersion != battleRulesVersion,
  );
}

/// The challenger of the last training, decoded; null without one (or
/// when its code cannot be read any more).
RobotSnapshot? currentChallenger(RobotState state) {
  final code = state.challengeCode;
  if (code == null) return null;
  try {
    return decodeRobot(code).robot;
  } on RobotCodeException {
    return null;
  }
}

/// Battles that count for the record (sixth phone test): challengers and
/// friends; practice battles can be repeated at will and do not count.
bool countsForRecord(RobotBattle b) => b.kind != BattleKind.practice;

/// The battle against the current challenger, if it was fought.
RobotBattle? challengeBattle(RobotState state, List<RobotBattle> battles) {
  final code = state.challengeCode;
  if (code == null) return null;
  for (final b in battles) {
    if (b.kind == BattleKind.challenge && b.opponentCode == code) return b;
  }
  return null;
}

/// The battle against the challenger (2.0.0): once only, no retry; through
/// the coin flip (twelfth phone test).
DuelSetup? challengeSetup(WidgetRef ref) {
  final state = ref.read(robotStateProvider).value;
  if (state == null || state.challengeFought) return null;
  final code = state.challengeCode;
  final challenger = currentChallenger(state);
  if (code == null || challenger == null) return null;
  return DuelSetup(
    opponent: challenger,
    opponentCode: code,
    kind: BattleKind.challenge,
  );
}

/// Practice against the robot of a logged battle (seventh phone test):
/// with the user's current program, new dice for every try, not counted;
/// through the coin flip (twelfth phone test). Null when its code cannot be
/// read any more.
DuelSetup? rematchSetup(WidgetRef ref, RobotBattle b) {
  final RobotSnapshot opponent;
  try {
    opponent = decodeRobot(b.opponentCode).robot;
  } on RobotCodeException {
    return null;
  }
  final battles = ref.read(robotBattlesProvider).value ?? const [];
  final tries = battles
      .where(
        (x) =>
            x.kind == BattleKind.practice && x.opponentCode == b.opponentCode,
      )
      .length;
  return DuelSetup(
    opponent: opponent,
    opponentCode: b.opponentCode,
    kind: BattleKind.practice,
    // Never the dice of the real battle.
    attempt: tries + 1,
  );
}
