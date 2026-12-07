import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/data/repositories/robot_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
import 'package:gymlog/features/robot/loadout_icons.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// Battles against practice robots, the battle screen and the log (2.0.0).
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await pumpApp(tester, db: db);
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
  }

  Future<List<RobotBattle>> battles(WidgetTester tester) =>
      dbWork(tester, () => db.select(db.robotBattles).get());

  /// Scrolls the robot tab until [f] is shown.
  Future<void> show(WidgetTester tester, Finder f) async {
    await tester.dragUntilVisible(
      f,
      find.byKey(const ValueKey('robot-list')),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
  }

  final fightList = find
      .descendant(
        of: find.byKey(const ValueKey('fight-list')),
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> fight(WidgetTester tester, int bot) async {
    final button = find.byKey(const ValueKey('robot-fight'));
    await show(tester, button);
    await tester.tap(button);
    await settle(tester);
    // The practice robots in a sheet (eleventh phone test).
    await tester.tap(find.byKey(const ValueKey('practice-open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('practice-$bot')));
    await settle(tester);
  }

  testWidgets('choose a practice robot; only the first is open', (
    tester,
  ) async {
    await open(tester);
    final button = find.byKey(const ValueKey('robot-fight'));
    await show(tester, button);
    await tester.tap(button);
    await settle(tester);
    // Its own page (fifth phone test): challenger, friends, practice.
    expect(find.text(S.challengeHeading), findsOneWidget);
    expect(find.byKey(const ValueKey('challenge-none')), findsOneWidget);
    expect(find.text(S.recordNone), findsOneWidget);
    // One screen without scrolling (eleventh phone test).
    expect(
      tester.state<ScrollableState>(fightList).position.maxScrollExtent,
      0,
    );
    expect(find.byKey(const ValueKey('practice-0')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('practice-open')));
    await tester.pumpAndSettle();
    expect(find.text('1. ${practiceBots[0].name}'), findsOneWidget);
    final second = tester.widget<ListTile>(
      find.byKey(const ValueKey('practice-1')),
    );
    expect(second.enabled, isFalse);
    expect(find.text(S.robotPracticeLocked('Rostlaube')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('a battle: challenge, turns, result; saved right away', (
    tester,
  ) async {
    await open(tester);
    await fight(tester, 0);
    expect(find.byKey(const ValueKey('battle-opponent')), findsOneWidget);
    expect(find.byKey(const ValueKey('battle-own')), findsOneWidget);
    expect(find.textContaining(S.robotChallenge('Rostlaube')), findsOneWidget);
    // Saved when the battle starts.
    expect(await battles(tester), hasLength(1));
    final saved = (await battles(tester)).single;
    expect(saved.kind, BattleKind.practice);
    expect(saved.opponentName, 'Rostlaube');
    expect(saved.ownCode, startsWith('BF8-'));

    // Tapping shows the turns one by one.
    await tester.tap(find.byKey(const ValueKey('battle-text')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining(' ein.'), findsOneWidget);
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    expect(find.text(S.robotOutcome(saved.outcome)), findsNothing);
    expect(find.textContaining(S.robotOutcome(saved.outcome)), findsOneWidget);
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    // Back on the fight page.
    expect(find.byKey(const ValueKey('fight-list')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('"Nochmal" rolls new dice; the log plays a battle again', (
    tester,
  ) async {
    await open(tester);
    await fight(tester, 0);
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('battle-again')));
    await settle(tester);
    final two = await battles(tester);
    expect(two, hasLength(2));
    expect(two[0].seed, isNot(two[1].seed));
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);

    // Practice battles are not in the log (seventh phone test).
    await tester.drag(fightList, const Offset(0, 20000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('robot-log')));
    await settle(tester);
    expect(find.text(S.robotBattleLog), findsOneWidget);
    expect(find.text(S.robotLogEmpty), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('automatic play runs to the end', (tester) async {
    await open(tester);
    await fight(tester, 0);
    await tester.tap(find.byKey(const ValueKey('battle-auto')));
    // Until a knockout: longer than five actions each.
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 1400));
    }
    await tester.pumpAndSettle();
    expect(find.text(S.robotDone), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('the challenger: badge, card, one battle only; challengers '
      'count for the record, practice does not', (tester) async {
    await open(tester);
    // A practice battle first: no record.
    await fight(tester, 0);
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    await tester.drag(fightList, const Offset(0, 20000));
    await tester.pumpAndSettle();
    expect(find.text(S.recordNone), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    final code = encodeRobot(practiceBots.first);
    await dbWork(
      tester,
      () => RobotRepository(db, newTestClock()).setChallenge(code, 1),
    );
    await settle(tester);
    final badge = tester.widget<Badge>(
      find.byKey(const ValueKey('challenge-badge')),
    );
    expect(badge.isLabelVisible, isTrue);
    await tester.tap(find.byKey(const ValueKey('robot-fight')));
    await settle(tester);
    expect(find.byKey(const ValueKey('challenge-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('challenge-prepare')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('challenge-fight')));
    await settle(tester);
    final saved = (await battles(tester)).last;
    expect(saved.kind, BattleKind.challenge);
    expect(saved.opponentCode, code);
    // Program and modules of both robots as small symbols.
    expect(find.byType(LoadoutIcons), findsNWidgets(2));
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    // Once only: no "Nochmal".
    expect(find.byKey(const ValueKey('battle-again')), findsNothing);
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    final state = (await dbWork(tester, () => db.robotDao.get()))!;
    expect(state.challengeFought, isTrue);
    expect(find.byKey(const ValueKey('challenge-fight')), findsNothing);
    final key = switch (saved.outcome) {
      BattleOutcome.win => 'challenge-won',
      BattleOutcome.loss => 'challenge-lost',
      BattleOutcome.draw => 'challenge-draw',
    };
    expect(find.byKey(ValueKey(key)), findsOneWidget);
    // Now the record counts that one battle.
    expect(find.text(S.recordNone), findsNothing);

    // The log: the battle is decided; watch it again or practise against
    // the same robot with the current program (not counted).
    await tester.tap(find.byKey(const ValueKey('robot-log')));
    await settle(tester);
    expect(find.byKey(ValueKey('battle-${saved.id}')), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('replay-${saved.id}')));
    await settle(tester);
    expect(
      find.text('${S.robotReplay}: ${practiceBots.first.name}'),
      findsOneWidget,
    );
    expect(await battles(tester), hasLength(2)); // a replay is not saved
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('rematch-${saved.id}')));
    await settle(tester);
    final practice = (await battles(tester)).last;
    expect(practice.kind, BattleKind.practice);
    expect(practice.opponentCode, code);
    expect(practice.seed, isNot(saved.seed));
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    // Still one battle in the log.
    expect(find.byType(Card), findsOneWidget);
    await disposeApp(tester, db);
  });
}
