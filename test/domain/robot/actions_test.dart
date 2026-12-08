import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/regions.dart';

void main() {
  Map<RobotRegion, int> strengths([Map<RobotRegion, int> s = const {}]) => {
    for (final r in RobotRegion.values) r: s[r] ?? 2,
  };

  test('one attack per region; upgrades and combat modules '
      '(fourteenth phone test)', () {
    for (final r in RobotRegion.values) {
      expect(RobotAction.values.where((a) => a.region == r), hasLength(1));
      expect(RobotAction.attackOf(r).region, r);
    }
    expect(RobotAction.values, hasLength(programLength));
    final codes = [for (final a in RobotAction.values) a.code];
    expect(codes.toSet(), hasLength(codes.length));
    for (final a in RobotAction.values) {
      expect(RobotAction.fromCode(a.code), a);
    }
    for (final m in RobotModule.values) {
      expect(RobotModule.fromCode(m.code), m);
      expect(m.cost, inInclusiveRange(1, 3));
      expect(m.isUpgrade, isNot(m.isCombat));
    }
    // Upgrades first (one bit each in robot codes): seven of them, the
    // repair drone among them; one extension (memory expansion).
    final passive = RobotModule.values.where((m) => m.passive).toList();
    expect(passive, hasLength(7));
    expect(passive, contains(RobotModule.repairDrone));
    expect(RobotModule.values.where((m) => m.isExtension), [
      RobotModule.moduleRack,
    ]);
    expect(passive.every((m) => m.index < 8), isTrue);
    // Every bought combat module has its combat module.
    for (final m in RobotModule.values.where((m) => m.isCombat)) {
      expect(AttackMod.of(m).module, m);
    }
    // Shield and overcharge 3 since 2.1.1 (before 2).
    expect(RobotModule.energyShield.cost, 3);
    expect(RobotModule.overcharge.cost, 3);
    expect(RobotModule.targetLock.cost, 1);
  });

  test('removed modules are dropped when read: their points come back', () {
    expect(
      RobotModule.fromCodes(const [
        'armor_plates',
        'memory_expansion',
        'lucky_strike',
        'repair_drone',
      ]),
      [RobotModule.armorPlates, RobotModule.repairDrone],
    );
    for (final c in AttackMod.removedCodes) {
      expect(AttackMod.values.any((m) => m.code == c), isFalse);
    }
    for (final c in RobotAction.removedCodes) {
      expect(RobotAction.values.any((a) => a.code == c), isFalse);
    }
  });

  test('every attack the same: damage = strength, 0 does nothing '
      '(thirteenth phone test)', () {
    for (final r in RobotRegion.values) {
      final a = RobotAction.attackOf(r);
      expect([for (var k = 0; k <= 3; k++) a.baseValue(k)], [0, 1, 2, 3]);
      expect(actionAlwaysHits(a, null), isFalse);
      expect(actionHeals(a, null), isFalse);
    }
  });

  test('combat modules: risk +1 −20 %, precise −1 +20 %, recuperation heals '
      'half, overcharge doubles, target lock always hits', () {
    final s = strengths({
      RobotRegion.legs: 3,
      RobotRegion.arms: 3,
      RobotRegion.chest: 1,
      RobotRegion.back: 3,
      RobotRegion.core: 0,
      RobotRegion.shoulders: 2,
    });
    const mods = {
      RobotRegion.legs: AttackMod.risk,
      RobotRegion.arms: AttackMod.recuperation,
      RobotRegion.chest: AttackMod.precise, // 1 − 1 = 0 (2.1.1)
      RobotRegion.back: AttackMod.overcharge,
      RobotRegion.core: AttackMod.risk, // strength 0 stays 0
      RobotRegion.shoulders: AttackMod.targetLock,
    };
    expect(
      programValues(
        [
          RobotAction.tornadoKick,
          RobotAction.rocketFist,
          RobotAction.hydraulicPress,
          RobotAction.winch,
          RobotAction.sixpackBattery,
          RobotAction.shoulderCannon,
        ],
        s,
        mods,
      ),
      [4, 2, 0, 6, 0, 2],
    );
    expect(AttackMod.risk.hitModifier, -20);
    expect(AttackMod.precise.hitModifier, 20);
    expect(AttackMod.overcharge.hitModifier, -10);
    expect(actionHeals(RobotAction.rocketFist, AttackMod.recuperation), isTrue);
    expect(
      actionAlwaysHits(RobotAction.rocketFist, AttackMod.recuperation),
      isTrue,
    );
    expect(
      actionAlwaysHits(RobotAction.rocketFist, AttackMod.targetLock),
      isTrue,
    );
    expect(actionHeals(RobotAction.rocketFist, null), isFalse);
    // Four free from the start, five in the shop.
    expect(AttackMod.owned(const []), hasLength(4));
    expect(
      AttackMod.owned(const [RobotModule.sparks, RobotModule.energyShield]),
      containsAll([AttackMod.sparks, AttackMod.energyShield]),
    );
    for (final m in AttackMod.values) {
      expect(AttackMod.fromCode(m.code), m);
      expect(m.module?.isCombat ?? true, isTrue);
    }
  });

  test('combat modules made valid: each once, only owned ones', () {
    final program = defaultProgram(strengths());
    final mods = normalizeMods(
      {
        RobotRegion.legs: AttackMod.risk,
        RobotRegion.arms: AttackMod.risk,
        RobotRegion.chest: AttackMod.sparks,
        RobotRegion.back: AttackMod.targetLock,
      },
      program,
      unlocked: const [RobotModule.targetLock],
    );
    expect(mods[RobotRegion.legs], AttackMod.risk);
    expect(mods.containsKey(RobotRegion.arms), isFalse, reason: 'twice');
    expect(mods.containsKey(RobotRegion.chest), isFalse, reason: 'not bought');
    expect(mods[RobotRegion.back], AttackMod.targetLock);
  });

  test('default program: every region once, the strongest first', () {
    final program = defaultProgram(
      strengths({
        RobotRegion.legs: 3,
        RobotRegion.arms: 3,
        RobotRegion.chest: 1,
        RobotRegion.core: 3,
      }),
    );
    // All attacks alike: legs, arms 3; back, shoulders 2 (by body order);
    // chest 1.
    expect(program, [
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.winch,
      RobotAction.shoulderCannon,
      RobotAction.hydraulicPress,
    ]);
    expect(isValidProgram(program), isTrue);
  });

  test('a valid program: the six attacks, every region once', () {
    final base = defaultProgram(strengths());
    expect(isValidProgram(base), isTrue);
    expect(isValidProgram(base.reversed.toList()), isTrue);
    expect(isValidProgram(base.take(5).toList()), isFalse);
    expect(
      isValidProgram([...base.take(5), base.first]),
      isFalse,
      reason: 'a region twice',
    );
    expect(isValidProgram([...base.take(5), null]), isFalse);
  });

  test('old programs become valid: order kept, repeats and former modules '
      'gone (fourteenth phone test)', () {
    final s = strengths({RobotRegion.legs: 3, RobotRegion.arms: 3});
    // Former modules are read as empty places (see removedCodes).
    final program = normalizeProgram(const [
      RobotAction.tornadoKick,
      null,
      null,
      RobotAction.tornadoKick,
      null,
      RobotAction.rocketFist,
      null,
    ], s);
    expect(program, [
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.hydraulicPress,
      RobotAction.winch,
      RobotAction.shoulderCannon,
    ]);
    expect(isValidProgram(program), isTrue);
    expect(normalizeProgram(null, s), defaultProgram(s));
  });
}
