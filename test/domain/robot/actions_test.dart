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
    expect(passive.every((m) => m.index < 8), isTrue);
    expect(RobotModule.jammer.passive, isTrue);
  });

  test('base values from the strength', () {
    // Every attack: stage + 1; Tornado +1 more, Seilwinde −1.
    expect(RobotAction.tornadoKick.baseValue(3), 5);
    expect(RobotAction.rocketFist.baseValue(1), 2);
    expect(RobotAction.rocketFist.baseValue(3), 4);
    expect(RobotAction.winch.baseValue(1), 1);
    expect(RobotAction.winch.baseValue(3), 3);
    expect(RobotAction.sixpackBattery.baseValue(3), 3);
    expect(RobotAction.repairDrone.baseValue(1), 3);
    expect(RobotAction.energyShield.baseValue(3), isNull);
    // An untrained region (strength 0) does nothing (eleventh phone test).
    expect(RobotAction.tornadoKick.baseValue(0), 0);
    expect(RobotAction.winch.baseValue(0), 0);
    expect(RobotAction.sixpackBattery.baseValue(0), 0);
    expect(RobotAction.tornadoKick.hitModifier, -15);
    expect(RobotAction.rocketFist.hitModifier, 10);
    expect(RobotAction.sixpackBattery.alwaysHits, isTrue);
    expect(RobotAction.targetLock.alwaysHits, isTrue);
    expect(RobotAction.tornadoKick.alwaysHits, isFalse);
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
      [5, 4, 3, 1, 0, null],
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
    expect(program, [
      RobotAction.tornadoKick,
      RobotAction.rocketFist,
      RobotAction.sixpackBattery,
      RobotAction.shoulderCannon,
      RobotAction.hydraulicPress,
      RobotAction.winch,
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
