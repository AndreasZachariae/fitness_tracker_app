/// The robot code (2.0.0, docs/ROBOTER.md §5.1): a robot as a short text
/// "BF1-…" for the battle log, text sharing, QR codes and NFC. Only the
/// robot's values – no training data. Pure Dart.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../models/robot_state.dart';
import 'actions.dart';
import 'battle.dart' show battleRulesVersion;
import 'paint_jobs.dart';
import 'regions.dart';
import 'snapshot.dart';
import 'stats.dart';

const robotCodePrefix = 'BF9-';
const robotCodeFormat = 9;

/// Codes of 2.0.0 test builds (BF1: tempo instead of cardio, BF2: battery
/// without quarters, BF3: 10 base hit points, names up to 12, BF4: strength
/// up to 4, active jammer, BF5: memory expansion in a slot, BF6: programs
/// of 5–7 actions with repeats and overheating, BF7: six actions without
/// combat modules, BF8: hotswapped active modules): no longer readable.
const _oldPrefixes = [
  'BF1-',
  'BF2-',
  'BF3-',
  'BF4-',
  'BF5-',
  'BF6-',
  'BF7-',
  'BF8-',
];

enum RobotCodeError {
  /// Not a robot code at all (prefix, base64, length).
  format,

  /// Damaged in transit.
  checksum,

  /// Written by a newer app version.
  newer,

  /// Written by an older app version.
  older,

  /// Values a robot cannot have.
  invalid,
}

final class RobotCodeException implements Exception {
  const RobotCodeException(this.error);

  final RobotCodeError error;

  @override
  String toString() => 'RobotCodeException(${error.name})';
}

/// Result of reading a code: the robot and the rules version it was made
/// with.
typedef DecodedRobot = ({RobotSnapshot robot, int rulesVersion});

String encodeRobot(RobotSnapshot r) {
  final name = utf8.encode(r.name);
  final bytes = BytesBuilder()
    ..addByte(robotCodeFormat)
    ..addByte(battleRulesVersion)
    ..addByte(name.length)
    ..add(name)
    ..addByte(r.paint.index);
  // Stages − 1 (2 bits) and strengths 0–3 (2 bits) of the six regions.
  var packed = 0;
  for (final region in RobotRegion.values) {
    packed = (packed << 2) | (r.stages[region]! - 1);
  }
  for (final region in RobotRegion.values) {
    packed = (packed << 2) | r.strengths[region]!;
  }
  bytes
    ..addByte((packed >> 16) & 0xFF)
    ..addByte((packed >> 8) & 0xFF)
    ..addByte(packed & 0xFF);
  for (final region in RobotRegion.values) {
    bytes.addByte(r.percents[region]!);
  }
  var passives = 0;
  for (final m in r.passives) {
    passives |= 1 << m.index;
  }
  bytes
    ..addByte(r.hitPoints)
    ..addByte((r.precision * 2).round())
    ..addByte(r.cardioMinutes.clamp(0, initiativeFullMinutes))
    ..addByte((r.luck * 2).round())
    ..addByte(r.battery.index * (batteryQuarters + 1) + r.batteryLevel)
    ..addByte(passives)
    ..addByte(r.program.length);
  for (final a in r.program) {
    bytes.addByte(a == null ? 0 : a.index + 1);
  }
  // Combat modules of the six regions, 4 bits each (0: none).
  var mods = 0;
  for (final region in RobotRegion.values) {
    final m = r.mods[region];
    mods = (mods << 4) | (m == null ? 0 : m.index + 1);
  }
  bytes
    ..addByte((mods >> 16) & 0xFF)
    ..addByte((mods >> 8) & 0xFF)
    ..addByte(mods & 0xFF);
  final body = bytes.toBytes();
  final crc = crc16(body);
  final all = Uint8List(body.length + 2)
    ..setAll(0, body)
    ..[body.length] = crc >> 8
    ..[body.length + 1] = crc & 0xFF;
  return robotCodePrefix + base64Url.encode(all).replaceAll('=', '');
}

