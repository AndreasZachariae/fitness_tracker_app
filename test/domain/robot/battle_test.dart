import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/battle.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/domain/robot/prng.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/domain/robot/snapshot.dart';
import 'package:gymlog/domain/robot/stats.dart';

Map<RobotRegion, int> _all(int v) => {for (final r in RobotRegion.values) r: v};

RobotSnapshot bot({
  String name = 'A',
  List<RobotAction?> program = const [null, null, null, null, null],
  int hp = 10,
  double precision = 95,
  double luck = 0,
  int strength = 3,
  int cardio = 0,
  List<RobotModule> passives = const [],
}) => RobotSnapshot(
  name: name,
  paint: PaintJob.steel,
  stages: _all(1),
  strengths: _all(strength),
  percents: _all(16),
  hitPoints: hp,
  precision: precision,
  cardioMinutes: cardio,
  luck: luck,
  battery: Battery.charged,
  batteryLevel: 4,
  passives: passives,
  program: program,
);

void main() {
  group('random numbers', () {
    test('mulberry32 and FNV-1a give the reference values', () {
      final r = BattleRandom(42);
      expect(
        [for (var i = 0; i < 5; i++) r.nextUint32()],
        [2581720956, 1925393290, 3661312704, 2876485805, 750819978],
      );
      expect(fnv1a(''), 2166136261);
      expect(fnv1a('a'), 3826002220);
    });

    test('the seed does not depend on the order of the codes', () {
      final a = battleSeed('BF1-abc', 'BF1-xyz', '2026-12-05');
      expect(battleSeed('BF1-xyz', 'BF1-abc', '2026-12-05'), a);
      expect(battleSeed('BF1-abc', 'BF1-xyz', '2026-12-06'), isNot(a));
      expect(
        battleSeed('BF1-abc', 'BF1-xyz', '2026-12-05', attempt: 1),
        isNot(a),
      );
      expect(isFirstFighter('BF1-abc', 'BF1-xyz'), isTrue);
      expect(isFirstFighter('BF1-xyz', 'BF1-abc'), isFalse);
    });
  });

  test('the same seed gives the same battle', () {
    final a = bot(
      program: const [
        RobotAction.tornadoKick,
        RobotAction.rocketFist,
        RobotAction.hydraulicPress,
        RobotAction.winch,
        RobotAction.shoulderCannon,
      ],
      precision: 75,
      luck: 10,
    );
    final b = bot(name: 'B', program: a.program, precision: 75, luck: 10);
    for (final seed in [1, 2, 3, 99999]) {
      final x = simulateBattle(a, b, seed);
      final y = simulateBattle(a, b, seed);
      expect(
        [
          for (final e in x.events)
            (e.actor, e.hit, e.damage, e.hitPoints.join(',')),
        ],
        [
          for (final e in y.events)
            (e.actor, e.hit, e.damage, e.hitPoints.join(',')),
        ],
      );
      expect(x.winner, y.winner);
    }
  });

  test('turns alternate; a sixth action comes last', () {
    final a = bot(
      program: const [null, null, null, null, null, null],
      passives: const [RobotModule.memoryExpansion],
    );
    final b = bot(name: 'B');
    final r = simulateBattle(a, b, 7);
    expect(r.events, hasLength(11));
    final starter = r.first;
    for (var i = 0; i < 10; i++) {
      expect(r.events[i].actor, i.isEven ? starter : 1 - starter);
    }
    expect(r.events.last.actor, 0);
    expect(r.events.last.slot, 5);
    // Nobody hurt: a draw.
    expect(r.winner, isNull);
    expect(r.knockout, isFalse);
  });

  test('start chance follows cardio and turbo fan, 30–70 %', () {
    int starts(RobotSnapshot a, RobotSnapshot b) =>
        [for (var s = 0; s < 2000; s++) simulateBattle(a, b, s).first]
            .where((f) => f == 0)
            .length;
    final even = starts(bot(), bot(name: 'B'));
    expect(even / 2000, closeTo(0.5, 0.04));
    final fast = starts(
      bot(cardio: 60, passives: const [RobotModule.turboFan]),
      bot(name: 'B'),
    );
    expect(fast / 2000, closeTo(0.7, 0.04)); // 50 + 20 + 10, capped
    // 30 minutes of cardio: +10 %.
    final cardio = starts(bot(cardio: 30), bot(name: 'B'));
    expect(cardio / 2000, closeTo(0.6, 0.04));
  });

  test('damage: value of the action, armour, critical and overcharge', () {
    // Always hit (95 % + rocket fist +10 % → capped 95 %, so use a lock).
    final a = bot(
      program: const [
        RobotAction.targetLock,
        RobotAction.rocketFist,
        RobotAction.overcharge,
        RobotAction.targetLock,
        RobotAction.shoulderCannon,
      ],
      hp: 15,
    );
    final b = bot(name: 'B', hp: 15, passives: const [RobotModule.armorPlates]);
    final r = simulateBattle(a, b, 3);
    final mine = r.events.where((e) => e.actor == 0).toList();
    expect(mine[1].damage, 3); // rocket fist 3 + 1 − armour 1
    expect(mine[2].selfDamage, 1);
    // Overcharged cannon: (3 + 1) × 2, ignores armour.
    expect(mine[4].damage, 8);
  });

  test('an attack overheated to 0 does nothing, armour leaves 1 otherwise', () {
    final a = bot(
      strength: 1,
      program: const [
        RobotAction.rocketFist,
        RobotAction.rocketFist,
        RobotAction.rocketFist,
        null,
        null,
      ],
    );
    final b = bot(name: 'B', hp: 30, passives: const [RobotModule.armorPlates]);
    var checked = false;
    for (var seed = 0; seed < 200 && !checked; seed++) {
      final mine = simulateBattle(a, b, seed).events.where((e) => e.actor == 0);
      final second = mine.elementAt(1);
      final third = mine.elementAt(2);
      if (!second.hit || !third.hit) continue;
      // Stage 1: 2, then 1 (armour leaves 1), then 0.
      expect(second.value, 1);
      expect(second.damage, 1);
      expect(third.value, 0);
      expect(third.damage, 0);
      checked = true;
    }
    expect(checked, isTrue);
  });

  test('a passive jammer makes every attack of the opponent 15 % worse', () {
    double hitRate(List<RobotModule> defender) {
      final a = bot(
        precision: 60,
        program: List.filled(5, RobotAction.hydraulicPress),
      );
      final b = bot(name: 'B', hp: 99, passives: defender);
      var hits = 0;
      var tries = 0;
      for (var seed = 0; seed < 400; seed++) {
        for (final e in simulateBattle(a, b, seed).events) {
          if (e.actor != 0) continue;
          tries++;
          if (e.hit) hits++;
        }
      }
      return hits / tries;
    }

    // The press also weakens the next action of the other robot only.
    expect(hitRate(const []), closeTo(0.60, 0.04));
    expect(hitRate(const [RobotModule.jammer]), closeTo(0.45, 0.04));
  });

  test('energy shield blocks one hit; the cannon pierces it', () {
    final a = bot(
      program: const [
        RobotAction.targetLock,
        RobotAction.rocketFist,
        RobotAction.targetLock,
        RobotAction.shoulderCannon,
        null,
      ],
    );
    final b = bot(
      name: 'B',
      program: const [
        RobotAction.energyShield,
        null,
        RobotAction.energyShield,
        null,
        null,
      ],
    );
    // B shields before A attacks when B starts; find a seed where it does.
    for (var seed = 0; seed < 50; seed++) {
      final r = simulateBattle(a, b, seed);
      if (r.first != 1) continue;
      final mine = r.events.where((e) => e.actor == 0).toList();
      expect(mine[1].blocked, isTrue);
      expect(mine[1].damage, 0);
      expect(mine[3].blocked, isFalse);
      expect(mine[3].damage, 4);
      return;
    }
    fail('no seed where B starts');
  });

  test('healing never goes above the maximum', () {
    final a = bot(
      program: const [
        RobotAction.sixpackBattery,
        RobotAction.repairDrone,
        null,
        null,
        null,
      ],
    );
    final r = simulateBattle(a, bot(name: 'B'), 1);
    final mine = r.events.where((e) => e.actor == 0).toList();
    expect(mine[0].healing, 0);
    expect(mine[1].healing, 0);
    expect(mine[0].hitPoints[0], 10);
  });

  test('knockout ends the battle; the emergency reserve saves once', () {
    final strong = bot(
      program: List.filled(5, RobotAction.shoulderCannon),
      strength: 4,
      precision: 95,
      luck: 0,
    );
    final weak = bot(name: 'B', hp: 5, precision: 30);
    final r = simulateBattle(strong, weak, 11);
    expect(r.knockout, isTrue);
    expect(r.winner, 0);
    expect(r.events.last.knockout, isTrue);
    expect(r.finalHitPoints[1], 0);

    final reserve = bot(
      name: 'B',
      hp: 5,
      precision: 30,
      passives: const [RobotModule.emergencyReserve],
    );
    final saved = simulateBattle(strong, reserve, 11);
    expect(saved.events.where((e) => e.saved), hasLength(1));
  });

  test('without knockout the higher share of hit points wins', () {
    final a = bot(
      hp: 12,
      program: const [
        RobotAction.targetLock,
        RobotAction.winch,
        null,
        null,
        null,
      ],
      strength: 1,
    );
    final b = bot(name: 'B', hp: 10);
    final r = simulateBattle(a, b, 5);
    expect(r.knockout, isFalse);
    expect(r.winner, 0);
  });

  test('both phones of a duel see the same battle', () {
    final a = bot(
      name: 'A',
      program: const [
        RobotAction.tornadoKick,
        RobotAction.rocketFist,
        RobotAction.hydraulicPress,
        RobotAction.winch,
        RobotAction.shoulderCannon,
      ],
      precision: 75,
      luck: 10,
    );
    final b = bot(name: 'B', program: a.program, precision: 70, luck: 5);
    const codeA = 'BF1-aaa';
    const codeB = 'BF1-bbb';
    final seed = battleSeed(codeA, codeB, '2026-12-05');
    final onA = simulateDuel(
      own: a,
      ownCode: codeA,
      other: b,
      otherCode: codeB,
      seed: seed,
    );
    final onB = simulateDuel(
      own: b,
      ownCode: codeB,
      other: a,
      otherCode: codeA,
      seed: battleSeed(codeB, codeA, '2026-12-05'),
    );
    expect(onA.own, 0);
    expect(onB.own, 1);
    String trace(BattleResult r) =>
        [for (final e in r.events) '${e.actor}${e.hit}${e.damage}'].join();
    expect(trace(onA.result), trace(onB.result));
    // A wins on one phone exactly when B loses on the other.
    expect(onA.result.winner, onB.result.winner);
  });
}
