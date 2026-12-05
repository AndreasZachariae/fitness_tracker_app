import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/robot.dart';
import 'package:gymlog/domain/robot/speech.dart';

import '../../helpers/trainings.dart';

void main() {
  final legs = exercise(1, category: ExerciseCategory.legs);

  test('the next line every day, around the list', () {
    final monday = LocalDate(2026, 1, 5);
    expect(speechLine(monday, 8), 0);
    expect(speechLine(monday.addDays(1), 8), 1);
    expect(speechLine(monday.addDays(8), 8), 0);
    expect(speechLine(monday.addDays(-1), 8), 7);
    expect(speechLine(monday, 0), 0);
  });

  test('every occasion has 8 lines', () {
    for (final o in SpeechOccasion.values) {
      expect(S.robotSpeech(o), hasLength(8), reason: '$o');
      expect(S.robotSpeech(o).toSet(), hasLength(8));
    }
  });

  test('occasion from the battery; a fresh record beats it', () {
    final today = LocalDate(2026, 11, 17);
    expect(
      speechOccasion(robotStatus(statsOf(const []), today: today), today),
      SpeechOccasion.fresh,
    );
    // Volume 500, 550, 600, 650: the fourth training is a skill record.
    final data = statsOf([
      for (final (i, kg) in [50.0, 55.0, 60.0, 65.0].indexed)
        training(LocalDate(2026, 11, 7).addDays(3 * i).toIsoString(), {
          legs: [workSet(w: kg, r: 10)],
        }),
    ]);
    // Record on 16.11.: today and the day after it is the occasion.
    for (final day in [16, 17]) {
      final t = LocalDate(2026, 11, day);
      expect(
        speechOccasion(robotStatus(data, today: t), t),
        SpeechOccasion.record,
      );
    }
    final later = LocalDate(2026, 11, 18);
    expect(
      speechOccasion(robotStatus(data, today: later), later),
      SpeechOccasion.full,
    );
  });
}
