// Prints the win rates of the balancing archetypes (2.0.0):
//
//   flutter test tool/robot/balance_report_test.dart
// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/challenger.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';

import '../../test/domain/robot/balance_archetypes.dart';

void main() {
  test('report', () {
    void line(String label, ({double winRate, double knockouts}) r) => print(
      '$label: ${(r.winRate * 100).toStringAsFixed(1)} % '
      '(K.O. ${(r.knockouts * 100).toStringAsFixed(0)} %)',
    );
    line('Neuling (1. Woche) vs Veteran', duel(newcomer, veteran));
    line('Neuling (4 Wochen) vs Veteran', duel(newcomerFull, veteran));
    line('Spezialist vs Allrounder', duel(specialist, allrounder));
    line('Veteran vs Auf Akku ¾', duel(veteran, skipped));
    line('Veteran vs Eingerostet', duel(veteran, rusty));
    line('Neuling (1. Woche) vs Allrounder', duel(newcomer, allrounder));
    line('Neuling (4 Wochen) vs Allrounder', duel(newcomerFull, allrounder));
    for (final (i, bot) in practiceBots.indexed) {
      line(
        'Neuling (1. Woche) vs Übung ${i + 1} ${bot.name}',
        duel(newcomer, bot),
      );
      line('Neuling (4 Wochen) vs Übung ${i + 1}', duel(newcomerFull, bot));
      line('Allrounder vs Übung ${i + 1}', duel(allrounder, bot));
    }
    for (final own in [newcomerFull, veteran, specialist, allrounder]) {
      final rates = [
        for (var seed = 1; seed <= 10; seed++)
          duel(
            own,
            makeChallenger(own: own, skillPoints: 6, seed: seed),
            n: 400,
          ).winRate,
      ];
      final avg = rates.reduce((a, b) => a + b) / rates.length;
      print(
        '${own.name} vs Herausforderer: Ø ${(avg * 100).toStringAsFixed(1)} % '
        '(${rates.map((r) => (r * 100).round()).join(' ')})',
      );
    }
    final names = programs.keys.toList();
    for (final a in names) {
      final rates = <String>[];
      for (final b in names) {
        if (a == b) continue;
        final r = duel(
          withProgram(allrounder, programs[a]!.program, programs[a]!.mods),
          withProgram(allrounder, programs[b]!.program, programs[b]!.mods),
          n: 1000,
        );
        rates.add('${(r.winRate * 100).round()}');
      }
      print('Programm $a: ${rates.join(' ')}');
    }
  });
}
