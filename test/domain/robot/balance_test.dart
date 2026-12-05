import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';

import 'balance_archetypes.dart';

/// The balancing simulator (docs/ROBOTER.md §4.5): fails when rules or
/// numbers tip the balance.
void main() {
  // The battery charges a quarter per week of training and caps the
  // strength (wish of the human after the second phone test): in the first
  // week every strength is 1. Once it is full (four weeks), a newcomer with
  // the same weekly effort holds up against a veteran.
  test('a newcomer with a full battery beats a veteran in at least 30 %', () {
    expect(duel(newcomerFull, veteran).winRate, greaterThanOrEqualTo(0.30));
  });

  test('a newcomer in the first week still beats the first practice robot', () {
    expect(duel(newcomer, practiceBots.first).winRate, greaterThan(0.7));
  });

  test('specialist against all-rounder stays between 35 and 65 %', () {
    expect(duel(specialist, allrounder).winRate, inInclusiveRange(0.35, 0.65));
  });

  test('running on the battery is a real disadvantage, rusted even more', () {
    expect(duel(veteran, skipped).winRate, greaterThan(0.7));
    expect(duel(veteran, rusty).winRate, greaterThan(0.95));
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

  // Overheating per kind of action (damage, healing) makes battles longer:
  // most end on points since the second phone test (before: 40–80 % K.O.).
  test('some battles end by knockout, not all', () {
    final rates = [
      duel(newcomerFull, veteran).knockouts,
      duel(specialist, allrounder).knockouts,
      duel(newcomerFull, allrounder).knockouts,
    ];
    final average = rates.reduce((a, b) => a + b) / rates.length;
    expect(average, inInclusiveRange(0.05, 0.80));
  });

  test('the practice robots get harder one after the other', () {
    for (final player in [newcomerFull, allrounder]) {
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
