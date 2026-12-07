import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/regions.dart';

void main() {
  Map<RobotRegion, int> strengths([Map<RobotRegion, int> s = const {}]) => {
    for (final r in RobotRegion.values) r: s[r] ?? 2,
  };

  test('one attack per region, one action per active module', () {
    for (final r in RobotRegion.values) {
      expect(RobotAction.values.where((a) => a.region == r), hasLength(1));
      expect(RobotAction.attackOf(r).region, r);
    }
    for (final m in RobotModule.values) {
      expect(
        RobotAction.values.where((a) => a.module == m),
        // The module rack is neither a slot nor an action.
        hasLength(m.isActive ? 1 : 0),
      );
    }
    final codes = [for (final a in RobotAction.values) a.code];
    expect(codes.toSet(), hasLength(codes.length));
    for (final a in RobotAction.values) {
      expect(RobotAction.fromCode(a.code), a);
      expect(a.isAttack, a.region != null);
    }
    for (final m in RobotModule.values) {
      expect(RobotModule.fromCode(m.code), m);
      expect(m.cost, inInclusiveRange(1, 3));
    }
    // Passive first (one bit each in robot codes): six of them; two
    // extensions (module rack, hotswap).
    final passive = RobotModule.values.where((m) => m.passive).toList();
    expect(passive, hasLength(6));
    expect(RobotModule.values.where((m) => m.isExtension), hasLength(2));
    expect(RobotModule.values.where((m) => m.isCombat), hasLength(3));
    expect(passive.every((m) => m.index < 8), isTrue);
    expect(RobotModule.jammer.passive, isTrue);
  });

  test('every attack the same: damage = strength, 0 does nothing '
      '(thirteenth phone test)', () {
    for (final r in RobotRegion.values) {
      final a = RobotAction.attackOf(r);
      expect([for (var k = 0; k <= 3; k++) a.baseValue(k)], [0, 1, 2, 3]);
      expect(a.alwaysHits, isFalse);
      expect(a.heals, isFalse);
    }
    expect(RobotAction.repairDrone.baseValue(1), 2);
    expect(RobotAction.energyShield.baseValue(3), isNull);
    expect(RobotAction.targetLock.alwaysHits, isTrue);
  });

  test('combat modules: risk +1 −20 %, precise −1 +20 %, recuperation heals '
      'half and always works', () {
    final s = strengths({
      RobotRegion.legs: 3,
      RobotRegion.arms: 3,
      RobotRegion.chest: 1,
      RobotRegion.back: 3,
      RobotRegion.core: 0,
    });
    const mods = {
      RobotRegion.legs: AttackMod.risk,
      RobotRegion.arms: AttackMod.recuperation,
      RobotRegion.chest: AttackMod.precise, // never below 1
      RobotRegion.back: AttackMod.precise,
      RobotRegion.core: AttackMod.risk, // strength 0 stays 0
    };
    expect(
      programValues(
        [
          RobotAction.tornadoKick,
          RobotAction.rocketFist,
          RobotAction.hydraulicPress,
          RobotAction.winch,
          RobotAction.sixpackBattery,
          RobotAction.targetLock,
        ],
        s,
        mods,
      ),
      [4, 2, 1, 2, 0, null],
    );
    expect(AttackMod.risk.hitModifier, -20);
    expect(AttackMod.precise.hitModifier, 20);
    expect(actionHeals(RobotAction.rocketFist, AttackMod.recuperation), isTrue);
    expect(
      actionAlwaysHits(RobotAction.rocketFist, AttackMod.recuperation),
      isTrue,
    );
    expect(actionHeals(RobotAction.rocketFist, null), isFalse);
    // Six free from the start, three in the shop.
    expect(AttackMod.owned(const []), hasLength(6));
    expect(
      AttackMod.owned(const [RobotModule.sparks]),
      contains(AttackMod.sparks),
    );
    for (final m in AttackMod.values) {
      expect(AttackMod.fromCode(m.code), m);
      expect(m.module?.isCombat ?? true, isTrue);
    }
  });

  test('combat modules made valid: only attacks in the program, each once, '
      'only owned ones', () {
    final program = defaultProgram(strengths());
    final swapped = [...program]..[5] = RobotAction.repairDrone;
    final lost = program[5].region!;
    final mods = normalizeMods(
      {
        RobotRegion.legs: AttackMod.risk,
        RobotRegion.arms: AttackMod.risk,
        lost: AttackMod.pull,
        RobotRegion.chest: AttackMod.sparks,
      },
      swapped,
      unlocked: const [],
    );
    expect(mods[RobotRegion.legs], AttackMod.risk);
    expect(mods.containsKey(RobotRegion.arms), isFalse, reason: 'twice');
    expect(mods.containsKey(lost), isFalse, reason: 'hotswapped away');
    expect(mods.containsKey(RobotRegion.chest), isFalse, reason: 'not bought');
  });

  test('values without overheating (eleventh phone test)', () {
    final s = strengths({
      RobotRegion.legs: 3,
      RobotRegion.arms: 3,
      RobotRegion.chest: 2,
      RobotRegion.back: 1,
      RobotRegion.core: 0,
    });
    expect(
      programValues([
        RobotAction.tornadoKick,
        RobotAction.rocketFist,
        RobotAction.hydraulicPress,
        RobotAction.winch,
        RobotAction.sixpackBattery,
        RobotAction.targetLock,
      ], s),
      [3, 3, 2, 1, 0, null],
    );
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
    // All attacks alike: legs, arms 4; back, shoulders 3 (by body order);
    // chest 2.
    expect(program, [
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.winch,
      RobotAction.shoulderCannon,
      RobotAction.hydraulicPress,
    ]);
    expect(isValidProgram(program, baseHotswaps), isTrue);
  });

  test('a valid program: six places, every region once, few modules', () {
    final base = defaultProgram(strengths());
    expect(isValidProgram(base, 0), isTrue);
    expect(isValidProgram(base.take(5).toList(), 1), isFalse);
    expect(
      isValidProgram([...base.take(5), base.first], 1),
      isFalse,
      reason: 'a region twice',
    );
    final swapped = [...base]..[5] = RobotAction.repairDrone;
    expect(isValidProgram(swapped, 1), isTrue);
    expect(isValidProgram(swapped, 0), isFalse);
    final two = [...swapped]..[4] = RobotAction.repairDrone;
    expect(isValidProgram(two, 3), isFalse, reason: 'a module twice');
    expect(hotswapsFor(const []), 1);
    expect(
      hotswapsFor(const [
        RobotModule.hotswap,
        RobotModule.hotswap,
        RobotModule.hotswap,
      ]),
      maxHotswaps,
    );
  });

  test('old programs become valid: order kept, repeats and surplus gone', () {
    final s = strengths({RobotRegion.legs: 3, RobotRegion.arms: 3});
    final program = normalizeProgram(
      const [
        RobotAction.tornadoKick,
        RobotAction.repairDrone,
        null,
        RobotAction.tornadoKick,
        RobotAction.energyShield,
        RobotAction.rocketFist,
        RobotAction.overcharge,
      ],
      s,
      unlocked: const [
        RobotModule.repairDrone,
        RobotModule.energyShield,
        RobotModule.hotswap,
      ],
    );
    // Two hotswaps: drone and shield stay, the overcharge does not.
    expect(program, [
      RobotAction.tornadoKick,
      RobotAction.repairDrone,
      RobotAction.energyShield,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.hydraulicPress,
    ]);
    expect(isValidProgram(program, 2), isTrue);
    // Locked modules never; no program at all gives the default.
    expect(
      normalizeProgram(const [RobotAction.overcharge], s, unlocked: const []),
      isNot(contains(RobotAction.overcharge)),
    );
    expect(normalizeProgram(null, s, unlocked: const []), defaultProgram(s));
  });
}
