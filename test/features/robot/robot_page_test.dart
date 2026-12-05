import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/features/robot/robot_icon.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/seed.dart';

/// Tab "Roboter" (2.0.0, stage 1: the place in the navigation).
void main() {
  test('the pixel icon is a square raster of # and .', () {
    for (final pixels in [RobotIcon.filledPixels, RobotIcon.outlinePixels]) {
      expect(pixels, hasLength(12));
      for (final row in pixels) {
        expect(row, hasLength(12));
        expect(row, matches(RegExp(r'^[#.]+$')));
      }
      // Symmetric like the robot.
      for (final row in pixels) {
        expect(row.split('').reversed.join(), row);
      }
    }
  });

  testWidgets('second tab is the robot with its pixel icon', (tester) async {
    final db = await pumpApp(tester);
    final bar = find.byType(NavigationBar);
    final destinations = tester
        .widget<NavigationBar>(bar)
        .destinations
        .cast<NavigationDestination>();
    expect(destinations.elementAt(1).label, S.tabRobot);
    expect(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: bar, matching: find.text(S.tabRobot)));
    await settle(tester);
    expect(find.text(S.robotSoon), findsOneWidget);
    // Selected: the filled head in the bar.
    final icons = tester.widgetList<RobotIcon>(
      find.descendant(of: bar, matching: find.byType(RobotIcon)),
    );
    expect(icons.single.filled, isTrue);
    await disposeApp(tester, db);
  });
}
