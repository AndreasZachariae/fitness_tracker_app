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
  Map<RobotRegion, AttackMod> mods = const {},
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
  mods: mods,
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

  test('the programs loop until the round limit; turns alternate', () {
    final a = bot(program: const [null, null, null, null, null, null]);
    final b = bot(name: 'B', program: const [null, null, null]);
    final r = simulateBattle(a, b, 7);
    // Nobody hurt: 30 rounds each, then a draw.
    expect(r.events, hasLength(2 * maxBattleRounds));
    final starter = r.first;
    for (var i = 0; i < r.events.length; i++) {
      final e = r.events[i];
      expect(e.actor, i.isEven ? starter : 1 - starter);
      expect(e.round, i ~/ 2);
      expect(e.slot, e.round % (e.actor == 0 ? 6 : 3));
    }
    expect(r.winner, isNull);
    expect(r.knockout, isFalse);
  });
  test('start chance: own initiative as a share of both (2.1.1)', () {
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
    // 50 + 20 cardio + 20 fan = 90 against 50: 90 / 140.
    expect(fast / 2000, closeTo(90 / 140, 0.04));
    // 30 minutes of cardio: 60 against 50.
    final cardio = starts(bot(cardio: 30), bot(name: 'B'));
    expect(cardio / 2000, closeTo(60 / 110, 0.04));
    // Equal initiative: 50 : 50, whatever its height.
    expect(startChance(bot(cardio: 60), bot(name: 'B', cardio: 60)), 50);
    expect(startChance(bot(cardio: 30), bot(name: 'B')), closeTo(54.5, 0.1));
  });

  test('damage: value of the action, armour, overcharge and pierce '
      '(fourteenth phone test: combat modules)', () {
    final a = bot(
      program: const [
        RobotAction.rocketFist,
        RobotAction.tornadoKick,
        RobotAction.shoulderCannon,
      ],
      hp: 15,
      // Target lock: always hits; overcharge: ×2 for 1 hit point.
      mods: const {
        RobotRegion.arms: AttackMod.targetLock,
        RobotRegion.legs: AttackMod.overcharge,
        RobotRegion.shoulders: AttackMod.pierce,
      },
    );
    final b = bot(
      name: 'B',
      hp: 40,
      precision: 30,
      passives: const [RobotModule.armorPlates],
    );
    for (var seed = 0; seed < 40; seed++) {
      final mine = simulateBattle(
        a,
        b,
        seed,
      ).events.where((e) => e.actor == 0).toList();
      expect(mine[0].hit, isTrue);
      expect(mine[0].damage, 2); // rocket fist 3 − armour 1
      expect(mine[1].value, 6);
      expect(mine[1].selfDamage, 2); // 2.1.1: 2 (before 1)
      if (mine[1].hit) expect(mine[1].damage, 5); // 6 − armour 1
      // Durchschlag ignores armour.
      if (mine[2].hit) expect(mine[2].damage, 3);
    }
  });

  test('an untrained region does nothing, armour leaves 1 otherwise', () {
    RobotSnapshot single(int strength) => bot(
      strength: strength,
      program: const [RobotAction.rocketFist],
      mods: const {RobotRegion.arms: AttackMod.targetLock},
    );
    final b = bot(name: 'B', hp: 30, passives: const [RobotModule.armorPlates]);
    final weak = simulateBattle(
      single(1),
      b,
      1,
    ).events.where((e) => e.actor == 0 && e.action == RobotAction.rocketFist);
    // Strength 1: 1, armour leaves 1.
    expect(weak.first.value, 1);
    expect(weak.first.damage, 1);
    final none = simulateBattle(
      single(0),
      b,
      1,
    ).events.where((e) => e.actor == 0 && e.action == RobotAction.rocketFist);
    expect(none.first.value, 0);
    expect(none.first.hit, isTrue);
    expect(none.first.damage, 0);
  });

  test('from round 13 the arena heats up: +1 damage per round', () {
    expect(heatOf(heatFromRound - 1), 0);
    expect(heatOf(heatFromRound), 1);
    expect(heatOf(heatFromRound + 2), 3);
    // Two robots that cannot hurt each other until the heat does.
    final a = bot(
      strength: 0,
      program: const [RobotAction.rocketFist],
      mods: const {RobotRegion.arms: AttackMod.targetLock},
    );
    final r = simulateBattle(a, bot(name: 'B', hp: 10), 4);
    final hits = r.events.where((e) => e.actor == 0 && e.damage > 0);
    expect(hits, isNotEmpty);
    for (final e in hits) {
      expect(e.round, greaterThanOrEqualTo(heatFromRound));
      expect(e.damage, e.heat);
    }
    expect(r.knockout, isTrue);
    expect(r.winner, 0);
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

    expect(hitRate(const []), closeTo(0.60, 0.04));
    expect(hitRate(const [RobotModule.jammer]), closeTo(0.45, 0.04));
  });

  test('energy shield: up after its attack, blocks one hit; Durchschlag '
      'pierces it (fourteenth phone test: a combat module)', () {
    final a = bot(
      program: const [RobotAction.rocketFist, RobotAction.shoulderCannon],
      mods: const {
        RobotRegion.arms: AttackMod.targetLock,
        RobotRegion.shoulders: AttackMod.pierce,
      },
    );
    final b = bot(
      name: 'B',
      precision: 30,
      program: const [RobotAction.winch],
      mods: const {RobotRegion.back: AttackMod.energyShield},
    );
    // B shields before A attacks when B starts; find a seed where it does.
    for (var seed = 0; seed < 50; seed++) {
      final r = simulateBattle(a, b, seed);
      if (r.first != 1) continue;
      final theirs = r.events.where((e) => e.actor == 1).toList();
      expect(theirs.first.shielded, isTrue);
      final mine = r.events.where((e) => e.actor == 0).toList();
      expect(mine[0].blocked, isTrue);
      expect(mine[0].damage, 0);
      // B shields again before A's second attack, which pierces.
      if (mine[1].hit) {
        expect(mine[1].blocked, isFalse);
        expect(mine[1].damage, 3);
      }
      return;
    }
    fail('no seed where B starts');
  });

  test('the repair drone heals 3 once below half the hit points '
      '(fourteenth phone test: an upgrade)', () {
    final a = bot(
      program: const [RobotAction.rocketFist],
      strength: 2,
      mods: const {RobotRegion.arms: AttackMod.targetLock},
    );
    final b = bot(
      name: 'B',
      hp: 10,
      precision: 30,
      strength: 0,
      program: const [RobotAction.winch],
      passives: const [RobotModule.repairDrone],
    );
    final r = simulateBattle(a, b, 2);
    final repairs = r.events.where((e) => e.repaired > 0).toList();
    expect(repairs, hasLength(1));
    final e = repairs.single;
    expect(e.actor, 0);
    expect(e.repaired, repairDroneHealing);
    // 10 → 8 → 6 → 4 (below 5) → +3 = 7.
    expect(e.hitPoints[1], 7);
    // Without the drone nothing heals.
    final plain = simulateBattle(
      a,
      bot(name: 'B', hp: 10, strength: 0, program: const [RobotAction.winch]),
      2,
    );
    expect(plain.events.where((e) => e.repaired > 0), isEmpty);
  });

  test('healing never goes above the maximum', () {
    final a = bot(
      program: const [RobotAction.sixpackBattery],
      mods: const {RobotRegion.core: AttackMod.recuperation},
    );
    final r = simulateBattle(a, bot(name: 'B', strength: 0), 1);
    final mine = r.events.where((e) => e.actor == 0).toList();
    expect(mine[0].healing, 0);
    expect(mine[0].hitPoints[0], 10);
  });

  test('knockout ends the battle; the emergency reserve saves once', () {
    final strong = bot(
      program: List.filled(5, RobotAction.shoulderCannon),
      strength: 3,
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
    // Overcharging costs 1 each time but never knocks itself out.
    // Only the heat hurts B, and rarely (30 %).
    final a = bot(
      hp: 10,
      strength: 0,
      precision: 30,
      program: const [RobotAction.rocketFist],
      mods: const {RobotRegion.arms: AttackMod.overcharge},
    );
    final b = bot(name: 'B', hp: 100, program: const [null]);
    final r = simulateBattle(a, b, 5);
    expect(r.knockout, isFalse);
    expect(r.finalHitPoints[0], 1);
    expect(r.finalHitPoints[1], greaterThan(10));
    expect(r.winner, 1);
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

  test('combat modules: recuperation heals, sparks hurt on a miss, '
      'corrosion takes armour', () {
    final a = bot(
      hp: 10,
      precision: 30,
      program: const [
        RobotAction.rocketFist,
        RobotAction.tornadoKick,
        RobotAction.hydraulicPress,
      ],
      strength: 2,
      mods: const {
        RobotRegion.arms: AttackMod.sparks,
        RobotRegion.legs: AttackMod.recuperation,
        RobotRegion.chest: AttackMod.corrosion,
      },
    );
    final b = bot(
      name: 'B',
      hp: 40,
      program: const [RobotAction.winch],
      passives: const [RobotModule.armorPlates],
    );
    var sparked = false;
    var corroded = false;
    for (var seed = 0; seed < 60; seed++) {
      final r = simulateBattle(a, b, seed);
      for (final e in r.events) {
        if (e.actor == 0 && e.action == RobotAction.tornadoKick) {
          // Recuperation: always works, never damages.
          expect(e.hit, isTrue);
          expect(e.damage, 0);
          expect(e.mod, AttackMod.recuperation);
        }
        if (e.actor == 0 && e.sparked) {
          sparked = true;
          expect(e.hit, isFalse);
          expect(e.damage, 1 + e.heat);
        }
        if (e.actor == 0 && e.corroded) corroded = true;
      }
    }
    expect(sparked, isTrue);
    expect(corroded, isTrue);
  });

  test('the coin flip before the battle sets who starts', () {
    final a = bot(program: const [RobotAction.rocketFist]);
    final b = bot(name: 'B', program: const [RobotAction.rocketFist]);
    for (final first in [0, 1]) {
      for (var seed = 0; seed < 5; seed++) {
        final r = simulateBattle(a, b, seed, first: first);
        expect(r.first, first);
        expect(r.events.first.actor, first);
      }
    }
  });

  test('the coin flip is the same on both phones and follows initiative', () {
    final a = bot(name: 'A', cardio: 60);
    final b = bot(name: 'B');
    var aStarts = 0;
    for (var day = 1; day <= 400; day++) {
      final iso = '2026-01-${day.toString().padLeft(3, '0')}';
      final mine = coinFlip(
        own: a,
        ownCode: 'BF8-a',
        other: b,
        otherCode: 'BF8-b',
        day: iso,
      );
      final theirs = coinFlip(
        own: b,
        ownCode: 'BF8-b',
        other: a,
        otherCode: 'BF8-a',
        day: iso,
      );
      // Exactly one starts, seen alike from both sides.
      expect(mine.ownStarts, isNot(theirs.ownStarts));
      expect(mine.ownChance + theirs.ownChance, closeTo(100, 1e-9));
      expect(mine.position + theirs.position, closeTo(100, 1e-9));
      // The marker stops on the starter's side.
      expect(mine.ownStarts, mine.position <= mine.ownChance);
      if (mine.ownStarts) aStarts++;
    }
    // 60 minutes of cardio: 70 against 50, 58 % start chance.
    expect(aStarts / 400, closeTo(70 / 120, 0.07));
    expect(starterOfSeed(seedWithStarter(12345, 0)), 0);
    expect(starterOfSeed(seedWithStarter(12345, 1)), 1);
  });
}
