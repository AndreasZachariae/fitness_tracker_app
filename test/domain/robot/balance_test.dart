import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';

import 'balance_archetypes.dart';

/// The balancing simulator (docs/ROBOTER.md §4.5): fails when rules or
/// numbers tip the balance.
void main() {
  // With the values chosen by the human after the phone tests (precision
  // 75–90 %, luck +20 % per record) a newcomer with the same weekly effort
  // wins about 23 % against a veteran (with luck +10 % it would be 29 %).
  test('a newcomer with the same weekly effort beats a veteran in at least '
      '20 % of the battles', () {
    expect(duel(newcomer, veteran).winRate, greaterThanOrEqualTo(0.20));
  });

  test('specialist against all-rounder stays between 35 and 65 %', () {
    expect(duel(specialist, allrounder).winRate, inInclusiveRange(0.35, 0.65));
  });

  test('emergency power is a real disadvantage', () {
    expect(duel(veteran, rusty).winRate, greaterThan(0.7));
  });

  test('no program beats every other one in more than 70 %', () {
    for (final MapEntry(key: name, value: program) in programs.entries) {
      var weakest = 1.0;
      for (final other in programs.entries) {
        if (other.key == name) continue;
        final rate = duel(
          withProgram(allrounder, program),
          withProgram(allrounder, other.value),
          n: 1000,
        ).winRate;
        if (rate < weakest) weakest = rate;
      }
      expect(weakest, lessThanOrEqualTo(0.70), reason: name);
    }
  });

  test('40–80 % of the battles end by knockout', () {
    final rates = [
      duel(newcomer, veteran).knockouts,
      duel(specialist, allrounder).knockouts,
      duel(newcomer, allrounder).knockouts,
    ];
    final average = rates.reduce((a, b) => a + b) / rates.length;
    expect(average, inInclusiveRange(0.40, 0.80));
  });

  test('the practice robots get harder one after the other', () {
    for (final player in [newcomer, allrounder]) {
      final rates = [for (final bot in practiceBots) duel(player, bot).winRate];
      for (var i = 1; i < rates.length; i++) {
        expect(rates[i], lessThan(rates[i - 1]), reason: '${player.name} $i');
      }
      // The first one is a warm-up, the last one a real challenge.
      expect(rates.first, greaterThan(0.9));
      expect(rates.last, lessThan(0.5));
    }
  });
}
