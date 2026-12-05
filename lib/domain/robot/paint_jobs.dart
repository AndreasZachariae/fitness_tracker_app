/// Paint jobs of the robot (2.0.0, docs/ROBOTER.md §6.5): looks only, no
/// battle advantage, unlocked by the number of finished trainings.
library;

import '../models/enums.dart';

enum PaintJob implements Coded {
  steel('steel', 0),
  blue('blue', 10),
  red('red', 25),
  gold('gold', 50),
  carbon('carbon', 100);

  const PaintJob(this.code, this.trainings);

  @override
  final String code;

  /// Finished trainings needed.
  final int trainings;

  static PaintJob fromCode(String code) => byCode(values, code);

  bool unlockedWith(int trainingCount) => trainingCount >= trainings;

  /// The best paint job unlocked with [trainingCount] trainings.
  static PaintJob bestFor(int trainingCount) =>
      values.lastWhere((p) => p.unlockedWith(trainingCount));
}
