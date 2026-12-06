import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/home_bridge.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
import 'package:gymlog/features/robot/home_widgets.dart';

import '../../helpers/fake_device.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';
import '../../helpers/test_db.dart';

/// The app waits for the robot (several database reads in a row).
Future<void> settleLong(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await settle(tester);
  }
}

/// The app and the home screen (2.0.0): messages with a robot code shared
/// to the app, widget taps, pictures for the widgets.
void main() {
  late AppDatabase db;
  final other = practiceBots[2];
  final otherCode = encodeRobot(other);

  setUp(() => db = newTestDatabase());

  Future<void> start(
    WidgetTester tester, {
    FakeHomeBridge? home,
    FakePngRenderer? renderer,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await pumpApp(tester, db: db, home: home, renderer: renderer);
    await settleLong(tester);
  }

  Future<List<RobotBattle>> battles(WidgetTester tester) =>
      dbWork(tester, () => db.select(db.robotBattles).get());

  testWidgets('a message shared to the app at its start fights the robot '
      'in it', (tester) async {
    final home = FakeHomeBridge(
      initial: SharedTextIntent(
        'Robo fordert dich heraus! Teile diese Nachricht …\n$otherCode',
      ),
    );
    await start(tester, home: home);
    expect(find.text(other.name), findsWidgets);
    final saved = (await battles(tester)).single;
    expect(saved.kind, BattleKind.textCode);
    expect(saved.opponentCode, otherCode);
    // Back from the battle: the fight page.
    await tester.tap(find.text(S.robotSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.robotDone));
    await settle(tester);
    expect(find.byKey(const ValueKey('fight-list')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('a message while the app runs; one without a code is '
      'explained', (tester) async {
    final home = FakeHomeBridge();
    await start(tester, home: home);
    home.send(const SharedTextIntent('Hallo, kommst du heute mit?'));
    await settle(tester);
    expect(find.text(S.robotSharedNoCode), findsOneWidget);
    expect(await battles(tester), isEmpty);

    home.send(SharedTextIntent(otherCode));
    await settleLong(tester);
    expect(find.text(other.name), findsWidgets);
    expect((await battles(tester)).single.kind, BattleKind.textCode);
    await disposeApp(tester, db);
  });

  testWidgets('a tap on a widget opens the robot tab', (tester) async {
    final home = FakeHomeBridge();
    await start(tester, home: home);
    expect(find.byKey(const ValueKey('robot-list')), findsNothing);
    home.send(const OpenRobotIntent());
    await settle(tester);
    expect(find.byKey(const ValueKey('robot-list')), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('widgets on the home screen get pictures at the start and when '
      'the app goes to the background; none without widgets', (tester) async {
    final renderer = FakePngRenderer();
    final home = FakeHomeBridge();
    await start(tester, home: home, renderer: renderer);
    expect(home.updates, isEmpty);
    expect(renderer.rendered, isEmpty);

    home.placed = {HomeWidgetSize.medium: const Size(200, 230)};
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await settleLong(tester);
    // All sizes (a new widget then has a picture), light and dark.
    expect(home.updates.single.keys, {
      for (final s in HomeWidgetSize.values)
        for (final b in ['light', 'dark']) '${s.name}_$b',
    });
    final views = renderer.rendered.map((r) => r.child).toList();
    expect(views, everyElement(isA<HomeWidgetView>()));
    final data = (views.first as HomeWidgetView).data;
    expect(data.robot.name, 'Robo');
    expect(data.next, isNull);
    expect(data.challenger, isNull);
    // The placed widget in the size the launcher reported, the others in
    // the usual size.
    expect(renderer.rendered.map((r) => r.size).toSet(), {
      homeWidgetCanvas(HomeWidgetSize.small),
      const Size(200, 230),
      homeWidgetCanvas(HomeWidgetSize.large),
    });
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    await disposeApp(tester, db);
  });
}
