import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
import 'package:gymlog/domain/robot/robot_share.dart';

void main() {
  test('a robot code is found in pasted text', () {
    final code = encodeRobot(practiceBots.first);
    expect(findRobotCode(' $code\n'), code);
    expect(findRobotCode('Robo fordert dich heraus!\nCode: $code'), code);
    expect(findRobotCode('nur Text'), isNull);
    // Older codes are found too (the app then explains them).
    expect(findRobotCode('alt: BF1-AQEEUm9ibw'), 'BF1-AQEEUm9ibw');
  });
}
