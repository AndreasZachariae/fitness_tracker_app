import 'package:drift/drift.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/local_date.dart';
import '../../domain/models/robot_state.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/regions.dart';

/// Stores a [Coded] enum as its code.
class CodedConverter<T extends Coded> extends TypeConverter<T, String> {
  const CodedConverter(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) => byCode(values, fromDb);

  @override
  String toSql(T value) => value.code;
}

class ExerciseTypeConverter extends CodedConverter<ExerciseType> {
  const ExerciseTypeConverter() : super(ExerciseType.values);
}

class ExerciseCategoryConverter extends CodedConverter<ExerciseCategory> {
  const ExerciseCategoryConverter() : super(ExerciseCategory.values);
}

class SessionExerciseStatusConverter
    extends CodedConverter<SessionExerciseStatus> {
  const SessionExerciseStatusConverter() : super(SessionExerciseStatus.values);
}

class PlanGroupKindConverter extends CodedConverter<PlanGroupKind> {
  const PlanGroupKindConverter() : super(PlanGroupKind.values);
}

class StepModeConverter extends CodedConverter<StepMode> {
  const StepModeConverter() : super(StepMode.values);
}

class WeightUnitConverter extends CodedConverter<WeightUnit> {
  const WeightUnitConverter() : super(WeightUnit.values);
}

class SexConverter extends CodedConverter<Sex> {
  const SexConverter() : super(Sex.values);
}

class TrainingLayoutConverter extends CodedConverter<TrainingLayout> {
  const TrainingLayoutConverter() : super(TrainingLayout.values);
}

class ThemePreferenceConverter extends CodedConverter<ThemePreference> {
  const ThemePreferenceConverter() : super(ThemePreference.values);
}

/// Stores a [LocalDate] as `YYYY-MM-DD`.
class LocalDateConverter extends TypeConverter<LocalDate, String> {
  const LocalDateConverter();

  @override
  LocalDate fromSql(String fromDb) => LocalDate.parse(fromDb);

  @override
  String toSql(LocalDate value) => value.toIsoString();
}

// Robot (schema 12, 2.0.0).

class PaintJobConverter extends CodedConverter<PaintJob> {
  const PaintJobConverter() : super(PaintJob.values);
}

class BattleKindConverter extends CodedConverter<BattleKind> {
  const BattleKindConverter() : super(BattleKind.values);
}

class BattleOutcomeConverter extends CodedConverter<BattleOutcome> {
  const BattleOutcomeConverter() : super(BattleOutcome.values);
}

/// A battle program as codes separated by commas; "-" is an empty slot
/// ("wait").
class RobotProgramConverter extends TypeConverter<List<RobotAction?>, String> {
  const RobotProgramConverter();

  static const empty = '-';

  @override
  List<RobotAction?> fromSql(String fromDb) => fromDb.isEmpty
      ? const []
      : [
          for (final code in fromDb.split(','))
            code == empty || RobotAction.removedCodes.contains(code)
                ? null
                : RobotAction.fromCode(code),
        ];

  @override
  String toSql(List<RobotAction?> value) =>
      value.map((a) => a?.code ?? empty).join(',');
}

/// Modules as codes separated by commas.
class RobotModulesConverter extends TypeConverter<List<RobotModule>, String> {
  const RobotModulesConverter();

  @override
  List<RobotModule> fromSql(String fromDb) => fromDb.isEmpty
      ? const []
      // Removed modules (hotswap, lucky strike) are dropped: their points
      // come back (fourteenth phone test).
      : RobotModule.fromCodes(fromDb.split(','));

  @override
  String toSql(List<RobotModule> value) => value.map((m) => m.code).join(',');
}

/// Combat modules per region as "legs:risk,arms:pierce" (schema 16);
/// removed ones are dropped.
class AttackModsConverter
    extends TypeConverter<Map<RobotRegion, AttackMod>, String> {
  const AttackModsConverter();

  @override
  Map<RobotRegion, AttackMod> fromSql(String fromDb) => fromDb.isEmpty
      ? const {}
      : {
          for (final pair in fromDb.split(','))
            if (!AttackMod.removedCodes.contains(pair.split(':').last))
              byCode(RobotRegion.values, pair.split(':').first):
                  AttackMod.fromCode(pair.split(':').last),
        };

  @override
  String toSql(Map<RobotRegion, AttackMod> value) => [
    for (final r in RobotRegion.values)
      if (value[r] case final m?) '${r.code}:${m.code}',
  ].join(',');
}
