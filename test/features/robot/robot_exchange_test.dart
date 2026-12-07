import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/battle.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
import 'package:gymlog/features/robot/exchange_pages.dart';
import 'package:gymlog/features/robot/robot_card.dart';

import '../../helpers/fake_device.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// Battles with another phone: NFC, QR code, text code (2.0.0, stage 6).
void main() {
  late AppDatabase db;
  late FakeRobotExchange exchange;
  late FakePngRenderer renderer;
  final other = practiceBots[2];
  final otherCode = encodeRobot(other);

  setUp(() {
    db = newTestDatabase();
    exchange = FakeRobotExchange();
    renderer = FakePngRenderer();
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await pumpApp(tester, db: db, exchange: exchange, renderer: renderer);
    await settle(tester);
    await tester.tap(find.text(S.tabRobot));
    await settle(tester);
    final fight = find.byKey(const ValueKey('robot-fight'));
    await tester.dragUntilVisible(
      fight,
      find.byKey(const ValueKey('robot-list')),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(fight);
    await settle(tester);
  }

  Future<List<RobotBattle>> battles(WidgetTester tester) =>
      dbWork(tester, () => db.select(db.robotBattles).get());

  /// "Gegen Freunde": one page for QR, NFC and codes (eleventh phone test).
  Future<void> friends(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('versus-friends')));
    await settle(tester);
  }

  /// The preview of the other robot, then the battle.
  Future<void> fightPreview(WidgetTester tester) async {
    expect(find.byKey(const ValueKey('opponent-card')), findsOneWidget);
    expect(find.text(other.name), findsOneWidget);
    // Nothing fought yet: the preview comes first.
    expect(await battles(tester), isEmpty);
    await tester.tap(find.byKey(const ValueKey('opponent-fight')));
    await settle(tester);
    expect(find.byKey(const ValueKey('battle-opponent')), findsOneWidget);
  }

  testWidgets('NFC: first touch shows the opponent and the coin flip; who '
      'does not start adjusts; the second touch starts the same battle', (
    tester,
  ) async {
    await open(tester);
    await friends(tester);
    await tester.tap(find.byKey(const ValueKey('robot-code-nfc')));
    await settle(tester);
    expect(find.text(S.robotNfcReady), findsOneWidget);
    expect(exchange.readyCode, startsWith(robotCodePrefix));
    final own = exchange.readyCode!;

    await tester.tap(find.byKey(const ValueKey('nfc-toggle')));
    // The progress bar runs while scanning: no settling.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(S.robotNfcScanning), findsOneWidget);
    expect(exchange.scanCode, own);
    expect(exchange.readyCode, isNull);

    // First touch: the opponent and the coin flip, nothing fought yet.
    exchange.receive(otherCode);
    await tester.pump();
    expect(find.byKey(const ValueKey('nfc-duel')), findsOneWidget);
    expect(find.byKey(const ValueKey('opponent-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('duel-flip')), findsOneWidget);
    // The flip animation runs from the next frame on.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 3));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('duel-result')), findsOneWidget);
    expect(await battles(tester), isEmpty);
    // A touch before both are ready changes nothing.
    exchange.receive(otherCode);
    await tester.pump();
    expect(await battles(tester), isEmpty);

    final adjusting = find.byKey(const ValueKey('nfc-done'));
    if (adjusting.evaluate().isNotEmpty) {
      // Not starting: a minute to adjust, then "Fertig".
      expect(find.byKey(const ValueKey('nfc-countdown')), findsOneWidget);
      expect(find.byKey(const ValueKey('duel-program')), findsOneWidget);
      await tester.tap(adjusting);
      await tester.pump();
    } else {
      // Starting: nothing to adjust.
      expect(find.byKey(const ValueKey('duel-program')), findsNothing);
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('nfc-again')), findsOneWidget);
    // Ready: the code goes out with the mark.
    expect(exchange.scanCode, endsWith(nfcReadyMark));

    // Second touch: both ready, the battle.
    exchange.receive('$otherCode$nfcReadyMark');
    await settle(tester);
    expect(find.byKey(const ValueKey('battle-opponent')), findsOneWidget);
    expect(exchange.stopped, isTrue);
    final saved = (await battles(tester)).single;
    expect(saved.kind, BattleKind.nfc);
    expect(saved.ownCode, own);
    expect(saved.opponentCode, otherCode);
    // The starter of the coin flip sits in the seed.
    expect(hasCoinFlip(saved.kind, saved.rulesVersion), isTrue);
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    // Back on the friends page, not the NFC page.
    expect(find.byKey(const ValueKey('robot-code-list')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('NFC off or missing', (tester) async {
    exchange.status = (supported: true, enabled: false);
    await open(tester);
    await friends(tester);
    await tester.tap(find.byKey(const ValueKey('robot-code-nfc')));
    await settle(tester);
    expect(find.text(S.robotNfcOff), findsOneWidget);
    expect(exchange.readyCode, isNull);
    await tester.tap(find.byKey(const ValueKey('nfc-settings')));
    expect(exchange.settingsOpened, 1);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // Back on the friends page.
    exchange.status = (supported: false, enabled: false);
    await tester.tap(find.byKey(const ValueKey('robot-code-nfc')));
    await settle(tester);
    expect(find.text(S.robotNfcUnsupported), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('friends page on one screen: QR code, shared as a picture, '
      'scanned; the preview lets the program be adjusted first', (
    tester,
  ) async {
    await open(tester);
    await friends(tester);
    expect(find.byKey(const ValueKey('robot-qr')), findsOneWidget);
    expect(
      tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('robot-code-list')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .maxScrollExtent,
      0,
    );
    final code = tester
        .widget<SelectableText>(find.byKey(const ValueKey('robot-code-text')))
        .data!;
    expect(decodeRobot(code).robot.name, 'Robo');
    // Shared as a picture of the robot with only the code as text.
    await tester.tap(find.byKey(const ValueKey('robot-code-share')));
    await tester.pump();
    expect(exchange.shared, isEmpty);
    final (png, text) = exchange.cards.single;
    expect(png, isNotEmpty);
    expect(text, code);
    expect(renderer.rendered.single.child, isA<RobotCard>());

    exchange.nextQr = otherCode;
    await tester.tap(find.byKey(const ValueKey('robot-code-scan')));
    await settle(tester);
    // "Programm anpassen" opens the own program and comes back.
    await tester.tap(find.byKey(const ValueKey('opponent-program')));
    await settle(tester);
    expect(find.byKey(const ValueKey('program-list')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await fightPreview(tester);
    expect((await battles(tester)).single.kind, BattleKind.qr);
    await disposeApp(tester, db);
  });

  testWidgets('typed in codes: wrong ones explained, the field cleared, a '
      'good one previewed and fought', (tester) async {
    await open(tester);
    await friends(tester);
    final field = find.byKey(const ValueKey('robot-code-field'));
    final go = find.byKey(const ValueKey('robot-code-fight'));
    await tester.enterText(field, 'hallo');
    await tester.tap(go);
    await settle(tester);
    expect(find.text(S.robotCodeError(RobotCodeError.format)), findsOneWidget);
    // The clear button empties the field for a new code.
    await tester.tap(find.byKey(const ValueKey('robot-code-clear')));
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.byKey(const ValueKey('robot-code-clear')), findsNothing);
    // A code of an older build; sent with the keyboard.
    await tester.enterText(field, 'BF6-BgYEUm9ibw');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await settle(tester);
    expect(find.text(S.robotCodeError(RobotCodeError.older)), findsOneWidget);
    expect(await battles(tester), isEmpty);

    // Text copied along with the code does not matter.
    await tester.enterText(field, 'Code:\n$otherCode ');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await settle(tester);
    await fightPreview(tester);
    final saved = (await battles(tester)).single;
    expect(saved.kind, BattleKind.textCode);
    expect(saved.opponentCode, otherCode);
    await disposeApp(tester, db);
  });
}