/// Reads a robot code; throws [RobotCodeException] for anything that is not
/// a valid robot (forged codes stay within the legal values).
DecodedRobot decodeRobot(String code) {
  final text = code.trim();
  if (_oldPrefixes.any(text.startsWith)) {
    throw const RobotCodeException(RobotCodeError.older);
  }
  if (!text.startsWith(robotCodePrefix)) {
    throw const RobotCodeException(RobotCodeError.format);
  }
  final Uint8List all;
  try {
    all = base64Url.decode(
      base64.normalize(text.substring(robotCodePrefix.length)),
    );
  } on FormatException {
    throw const RobotCodeException(RobotCodeError.format);
  }
  if (all.length < 3) throw const RobotCodeException(RobotCodeError.format);
  final body = Uint8List.sublistView(all, 0, all.length - 2);
  final crc = (all[all.length - 2] << 8) | all[all.length - 1];
  if (crc16(body) != crc) {
    throw const RobotCodeException(RobotCodeError.checksum);
  }
  var i = 0;
  int next() {
    if (i >= body.length) throw const RobotCodeException(RobotCodeError.format);
    return body[i++];
  }

  Never invalid() => throw const RobotCodeException(RobotCodeError.invalid);
  int ranged(int value, int min, int max) =>
      value < min || value > max ? invalid() : value;

  final format = next();
  if (format > robotCodeFormat) {
    throw const RobotCodeException(RobotCodeError.newer);
  }
  if (format < 1) invalid();
  final rules = next();
  final nameLength = next();
  final nameBytes = [for (var k = 0; k < nameLength; k++) next()];
  final String name;
  try {
    name = utf8.decode(nameBytes);
  } on FormatException {
    invalid();
  }
  if (name.trim().isEmpty || name.length > RobotState.maxNameLength) {
    invalid();
  }
  final paint = ranged(next(), 0, PaintJob.values.length - 1);
  final packed = (next() << 16) | (next() << 8) | next();
  final stages = <RobotRegion, int>{};
  final strengths = <RobotRegion, int>{};
  for (final (k, region) in RobotRegion.values.indexed) {
    final n = RobotRegion.values.length;
    final stage = ((packed >> (2 * (2 * n - 1 - k))) & 3) + 1;
    final strength = (packed >> (2 * (n - 1 - k))) & 3;
    stages[region] = ranged(stage, 1, 3);
    strengths[region] = ranged(strength, 0, maxStrength);
  }
  final percents = {
    for (final region in RobotRegion.values) region: ranged(next(), 0, 100),
  };
  final hitPoints = ranged(next(), minCodeHitPoints, maxCodeHitPoints);
  final precision = ranged(next(), 60, 190) / 2;
  final cardio = ranged(next(), 0, initiativeFullMinutes);
  final luck =
      ranged(next(), (luckBase * 2).round(), (luckMax * 2).round()) / 2;
  final batteryByte = ranged(
    next(),
    0,
    Battery.values.length * (batteryQuarters + 1) - 1,
  );
  final battery = Battery.values[batteryByte ~/ (batteryQuarters + 1)];
  final batteryLevel = batteryByte % (batteryQuarters + 1);
  // Upgrades are the first modules of the catalog: one bit each.
  final passiveBits = next();
  final passives = <RobotModule>[
    for (final m in RobotModule.values)
      if (m.index < 8 && passiveBits & (1 << m.index) != 0) m,
  ];
  if (passives.length > passiveSlotsExpanded ||
      passives.any((m) => !m.passive)) {
    invalid();
  }
  final length = next();
  if (length != programLength) invalid();
  final program = <RobotAction?>[
    for (var k = 0; k < length; k++)
      RobotAction.values[ranged(next(), 1, RobotAction.values.length) - 1],
  ];
  // The six attacks, every region once (fourteenth phone test).
  if (!isValidProgram(program)) invalid();
  // Combat modules: only on attacks in the program, each once.
  final packedMods = (next() << 16) | (next() << 8) | next();
  final mods = <RobotRegion, AttackMod>{};
  for (final (k, region) in RobotRegion.values.indexed) {
    final n = RobotRegion.values.length;
    final value = (packedMods >> (4 * (n - 1 - k))) & 0xF;
    if (value == 0) continue;
    mods[region] =
        AttackMod.values[ranged(value, 1, AttackMod.values.length) - 1];
  }
  if (normalizeMods(mods, program).length != mods.length) invalid();
  if (i != body.length) invalid();
  return (
    robot: RobotSnapshot(
      name: name,
      paint: PaintJob.values[paint],
      stages: stages,
      strengths: strengths,
      percents: percents,
      hitPoints: hitPoints,
      precision: precision,
      cardioMinutes: cardio,
      luck: luck,
      battery: battery,
      batteryLevel: batteryLevel,
      passives: passives,
      program: program,
      mods: mods,
    ),
    rulesVersion: rules,
  );
}

/// Hit points a robot can have: on an empty battery … with the extra
/// battery.
const minCodeHitPoints =
    baseHitPoints - (batteryQuarters - freeQuarters) * drainHitPointPenalty;
const maxCodeHitPoints =
    baseHitPoints + maxEnduranceBonus + extraBatteryHitPoints;

/// CRC-16/CCITT-FALSE.
int crc16(List<int> bytes) {
  var crc = 0xFFFF;
  for (final b in bytes) {
    crc ^= b << 8;
    for (var k = 0; k < 8; k++) {
      crc = (crc & 0x8000) != 0
          ? ((crc << 1) ^ 0x1021) & 0xFFFF
          : (crc << 1) & 0xFFFF;
    }
  }
  return crc;
}
