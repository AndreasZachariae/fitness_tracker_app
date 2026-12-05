// Prints the win rates of the balancing archetypes (2.0.0):
//
//   flutter test tool/robot/balance_report_test.dart
// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/practice_bots.dart';

import '../../test/domain/robot/balance_archetypes.dart';

void main() {
  test('report', () {
    void line(String label, ({double winRate, double knockouts}) r) => print(
      '$label: ${(r.winRate * 100).toStringAsFixed(1)} % '
      '(K.O. ${(r.knockouts * 100).toStringAsFixed(0)} %)',
    );
    line('Neuling vs Veteran', duel(newcomer, veteran));
    line('Spezialist vs Allrounder', duel(specialist, allrounder));
    line('Veteran vs Notstrom', duel(veteran, rusty));
    line('Neuling vs Allrounder', duel(newcomer, allrounder));
    for (final (i, bot) in practiceBots.indexed) {
      line('Neuling vs Übung ${i + 1} ${bot.name}', duel(newcomer, bot));
      line('Allrounder vs Übung ${i + 1} ${bot.name}', duel(allrounder, bot));
    }
    final names = programs.keys.toList();
    for (final a in names) {
      final rates = <String>[];
      for (final b in names) {
        if (a == b) continue;
        final r = duel(
          withProgram(allrounder, programs[a]!),
          withProgram(allrounder, programs[b]!),
          n: 1000,
        );
        rates.add('${(r.winRate * 100).round()}');
      }
      print('Programm $a: ${rates.join(' ')}');
    }
  });
}
