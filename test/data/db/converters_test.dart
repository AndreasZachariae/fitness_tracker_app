import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/data/db/converters.dart';
import 'package:gymlog/domain/robot/actions.dart';

void main() {
  test('stored programs read removed actions (active jammer) as "wait"', () {
    const c = RobotProgramConverter();
    expect(c.fromSql('rocket_fist,jammer,-'), [
      RobotAction.rocketFist,
      null,
      null,
    ]);
    expect(c.toSql(const [RobotAction.winch, null]), 'winch,-');
  });
}
