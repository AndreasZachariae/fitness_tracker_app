import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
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

  testWidgets('NFC: ready at once, "Ich scanne" reads; a code starts the '
      'battle', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('versus-nfc')));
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

    exchange.receive(otherCode);
    await settle(tester);
    expect(find.text(other.name), findsWidgets);
    expect(exchange.stopped, isTrue);
    final saved = (await battles(tester)).single;
    expect(saved.kind, BattleKind.nfc);
    expect(saved.ownCode, own);
    expect(saved.opponentCode, otherCode);
    // Back from the battle: the robot tab, not the NFC page.
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    // Back on the fight page, not the NFC page.
    expect(find.byKey(const ValueKey('fight-list')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('NFC off or missing', (tester) async {
    exchange.status = (supported: true, enabled: false);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('versus-nfc')));
    await settle(tester);
    expect(find.text(S.robotNfcOff), findsOneWidget);
    expect(exchange.readyCode, isNull);
    await tester.tap(find.byKey(const ValueKey('nfc-settings')));
    expect(exchange.settingsOpened, 1);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // Back on the fight page.
    exchange.status = (supported: false, enabled: false);
    await tester.tap(find.byKey(const ValueKey('versus-nfc')));
    await settle(tester);
    expect(find.text(S.robotNfcUnsupported), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('QR code: shown with the text code, shared, scanned', (
    tester,
  ) async {
    await open(tester);
    // One entry for showing, scanning and typing in a code.
    expect(find.byKey(const ValueKey('versus-show')), findsNothing);
    expect(find.byKey(const ValueKey('versus-scan')), findsNothing);
    expect(find.byKey(const ValueKey('versus-paste')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('versus-qr')));
    await settle(tester);
    expect(find.byKey(const ValueKey('robot-qr')), findsOneWidget);
    final code = tester
        .widget<SelectableText>(find.byKey(const ValueKey('robot-code-text')))
        .data!;
    expect(decodeRobot(code).robot.name, 'Robo');
    // Shared as a picture of the robot with the code in the text (2.0.0).
    await tester.tap(find.text(S.robotShare));
    await tester.pump();
    expect(exchange.shared, isEmpty);
    final (png, text) = exchange.cards.single;
    expect(png, isNotEmpty);
    expect(text, contains(code));
    expect(text, contains('Robo'));
    expect(renderer.rendered.single.child, isA<RobotCard>());

    exchange.nextQr = otherCode;
    final scan = find.byKey(const ValueKey('robot-code-scan'));
    await tester.ensureVisible(scan);
    await tester.pumpAndSettle();
    await tester.tap(scan);
    await settle(tester);
    expect(find.text(other.name), findsWidgets);
    expect((await battles(tester)).single.kind, BattleKind.qr);
    await disposeApp(tester, db);
  });

  testWidgets('typed in codes: wrong ones explained, a good one fights', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('versus-qr')));
    await settle(tester);
    final field = find.byKey(const ValueKey('robot-code-field'));
    final go = find.byKey(const ValueKey('robot-code-fight'));
    await tester.scrollUntilVisible(
      go,
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('robot-code-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(field, 'hallo');
    await tester.tap(go);
    await settle(tester);
    expect(find.text(S.robotCodeError(RobotCodeError.format)), findsOneWidget);
    // A code of the first test builds; sent with the keyboard (the message
    // above covers the button).
    await tester.enterText(field, 'BF1-AQEEUm9ibw');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await settle(tester);
    expect(find.text(S.robotCodeError(RobotCodeError.older)), findsOneWidget);
    expect(await battles(tester), isEmpty);

    // The whole shared message works too (eighth phone test).
    await tester.enterText(
      field,
      'Robo fordert dich in body.fit() heraus! Code einfügen:\n$otherCode',
    );
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await settle(tester);
    expect(find.text(other.name), findsWidgets);
    final saved = (await battles(tester)).single;
    expect(saved.kind, BattleKind.textCode);
    expect(saved.opponentCode, otherCode);
    await disposeApp(tester, db);
  });
}
