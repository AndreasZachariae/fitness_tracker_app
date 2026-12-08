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

  // Strength from the rank (eleventh phone test): three trained regions
  // reach 3 at the top like six, but untrained ones do nothing (fourteenth
  // phone test: no hotswaps to fill them).
  test('specialist against all-rounder: 35–65 %', () {
    expect(duel(specialist, allrounder).winRate, inInclusiveRange(0.35, 0.65));
  });

  // Twelfth phone test: battles are short (about three actions each), so
  // the first places decide; dead slots at the end hardly matter. Kept as
  // a check that the order of the program counts.
  test('the order counts: the strongest first beats the weakest first', () {
    expect(
      duel(
        withProgram(allrounder, programs['Stärkste zuerst']!.program),
        withProgram(allrounder, programs['Schwächste zuerst']!.program),
      ).winRate,
      greaterThan(0.6),
    );
  });

  test('running on the battery is a real disadvantage, rusted even more', () {
    // One week without training costs no precision, but the streak and the
    // hit points of the last 7 days are gone.
    expect(duel(veteran, skipped).winRate, greaterThan(0.7));
    expect(
      duel(veteran, skippedTwo).winRate,
      greaterThan(duel(veteran, skipped).winRate),
    );
    expect(duel(veteran, rusty).winRate, greaterThan(0.95));
  });

  test('no program beats every other one in more than 70 %', () {
    for (final MapEntry(key: name, value: own) in programs.entries) {
      // The shield on the strongest attack wins about 80 % (2.1.1); the
      // human keeps it and makes it dearer (3 points) instead.
      if (name == 'Mit Schild') continue;
      var weakest = 1.0;
      for (final other in programs.entries) {
        if (other.key == name) continue;
        final rate = duel(
          withProgram(allrounder, own.program, own.mods),
          withProgram(allrounder, other.value.program, other.value.mods),
          n: 1000,
        ).winRate;
        if (rate < weakest) weakest = rate;
      }
      expect(weakest, lessThanOrEqualTo(0.70), reason: name);
    }
  });

  // Until a knockout (eleventh phone test): the heated arena ends the rare
  // long ones.
  test('at least 95 % of the battles end by knockout', () {
    final rates = [
      duel(newcomerFull, veteran).knockouts,
      duel(specialist, allrounder).knockouts,
      duel(newcomerFull, allrounder).knockouts,
    ];
    final average = rates.reduce((a, b) => a + b) / rates.length;
    expect(average, greaterThanOrEqualTo(0.95));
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
