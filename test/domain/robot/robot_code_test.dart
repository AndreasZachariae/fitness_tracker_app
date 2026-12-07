import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/battle.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/robot_code.dart';
import 'package:gymlog/domain/robot/snapshot.dart';
import 'package:gymlog/domain/robot/stats.dart';

void main() {
  test('every practice robot survives the round trip', () {
    for (final bot in practiceBots) {
      final code = encodeRobot(bot);
      expect(code, startsWith('BF9-'));
      expect(code.length, lessThan(80), reason: 'short for QR and NFC');
      final decoded = decodeRobot(code);
      expect(decoded.robot, bot, reason: bot.name);
      expect(decoded.rulesVersion, battleRulesVersion);
      // Spaces around a pasted code do not matter.
      expect(decodeRobot('  $code\n').robot, bot);
    }
  });

  test('umlauts and 20 characters in the name; combat modules from the shop '
      'and an untrained region', () {
    final bot = practiceBots[3];
    final r = RobotSnapshot(
      name: 'Blechbüchsen-Armee 2',
      paint: bot.paint,
      stages: bot.stages,
      strengths: {...bot.strengths, RobotRegion.core: 0},
      percents: {...bot.percents, RobotRegion.core: 0},
      hitPoints: 9,
      precision: 57,
      cardioMinutes: 30,
      luck: 15,
      battery: Battery.draining,
      batteryLevel: 2,
      passives: const [RobotModule.extraBattery, RobotModule.repairDrone],
      program: const [
        RobotAction.winch,
        RobotAction.tornadoKick,
        RobotAction.hydraulicPress,
        RobotAction.rocketFist,
        RobotAction.shoulderCannon,
        RobotAction.sixpackBattery,
      ],
      mods: const {
        RobotRegion.legs: AttackMod.overcharge,
        RobotRegion.arms: AttackMod.recuperation,
        RobotRegion.back: AttackMod.targetLock,
        RobotRegion.chest: AttackMod.sparks,
        RobotRegion.core: AttackMod.energyShield,
      },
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
    expect(errorOf('BF9-%%%'), RobotCodeError.format);
    // Codes of earlier test builds (tempo; battery without quarters).
    expect(errorOf('BF1-AQEEUm9ibw'), RobotCodeError.older);
    expect(errorOf('BF2-AgIEUm9ibw'), RobotCodeError.older);
    expect(errorOf('BF3-AwMEUm9ibw'), RobotCodeError.older);
    expect(errorOf('BF4-BAQEUm9ibw'), RobotCodeError.older);
    expect(errorOf('BF5-BQUEUm9ibw'), RobotCodeError.older);
    // 5–7 actions with repeats (before the eleventh phone test).
    expect(errorOf('BF6-BgYEUm9ibw'), RobotCodeError.older);
    // Six actions without combat modules (before the twelfth phone test).
    expect(errorOf('BF7-BwcEUm9ibw'), RobotCodeError.older);
    // Hotswapped modules (before the fourteenth phone test).
    expect(errorOf('BF8-CAgEUm9ibw'), RobotCodeError.older);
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
    // Five upgrades: more than two memory expansions allow.
    expect(errorOf(forge((b) => b[hp + 5] = 0x1F)), RobotCodeError.invalid);
    // The memory expansion is no upgrade for a slot.
    expect(errorOf(forge((b) => b[hp + 5] = 0x81)), RobotCodeError.invalid);
    // Four are fine (two memory expansions bought).
    expect(
      decodeRobot(forge((b) => b[hp + 5] = 0x0F)).robot.passives,
      hasLength(4),
    );
    // Stage 4 does not exist (1–3).
    expect(
      errorOf(forge((b) => b[nameEnd + 1] = 0xFF)),
      RobotCodeError.invalid,
    );
    // Always six actions (eleventh phone test) …
    expect(errorOf(forge((b) => b[hp + 6] = 5)), RobotCodeError.invalid);
    expect(errorOf(forge((b) => b[hp + 7] = 99)), RobotCodeError.invalid);
    // … no waiting, no region twice, no former module.
    expect(errorOf(forge((b) => b[hp + 7] = 0)), RobotCodeError.invalid);
    expect(
      errorOf(forge((b) => b[hp + 8] = b[hp + 7])),
      RobotCodeError.invalid,
    );
    // A combat module twice, or one on an attack that is not there.
    final mods = hp + 7 + 6;
    expect(errorOf(forge((b) => b[mods] = 0x11)), RobotCodeError.invalid);
    expect(errorOf(forge((b) => b[mods] = 0xF0)), RobotCodeError.invalid);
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
