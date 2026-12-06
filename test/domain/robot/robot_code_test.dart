import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/battle.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
import 'package:gymlog/domain/robot/snapshot.dart';
import 'package:gymlog/domain/robot/stats.dart';

void main() {
  test('every practice robot survives the round trip', () {
    for (final bot in practiceBots) {
      final code = encodeRobot(bot);
      expect(code, startsWith('BF4-'));
      expect(code.length, lessThan(80), reason: 'short for QR and NFC');
      final decoded = decodeRobot(code);
      expect(decoded.robot, bot, reason: bot.name);
      expect(decoded.rulesVersion, battleRulesVersion);
      // Spaces around a pasted code do not matter.
      expect(decodeRobot('  $code\n').robot, bot);
    }
  });

  test('umlauts and 20 characters in the name; six actions with the memory '
      'expansion', () {
    final bot = practiceBots[3];
    final r = RobotSnapshot(
      name: 'Blechbüchsen-Armee 2',
      paint: bot.paint,
      stages: bot.stages,
      strengths: bot.strengths,
      percents: bot.percents,
      hitPoints: 9,
      precision: 57,
      cardioMinutes: 30,
      luck: 15,
      battery: Battery.draining,
      batteryLevel: 2,
      passives: const [RobotModule.memoryExpansion, RobotModule.extraBattery],
      program: const [
        RobotAction.targetLock,
        null,
        RobotAction.jammer,
        RobotAction.rocketFist,
        RobotAction.energyShield,
        RobotAction.sixpackBattery,
      ],
    );
    expect(decodeRobot(encodeRobot(r)).robot, r);
  });

  RobotCodeError errorOf(String code) {
    try {
      decodeRobot(code);
    } on RobotCodeException catch (e) {
      return e.error;
    }
    fail('accepted $code');
  }

  /// Changes the bytes of a valid code and fixes its checksum.
  String forge(void Function(List<int> body) change) {
    final code = encodeRobot(practiceBots.first);
    final bytes = base64Url.decode(
      base64.normalize(code.substring(robotCodePrefix.length)),
    );
    final body = bytes.sublist(0, bytes.length - 2);
    change(body);
    final crc = crc16(body);
    return '$robotCodePrefix'
        '${base64Url.encode([...body, crc >> 8, crc & 0xFF]).replaceAll('=', '')}';
  }

  test('broken, foreign, newer and impossible codes are refused', () {
    final code = encodeRobot(practiceBots.first);
    expect(errorOf('hallo'), RobotCodeError.format);
    expect(errorOf('BF4-%%%'), RobotCodeError.format);
    // Codes of earlier test builds (tempo; battery without quarters).
    expect(errorOf('BF1-AQEEUm9ibw'), RobotCodeError.older);
    expect(errorOf('BF2-AgIEUm9ibw'), RobotCodeError.older);
    expect(errorOf('BF3-AwMEUm9ibw'), RobotCodeError.older);
    // One character changed in transit.
    final last = code[code.length - 3] == 'A' ? 'B' : 'A';
    expect(
      errorOf(code.replaceRange(code.length - 3, code.length - 2, last)),
      RobotCodeError.checksum,
    );
    expect(
      errorOf(forge((b) => b[0] = robotCodeFormat + 1)),
      RobotCodeError.newer,
    );
    // Byte layout: 0 format, 1 rules, 2 name length, name, paint …
    final nameEnd = 3 + practiceBots.first.name.length;
    final hp = nameEnd + 1 + 3 + 6;
    expect(errorOf(forge((b) => b[hp] = 99)), RobotCodeError.invalid);
    expect(errorOf(forge((b) => b[hp + 1] = 200)), RobotCodeError.invalid);
    // More cardio minutes than count.
    expect(errorOf(forge((b) => b[hp + 2] = 61)), RobotCodeError.invalid);
    // A battery byte beyond phase and quarters.
    expect(errorOf(forge((b) => b[hp + 4] = 30)), RobotCodeError.invalid);
    // Three passive modules.
    expect(errorOf(forge((b) => b[hp + 5] = 0x07)), RobotCodeError.invalid);
    // An active module in a passive slot.
    expect(
      errorOf(forge((b) => b[hp + 5] = 1 << RobotModule.energyShield.index)),
      RobotCodeError.invalid,
    );
    // Six actions without the memory expansion.
    expect(errorOf(forge((b) => b[hp + 6] = 6)), RobotCodeError.invalid);
    expect(errorOf(forge((b) => b[hp + 7] = 99)), RobotCodeError.invalid);
  });

  test('practice robots unlock one after the other', () {
    expect(unlockedPracticeBots({}), 1);
    expect(unlockedPracticeBots({'Rostlaube'}), 2);
    expect(unlockedPracticeBots({'Kurbelwelle'}), 1);
    expect(
      unlockedPracticeBots({for (final b in practiceBots) b.name}),
      practiceBots.length,
    );
  });
}
