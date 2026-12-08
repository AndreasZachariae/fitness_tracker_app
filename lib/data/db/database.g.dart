// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, Exercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(StringExpressionOperators(name).trim().length)
            .isBiggerThanValue(0),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        check: () => type.isIn(const ['weight_reps', 'bodyweight', 'timed']),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ExerciseType>($ExercisesTable.$convertertype);
  static const VerificationMeta _legacyCategoryMeta = const VerificationMeta(
    'legacyCategory',
  );
  @override
  late final GeneratedColumn<String> legacyCategory = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    check: () => legacyCategory.isIn(const [
      'chest',
      'back',
      'legs',
      'shoulders',
      'arms',
      'core',
      'full_body',
      'other',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incrementKgMeta = const VerificationMeta(
    'incrementKg',
  );
  @override
  late final GeneratedColumn<double> incrementKg = GeneratedColumn<double>(
    'increment_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(incrementKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(restSec).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _includeInStrengthIndexMeta =
      const VerificationMeta('includeInStrengthIndex');
  @override
  late final GeneratedColumn<bool> includeInStrengthIndex =
      GeneratedColumn<bool>(
        'include_in_strength_index',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("include_in_strength_index" IN (0, 1))',
        ),
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StepMode, String> stepMode =
      GeneratedColumn<String>(
        'step_mode',
        aliasedName,
        false,
        check: () => stepMode.isIn(const ['standard', 'kg', 'lbs', 'levels']),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('kg'),
      ).withConverter<StepMode>($ExercisesTable.$converterstepMode);
  static const VerificationMeta _incrementLbsMeta = const VerificationMeta(
    'incrementLbs',
  );
  @override
  late final GeneratedColumn<double> incrementLbs = GeneratedColumn<double>(
    'increment_lbs',
    aliasedName,
    false,
    check: () => ComparableExpr(incrementLbs).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(15),
  );
  static const VerificationMeta _levelKgMeta = const VerificationMeta(
    'levelKg',
  );
  @override
  late final GeneratedColumn<double> levelKg = GeneratedColumn<double>(
    'level_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(levelKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timerCountdownMeta = const VerificationMeta(
    'timerCountdown',
  );
  @override
  late final GeneratedColumn<bool> timerCountdown = GeneratedColumn<bool>(
    'timer_countdown',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("timer_countdown" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _restByHeartRateMeta = const VerificationMeta(
    'restByHeartRate',
  );
  @override
  late final GeneratedColumn<bool> restByHeartRate = GeneratedColumn<bool>(
    'rest_by_heart_rate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rest_by_heart_rate" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hrTargetZoneMeta = const VerificationMeta(
    'hrTargetZone',
  );
  @override
  late final GeneratedColumn<int> hrTargetZone = GeneratedColumn<int>(
    'hr_target_range',
    aliasedName,
    true,
    check: () => ComparableExpr(hrTargetZone).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrTargetBpmMeta = const VerificationMeta(
    'hrTargetBpm',
  );
  @override
  late final GeneratedColumn<int> hrTargetBpm = GeneratedColumn<int>(
    'hr_target_bpm',
    aliasedName,
    true,
    check: () => ComparableExpr(hrTargetBpm).isBetweenValues(40, 250),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrTargetMinutesMeta = const VerificationMeta(
    'hrTargetMinutes',
  );
  @override
  late final GeneratedColumn<int> hrTargetMinutes = GeneratedColumn<int>(
    'hr_target_minutes',
    aliasedName,
    true,
    check: () => ComparableExpr(hrTargetMinutes).isBetweenValues(1, 180),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseCategory?, String>
  category = GeneratedColumn<String>(
    'category_v2',
    aliasedName,
    true,
    check: () => category.isIn(const [
      'chest',
      'back',
      'legs',
      'shoulders',
      'arms',
      'core',
      'full_body',
      'cardio',
      'other',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ExerciseCategory?>($ExercisesTable.$convertercategoryn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    legacyCategory,
    incrementKg,
    restSec,
    includeInStrengthIndex,
    notes,
    archived,
    createdAt,
    stepMode,
    incrementLbs,
    levelKg,
    timerCountdown,
    restByHeartRate,
    hrTargetZone,
    hrTargetBpm,
    hrTargetMinutes,
    category,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _legacyCategoryMeta,
        legacyCategory.isAcceptableOrUnknown(
          data['category']!,
          _legacyCategoryMeta,
        ),
      );
    }
    if (data.containsKey('increment_kg')) {
      context.handle(
        _incrementKgMeta,
        incrementKg.isAcceptableOrUnknown(
          data['increment_kg']!,
          _incrementKgMeta,
        ),
      );
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    if (data.containsKey('include_in_strength_index')) {
      context.handle(
        _includeInStrengthIndexMeta,
        includeInStrengthIndex.isAcceptableOrUnknown(
          data['include_in_strength_index']!,
          _includeInStrengthIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_includeInStrengthIndexMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('increment_lbs')) {
      context.handle(
        _incrementLbsMeta,
        incrementLbs.isAcceptableOrUnknown(
          data['increment_lbs']!,
          _incrementLbsMeta,
        ),
      );
    }
    if (data.containsKey('level_kg')) {
      context.handle(
        _levelKgMeta,
        levelKg.isAcceptableOrUnknown(data['level_kg']!, _levelKgMeta),
      );
    }
    if (data.containsKey('timer_countdown')) {
      context.handle(
        _timerCountdownMeta,
        timerCountdown.isAcceptableOrUnknown(
          data['timer_countdown']!,
          _timerCountdownMeta,
        ),
      );
    }
    if (data.containsKey('rest_by_heart_rate')) {
      context.handle(
        _restByHeartRateMeta,
        restByHeartRate.isAcceptableOrUnknown(
          data['rest_by_heart_rate']!,
          _restByHeartRateMeta,
        ),
      );
    }
    if (data.containsKey('hr_target_range')) {
      context.handle(
        _hrTargetZoneMeta,
        hrTargetZone.isAcceptableOrUnknown(
          data['hr_target_range']!,
          _hrTargetZoneMeta,
        ),
      );
    }
    if (data.containsKey('hr_target_bpm')) {
      context.handle(
        _hrTargetBpmMeta,
        hrTargetBpm.isAcceptableOrUnknown(
          data['hr_target_bpm']!,
          _hrTargetBpmMeta,
        ),
      );
    }
    if (data.containsKey('hr_target_minutes')) {
      context.handle(
        _hrTargetMinutesMeta,
        hrTargetMinutes.isAcceptableOrUnknown(
          data['hr_target_minutes']!,
          _hrTargetMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $ExercisesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      category: $ExercisesTable.$convertercategoryn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category_v2'],
        ),
      ),
      incrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}increment_kg'],
      )!,
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      ),
      includeInStrengthIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_in_strength_index'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      stepMode: $ExercisesTable.$converterstepMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}step_mode'],
        )!,
      ),
      incrementLbs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}increment_lbs'],
      )!,
      levelKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}level_kg'],
      ),
      timerCountdown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}timer_countdown'],
      )!,
      restByHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rest_by_heart_rate'],
      )!,
      hrTargetZone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_target_range'],
      ),
      hrTargetBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_target_bpm'],
      ),
      hrTargetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_target_minutes'],
      ),
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }

  static TypeConverter<ExerciseType, String> $convertertype =
      const ExerciseTypeConverter();
  static TypeConverter<StepMode, String> $converterstepMode =
      const StepModeConverter();
  static TypeConverter<ExerciseCategory, String> $convertercategory =
      const ExerciseCategoryConverter();
  static TypeConverter<ExerciseCategory?, String?> $convertercategoryn =
      NullAwareTypeConverter.wrap($convertercategory);
}

class ExercisesCompanion extends UpdateCompanion<Exercise> {
  final Value<int> id;
  final Value<String> name;
  final Value<ExerciseType> type;
  final Value<String?> legacyCategory;
  final Value<double> incrementKg;
  final Value<int?> restSec;
  final Value<bool> includeInStrengthIndex;
  final Value<String> notes;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<StepMode> stepMode;
  final Value<double> incrementLbs;
  final Value<double?> levelKg;
  final Value<bool> timerCountdown;
  final Value<bool> restByHeartRate;
  final Value<int?> hrTargetZone;
  final Value<int?> hrTargetBpm;
  final Value<int?> hrTargetMinutes;
  final Value<ExerciseCategory?> category;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.legacyCategory = const Value.absent(),
    this.incrementKg = const Value.absent(),
    this.restSec = const Value.absent(),
    this.includeInStrengthIndex = const Value.absent(),
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.stepMode = const Value.absent(),
    this.incrementLbs = const Value.absent(),
    this.levelKg = const Value.absent(),
    this.timerCountdown = const Value.absent(),
    this.restByHeartRate = const Value.absent(),
    this.hrTargetZone = const Value.absent(),
    this.hrTargetBpm = const Value.absent(),
    this.hrTargetMinutes = const Value.absent(),
    this.category = const Value.absent(),
  });
  ExercisesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required ExerciseType type,
    this.legacyCategory = const Value.absent(),
    this.incrementKg = const Value.absent(),
    this.restSec = const Value.absent(),
    required bool includeInStrengthIndex,
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime createdAt,
    this.stepMode = const Value.absent(),
    this.incrementLbs = const Value.absent(),
    this.levelKg = const Value.absent(),
    this.timerCountdown = const Value.absent(),
    this.restByHeartRate = const Value.absent(),
    this.hrTargetZone = const Value.absent(),
    this.hrTargetBpm = const Value.absent(),
    this.hrTargetMinutes = const Value.absent(),
    this.category = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       includeInStrengthIndex = Value(includeInStrengthIndex),
       createdAt = Value(createdAt);
  static Insertable<Exercise> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? legacyCategory,
    Expression<double>? incrementKg,
    Expression<int>? restSec,
    Expression<bool>? includeInStrengthIndex,
    Expression<String>? notes,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<String>? stepMode,
    Expression<double>? incrementLbs,
    Expression<double>? levelKg,
    Expression<bool>? timerCountdown,
    Expression<bool>? restByHeartRate,
    Expression<int>? hrTargetZone,
    Expression<int>? hrTargetBpm,
    Expression<int>? hrTargetMinutes,
    Expression<String>? category,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (legacyCategory != null) 'category': legacyCategory,
      if (incrementKg != null) 'increment_kg': incrementKg,
      if (restSec != null) 'rest_sec': restSec,
      if (includeInStrengthIndex != null)
        'include_in_strength_index': includeInStrengthIndex,
      if (notes != null) 'notes': notes,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (stepMode != null) 'step_mode': stepMode,
      if (incrementLbs != null) 'increment_lbs': incrementLbs,
      if (levelKg != null) 'level_kg': levelKg,
      if (timerCountdown != null) 'timer_countdown': timerCountdown,
      if (restByHeartRate != null) 'rest_by_heart_rate': restByHeartRate,
      if (hrTargetZone != null) 'hr_target_range': hrTargetZone,
      if (hrTargetBpm != null) 'hr_target_bpm': hrTargetBpm,
      if (hrTargetMinutes != null) 'hr_target_minutes': hrTargetMinutes,
      if (category != null) 'category_v2': category,
    });
  }

  ExercisesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<ExerciseType>? type,
    Value<String?>? legacyCategory,
    Value<double>? incrementKg,
    Value<int?>? restSec,
    Value<bool>? includeInStrengthIndex,
    Value<String>? notes,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<StepMode>? stepMode,
    Value<double>? incrementLbs,
    Value<double?>? levelKg,
    Value<bool>? timerCountdown,
    Value<bool>? restByHeartRate,
    Value<int?>? hrTargetZone,
    Value<int?>? hrTargetBpm,
    Value<int?>? hrTargetMinutes,
    Value<ExerciseCategory?>? category,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      legacyCategory: legacyCategory ?? this.legacyCategory,
      incrementKg: incrementKg ?? this.incrementKg,
      restSec: restSec ?? this.restSec,
      includeInStrengthIndex:
          includeInStrengthIndex ?? this.includeInStrengthIndex,
      notes: notes ?? this.notes,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      stepMode: stepMode ?? this.stepMode,
      incrementLbs: incrementLbs ?? this.incrementLbs,
      levelKg: levelKg ?? this.levelKg,
      timerCountdown: timerCountdown ?? this.timerCountdown,
      restByHeartRate: restByHeartRate ?? this.restByHeartRate,
      hrTargetZone: hrTargetZone ?? this.hrTargetZone,
      hrTargetBpm: hrTargetBpm ?? this.hrTargetBpm,
      hrTargetMinutes: hrTargetMinutes ?? this.hrTargetMinutes,
      category: category ?? this.category,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $ExercisesTable.$convertertype.toSql(type.value),
      );
    }
    if (legacyCategory.present) {
      map['category'] = Variable<String>(legacyCategory.value);
    }
    if (incrementKg.present) {
      map['increment_kg'] = Variable<double>(incrementKg.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (includeInStrengthIndex.present) {
      map['include_in_strength_index'] = Variable<bool>(
        includeInStrengthIndex.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (stepMode.present) {
      map['step_mode'] = Variable<String>(
        $ExercisesTable.$converterstepMode.toSql(stepMode.value),
      );
    }
    if (incrementLbs.present) {
      map['increment_lbs'] = Variable<double>(incrementLbs.value);
    }
    if (levelKg.present) {
      map['level_kg'] = Variable<double>(levelKg.value);
    }
    if (timerCountdown.present) {
      map['timer_countdown'] = Variable<bool>(timerCountdown.value);
    }
    if (restByHeartRate.present) {
      map['rest_by_heart_rate'] = Variable<bool>(restByHeartRate.value);
    }
    if (hrTargetZone.present) {
      map['hr_target_range'] = Variable<int>(hrTargetZone.value);
    }
    if (hrTargetBpm.present) {
      map['hr_target_bpm'] = Variable<int>(hrTargetBpm.value);
    }
    if (hrTargetMinutes.present) {
      map['hr_target_minutes'] = Variable<int>(hrTargetMinutes.value);
    }
    if (category.present) {
      map['category_v2'] = Variable<String>(
        $ExercisesTable.$convertercategoryn.toSql(category.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('legacyCategory: $legacyCategory, ')
          ..write('incrementKg: $incrementKg, ')
          ..write('restSec: $restSec, ')
          ..write('includeInStrengthIndex: $includeInStrengthIndex, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('stepMode: $stepMode, ')
          ..write('incrementLbs: $incrementLbs, ')
          ..write('levelKg: $levelKg, ')
          ..write('timerCountdown: $timerCountdown, ')
          ..write('restByHeartRate: $restByHeartRate, ')
          ..write('hrTargetZone: $hrTargetZone, ')
          ..write('hrTargetBpm: $hrTargetBpm, ')
          ..write('hrTargetMinutes: $hrTargetMinutes, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }
}

class _$ExerciseInsertable implements Insertable<Exercise> {
  Exercise _object;
  _$ExerciseInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(_object.id),
      name: Value(_object.name),
      type: Value(_object.type),
      incrementKg: Value(_object.incrementKg),
      restSec: Value(_object.restSec),
      includeInStrengthIndex: Value(_object.includeInStrengthIndex),
      notes: Value(_object.notes),
      archived: Value(_object.archived),
      createdAt: Value(_object.createdAt),
      stepMode: Value(_object.stepMode),
      incrementLbs: Value(_object.incrementLbs),
      levelKg: Value(_object.levelKg),
      timerCountdown: Value(_object.timerCountdown),
      restByHeartRate: Value(_object.restByHeartRate),
      hrTargetZone: Value(_object.hrTargetZone),
      hrTargetBpm: Value(_object.hrTargetBpm),
      hrTargetMinutes: Value(_object.hrTargetMinutes),
      category: Value(_object.category),
    ).toColumns(false);
  }
}

extension ExerciseToInsertable on Exercise {
  _$ExerciseInsertable toInsertable() {
    return _$ExerciseInsertable(this);
  }
}

class $PlansTable extends Plans with TableInfo<$PlansTable, Plan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(StringExpressionOperators(name).trim().length)
            .isBiggerThanValue(0),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, position, createdAt, active];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Plan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Plan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Plan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $PlansTable createAlias(String alias) {
    return $PlansTable(attachedDatabase, alias);
  }
}

class PlansCompanion extends UpdateCompanion<Plan> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> position;
  final Value<DateTime> createdAt;
  final Value<bool> active;
  const PlansCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.active = const Value.absent(),
  });
  PlansCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int position,
    required DateTime createdAt,
    this.active = const Value.absent(),
  }) : name = Value(name),
       position = Value(position),
       createdAt = Value(createdAt);
  static Insertable<Plan> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<DateTime>? createdAt,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (createdAt != null) 'created_at': createdAt,
      if (active != null) 'active': active,
    });
  }

  PlansCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? position,
    Value<DateTime>? createdAt,
    Value<bool>? active,
  }) {
    return PlansCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlansCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class _$PlanInsertable implements Insertable<Plan> {
  Plan _object;
  _$PlanInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return PlansCompanion(
      id: Value(_object.id),
      name: Value(_object.name),
      position: Value(_object.position),
      createdAt: Value(_object.createdAt),
      active: Value(_object.active),
    ).toColumns(false);
  }
}

extension PlanToInsertable on Plan {
  _$PlanInsertable toInsertable() {
    return _$PlanInsertable(this);
  }
}

class $PlanGroupsTable extends PlanGroups
    with TableInfo<$PlanGroupsTable, PlanGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlanGroupKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        check: () => kind.isIn(const ['superset', 'rotation']),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlanGroupKind>($PlanGroupsTable.$converterkind);
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(restSec).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rotationEveryMeta = const VerificationMeta(
    'rotationEvery',
  );
  @override
  late final GeneratedColumn<int> rotationEvery = GeneratedColumn<int>(
    'rotation_every',
    aliasedName,
    false,
    check: () => ComparableExpr(rotationEvery).isBetweenValues(1, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _rotationExerciseIdMeta =
      const VerificationMeta('rotationExerciseId');
  @override
  late final GeneratedColumn<int> rotationExerciseId = GeneratedColumn<int>(
    'rotation_exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rotationDoneMeta = const VerificationMeta(
    'rotationDone',
  );
  @override
  late final GeneratedColumn<int> rotationDone = GeneratedColumn<int>(
    'rotation_done',
    aliasedName,
    false,
    check: () => ComparableExpr(rotationDone).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    kind,
    restSec,
    rotationEvery,
    rotationExerciseId,
    rotationDone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    if (data.containsKey('rotation_every')) {
      context.handle(
        _rotationEveryMeta,
        rotationEvery.isAcceptableOrUnknown(
          data['rotation_every']!,
          _rotationEveryMeta,
        ),
      );
    }
    if (data.containsKey('rotation_exercise_id')) {
      context.handle(
        _rotationExerciseIdMeta,
        rotationExerciseId.isAcceptableOrUnknown(
          data['rotation_exercise_id']!,
          _rotationExerciseIdMeta,
        ),
      );
    }
    if (data.containsKey('rotation_done')) {
      context.handle(
        _rotationDoneMeta,
        rotationDone.isAcceptableOrUnknown(
          data['rotation_done']!,
          _rotationDoneMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      )!,
      kind: $PlanGroupsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      ),
      rotationEvery: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation_every'],
      )!,
      rotationExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation_exercise_id'],
      ),
      rotationDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation_done'],
      )!,
    );
  }

  @override
  $PlanGroupsTable createAlias(String alias) {
    return $PlanGroupsTable(attachedDatabase, alias);
  }

  static TypeConverter<PlanGroupKind, String> $converterkind =
      const PlanGroupKindConverter();
}

class PlanGroupsCompanion extends UpdateCompanion<PlanGroup> {
  final Value<int> id;
  final Value<int> planId;
  final Value<PlanGroupKind> kind;
  final Value<int?> restSec;
  final Value<int> rotationEvery;
  final Value<int?> rotationExerciseId;
  final Value<int> rotationDone;
  const PlanGroupsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.kind = const Value.absent(),
    this.restSec = const Value.absent(),
    this.rotationEvery = const Value.absent(),
    this.rotationExerciseId = const Value.absent(),
    this.rotationDone = const Value.absent(),
  });
  PlanGroupsCompanion.insert({
    this.id = const Value.absent(),
    required int planId,
    required PlanGroupKind kind,
    this.restSec = const Value.absent(),
    this.rotationEvery = const Value.absent(),
    this.rotationExerciseId = const Value.absent(),
    this.rotationDone = const Value.absent(),
  }) : planId = Value(planId),
       kind = Value(kind);
  static Insertable<PlanGroup> custom({
    Expression<int>? id,
    Expression<int>? planId,
    Expression<String>? kind,
    Expression<int>? restSec,
    Expression<int>? rotationEvery,
    Expression<int>? rotationExerciseId,
    Expression<int>? rotationDone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (kind != null) 'kind': kind,
      if (restSec != null) 'rest_sec': restSec,
      if (rotationEvery != null) 'rotation_every': rotationEvery,
      if (rotationExerciseId != null)
        'rotation_exercise_id': rotationExerciseId,
      if (rotationDone != null) 'rotation_done': rotationDone,
    });
  }

  PlanGroupsCompanion copyWith({
    Value<int>? id,
    Value<int>? planId,
    Value<PlanGroupKind>? kind,
    Value<int?>? restSec,
    Value<int>? rotationEvery,
    Value<int?>? rotationExerciseId,
    Value<int>? rotationDone,
  }) {
    return PlanGroupsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      kind: kind ?? this.kind,
      restSec: restSec ?? this.restSec,
      rotationEvery: rotationEvery ?? this.rotationEvery,
      rotationExerciseId: rotationExerciseId ?? this.rotationExerciseId,
      rotationDone: rotationDone ?? this.rotationDone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PlanGroupsTable.$converterkind.toSql(kind.value),
      );
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (rotationEvery.present) {
      map['rotation_every'] = Variable<int>(rotationEvery.value);
    }
    if (rotationExerciseId.present) {
      map['rotation_exercise_id'] = Variable<int>(rotationExerciseId.value);
    }
    if (rotationDone.present) {
      map['rotation_done'] = Variable<int>(rotationDone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanGroupsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('kind: $kind, ')
          ..write('restSec: $restSec, ')
          ..write('rotationEvery: $rotationEvery, ')
          ..write('rotationExerciseId: $rotationExerciseId, ')
          ..write('rotationDone: $rotationDone')
          ..write(')'))
        .toString();
  }
}

class _$PlanGroupInsertable implements Insertable<PlanGroup> {
  PlanGroup _object;
  _$PlanGroupInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return PlanGroupsCompanion(
      id: Value(_object.id),
      planId: Value(_object.planId),
      kind: Value(_object.kind),
      restSec: Value(_object.restSec),
      rotationEvery: Value(_object.rotationEvery),
      rotationExerciseId: Value(_object.rotationExerciseId),
      rotationDone: Value(_object.rotationDone),
    ).toColumns(false);
  }
}

extension PlanGroupToInsertable on PlanGroup {
  _$PlanGroupInsertable toInsertable() {
    return _$PlanGroupInsertable(this);
  }
}

class $PlanExercisesTable extends PlanExercises
    with TableInfo<$PlanExercisesTable, PlanExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    false,
    check: () => ComparableExpr(targetSets).isBetweenValues(1, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    true,
    check: () => ComparableExpr(targetReps).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetDurationSecMeta = const VerificationMeta(
    'targetDurationSec',
  );
  @override
  late final GeneratedColumn<int> targetDurationSec = GeneratedColumn<int>(
    'target_duration_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(targetDurationSec).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(restSec).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_groups (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    exerciseId,
    position,
    targetSets,
    targetReps,
    targetDurationSec,
    restSec,
    groupId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetSetsMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    if (data.containsKey('target_duration_sec')) {
      context.handle(
        _targetDurationSecMeta,
        targetDurationSec.isAcceptableOrUnknown(
          data['target_duration_sec']!,
          _targetDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {planId, exerciseId},
  ];
  @override
  PlanExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      ),
      targetDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_duration_sec'],
      ),
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
    );
  }

  @override
  $PlanExercisesTable createAlias(String alias) {
    return $PlanExercisesTable(attachedDatabase, alias);
  }
}

class PlanExercisesCompanion extends UpdateCompanion<PlanExercise> {
  final Value<int> id;
  final Value<int> planId;
  final Value<int> exerciseId;
  final Value<int> position;
  final Value<int> targetSets;
  final Value<int?> targetReps;
  final Value<int?> targetDurationSec;
  final Value<int?> restSec;
  final Value<int?> groupId;
  const PlanExercisesCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.targetDurationSec = const Value.absent(),
    this.restSec = const Value.absent(),
    this.groupId = const Value.absent(),
  });
  PlanExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int planId,
    required int exerciseId,
    required int position,
    required int targetSets,
    this.targetReps = const Value.absent(),
    this.targetDurationSec = const Value.absent(),
    this.restSec = const Value.absent(),
    this.groupId = const Value.absent(),
  }) : planId = Value(planId),
       exerciseId = Value(exerciseId),
       position = Value(position),
       targetSets = Value(targetSets);
  static Insertable<PlanExercise> custom({
    Expression<int>? id,
    Expression<int>? planId,
    Expression<int>? exerciseId,
    Expression<int>? position,
    Expression<int>? targetSets,
    Expression<int>? targetReps,
    Expression<int>? targetDurationSec,
    Expression<int>? restSec,
    Expression<int>? groupId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (targetDurationSec != null) 'target_duration_sec': targetDurationSec,
      if (restSec != null) 'rest_sec': restSec,
      if (groupId != null) 'group_id': groupId,
    });
  }

  PlanExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? planId,
    Value<int>? exerciseId,
    Value<int>? position,
    Value<int>? targetSets,
    Value<int?>? targetReps,
    Value<int?>? targetDurationSec,
    Value<int?>? restSec,
    Value<int?>? groupId,
  }) {
    return PlanExercisesCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      targetDurationSec: targetDurationSec ?? this.targetDurationSec,
      restSec: restSec ?? this.restSec,
      groupId: groupId ?? this.groupId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (targetDurationSec.present) {
      map['target_duration_sec'] = Variable<int>(targetDurationSec.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanExercisesCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetDurationSec: $targetDurationSec, ')
          ..write('restSec: $restSec, ')
          ..write('groupId: $groupId')
          ..write(')'))
        .toString();
  }
}

class _$PlanExerciseInsertable implements Insertable<PlanExercise> {
  PlanExercise _object;
  _$PlanExerciseInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return PlanExercisesCompanion(
      id: Value(_object.id),
      planId: Value(_object.planId),
      exerciseId: Value(_object.exerciseId),
      position: Value(_object.position),
      targetSets: Value(_object.targetSets),
      targetReps: Value(_object.targetReps),
      targetDurationSec: Value(_object.targetDurationSec),
      restSec: Value(_object.restSec),
      groupId: Value(_object.groupId),
    ).toColumns(false);
  }
}

extension PlanExerciseToInsertable on PlanExercise {
  _$PlanExerciseInsertable toInsertable() {
    return _$PlanExerciseInsertable(this);
  }
}

class $PlanSchedulesTable extends PlanSchedules
    with TableInfo<$PlanSchedulesTable, PlanScheduleEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    false,
    check: () => ComparableExpr(minuteOfDay).isBetweenValues(0, 24 * 60 - 1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, planId, weekday, minuteOfDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanScheduleEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minuteOfDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanScheduleEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanScheduleEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      )!,
    );
  }

  @override
  $PlanSchedulesTable createAlias(String alias) {
    return $PlanSchedulesTable(attachedDatabase, alias);
  }
}

class PlanSchedulesCompanion extends UpdateCompanion<PlanScheduleEntry> {
  final Value<int> id;
  final Value<int> planId;
  final Value<int> weekday;
  final Value<int> minuteOfDay;
  const PlanSchedulesCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
  });
  PlanSchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int planId,
    required int weekday,
    required int minuteOfDay,
  }) : planId = Value(planId),
       weekday = Value(weekday),
       minuteOfDay = Value(minuteOfDay);
  static Insertable<PlanScheduleEntry> custom({
    Expression<int>? id,
    Expression<int>? planId,
    Expression<int>? weekday,
    Expression<int>? minuteOfDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (weekday != null) 'weekday': weekday,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
    });
  }

  PlanSchedulesCompanion copyWith({
    Value<int>? id,
    Value<int>? planId,
    Value<int>? weekday,
    Value<int>? minuteOfDay,
  }) {
    return PlanSchedulesCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      weekday: weekday ?? this.weekday,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('weekday: $weekday, ')
          ..write('minuteOfDay: $minuteOfDay')
          ..write(')'))
        .toString();
  }
}

class _$PlanScheduleEntryInsertable implements Insertable<PlanScheduleEntry> {
  PlanScheduleEntry _object;
  _$PlanScheduleEntryInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return PlanSchedulesCompanion(
      id: Value(_object.id),
      planId: Value(_object.planId),
      weekday: Value(_object.weekday),
      minuteOfDay: Value(_object.minuteOfDay),
    ).toColumns(false);
  }
}

extension PlanScheduleEntryToInsertable on PlanScheduleEntry {
  _$PlanScheduleEntryInsertable toInsertable() {
    return _$PlanScheduleEntryInsertable(this);
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _planNameSnapshotMeta = const VerificationMeta(
    'planNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> planNameSnapshot = GeneratedColumn<String>(
    'plan_name_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    planNameSnapshot,
    startedAt,
    endedAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    }
    if (data.containsKey('plan_name_snapshot')) {
      context.handle(
        _planNameSnapshotMeta,
        planNameSnapshot.isAcceptableOrUnknown(
          data['plan_name_snapshot']!,
          _planNameSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      ),
      planNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_name_snapshot'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<int?> planId;
  final Value<String?> planNameSnapshot;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> notes;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.planNameSnapshot = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.planNameSnapshot = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
  }) : startedAt = Value(startedAt);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<int>? planId,
    Expression<String>? planNameSnapshot,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (planNameSnapshot != null) 'plan_name_snapshot': planNameSnapshot,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (notes != null) 'notes': notes,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<int?>? planId,
    Value<String?>? planNameSnapshot,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? notes,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      planNameSnapshot: planNameSnapshot ?? this.planNameSnapshot,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (planNameSnapshot.present) {
      map['plan_name_snapshot'] = Variable<String>(planNameSnapshot.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('planNameSnapshot: $planNameSnapshot, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class _$SessionInsertable implements Insertable<Session> {
  Session _object;
  _$SessionInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(_object.id),
      planId: Value(_object.planId),
      planNameSnapshot: Value(_object.planNameSnapshot),
      startedAt: Value(_object.startedAt),
      endedAt: Value(_object.endedAt),
      notes: Value(_object.notes),
    ).toColumns(false);
  }
}

extension SessionToInsertable on Session {
  _$SessionInsertable toInsertable() {
    return _$SessionInsertable(this);
  }
}

class $SessionSupersetsTable extends SessionSupersets
    with TableInfo<$SessionSupersetsTable, SessionSuperset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSupersetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(restSec).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sessionId, restSec];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_supersets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionSuperset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionSuperset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSuperset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      ),
    );
  }

  @override
  $SessionSupersetsTable createAlias(String alias) {
    return $SessionSupersetsTable(attachedDatabase, alias);
  }
}

class SessionSupersetsCompanion extends UpdateCompanion<SessionSuperset> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int?> restSec;
  const SessionSupersetsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.restSec = const Value.absent(),
  });
  SessionSupersetsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    this.restSec = const Value.absent(),
  }) : sessionId = Value(sessionId);
  static Insertable<SessionSuperset> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? restSec,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (restSec != null) 'rest_sec': restSec,
    });
  }

  SessionSupersetsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int?>? restSec,
  }) {
    return SessionSupersetsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      restSec: restSec ?? this.restSec,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSupersetsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('restSec: $restSec')
          ..write(')'))
        .toString();
  }
}

class _$SessionSupersetInsertable implements Insertable<SessionSuperset> {
  SessionSuperset _object;
  _$SessionSupersetInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SessionSupersetsCompanion(
      id: Value(_object.id),
      sessionId: Value(_object.sessionId),
      restSec: Value(_object.restSec),
    ).toColumns(false);
  }
}

extension SessionSupersetToInsertable on SessionSuperset {
  _$SessionSupersetInsertable toInsertable() {
    return _$SessionSupersetInsertable(this);
  }
}

class $SessionExercisesTable extends SessionExercises
    with TableInfo<$SessionExercisesTable, SessionExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    false,
    check: () => ComparableExpr(targetSets).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    true,
    check: () => ComparableExpr(targetReps).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetDurationSecMeta = const VerificationMeta(
    'targetDurationSec',
  );
  @override
  late final GeneratedColumn<int> targetDurationSec = GeneratedColumn<int>(
    'target_duration_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(targetDurationSec).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(restSec).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SessionExerciseStatus, String>
  status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        check: () =>
            status.isIn(const ['pending', 'active', 'done', 'skipped']),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionExerciseStatus>(
        $SessionExercisesTable.$converterstatus,
      );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supersetIdMeta = const VerificationMeta(
    'supersetId',
  );
  @override
  late final GeneratedColumn<int> supersetId = GeneratedColumn<int>(
    'superset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_supersets (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _hrAvgMeta = const VerificationMeta('hrAvg');
  @override
  late final GeneratedColumn<int> hrAvg = GeneratedColumn<int>(
    'hr_avg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrMaxMeta = const VerificationMeta('hrMax');
  @override
  late final GeneratedColumn<int> hrMax = GeneratedColumn<int>(
    'hr_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    position,
    targetSets,
    targetReps,
    targetDurationSec,
    restSec,
    status,
    completedAt,
    supersetId,
    hrAvg,
    hrMax,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetSetsMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    if (data.containsKey('target_duration_sec')) {
      context.handle(
        _targetDurationSecMeta,
        targetDurationSec.isAcceptableOrUnknown(
          data['target_duration_sec']!,
          _targetDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('superset_id')) {
      context.handle(
        _supersetIdMeta,
        supersetId.isAcceptableOrUnknown(data['superset_id']!, _supersetIdMeta),
      );
    }
    if (data.containsKey('hr_avg')) {
      context.handle(
        _hrAvgMeta,
        hrAvg.isAcceptableOrUnknown(data['hr_avg']!, _hrAvgMeta),
      );
    }
    if (data.containsKey('hr_max')) {
      context.handle(
        _hrMaxMeta,
        hrMax.isAcceptableOrUnknown(data['hr_max']!, _hrMaxMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, exerciseId},
  ];
  @override
  SessionExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      ),
      targetDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_duration_sec'],
      ),
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      ),
      status: $SessionExercisesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      supersetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}superset_id'],
      ),
      hrAvg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_avg'],
      ),
      hrMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_max'],
      ),
    );
  }

  @override
  $SessionExercisesTable createAlias(String alias) {
    return $SessionExercisesTable(attachedDatabase, alias);
  }

  static TypeConverter<SessionExerciseStatus, String> $converterstatus =
      const SessionExerciseStatusConverter();
}

class SessionExercisesCompanion extends UpdateCompanion<SessionExercise> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> exerciseId;
  final Value<int> position;
  final Value<int> targetSets;
  final Value<int?> targetReps;
  final Value<int?> targetDurationSec;
  final Value<int?> restSec;
  final Value<SessionExerciseStatus> status;
  final Value<DateTime?> completedAt;
  final Value<int?> supersetId;
  final Value<int?> hrAvg;
  final Value<int?> hrMax;
  const SessionExercisesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.targetDurationSec = const Value.absent(),
    this.restSec = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.supersetId = const Value.absent(),
    this.hrAvg = const Value.absent(),
    this.hrMax = const Value.absent(),
  });
  SessionExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int exerciseId,
    required int position,
    required int targetSets,
    this.targetReps = const Value.absent(),
    this.targetDurationSec = const Value.absent(),
    this.restSec = const Value.absent(),
    required SessionExerciseStatus status,
    this.completedAt = const Value.absent(),
    this.supersetId = const Value.absent(),
    this.hrAvg = const Value.absent(),
    this.hrMax = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       position = Value(position),
       targetSets = Value(targetSets),
       status = Value(status);
  static Insertable<SessionExercise> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? exerciseId,
    Expression<int>? position,
    Expression<int>? targetSets,
    Expression<int>? targetReps,
    Expression<int>? targetDurationSec,
    Expression<int>? restSec,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
    Expression<int>? supersetId,
    Expression<int>? hrAvg,
    Expression<int>? hrMax,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (targetDurationSec != null) 'target_duration_sec': targetDurationSec,
      if (restSec != null) 'rest_sec': restSec,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (supersetId != null) 'superset_id': supersetId,
      if (hrAvg != null) 'hr_avg': hrAvg,
      if (hrMax != null) 'hr_max': hrMax,
    });
  }

  SessionExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? exerciseId,
    Value<int>? position,
    Value<int>? targetSets,
    Value<int?>? targetReps,
    Value<int?>? targetDurationSec,
    Value<int?>? restSec,
    Value<SessionExerciseStatus>? status,
    Value<DateTime?>? completedAt,
    Value<int?>? supersetId,
    Value<int?>? hrAvg,
    Value<int?>? hrMax,
  }) {
    return SessionExercisesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      targetDurationSec: targetDurationSec ?? this.targetDurationSec,
      restSec: restSec ?? this.restSec,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      supersetId: supersetId ?? this.supersetId,
      hrAvg: hrAvg ?? this.hrAvg,
      hrMax: hrMax ?? this.hrMax,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (targetDurationSec.present) {
      map['target_duration_sec'] = Variable<int>(targetDurationSec.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $SessionExercisesTable.$converterstatus.toSql(status.value),
      );
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (supersetId.present) {
      map['superset_id'] = Variable<int>(supersetId.value);
    }
    if (hrAvg.present) {
      map['hr_avg'] = Variable<int>(hrAvg.value);
    }
    if (hrMax.present) {
      map['hr_max'] = Variable<int>(hrMax.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercisesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetDurationSec: $targetDurationSec, ')
          ..write('restSec: $restSec, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('supersetId: $supersetId, ')
          ..write('hrAvg: $hrAvg, ')
          ..write('hrMax: $hrMax')
          ..write(')'))
        .toString();
  }
}

class _$SessionExerciseInsertable implements Insertable<SessionExercise> {
  SessionExercise _object;
  _$SessionExerciseInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SessionExercisesCompanion(
      id: Value(_object.id),
      sessionId: Value(_object.sessionId),
      exerciseId: Value(_object.exerciseId),
      position: Value(_object.position),
      targetSets: Value(_object.targetSets),
      targetReps: Value(_object.targetReps),
      targetDurationSec: Value(_object.targetDurationSec),
      restSec: Value(_object.restSec),
      status: Value(_object.status),
      completedAt: Value(_object.completedAt),
      supersetId: Value(_object.supersetId),
      hrAvg: Value(_object.hrAvg),
      hrMax: Value(_object.hrMax),
    ).toColumns(false);
  }
}

extension SessionExerciseToInsertable on SessionExercise {
  _$SessionExerciseInsertable toInsertable() {
    return _$SessionExerciseInsertable(this);
  }
}

class $SetEntriesTable extends SetEntries
    with TableInfo<$SetEntriesTable, SetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionExerciseIdMeta = const VerificationMeta(
    'sessionExerciseId',
  );
  @override
  late final GeneratedColumn<int> sessionExerciseId = GeneratedColumn<int>(
    'session_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _setIndexMeta = const VerificationMeta(
    'setIndex',
  );
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
    'set_index',
    aliasedName,
    false,
    check: () => ComparableExpr(setIndex).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    check: () => ComparableExpr(reps).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    true,
    check: () => ComparableExpr(durationSec).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isWarmupMeta = const VerificationMeta(
    'isWarmup',
  );
  @override
  late final GeneratedColumn<bool> isWarmup = GeneratedColumn<bool>(
    'is_warmup',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_warmup" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hrAvgMeta = const VerificationMeta('hrAvg');
  @override
  late final GeneratedColumn<int> hrAvg = GeneratedColumn<int>(
    'hr_avg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrPeakMeta = const VerificationMeta('hrPeak');
  @override
  late final GeneratedColumn<int> hrPeak = GeneratedColumn<int>(
    'hr_peak',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrTargetSecMeta = const VerificationMeta(
    'hrTargetSec',
  );
  @override
  late final GeneratedColumn<int> hrTargetSec = GeneratedColumn<int>(
    'hr_target_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionExerciseId,
    setIndex,
    weightKg,
    reps,
    durationSec,
    isWarmup,
    completedAt,
    hrAvg,
    hrPeak,
    hrTargetSec,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'set_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_exercise_id')) {
      context.handle(
        _sessionExerciseIdMeta,
        sessionExerciseId.isAcceptableOrUnknown(
          data['session_exercise_id']!,
          _sessionExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionExerciseIdMeta);
    }
    if (data.containsKey('set_index')) {
      context.handle(
        _setIndexMeta,
        setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_setIndexMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('is_warmup')) {
      context.handle(
        _isWarmupMeta,
        isWarmup.isAcceptableOrUnknown(data['is_warmup']!, _isWarmupMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('hr_avg')) {
      context.handle(
        _hrAvgMeta,
        hrAvg.isAcceptableOrUnknown(data['hr_avg']!, _hrAvgMeta),
      );
    }
    if (data.containsKey('hr_peak')) {
      context.handle(
        _hrPeakMeta,
        hrPeak.isAcceptableOrUnknown(data['hr_peak']!, _hrPeakMeta),
      );
    }
    if (data.containsKey('hr_target_sec')) {
      context.handle(
        _hrTargetSecMeta,
        hrTargetSec.isAcceptableOrUnknown(
          data['hr_target_sec']!,
          _hrTargetSecMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_exercise_id'],
      )!,
      setIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_index'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      ),
      isWarmup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_warmup'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      hrAvg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_avg'],
      ),
      hrPeak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_peak'],
      ),
      hrTargetSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_target_sec'],
      ),
    );
  }

  @override
  $SetEntriesTable createAlias(String alias) {
    return $SetEntriesTable(attachedDatabase, alias);
  }
}

class SetEntriesCompanion extends UpdateCompanion<SetEntry> {
  final Value<int> id;
  final Value<int> sessionExerciseId;
  final Value<int> setIndex;
  final Value<double?> weightKg;
  final Value<int?> reps;
  final Value<int?> durationSec;
  final Value<bool> isWarmup;
  final Value<DateTime> completedAt;
  final Value<int?> hrAvg;
  final Value<int?> hrPeak;
  final Value<int?> hrTargetSec;
  const SetEntriesCompanion({
    this.id = const Value.absent(),
    this.sessionExerciseId = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.isWarmup = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.hrAvg = const Value.absent(),
    this.hrPeak = const Value.absent(),
    this.hrTargetSec = const Value.absent(),
  });
  SetEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionExerciseId,
    required int setIndex,
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.isWarmup = const Value.absent(),
    required DateTime completedAt,
    this.hrAvg = const Value.absent(),
    this.hrPeak = const Value.absent(),
    this.hrTargetSec = const Value.absent(),
  }) : sessionExerciseId = Value(sessionExerciseId),
       setIndex = Value(setIndex),
       completedAt = Value(completedAt);
  static Insertable<SetEntry> custom({
    Expression<int>? id,
    Expression<int>? sessionExerciseId,
    Expression<int>? setIndex,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? durationSec,
    Expression<bool>? isWarmup,
    Expression<DateTime>? completedAt,
    Expression<int>? hrAvg,
    Expression<int>? hrPeak,
    Expression<int>? hrTargetSec,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionExerciseId != null) 'session_exercise_id': sessionExerciseId,
      if (setIndex != null) 'set_index': setIndex,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (durationSec != null) 'duration_sec': durationSec,
      if (isWarmup != null) 'is_warmup': isWarmup,
      if (completedAt != null) 'completed_at': completedAt,
      if (hrAvg != null) 'hr_avg': hrAvg,
      if (hrPeak != null) 'hr_peak': hrPeak,
      if (hrTargetSec != null) 'hr_target_sec': hrTargetSec,
    });
  }

  SetEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionExerciseId,
    Value<int>? setIndex,
    Value<double?>? weightKg,
    Value<int?>? reps,
    Value<int?>? durationSec,
    Value<bool>? isWarmup,
    Value<DateTime>? completedAt,
    Value<int?>? hrAvg,
    Value<int?>? hrPeak,
    Value<int?>? hrTargetSec,
  }) {
    return SetEntriesCompanion(
      id: id ?? this.id,
      sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
      setIndex: setIndex ?? this.setIndex,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      durationSec: durationSec ?? this.durationSec,
      isWarmup: isWarmup ?? this.isWarmup,
      completedAt: completedAt ?? this.completedAt,
      hrAvg: hrAvg ?? this.hrAvg,
      hrPeak: hrPeak ?? this.hrPeak,
      hrTargetSec: hrTargetSec ?? this.hrTargetSec,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionExerciseId.present) {
      map['session_exercise_id'] = Variable<int>(sessionExerciseId.value);
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (isWarmup.present) {
      map['is_warmup'] = Variable<bool>(isWarmup.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (hrAvg.present) {
      map['hr_avg'] = Variable<int>(hrAvg.value);
    }
    if (hrPeak.present) {
      map['hr_peak'] = Variable<int>(hrPeak.value);
    }
    if (hrTargetSec.present) {
      map['hr_target_sec'] = Variable<int>(hrTargetSec.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetEntriesCompanion(')
          ..write('id: $id, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('setIndex: $setIndex, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSec: $durationSec, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('completedAt: $completedAt, ')
          ..write('hrAvg: $hrAvg, ')
          ..write('hrPeak: $hrPeak, ')
          ..write('hrTargetSec: $hrTargetSec')
          ..write(')'))
        .toString();
  }
}

class _$SetEntryInsertable implements Insertable<SetEntry> {
  SetEntry _object;
  _$SetEntryInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SetEntriesCompanion(
      id: Value(_object.id),
      sessionExerciseId: Value(_object.sessionExerciseId),
      setIndex: Value(_object.setIndex),
      weightKg: Value(_object.weightKg),
      reps: Value(_object.reps),
      durationSec: Value(_object.durationSec),
      isWarmup: Value(_object.isWarmup),
      completedAt: Value(_object.completedAt),
      hrAvg: Value(_object.hrAvg),
      hrPeak: Value(_object.hrPeak),
      hrTargetSec: Value(_object.hrTargetSec),
    ).toColumns(false);
  }
}

extension SetEntryToInsertable on SetEntry {
  _$SetEntryInsertable toInsertable() {
    return _$SetEntryInsertable(this);
  }
}

class $BodyWeightEntriesTable extends BodyWeightEntries
    with TableInfo<$BodyWeightEntriesTable, BodyWeightEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyWeightEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        check: () => date.length.equals(10),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      ).withConverter<LocalDate>($BodyWeightEntriesTable.$converterdate);
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(weightKg).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _musclePctMeta = const VerificationMeta(
    'musclePct',
  );
  @override
  late final GeneratedColumn<double> musclePct = GeneratedColumn<double>(
    'muscle_pct',
    aliasedName,
    true,
    check: () => ComparableExpr(musclePct).isBetweenValues(1, 99),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatPctMeta = const VerificationMeta('fatPct');
  @override
  late final GeneratedColumn<double> fatPct = GeneratedColumn<double>(
    'fat_pct',
    aliasedName,
    true,
    check: () => ComparableExpr(fatPct).isBetweenValues(1, 99),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterPctMeta = const VerificationMeta(
    'waterPct',
  );
  @override
  late final GeneratedColumn<double> waterPct = GeneratedColumn<double>(
    'water_pct',
    aliasedName,
    true,
    check: () => ComparableExpr(waterPct).isBetweenValues(1, 99),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _boneKgMeta = const VerificationMeta('boneKg');
  @override
  late final GeneratedColumn<double> boneKg = GeneratedColumn<double>(
    'bone_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(boneKg).isBetweenValues(0.1, 20),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    weightKg,
    createdAt,
    musclePct,
    fatPct,
    waterPct,
    boneKg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyWeightEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('muscle_pct')) {
      context.handle(
        _musclePctMeta,
        musclePct.isAcceptableOrUnknown(data['muscle_pct']!, _musclePctMeta),
      );
    }
    if (data.containsKey('fat_pct')) {
      context.handle(
        _fatPctMeta,
        fatPct.isAcceptableOrUnknown(data['fat_pct']!, _fatPctMeta),
      );
    }
    if (data.containsKey('water_pct')) {
      context.handle(
        _waterPctMeta,
        waterPct.isAcceptableOrUnknown(data['water_pct']!, _waterPctMeta),
      );
    }
    if (data.containsKey('bone_kg')) {
      context.handle(
        _boneKgMeta,
        boneKg.isAcceptableOrUnknown(data['bone_kg']!, _boneKgMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyWeightEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyWeightEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: $BodyWeightEntriesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      musclePct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}muscle_pct'],
      ),
      fatPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_pct'],
      ),
      waterPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_pct'],
      ),
      boneKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bone_kg'],
      ),
    );
  }

  @override
  $BodyWeightEntriesTable createAlias(String alias) {
    return $BodyWeightEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<LocalDate, String> $converterdate =
      const LocalDateConverter();
}

class BodyWeightEntriesCompanion extends UpdateCompanion<BodyWeightEntry> {
  final Value<int> id;
  final Value<LocalDate> date;
  final Value<double> weightKg;
  final Value<DateTime> createdAt;
  final Value<double?> musclePct;
  final Value<double?> fatPct;
  final Value<double?> waterPct;
  final Value<double?> boneKg;
  const BodyWeightEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.musclePct = const Value.absent(),
    this.fatPct = const Value.absent(),
    this.waterPct = const Value.absent(),
    this.boneKg = const Value.absent(),
  });
  BodyWeightEntriesCompanion.insert({
    this.id = const Value.absent(),
    required LocalDate date,
    required double weightKg,
    required DateTime createdAt,
    this.musclePct = const Value.absent(),
    this.fatPct = const Value.absent(),
    this.waterPct = const Value.absent(),
    this.boneKg = const Value.absent(),
  }) : date = Value(date),
       weightKg = Value(weightKg),
       createdAt = Value(createdAt);
  static Insertable<BodyWeightEntry> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<double>? weightKg,
    Expression<DateTime>? createdAt,
    Expression<double>? musclePct,
    Expression<double>? fatPct,
    Expression<double>? waterPct,
    Expression<double>? boneKg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
      if (createdAt != null) 'created_at': createdAt,
      if (musclePct != null) 'muscle_pct': musclePct,
      if (fatPct != null) 'fat_pct': fatPct,
      if (waterPct != null) 'water_pct': waterPct,
      if (boneKg != null) 'bone_kg': boneKg,
    });
  }

  BodyWeightEntriesCompanion copyWith({
    Value<int>? id,
    Value<LocalDate>? date,
    Value<double>? weightKg,
    Value<DateTime>? createdAt,
    Value<double?>? musclePct,
    Value<double?>? fatPct,
    Value<double?>? waterPct,
    Value<double?>? boneKg,
  }) {
    return BodyWeightEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      createdAt: createdAt ?? this.createdAt,
      musclePct: musclePct ?? this.musclePct,
      fatPct: fatPct ?? this.fatPct,
      waterPct: waterPct ?? this.waterPct,
      boneKg: boneKg ?? this.boneKg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $BodyWeightEntriesTable.$converterdate.toSql(date.value),
      );
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (musclePct.present) {
      map['muscle_pct'] = Variable<double>(musclePct.value);
    }
    if (fatPct.present) {
      map['fat_pct'] = Variable<double>(fatPct.value);
    }
    if (waterPct.present) {
      map['water_pct'] = Variable<double>(waterPct.value);
    }
    if (boneKg.present) {
      map['bone_kg'] = Variable<double>(boneKg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('musclePct: $musclePct, ')
          ..write('fatPct: $fatPct, ')
          ..write('waterPct: $waterPct, ')
          ..write('boneKg: $boneKg')
          ..write(')'))
        .toString();
  }
}

class _$BodyWeightEntryInsertable implements Insertable<BodyWeightEntry> {
  BodyWeightEntry _object;
  _$BodyWeightEntryInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return BodyWeightEntriesCompanion(
      id: Value(_object.id),
      date: Value(_object.date),
      weightKg: Value(_object.weightKg),
      createdAt: Value(_object.createdAt),
      musclePct: Value(_object.musclePct),
      fatPct: Value(_object.fatPct),
      waterPct: Value(_object.waterPct),
      boneKg: Value(_object.boneKg),
    ).toColumns(false);
  }
}

extension BodyWeightEntryToInsertable on BodyWeightEntry {
  _$BodyWeightEntryInsertable toInsertable() {
    return _$BodyWeightEntryInsertable(this);
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettings> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(AppSettings.singletonId),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultSetsMeta = const VerificationMeta(
    'defaultSets',
  );
  @override
  late final GeneratedColumn<int> defaultSets = GeneratedColumn<int>(
    'default_sets',
    aliasedName,
    false,
    check: () => ComparableExpr(defaultSets).isBetweenValues(1, 10),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _defaultRestSecMeta = const VerificationMeta(
    'defaultRestSec',
  );
  @override
  late final GeneratedColumn<int> defaultRestSec = GeneratedColumn<int>(
    'default_rest_sec',
    aliasedName,
    false,
    check: () => ComparableExpr(defaultRestSec).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _restTimerEnabledMeta = const VerificationMeta(
    'restTimerEnabled',
  );
  @override
  late final GeneratedColumn<bool> restTimerEnabled = GeneratedColumn<bool>(
    'rest_timer_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rest_timer_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _vibrationEnabledMeta = const VerificationMeta(
    'vibrationEnabled',
  );
  @override
  late final GeneratedColumn<bool> vibrationEnabled = GeneratedColumn<bool>(
    'vibration_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vibration_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _keepScreenOnMeta = const VerificationMeta(
    'keepScreenOn',
  );
  @override
  late final GeneratedColumn<bool> keepScreenOn = GeneratedColumn<bool>(
    'keep_screen_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_screen_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _autoActivateNextMeta = const VerificationMeta(
    'autoActivateNext',
  );
  @override
  late final GeneratedColumn<bool> autoActivateNext = GeneratedColumn<bool>(
    'auto_activate_next',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_activate_next" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemePreference, String>
  themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    check: () => themeMode.isIn(const ['system', 'light', 'dark']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  ).withConverter<ThemePreference>($AppSettingsTableTable.$converterthemeMode);
  static const VerificationMeta _lastSelectedPlanIdMeta =
      const VerificationMeta('lastSelectedPlanId');
  @override
  late final GeneratedColumn<int> lastSelectedPlanId = GeneratedColumn<int>(
    'last_selected_plan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _lastBackupAtMeta = const VerificationMeta(
    'lastBackupAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastBackupAt = GeneratedColumn<DateTime>(
    'last_backup_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backupReminderDaysMeta =
      const VerificationMeta('backupReminderDays');
  @override
  late final GeneratedColumn<int> backupReminderDays = GeneratedColumn<int>(
    'backup_reminder_days',
    aliasedName,
    false,
    check: () => ComparableExpr(backupReminderDays).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(14),
  );
  static const VerificationMeta _defaultStepMeta = const VerificationMeta(
    'defaultStep',
  );
  @override
  late final GeneratedColumn<double> defaultStep = GeneratedColumn<double>(
    'default_step',
    aliasedName,
    false,
    check: () => ComparableExpr(defaultStep).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(15),
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeightUnit, String>
  defaultStepUnit = GeneratedColumn<String>(
    'default_step_unit',
    aliasedName,
    false,
    check: () => defaultStepUnit.isIn(const ['kg', 'lbs']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('lbs'),
  ).withConverter<WeightUnit>($AppSettingsTableTable.$converterdefaultStepUnit);
  static const VerificationMeta _notifyEveningMeta = const VerificationMeta(
    'notifyEvening',
  );
  @override
  late final GeneratedColumn<bool> notifyEvening = GeneratedColumn<bool>(
    'notify_evening',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_evening" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _eveningMinuteMeta = const VerificationMeta(
    'eveningMinute',
  );
  @override
  late final GeneratedColumn<int> eveningMinute = GeneratedColumn<int>(
    'evening_minute',
    aliasedName,
    false,
    check: () => ComparableExpr(eveningMinute).isBetweenValues(0, 24 * 60 - 1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20 * 60),
  );
  static const VerificationMeta _notifyBeforeMeta = const VerificationMeta(
    'notifyBefore',
  );
  @override
  late final GeneratedColumn<bool> notifyBefore = GeneratedColumn<bool>(
    'notify_before',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_before" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _beforeMinutesMeta = const VerificationMeta(
    'beforeMinutes',
  );
  @override
  late final GeneratedColumn<int> beforeMinutes = GeneratedColumn<int>(
    'before_minutes',
    aliasedName,
    false,
    check: () => ComparableExpr(beforeMinutes).isBetweenValues(5, 24 * 60),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _notifyRestMeta = const VerificationMeta(
    'notifyRest',
  );
  @override
  late final GeneratedColumn<bool> notifyRest = GeneratedColumn<bool>(
    'notify_rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_rest" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notifyOpenSessionMeta = const VerificationMeta(
    'notifyOpenSession',
  );
  @override
  late final GeneratedColumn<bool> notifyOpenSession = GeneratedColumn<bool>(
    'notify_open_session',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_open_session" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notifyBackupMeta = const VerificationMeta(
    'notifyBackup',
  );
  @override
  late final GeneratedColumn<bool> notifyBackup = GeneratedColumn<bool>(
    'notify_backup',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_backup" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notifyStreakMeta = const VerificationMeta(
    'notifyStreak',
  );
  @override
  late final GeneratedColumn<bool> notifyStreak = GeneratedColumn<bool>(
    'notify_streak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_streak" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _checkUpdatesMeta = const VerificationMeta(
    'checkUpdates',
  );
  @override
  late final GeneratedColumn<bool> checkUpdates = GeneratedColumn<bool>(
    'check_updates',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("check_updates" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _bookingUrlMeta = const VerificationMeta(
    'bookingUrl',
  );
  @override
  late final GeneratedColumn<String> bookingUrl = GeneratedColumn<String>(
    'booking_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettings.defaultBookingUrl),
  );
  static const VerificationMeta _lastUpdateCheckAtMeta = const VerificationMeta(
    'lastUpdateCheckAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdateCheckAt =
      GeneratedColumn<DateTime>(
        'last_update_check_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _latestVersionMeta = const VerificationMeta(
    'latestVersion',
  );
  @override
  late final GeneratedColumn<String> latestVersion = GeneratedColumn<String>(
    'latest_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationsAskedMeta =
      const VerificationMeta('notificationsAsked');
  @override
  late final GeneratedColumn<bool> notificationsAsked = GeneratedColumn<bool>(
    'notifications_asked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_asked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hrDeviceIdMeta = const VerificationMeta(
    'hrDeviceId',
  );
  @override
  late final GeneratedColumn<String> hrDeviceId = GeneratedColumn<String>(
    'hr_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrDeviceNameMeta = const VerificationMeta(
    'hrDeviceName',
  );
  @override
  late final GeneratedColumn<String> hrDeviceName = GeneratedColumn<String>(
    'hr_device_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrMaxMeta = const VerificationMeta('hrMax');
  @override
  late final GeneratedColumn<int> hrMax = GeneratedColumn<int>(
    'hr_max',
    aliasedName,
    true,
    check: () => ComparableExpr(hrMax).isBetweenValues(100, 250),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    true,
    check: () => ComparableExpr(birthYear).isBetweenValues(1900, 2100),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Sex?, String> sex =
      GeneratedColumn<String>(
        'sex',
        aliasedName,
        true,
        check: () => sex.isIn(const ['male', 'female']),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Sex?>($AppSettingsTableTable.$convertersexn);
  static const VerificationMeta _hrWarnBpmMeta = const VerificationMeta(
    'hrWarnBpm',
  );
  @override
  late final GeneratedColumn<int> hrWarnBpm = GeneratedColumn<int>(
    'hr_warn_bpm',
    aliasedName,
    true,
    check: () => ComparableExpr(hrWarnBpm).isBetweenValues(60, 250),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrPauseBpmMeta = const VerificationMeta(
    'hrPauseBpm',
  );
  @override
  late final GeneratedColumn<int> hrPauseBpm = GeneratedColumn<int>(
    'hr_pause_bpm',
    aliasedName,
    true,
    check: () => ComparableExpr(hrPauseBpm).isBetweenValues(40, 220),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hrThresholdMeta = const VerificationMeta(
    'hrThreshold',
  );
  @override
  late final GeneratedColumn<int> hrThreshold = GeneratedColumn<int>(
    'hr_threshold',
    aliasedName,
    true,
    check: () => ComparableExpr(hrThreshold).isBetweenValues(80, 230),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vibrationStrengthMeta = const VerificationMeta(
    'vibrationStrength',
  );
  @override
  late final GeneratedColumn<int> vibrationStrength = GeneratedColumn<int>(
    'vibration_strength',
    aliasedName,
    false,
    check: () => ComparableExpr(vibrationStrength).isBetweenValues(0, 100),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TrainingLayout, String>
  trainingLayout =
      GeneratedColumn<String>(
        'training_layout',
        aliasedName,
        false,
        check: () => trainingLayout.isIn(const ['standard', 'mount']),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('standard'),
      ).withConverter<TrainingLayout>(
        $AppSettingsTableTable.$convertertrainingLayout,
      );
  static const VerificationMeta _notifyRobotMeta = const VerificationMeta(
    'notifyRobot',
  );
  @override
  late final GeneratedColumn<bool> notifyRobot = GeneratedColumn<bool>(
    'notify_robot',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_robot" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    defaultSets,
    defaultRestSec,
    restTimerEnabled,
    vibrationEnabled,
    keepScreenOn,
    autoActivateNext,
    themeMode,
    lastSelectedPlanId,
    lastBackupAt,
    backupReminderDays,
    defaultStep,
    defaultStepUnit,
    notifyEvening,
    eveningMinute,
    notifyBefore,
    beforeMinutes,
    notifyRest,
    notifyOpenSession,
    notifyBackup,
    notifyStreak,
    checkUpdates,
    bookingUrl,
    lastUpdateCheckAt,
    latestVersion,
    notificationsAsked,
    hrDeviceId,
    hrDeviceName,
    hrMax,
    birthYear,
    sex,
    hrWarnBpm,
    hrPauseBpm,
    hrThreshold,
    vibrationStrength,
    trainingLayout,
    notifyRobot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettings> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('default_sets')) {
      context.handle(
        _defaultSetsMeta,
        defaultSets.isAcceptableOrUnknown(
          data['default_sets']!,
          _defaultSetsMeta,
        ),
      );
    }
    if (data.containsKey('default_rest_sec')) {
      context.handle(
        _defaultRestSecMeta,
        defaultRestSec.isAcceptableOrUnknown(
          data['default_rest_sec']!,
          _defaultRestSecMeta,
        ),
      );
    }
    if (data.containsKey('rest_timer_enabled')) {
      context.handle(
        _restTimerEnabledMeta,
        restTimerEnabled.isAcceptableOrUnknown(
          data['rest_timer_enabled']!,
          _restTimerEnabledMeta,
        ),
      );
    }
    if (data.containsKey('vibration_enabled')) {
      context.handle(
        _vibrationEnabledMeta,
        vibrationEnabled.isAcceptableOrUnknown(
          data['vibration_enabled']!,
          _vibrationEnabledMeta,
        ),
      );
    }
    if (data.containsKey('keep_screen_on')) {
      context.handle(
        _keepScreenOnMeta,
        keepScreenOn.isAcceptableOrUnknown(
          data['keep_screen_on']!,
          _keepScreenOnMeta,
        ),
      );
    }
    if (data.containsKey('auto_activate_next')) {
      context.handle(
        _autoActivateNextMeta,
        autoActivateNext.isAcceptableOrUnknown(
          data['auto_activate_next']!,
          _autoActivateNextMeta,
        ),
      );
    }
    if (data.containsKey('last_selected_plan_id')) {
      context.handle(
        _lastSelectedPlanIdMeta,
        lastSelectedPlanId.isAcceptableOrUnknown(
          data['last_selected_plan_id']!,
          _lastSelectedPlanIdMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
        _lastBackupAtMeta,
        lastBackupAt.isAcceptableOrUnknown(
          data['last_backup_at']!,
          _lastBackupAtMeta,
        ),
      );
    }
    if (data.containsKey('backup_reminder_days')) {
      context.handle(
        _backupReminderDaysMeta,
        backupReminderDays.isAcceptableOrUnknown(
          data['backup_reminder_days']!,
          _backupReminderDaysMeta,
        ),
      );
    }
    if (data.containsKey('default_step')) {
      context.handle(
        _defaultStepMeta,
        defaultStep.isAcceptableOrUnknown(
          data['default_step']!,
          _defaultStepMeta,
        ),
      );
    }
    if (data.containsKey('notify_evening')) {
      context.handle(
        _notifyEveningMeta,
        notifyEvening.isAcceptableOrUnknown(
          data['notify_evening']!,
          _notifyEveningMeta,
        ),
      );
    }
    if (data.containsKey('evening_minute')) {
      context.handle(
        _eveningMinuteMeta,
        eveningMinute.isAcceptableOrUnknown(
          data['evening_minute']!,
          _eveningMinuteMeta,
        ),
      );
    }
    if (data.containsKey('notify_before')) {
      context.handle(
        _notifyBeforeMeta,
        notifyBefore.isAcceptableOrUnknown(
          data['notify_before']!,
          _notifyBeforeMeta,
        ),
      );
    }
    if (data.containsKey('before_minutes')) {
      context.handle(
        _beforeMinutesMeta,
        beforeMinutes.isAcceptableOrUnknown(
          data['before_minutes']!,
          _beforeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('notify_rest')) {
      context.handle(
        _notifyRestMeta,
        notifyRest.isAcceptableOrUnknown(data['notify_rest']!, _notifyRestMeta),
      );
    }
    if (data.containsKey('notify_open_session')) {
      context.handle(
        _notifyOpenSessionMeta,
        notifyOpenSession.isAcceptableOrUnknown(
          data['notify_open_session']!,
          _notifyOpenSessionMeta,
        ),
      );
    }
    if (data.containsKey('notify_backup')) {
      context.handle(
        _notifyBackupMeta,
        notifyBackup.isAcceptableOrUnknown(
          data['notify_backup']!,
          _notifyBackupMeta,
        ),
      );
    }
    if (data.containsKey('notify_streak')) {
      context.handle(
        _notifyStreakMeta,
        notifyStreak.isAcceptableOrUnknown(
          data['notify_streak']!,
          _notifyStreakMeta,
        ),
      );
    }
    if (data.containsKey('check_updates')) {
      context.handle(
        _checkUpdatesMeta,
        checkUpdates.isAcceptableOrUnknown(
          data['check_updates']!,
          _checkUpdatesMeta,
        ),
      );
    }
    if (data.containsKey('booking_url')) {
      context.handle(
        _bookingUrlMeta,
        bookingUrl.isAcceptableOrUnknown(data['booking_url']!, _bookingUrlMeta),
      );
    }
    if (data.containsKey('last_update_check_at')) {
      context.handle(
        _lastUpdateCheckAtMeta,
        lastUpdateCheckAt.isAcceptableOrUnknown(
          data['last_update_check_at']!,
          _lastUpdateCheckAtMeta,
        ),
      );
    }
    if (data.containsKey('latest_version')) {
      context.handle(
        _latestVersionMeta,
        latestVersion.isAcceptableOrUnknown(
          data['latest_version']!,
          _latestVersionMeta,
        ),
      );
    }
    if (data.containsKey('notifications_asked')) {
      context.handle(
        _notificationsAskedMeta,
        notificationsAsked.isAcceptableOrUnknown(
          data['notifications_asked']!,
          _notificationsAskedMeta,
        ),
      );
    }
    if (data.containsKey('hr_device_id')) {
      context.handle(
        _hrDeviceIdMeta,
        hrDeviceId.isAcceptableOrUnknown(
          data['hr_device_id']!,
          _hrDeviceIdMeta,
        ),
      );
    }
    if (data.containsKey('hr_device_name')) {
      context.handle(
        _hrDeviceNameMeta,
        hrDeviceName.isAcceptableOrUnknown(
          data['hr_device_name']!,
          _hrDeviceNameMeta,
        ),
      );
    }
    if (data.containsKey('hr_max')) {
      context.handle(
        _hrMaxMeta,
        hrMax.isAcceptableOrUnknown(data['hr_max']!, _hrMaxMeta),
      );
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    }
    if (data.containsKey('hr_warn_bpm')) {
      context.handle(
        _hrWarnBpmMeta,
        hrWarnBpm.isAcceptableOrUnknown(data['hr_warn_bpm']!, _hrWarnBpmMeta),
      );
    }
    if (data.containsKey('hr_pause_bpm')) {
      context.handle(
        _hrPauseBpmMeta,
        hrPauseBpm.isAcceptableOrUnknown(
          data['hr_pause_bpm']!,
          _hrPauseBpmMeta,
        ),
      );
    }
    if (data.containsKey('hr_threshold')) {
      context.handle(
        _hrThresholdMeta,
        hrThreshold.isAcceptableOrUnknown(
          data['hr_threshold']!,
          _hrThresholdMeta,
        ),
      );
    }
    if (data.containsKey('vibration_strength')) {
      context.handle(
        _vibrationStrengthMeta,
        vibrationStrength.isAcceptableOrUnknown(
          data['vibration_strength']!,
          _vibrationStrengthMeta,
        ),
      );
    }
    if (data.containsKey('notify_robot')) {
      context.handle(
        _notifyRobotMeta,
        notifyRobot.isAcceptableOrUnknown(
          data['notify_robot']!,
          _notifyRobotMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettings map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettings(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      defaultSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_sets'],
      )!,
      defaultRestSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_rest_sec'],
      )!,
      restTimerEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rest_timer_enabled'],
      )!,
      vibrationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vibration_enabled'],
      )!,
      keepScreenOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_screen_on'],
      )!,
      autoActivateNext: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_activate_next'],
      )!,
      themeMode: $AppSettingsTableTable.$converterthemeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_mode'],
        )!,
      ),
      lastSelectedPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_selected_plan_id'],
      ),
      lastBackupAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_backup_at'],
      ),
      backupReminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}backup_reminder_days'],
      )!,
      defaultStep: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_step'],
      )!,
      defaultStepUnit: $AppSettingsTableTable.$converterdefaultStepUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_step_unit'],
        )!,
      ),
      notifyEvening: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_evening'],
      )!,
      eveningMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evening_minute'],
      )!,
      notifyBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_before'],
      )!,
      beforeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}before_minutes'],
      )!,
      notifyRest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_rest'],
      )!,
      notifyOpenSession: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_open_session'],
      )!,
      notifyBackup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_backup'],
      )!,
      notifyStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_streak'],
      )!,
      checkUpdates: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_updates'],
      )!,
      bookingUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}booking_url'],
      )!,
      lastUpdateCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_update_check_at'],
      ),
      latestVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_version'],
      ),
      notificationsAsked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_asked'],
      )!,
      hrDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hr_device_id'],
      ),
      hrDeviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hr_device_name'],
      ),
      hrMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_max'],
      ),
      hrThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_threshold'],
      ),
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      ),
      sex: $AppSettingsTableTable.$convertersexn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sex'],
        ),
      ),
      hrWarnBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_warn_bpm'],
      ),
      hrPauseBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hr_pause_bpm'],
      ),
      vibrationStrength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vibration_strength'],
      )!,
      trainingLayout: $AppSettingsTableTable.$convertertrainingLayout.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}training_layout'],
        )!,
      ),
      notifyRobot: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_robot'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }

  static TypeConverter<ThemePreference, String> $converterthemeMode =
      const ThemePreferenceConverter();
  static TypeConverter<WeightUnit, String> $converterdefaultStepUnit =
      const WeightUnitConverter();
  static TypeConverter<Sex, String> $convertersex = const SexConverter();
  static TypeConverter<Sex?, String?> $convertersexn =
      NullAwareTypeConverter.wrap($convertersex);
  static TypeConverter<TrainingLayout, String> $convertertrainingLayout =
      const TrainingLayoutConverter();
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettings> {
  final Value<int> id;
  final Value<int> defaultSets;
  final Value<int> defaultRestSec;
  final Value<bool> restTimerEnabled;
  final Value<bool> vibrationEnabled;
  final Value<bool> keepScreenOn;
  final Value<bool> autoActivateNext;
  final Value<ThemePreference> themeMode;
  final Value<int?> lastSelectedPlanId;
  final Value<DateTime?> lastBackupAt;
  final Value<int> backupReminderDays;
  final Value<double> defaultStep;
  final Value<WeightUnit> defaultStepUnit;
  final Value<bool> notifyEvening;
  final Value<int> eveningMinute;
  final Value<bool> notifyBefore;
  final Value<int> beforeMinutes;
  final Value<bool> notifyRest;
  final Value<bool> notifyOpenSession;
  final Value<bool> notifyBackup;
  final Value<bool> notifyStreak;
  final Value<bool> checkUpdates;
  final Value<String> bookingUrl;
  final Value<DateTime?> lastUpdateCheckAt;
  final Value<String?> latestVersion;
  final Value<bool> notificationsAsked;
  final Value<String?> hrDeviceId;
  final Value<String?> hrDeviceName;
  final Value<int?> hrMax;
  final Value<int?> birthYear;
  final Value<Sex?> sex;
  final Value<int?> hrWarnBpm;
  final Value<int?> hrPauseBpm;
  final Value<int?> hrThreshold;
  final Value<int> vibrationStrength;
  final Value<TrainingLayout> trainingLayout;
  final Value<bool> notifyRobot;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.defaultSets = const Value.absent(),
    this.defaultRestSec = const Value.absent(),
    this.restTimerEnabled = const Value.absent(),
    this.vibrationEnabled = const Value.absent(),
    this.keepScreenOn = const Value.absent(),
    this.autoActivateNext = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lastSelectedPlanId = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.backupReminderDays = const Value.absent(),
    this.defaultStep = const Value.absent(),
    this.defaultStepUnit = const Value.absent(),
    this.notifyEvening = const Value.absent(),
    this.eveningMinute = const Value.absent(),
    this.notifyBefore = const Value.absent(),
    this.beforeMinutes = const Value.absent(),
    this.notifyRest = const Value.absent(),
    this.notifyOpenSession = const Value.absent(),
    this.notifyBackup = const Value.absent(),
    this.notifyStreak = const Value.absent(),
    this.checkUpdates = const Value.absent(),
    this.bookingUrl = const Value.absent(),
    this.lastUpdateCheckAt = const Value.absent(),
    this.latestVersion = const Value.absent(),
    this.notificationsAsked = const Value.absent(),
    this.hrDeviceId = const Value.absent(),
    this.hrDeviceName = const Value.absent(),
    this.hrMax = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.sex = const Value.absent(),
    this.hrWarnBpm = const Value.absent(),
    this.hrPauseBpm = const Value.absent(),
    this.hrThreshold = const Value.absent(),
    this.vibrationStrength = const Value.absent(),
    this.trainingLayout = const Value.absent(),
    this.notifyRobot = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.defaultSets = const Value.absent(),
    this.defaultRestSec = const Value.absent(),
    this.restTimerEnabled = const Value.absent(),
    this.vibrationEnabled = const Value.absent(),
    this.keepScreenOn = const Value.absent(),
    this.autoActivateNext = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.lastSelectedPlanId = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.backupReminderDays = const Value.absent(),
    this.defaultStep = const Value.absent(),
    this.defaultStepUnit = const Value.absent(),
    this.notifyEvening = const Value.absent(),
    this.eveningMinute = const Value.absent(),
    this.notifyBefore = const Value.absent(),
    this.beforeMinutes = const Value.absent(),
    this.notifyRest = const Value.absent(),
    this.notifyOpenSession = const Value.absent(),
    this.notifyBackup = const Value.absent(),
    this.notifyStreak = const Value.absent(),
    this.checkUpdates = const Value.absent(),
    this.bookingUrl = const Value.absent(),
    this.lastUpdateCheckAt = const Value.absent(),
    this.latestVersion = const Value.absent(),
    this.notificationsAsked = const Value.absent(),
    this.hrDeviceId = const Value.absent(),
    this.hrDeviceName = const Value.absent(),
    this.hrMax = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.sex = const Value.absent(),
    this.hrWarnBpm = const Value.absent(),
    this.hrPauseBpm = const Value.absent(),
    this.hrThreshold = const Value.absent(),
    this.vibrationStrength = const Value.absent(),
    this.trainingLayout = const Value.absent(),
    this.notifyRobot = const Value.absent(),
  });
  static Insertable<AppSettings> custom({
    Expression<int>? id,
    Expression<int>? defaultSets,
    Expression<int>? defaultRestSec,
    Expression<bool>? restTimerEnabled,
    Expression<bool>? vibrationEnabled,
    Expression<bool>? keepScreenOn,
    Expression<bool>? autoActivateNext,
    Expression<String>? themeMode,
    Expression<int>? lastSelectedPlanId,
    Expression<DateTime>? lastBackupAt,
    Expression<int>? backupReminderDays,
    Expression<double>? defaultStep,
    Expression<String>? defaultStepUnit,
    Expression<bool>? notifyEvening,
    Expression<int>? eveningMinute,
    Expression<bool>? notifyBefore,
    Expression<int>? beforeMinutes,
    Expression<bool>? notifyRest,
    Expression<bool>? notifyOpenSession,
    Expression<bool>? notifyBackup,
    Expression<bool>? notifyStreak,
    Expression<bool>? checkUpdates,
    Expression<String>? bookingUrl,
    Expression<DateTime>? lastUpdateCheckAt,
    Expression<String>? latestVersion,
    Expression<bool>? notificationsAsked,
    Expression<String>? hrDeviceId,
    Expression<String>? hrDeviceName,
    Expression<int>? hrMax,
    Expression<int>? birthYear,
    Expression<String>? sex,
    Expression<int>? hrWarnBpm,
    Expression<int>? hrPauseBpm,
    Expression<int>? hrThreshold,
    Expression<int>? vibrationStrength,
    Expression<String>? trainingLayout,
    Expression<bool>? notifyRobot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (defaultSets != null) 'default_sets': defaultSets,
      if (defaultRestSec != null) 'default_rest_sec': defaultRestSec,
      if (restTimerEnabled != null) 'rest_timer_enabled': restTimerEnabled,
      if (vibrationEnabled != null) 'vibration_enabled': vibrationEnabled,
      if (keepScreenOn != null) 'keep_screen_on': keepScreenOn,
      if (autoActivateNext != null) 'auto_activate_next': autoActivateNext,
      if (themeMode != null) 'theme_mode': themeMode,
      if (lastSelectedPlanId != null)
        'last_selected_plan_id': lastSelectedPlanId,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (backupReminderDays != null)
        'backup_reminder_days': backupReminderDays,
      if (defaultStep != null) 'default_step': defaultStep,
      if (defaultStepUnit != null) 'default_step_unit': defaultStepUnit,
      if (notifyEvening != null) 'notify_evening': notifyEvening,
      if (eveningMinute != null) 'evening_minute': eveningMinute,
      if (notifyBefore != null) 'notify_before': notifyBefore,
      if (beforeMinutes != null) 'before_minutes': beforeMinutes,
      if (notifyRest != null) 'notify_rest': notifyRest,
      if (notifyOpenSession != null) 'notify_open_session': notifyOpenSession,
      if (notifyBackup != null) 'notify_backup': notifyBackup,
      if (notifyStreak != null) 'notify_streak': notifyStreak,
      if (checkUpdates != null) 'check_updates': checkUpdates,
      if (bookingUrl != null) 'booking_url': bookingUrl,
      if (lastUpdateCheckAt != null) 'last_update_check_at': lastUpdateCheckAt,
      if (latestVersion != null) 'latest_version': latestVersion,
      if (notificationsAsked != null) 'notifications_asked': notificationsAsked,
      if (hrDeviceId != null) 'hr_device_id': hrDeviceId,
      if (hrDeviceName != null) 'hr_device_name': hrDeviceName,
      if (hrMax != null) 'hr_max': hrMax,
      if (birthYear != null) 'birth_year': birthYear,
      if (sex != null) 'sex': sex,
      if (hrWarnBpm != null) 'hr_warn_bpm': hrWarnBpm,
      if (hrPauseBpm != null) 'hr_pause_bpm': hrPauseBpm,
      if (hrThreshold != null) 'hr_threshold': hrThreshold,
      if (vibrationStrength != null) 'vibration_strength': vibrationStrength,
      if (trainingLayout != null) 'training_layout': trainingLayout,
      if (notifyRobot != null) 'notify_robot': notifyRobot,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? defaultSets,
    Value<int>? defaultRestSec,
    Value<bool>? restTimerEnabled,
    Value<bool>? vibrationEnabled,
    Value<bool>? keepScreenOn,
    Value<bool>? autoActivateNext,
    Value<ThemePreference>? themeMode,
    Value<int?>? lastSelectedPlanId,
    Value<DateTime?>? lastBackupAt,
    Value<int>? backupReminderDays,
    Value<double>? defaultStep,
    Value<WeightUnit>? defaultStepUnit,
    Value<bool>? notifyEvening,
    Value<int>? eveningMinute,
    Value<bool>? notifyBefore,
    Value<int>? beforeMinutes,
    Value<bool>? notifyRest,
    Value<bool>? notifyOpenSession,
    Value<bool>? notifyBackup,
    Value<bool>? notifyStreak,
    Value<bool>? checkUpdates,
    Value<String>? bookingUrl,
    Value<DateTime?>? lastUpdateCheckAt,
    Value<String?>? latestVersion,
    Value<bool>? notificationsAsked,
    Value<String?>? hrDeviceId,
    Value<String?>? hrDeviceName,
    Value<int?>? hrMax,
    Value<int?>? birthYear,
    Value<Sex?>? sex,
    Value<int?>? hrWarnBpm,
    Value<int?>? hrPauseBpm,
    Value<int?>? hrThreshold,
    Value<int>? vibrationStrength,
    Value<TrainingLayout>? trainingLayout,
    Value<bool>? notifyRobot,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      defaultSets: defaultSets ?? this.defaultSets,
      defaultRestSec: defaultRestSec ?? this.defaultRestSec,
      restTimerEnabled: restTimerEnabled ?? this.restTimerEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      autoActivateNext: autoActivateNext ?? this.autoActivateNext,
      themeMode: themeMode ?? this.themeMode,
      lastSelectedPlanId: lastSelectedPlanId ?? this.lastSelectedPlanId,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      backupReminderDays: backupReminderDays ?? this.backupReminderDays,
      defaultStep: defaultStep ?? this.defaultStep,
      defaultStepUnit: defaultStepUnit ?? this.defaultStepUnit,
      notifyEvening: notifyEvening ?? this.notifyEvening,
      eveningMinute: eveningMinute ?? this.eveningMinute,
      notifyBefore: notifyBefore ?? this.notifyBefore,
      beforeMinutes: beforeMinutes ?? this.beforeMinutes,
      notifyRest: notifyRest ?? this.notifyRest,
      notifyOpenSession: notifyOpenSession ?? this.notifyOpenSession,
      notifyBackup: notifyBackup ?? this.notifyBackup,
      notifyStreak: notifyStreak ?? this.notifyStreak,
      checkUpdates: checkUpdates ?? this.checkUpdates,
      bookingUrl: bookingUrl ?? this.bookingUrl,
      lastUpdateCheckAt: lastUpdateCheckAt ?? this.lastUpdateCheckAt,
      latestVersion: latestVersion ?? this.latestVersion,
      notificationsAsked: notificationsAsked ?? this.notificationsAsked,
      hrDeviceId: hrDeviceId ?? this.hrDeviceId,
      hrDeviceName: hrDeviceName ?? this.hrDeviceName,
      hrMax: hrMax ?? this.hrMax,
      birthYear: birthYear ?? this.birthYear,
      sex: sex ?? this.sex,
      hrWarnBpm: hrWarnBpm ?? this.hrWarnBpm,
      hrPauseBpm: hrPauseBpm ?? this.hrPauseBpm,
      hrThreshold: hrThreshold ?? this.hrThreshold,
      vibrationStrength: vibrationStrength ?? this.vibrationStrength,
      trainingLayout: trainingLayout ?? this.trainingLayout,
      notifyRobot: notifyRobot ?? this.notifyRobot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (defaultSets.present) {
      map['default_sets'] = Variable<int>(defaultSets.value);
    }
    if (defaultRestSec.present) {
      map['default_rest_sec'] = Variable<int>(defaultRestSec.value);
    }
    if (restTimerEnabled.present) {
      map['rest_timer_enabled'] = Variable<bool>(restTimerEnabled.value);
    }
    if (vibrationEnabled.present) {
      map['vibration_enabled'] = Variable<bool>(vibrationEnabled.value);
    }
    if (keepScreenOn.present) {
      map['keep_screen_on'] = Variable<bool>(keepScreenOn.value);
    }
    if (autoActivateNext.present) {
      map['auto_activate_next'] = Variable<bool>(autoActivateNext.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(
        $AppSettingsTableTable.$converterthemeMode.toSql(themeMode.value),
      );
    }
    if (lastSelectedPlanId.present) {
      map['last_selected_plan_id'] = Variable<int>(lastSelectedPlanId.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt.value);
    }
    if (backupReminderDays.present) {
      map['backup_reminder_days'] = Variable<int>(backupReminderDays.value);
    }
    if (defaultStep.present) {
      map['default_step'] = Variable<double>(defaultStep.value);
    }
    if (defaultStepUnit.present) {
      map['default_step_unit'] = Variable<String>(
        $AppSettingsTableTable.$converterdefaultStepUnit.toSql(
          defaultStepUnit.value,
        ),
      );
    }
    if (notifyEvening.present) {
      map['notify_evening'] = Variable<bool>(notifyEvening.value);
    }
    if (eveningMinute.present) {
      map['evening_minute'] = Variable<int>(eveningMinute.value);
    }
    if (notifyBefore.present) {
      map['notify_before'] = Variable<bool>(notifyBefore.value);
    }
    if (beforeMinutes.present) {
      map['before_minutes'] = Variable<int>(beforeMinutes.value);
    }
    if (notifyRest.present) {
      map['notify_rest'] = Variable<bool>(notifyRest.value);
    }
    if (notifyOpenSession.present) {
      map['notify_open_session'] = Variable<bool>(notifyOpenSession.value);
    }
    if (notifyBackup.present) {
      map['notify_backup'] = Variable<bool>(notifyBackup.value);
    }
    if (notifyStreak.present) {
      map['notify_streak'] = Variable<bool>(notifyStreak.value);
    }
    if (checkUpdates.present) {
      map['check_updates'] = Variable<bool>(checkUpdates.value);
    }
    if (bookingUrl.present) {
      map['booking_url'] = Variable<String>(bookingUrl.value);
    }
    if (lastUpdateCheckAt.present) {
      map['last_update_check_at'] = Variable<DateTime>(lastUpdateCheckAt.value);
    }
    if (latestVersion.present) {
      map['latest_version'] = Variable<String>(latestVersion.value);
    }
    if (notificationsAsked.present) {
      map['notifications_asked'] = Variable<bool>(notificationsAsked.value);
    }
    if (hrDeviceId.present) {
      map['hr_device_id'] = Variable<String>(hrDeviceId.value);
    }
    if (hrDeviceName.present) {
      map['hr_device_name'] = Variable<String>(hrDeviceName.value);
    }
    if (hrMax.present) {
      map['hr_max'] = Variable<int>(hrMax.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(
        $AppSettingsTableTable.$convertersexn.toSql(sex.value),
      );
    }
    if (hrWarnBpm.present) {
      map['hr_warn_bpm'] = Variable<int>(hrWarnBpm.value);
    }
    if (hrPauseBpm.present) {
      map['hr_pause_bpm'] = Variable<int>(hrPauseBpm.value);
    }
    if (hrThreshold.present) {
      map['hr_threshold'] = Variable<int>(hrThreshold.value);
    }
    if (vibrationStrength.present) {
      map['vibration_strength'] = Variable<int>(vibrationStrength.value);
    }
    if (trainingLayout.present) {
      map['training_layout'] = Variable<String>(
        $AppSettingsTableTable.$convertertrainingLayout.toSql(
          trainingLayout.value,
        ),
      );
    }
    if (notifyRobot.present) {
      map['notify_robot'] = Variable<bool>(notifyRobot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('defaultSets: $defaultSets, ')
          ..write('defaultRestSec: $defaultRestSec, ')
          ..write('restTimerEnabled: $restTimerEnabled, ')
          ..write('vibrationEnabled: $vibrationEnabled, ')
          ..write('keepScreenOn: $keepScreenOn, ')
          ..write('autoActivateNext: $autoActivateNext, ')
          ..write('themeMode: $themeMode, ')
          ..write('lastSelectedPlanId: $lastSelectedPlanId, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('backupReminderDays: $backupReminderDays, ')
          ..write('defaultStep: $defaultStep, ')
          ..write('defaultStepUnit: $defaultStepUnit, ')
          ..write('notifyEvening: $notifyEvening, ')
          ..write('eveningMinute: $eveningMinute, ')
          ..write('notifyBefore: $notifyBefore, ')
          ..write('beforeMinutes: $beforeMinutes, ')
          ..write('notifyRest: $notifyRest, ')
          ..write('notifyOpenSession: $notifyOpenSession, ')
          ..write('notifyBackup: $notifyBackup, ')
          ..write('notifyStreak: $notifyStreak, ')
          ..write('checkUpdates: $checkUpdates, ')
          ..write('bookingUrl: $bookingUrl, ')
          ..write('lastUpdateCheckAt: $lastUpdateCheckAt, ')
          ..write('latestVersion: $latestVersion, ')
          ..write('notificationsAsked: $notificationsAsked, ')
          ..write('hrDeviceId: $hrDeviceId, ')
          ..write('hrDeviceName: $hrDeviceName, ')
          ..write('hrMax: $hrMax, ')
          ..write('birthYear: $birthYear, ')
          ..write('sex: $sex, ')
          ..write('hrWarnBpm: $hrWarnBpm, ')
          ..write('hrPauseBpm: $hrPauseBpm, ')
          ..write('hrThreshold: $hrThreshold, ')
          ..write('vibrationStrength: $vibrationStrength, ')
          ..write('trainingLayout: $trainingLayout, ')
          ..write('notifyRobot: $notifyRobot')
          ..write(')'))
        .toString();
  }
}

class _$AppSettingsInsertable implements Insertable<AppSettings> {
  AppSettings _object;
  _$AppSettingsInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(_object.id),
      defaultSets: Value(_object.defaultSets),
      defaultRestSec: Value(_object.defaultRestSec),
      restTimerEnabled: Value(_object.restTimerEnabled),
      vibrationEnabled: Value(_object.vibrationEnabled),
      keepScreenOn: Value(_object.keepScreenOn),
      autoActivateNext: Value(_object.autoActivateNext),
      themeMode: Value(_object.themeMode),
      lastSelectedPlanId: Value(_object.lastSelectedPlanId),
      lastBackupAt: Value(_object.lastBackupAt),
      backupReminderDays: Value(_object.backupReminderDays),
      defaultStep: Value(_object.defaultStep),
      defaultStepUnit: Value(_object.defaultStepUnit),
      notifyEvening: Value(_object.notifyEvening),
      eveningMinute: Value(_object.eveningMinute),
      notifyBefore: Value(_object.notifyBefore),
      beforeMinutes: Value(_object.beforeMinutes),
      notifyRest: Value(_object.notifyRest),
      notifyOpenSession: Value(_object.notifyOpenSession),
      notifyBackup: Value(_object.notifyBackup),
      notifyStreak: Value(_object.notifyStreak),
      checkUpdates: Value(_object.checkUpdates),
      bookingUrl: Value(_object.bookingUrl),
      lastUpdateCheckAt: Value(_object.lastUpdateCheckAt),
      latestVersion: Value(_object.latestVersion),
      notificationsAsked: Value(_object.notificationsAsked),
      hrDeviceId: Value(_object.hrDeviceId),
      hrDeviceName: Value(_object.hrDeviceName),
      hrMax: Value(_object.hrMax),
      birthYear: Value(_object.birthYear),
      sex: Value(_object.sex),
      hrWarnBpm: Value(_object.hrWarnBpm),
      hrPauseBpm: Value(_object.hrPauseBpm),
      hrThreshold: Value(_object.hrThreshold),
      vibrationStrength: Value(_object.vibrationStrength),
      trainingLayout: Value(_object.trainingLayout),
      notifyRobot: Value(_object.notifyRobot),
    ).toColumns(false);
  }
}

extension AppSettingsToInsertable on AppSettings {
  _$AppSettingsInsertable toInsertable() {
    return _$AppSettingsInsertable(this);
  }
}

class $HeartRateSamplesTable extends HeartRateSamples
    with TableInfo<$HeartRateSamplesTable, HeartRateSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartRateSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<int> bpm = GeneratedColumn<int>(
    'bpm',
    aliasedName,
    false,
    check: () => ComparableExpr(bpm).isBetweenValues(20, 255),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sessionId, recordedAt, bpm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_rate_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartRateSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    } else if (isInserting) {
      context.missing(_bpmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartRateSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartRateSample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bpm'],
      )!,
    );
  }

  @override
  $HeartRateSamplesTable createAlias(String alias) {
    return $HeartRateSamplesTable(attachedDatabase, alias);
  }
}

class HeartRateSamplesCompanion extends UpdateCompanion<HeartRateSample> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<DateTime> recordedAt;
  final Value<int> bpm;
  const HeartRateSamplesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.bpm = const Value.absent(),
  });
  HeartRateSamplesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required DateTime recordedAt,
    required int bpm,
  }) : sessionId = Value(sessionId),
       recordedAt = Value(recordedAt),
       bpm = Value(bpm);
  static Insertable<HeartRateSample> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<DateTime>? recordedAt,
    Expression<int>? bpm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (bpm != null) 'bpm': bpm,
    });
  }

  HeartRateSamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<DateTime>? recordedAt,
    Value<int>? bpm,
  }) {
    return HeartRateSamplesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      recordedAt: recordedAt ?? this.recordedAt,
      bpm: bpm ?? this.bpm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<int>(bpm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartRateSamplesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('bpm: $bpm')
          ..write(')'))
        .toString();
  }
}

class _$HeartRateSampleInsertable implements Insertable<HeartRateSample> {
  HeartRateSample _object;
  _$HeartRateSampleInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return HeartRateSamplesCompanion(
      id: Value(_object.id),
      sessionId: Value(_object.sessionId),
      recordedAt: Value(_object.recordedAt),
      bpm: Value(_object.bpm),
    ).toColumns(false);
  }
}

extension HeartRateSampleToInsertable on HeartRateSample {
  _$HeartRateSampleInsertable toInsertable() {
    return _$HeartRateSampleInsertable(this);
  }
}

class $SessionHeartRatesTable extends SessionHeartRates
    with TableInfo<$SessionHeartRatesTable, SessionHeartRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionHeartRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _avgBpmMeta = const VerificationMeta('avgBpm');
  @override
  late final GeneratedColumn<int> avgBpm = GeneratedColumn<int>(
    'avg_bpm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxBpmMeta = const VerificationMeta('maxBpm');
  @override
  late final GeneratedColumn<int> maxBpm = GeneratedColumn<int>(
    'max_bpm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minBpmMeta = const VerificationMeta('minBpm');
  @override
  late final GeneratedColumn<int> minBpm = GeneratedColumn<int>(
    'min_bpm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _histogramMeta = const VerificationMeta(
    'histogram',
  );
  @override
  late final GeneratedColumn<String> histogram = GeneratedColumn<String>(
    'histogram',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _curveMeta = const VerificationMeta('curve');
  @override
  late final GeneratedColumn<String> curve = GeneratedColumn<String>(
    'curve',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recoveryBpmMeta = const VerificationMeta(
    'recoveryBpm',
  );
  @override
  late final GeneratedColumn<int> recoveryBpm = GeneratedColumn<int>(
    'recovery_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    avgBpm,
    maxBpm,
    minBpm,
    seconds,
    histogram,
    curve,
    recoveryBpm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_heart_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionHeartRate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('avg_bpm')) {
      context.handle(
        _avgBpmMeta,
        avgBpm.isAcceptableOrUnknown(data['avg_bpm']!, _avgBpmMeta),
      );
    } else if (isInserting) {
      context.missing(_avgBpmMeta);
    }
    if (data.containsKey('max_bpm')) {
      context.handle(
        _maxBpmMeta,
        maxBpm.isAcceptableOrUnknown(data['max_bpm']!, _maxBpmMeta),
      );
    } else if (isInserting) {
      context.missing(_maxBpmMeta);
    }
    if (data.containsKey('min_bpm')) {
      context.handle(
        _minBpmMeta,
        minBpm.isAcceptableOrUnknown(data['min_bpm']!, _minBpmMeta),
      );
    } else if (isInserting) {
      context.missing(_minBpmMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('histogram')) {
      context.handle(
        _histogramMeta,
        histogram.isAcceptableOrUnknown(data['histogram']!, _histogramMeta),
      );
    } else if (isInserting) {
      context.missing(_histogramMeta);
    }
    if (data.containsKey('curve')) {
      context.handle(
        _curveMeta,
        curve.isAcceptableOrUnknown(data['curve']!, _curveMeta),
      );
    } else if (isInserting) {
      context.missing(_curveMeta);
    }
    if (data.containsKey('recovery_bpm')) {
      context.handle(
        _recoveryBpmMeta,
        recoveryBpm.isAcceptableOrUnknown(
          data['recovery_bpm']!,
          _recoveryBpmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  SessionHeartRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionHeartRate(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      avgBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avg_bpm'],
      )!,
      maxBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_bpm'],
      )!,
      minBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_bpm'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      histogram: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}histogram'],
      )!,
      curve: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}curve'],
      )!,
      recoveryBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recovery_bpm'],
      ),
    );
  }

  @override
  $SessionHeartRatesTable createAlias(String alias) {
    return $SessionHeartRatesTable(attachedDatabase, alias);
  }
}

class SessionHeartRatesCompanion extends UpdateCompanion<SessionHeartRate> {
  final Value<int> sessionId;
  final Value<int> avgBpm;
  final Value<int> maxBpm;
  final Value<int> minBpm;
  final Value<int> seconds;
  final Value<String> histogram;
  final Value<String> curve;
  final Value<int?> recoveryBpm;
  const SessionHeartRatesCompanion({
    this.sessionId = const Value.absent(),
    this.avgBpm = const Value.absent(),
    this.maxBpm = const Value.absent(),
    this.minBpm = const Value.absent(),
    this.seconds = const Value.absent(),
    this.histogram = const Value.absent(),
    this.curve = const Value.absent(),
    this.recoveryBpm = const Value.absent(),
  });
  SessionHeartRatesCompanion.insert({
    this.sessionId = const Value.absent(),
    required int avgBpm,
    required int maxBpm,
    required int minBpm,
    required int seconds,
    required String histogram,
    required String curve,
    this.recoveryBpm = const Value.absent(),
  }) : avgBpm = Value(avgBpm),
       maxBpm = Value(maxBpm),
       minBpm = Value(minBpm),
       seconds = Value(seconds),
       histogram = Value(histogram),
       curve = Value(curve);
  static Insertable<SessionHeartRate> custom({
    Expression<int>? sessionId,
    Expression<int>? avgBpm,
    Expression<int>? maxBpm,
    Expression<int>? minBpm,
    Expression<int>? seconds,
    Expression<String>? histogram,
    Expression<String>? curve,
    Expression<int>? recoveryBpm,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (avgBpm != null) 'avg_bpm': avgBpm,
      if (maxBpm != null) 'max_bpm': maxBpm,
      if (minBpm != null) 'min_bpm': minBpm,
      if (seconds != null) 'seconds': seconds,
      if (histogram != null) 'histogram': histogram,
      if (curve != null) 'curve': curve,
      if (recoveryBpm != null) 'recovery_bpm': recoveryBpm,
    });
  }

  SessionHeartRatesCompanion copyWith({
    Value<int>? sessionId,
    Value<int>? avgBpm,
    Value<int>? maxBpm,
    Value<int>? minBpm,
    Value<int>? seconds,
    Value<String>? histogram,
    Value<String>? curve,
    Value<int?>? recoveryBpm,
  }) {
    return SessionHeartRatesCompanion(
      sessionId: sessionId ?? this.sessionId,
      avgBpm: avgBpm ?? this.avgBpm,
      maxBpm: maxBpm ?? this.maxBpm,
      minBpm: minBpm ?? this.minBpm,
      seconds: seconds ?? this.seconds,
      histogram: histogram ?? this.histogram,
      curve: curve ?? this.curve,
      recoveryBpm: recoveryBpm ?? this.recoveryBpm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (avgBpm.present) {
      map['avg_bpm'] = Variable<int>(avgBpm.value);
    }
    if (maxBpm.present) {
      map['max_bpm'] = Variable<int>(maxBpm.value);
    }
    if (minBpm.present) {
      map['min_bpm'] = Variable<int>(minBpm.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (histogram.present) {
      map['histogram'] = Variable<String>(histogram.value);
    }
    if (curve.present) {
      map['curve'] = Variable<String>(curve.value);
    }
    if (recoveryBpm.present) {
      map['recovery_bpm'] = Variable<int>(recoveryBpm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionHeartRatesCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('avgBpm: $avgBpm, ')
          ..write('maxBpm: $maxBpm, ')
          ..write('minBpm: $minBpm, ')
          ..write('seconds: $seconds, ')
          ..write('histogram: $histogram, ')
          ..write('curve: $curve, ')
          ..write('recoveryBpm: $recoveryBpm')
          ..write(')'))
        .toString();
  }
}

class _$SessionHeartRateInsertable implements Insertable<SessionHeartRate> {
  SessionHeartRate _object;
  _$SessionHeartRateInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return SessionHeartRatesCompanion(
      sessionId: Value(_object.sessionId),
      avgBpm: Value(_object.avgBpm),
      maxBpm: Value(_object.maxBpm),
      minBpm: Value(_object.minBpm),
      seconds: Value(_object.seconds),
      histogram: Value(_object.histogram),
      curve: Value(_object.curve),
      recoveryBpm: Value(_object.recoveryBpm),
    ).toColumns(false);
  }
}

extension SessionHeartRateToInsertable on SessionHeartRate {
  _$SessionHeartRateInsertable toInsertable() {
    return _$SessionHeartRateInsertable(this);
  }
}

class $RobotTableTable extends RobotTable
    with TableInfo<$RobotTableTable, RobotState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RobotTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(RobotState.singletonId),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shortNameMeta = const VerificationMeta(
    'shortName',
  );
  @override
  late final GeneratedColumn<String> shortName = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(shortName.length)
            .isBetweenValues(1, RobotState.maxShortName),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(RobotState.defaultName),
  );
  static const VerificationMeta _longNameMeta = const VerificationMeta(
    'longName',
  );
  @override
  late final GeneratedColumn<String> longName = GeneratedColumn<String>(
    'long_name',
    aliasedName,
    true,
    check: () =>
        ComparableExpr(longName.length)
            .isBetweenValues(1, RobotState.maxNameLength),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _builtAtMeta = const VerificationMeta(
    'builtAt',
  );
  @override
  late final GeneratedColumn<DateTime> builtAt = GeneratedColumn<DateTime>(
    'built_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namedMeta = const VerificationMeta('named');
  @override
  late final GeneratedColumn<bool> named = GeneratedColumn<bool>(
    'named',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("named" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaintJob?, String> paint =
      GeneratedColumn<String>(
        'paint',
        aliasedName,
        true,
        check: () =>
            paint.isIn(const ['steel', 'blue', 'red', 'gold', 'carbon']),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PaintJob?>($RobotTableTable.$converterpaintn);
  @override
  late final GeneratedColumnWithTypeConverter<List<RobotAction?>?, String>
  program = GeneratedColumn<String>(
    'program',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<RobotAction?>?>($RobotTableTable.$converterprogramn);
  @override
  late final GeneratedColumnWithTypeConverter<
    Map<RobotRegion, AttackMod>,
    String
  >
  mods = GeneratedColumn<String>(
    'attack_mods',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  ).withConverter<Map<RobotRegion, AttackMod>>($RobotTableTable.$convertermods);
  @override
  late final GeneratedColumnWithTypeConverter<List<RobotModule>, String>
  passiveSlots = GeneratedColumn<String>(
    'passive_slots',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  ).withConverter<List<RobotModule>>($RobotTableTable.$converterpassiveSlots);
  @override
  late final GeneratedColumnWithTypeConverter<List<RobotModule>, String>
  unlockedModules =
      GeneratedColumn<String>(
        'unlocked_modules',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      ).withConverter<List<RobotModule>>(
        $RobotTableTable.$converterunlockedModules,
      );
  static const VerificationMeta _challengeCodeMeta = const VerificationMeta(
    'challengeCode',
  );
  @override
  late final GeneratedColumn<String> challengeCode = GeneratedColumn<String>(
    'challenge_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _challengeSessionIdMeta =
      const VerificationMeta('challengeSessionId');
  @override
  late final GeneratedColumn<int> challengeSessionId = GeneratedColumn<int>(
    'challenge_session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _challengeFoughtMeta = const VerificationMeta(
    'challengeFought',
  );
  @override
  late final GeneratedColumn<bool> challengeFought = GeneratedColumn<bool>(
    'challenge_beaten',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("challenge_beaten" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shortName,
    longName,
    builtAt,
    named,
    paint,
    program,
    mods,
    passiveSlots,
    unlockedModules,
    challengeCode,
    challengeSessionId,
    challengeFought,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'robot';
  @override
  VerificationContext validateIntegrity(
    Insertable<RobotState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _shortNameMeta,
        shortName.isAcceptableOrUnknown(data['name']!, _shortNameMeta),
      );
    }
    if (data.containsKey('long_name')) {
      context.handle(
        _longNameMeta,
        longName.isAcceptableOrUnknown(data['long_name']!, _longNameMeta),
      );
    }
    if (data.containsKey('built_at')) {
      context.handle(
        _builtAtMeta,
        builtAt.isAcceptableOrUnknown(data['built_at']!, _builtAtMeta),
      );
    } else if (isInserting) {
      context.missing(_builtAtMeta);
    }
    if (data.containsKey('named')) {
      context.handle(
        _namedMeta,
        named.isAcceptableOrUnknown(data['named']!, _namedMeta),
      );
    }
    if (data.containsKey('challenge_code')) {
      context.handle(
        _challengeCodeMeta,
        challengeCode.isAcceptableOrUnknown(
          data['challenge_code']!,
          _challengeCodeMeta,
        ),
      );
    }
    if (data.containsKey('challenge_session_id')) {
      context.handle(
        _challengeSessionIdMeta,
        challengeSessionId.isAcceptableOrUnknown(
          data['challenge_session_id']!,
          _challengeSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('challenge_beaten')) {
      context.handle(
        _challengeFoughtMeta,
        challengeFought.isAcceptableOrUnknown(
          data['challenge_beaten']!,
          _challengeFoughtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RobotState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RobotState.fromDb(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      shortName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      longName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}long_name'],
      ),
      builtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}built_at'],
      )!,
      named: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}named'],
      )!,
      paint: $RobotTableTable.$converterpaintn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}paint'],
        ),
      ),
      program: $RobotTableTable.$converterprogramn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}program'],
        ),
      ),
      mods: $RobotTableTable.$convertermods.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}attack_mods'],
        )!,
      ),
      passiveSlots: $RobotTableTable.$converterpassiveSlots.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}passive_slots'],
        )!,
      ),
      unlockedModules: $RobotTableTable.$converterunlockedModules.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unlocked_modules'],
        )!,
      ),
      challengeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge_code'],
      ),
      challengeSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_session_id'],
      ),
      challengeFought: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}challenge_beaten'],
      )!,
    );
  }

  @override
  $RobotTableTable createAlias(String alias) {
    return $RobotTableTable(attachedDatabase, alias);
  }

  static TypeConverter<PaintJob, String> $converterpaint =
      const PaintJobConverter();
  static TypeConverter<PaintJob?, String?> $converterpaintn =
      NullAwareTypeConverter.wrap($converterpaint);
  static TypeConverter<List<RobotAction?>, String> $converterprogram =
      const RobotProgramConverter();
  static TypeConverter<List<RobotAction?>?, String?> $converterprogramn =
      NullAwareTypeConverter.wrap($converterprogram);
  static TypeConverter<Map<RobotRegion, AttackMod>, String> $convertermods =
      const AttackModsConverter();
  static TypeConverter<List<RobotModule>, String> $converterpassiveSlots =
      const RobotModulesConverter();
  static TypeConverter<List<RobotModule>, String> $converterunlockedModules =
      const RobotModulesConverter();
}

class RobotTableCompanion extends UpdateCompanion<RobotState> {
  final Value<int> id;
  final Value<String> shortName;
  final Value<String?> longName;
  final Value<DateTime> builtAt;
  final Value<bool> named;
  final Value<PaintJob?> paint;
  final Value<List<RobotAction?>?> program;
  final Value<Map<RobotRegion, AttackMod>> mods;
  final Value<List<RobotModule>> passiveSlots;
  final Value<List<RobotModule>> unlockedModules;
  final Value<String?> challengeCode;
  final Value<int?> challengeSessionId;
  final Value<bool> challengeFought;
  const RobotTableCompanion({
    this.id = const Value.absent(),
    this.shortName = const Value.absent(),
    this.longName = const Value.absent(),
    this.builtAt = const Value.absent(),
    this.named = const Value.absent(),
    this.paint = const Value.absent(),
    this.program = const Value.absent(),
    this.mods = const Value.absent(),
    this.passiveSlots = const Value.absent(),
    this.unlockedModules = const Value.absent(),
    this.challengeCode = const Value.absent(),
    this.challengeSessionId = const Value.absent(),
    this.challengeFought = const Value.absent(),
  });
  RobotTableCompanion.insert({
    this.id = const Value.absent(),
    this.shortName = const Value.absent(),
    this.longName = const Value.absent(),
    required DateTime builtAt,
    this.named = const Value.absent(),
    this.paint = const Value.absent(),
    this.program = const Value.absent(),
    this.mods = const Value.absent(),
    this.passiveSlots = const Value.absent(),
    this.unlockedModules = const Value.absent(),
    this.challengeCode = const Value.absent(),
    this.challengeSessionId = const Value.absent(),
    this.challengeFought = const Value.absent(),
  }) : builtAt = Value(builtAt);
  static Insertable<RobotState> custom({
    Expression<int>? id,
    Expression<String>? shortName,
    Expression<String>? longName,
    Expression<DateTime>? builtAt,
    Expression<bool>? named,
    Expression<String>? paint,
    Expression<String>? program,
    Expression<String>? mods,
    Expression<String>? passiveSlots,
    Expression<String>? unlockedModules,
    Expression<String>? challengeCode,
    Expression<int>? challengeSessionId,
    Expression<bool>? challengeFought,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shortName != null) 'name': shortName,
      if (longName != null) 'long_name': longName,
      if (builtAt != null) 'built_at': builtAt,
      if (named != null) 'named': named,
      if (paint != null) 'paint': paint,
      if (program != null) 'program': program,
      if (mods != null) 'attack_mods': mods,
      if (passiveSlots != null) 'passive_slots': passiveSlots,
      if (unlockedModules != null) 'unlocked_modules': unlockedModules,
      if (challengeCode != null) 'challenge_code': challengeCode,
      if (challengeSessionId != null)
        'challenge_session_id': challengeSessionId,
      if (challengeFought != null) 'challenge_beaten': challengeFought,
    });
  }

  RobotTableCompanion copyWith({
    Value<int>? id,
    Value<String>? shortName,
    Value<String?>? longName,
    Value<DateTime>? builtAt,
    Value<bool>? named,
    Value<PaintJob?>? paint,
    Value<List<RobotAction?>?>? program,
    Value<Map<RobotRegion, AttackMod>>? mods,
    Value<List<RobotModule>>? passiveSlots,
    Value<List<RobotModule>>? unlockedModules,
    Value<String?>? challengeCode,
    Value<int?>? challengeSessionId,
    Value<bool>? challengeFought,
  }) {
    return RobotTableCompanion(
      id: id ?? this.id,
      shortName: shortName ?? this.shortName,
      longName: longName ?? this.longName,
      builtAt: builtAt ?? this.builtAt,
      named: named ?? this.named,
      paint: paint ?? this.paint,
      program: program ?? this.program,
      mods: mods ?? this.mods,
      passiveSlots: passiveSlots ?? this.passiveSlots,
      unlockedModules: unlockedModules ?? this.unlockedModules,
      challengeCode: challengeCode ?? this.challengeCode,
      challengeSessionId: challengeSessionId ?? this.challengeSessionId,
      challengeFought: challengeFought ?? this.challengeFought,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (shortName.present) {
      map['name'] = Variable<String>(shortName.value);
    }
    if (longName.present) {
      map['long_name'] = Variable<String>(longName.value);
    }
    if (builtAt.present) {
      map['built_at'] = Variable<DateTime>(builtAt.value);
    }
    if (named.present) {
      map['named'] = Variable<bool>(named.value);
    }
    if (paint.present) {
      map['paint'] = Variable<String>(
        $RobotTableTable.$converterpaintn.toSql(paint.value),
      );
    }
    if (program.present) {
      map['program'] = Variable<String>(
        $RobotTableTable.$converterprogramn.toSql(program.value),
      );
    }
    if (mods.present) {
      map['attack_mods'] = Variable<String>(
        $RobotTableTable.$convertermods.toSql(mods.value),
      );
    }
    if (passiveSlots.present) {
      map['passive_slots'] = Variable<String>(
        $RobotTableTable.$converterpassiveSlots.toSql(passiveSlots.value),
      );
    }
    if (unlockedModules.present) {
      map['unlocked_modules'] = Variable<String>(
        $RobotTableTable.$converterunlockedModules.toSql(unlockedModules.value),
      );
    }
    if (challengeCode.present) {
      map['challenge_code'] = Variable<String>(challengeCode.value);
    }
    if (challengeSessionId.present) {
      map['challenge_session_id'] = Variable<int>(challengeSessionId.value);
    }
    if (challengeFought.present) {
      map['challenge_beaten'] = Variable<bool>(challengeFought.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RobotTableCompanion(')
          ..write('id: $id, ')
          ..write('shortName: $shortName, ')
          ..write('longName: $longName, ')
          ..write('builtAt: $builtAt, ')
          ..write('named: $named, ')
          ..write('paint: $paint, ')
          ..write('program: $program, ')
          ..write('mods: $mods, ')
          ..write('passiveSlots: $passiveSlots, ')
          ..write('unlockedModules: $unlockedModules, ')
          ..write('challengeCode: $challengeCode, ')
          ..write('challengeSessionId: $challengeSessionId, ')
          ..write('challengeFought: $challengeFought')
          ..write(')'))
        .toString();
  }
}

class _$RobotStateInsertable implements Insertable<RobotState> {
  RobotState _object;
  _$RobotStateInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return RobotTableCompanion(
      id: Value(_object.id),
      shortName: Value(_object.shortName),
      longName: Value(_object.longName),
      builtAt: Value(_object.builtAt),
      named: Value(_object.named),
      paint: Value(_object.paint),
      program: Value(_object.program),
      mods: Value(_object.mods),
      passiveSlots: Value(_object.passiveSlots),
      unlockedModules: Value(_object.unlockedModules),
      challengeCode: Value(_object.challengeCode),
      challengeSessionId: Value(_object.challengeSessionId),
      challengeFought: Value(_object.challengeFought),
    ).toColumns(false);
  }
}

extension RobotStateToInsertable on RobotState {
  _$RobotStateInsertable toInsertable() {
    return _$RobotStateInsertable(this);
  }
}

class $RobotBattlesTable extends RobotBattles
    with TableInfo<$RobotBattlesTable, RobotBattle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RobotBattlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _foughtAtMeta = const VerificationMeta(
    'foughtAt',
  );
  @override
  late final GeneratedColumn<DateTime> foughtAt = GeneratedColumn<DateTime>(
    'fought_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedKindMeta = const VerificationMeta(
    'storedKind',
  );
  @override
  late final GeneratedColumn<String> storedKind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => storedKind.isIn(const ['practice', 'nfc', 'qr', 'code']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opponentNameMeta = const VerificationMeta(
    'opponentName',
  );
  @override
  late final GeneratedColumn<String> opponentName = GeneratedColumn<String>(
    'opponent_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opponentCodeMeta = const VerificationMeta(
    'opponentCode',
  );
  @override
  late final GeneratedColumn<String> opponentCode = GeneratedColumn<String>(
    'opponent_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownCodeMeta = const VerificationMeta(
    'ownCode',
  );
  @override
  late final GeneratedColumn<String> ownCode = GeneratedColumn<String>(
    'own_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BattleOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        check: () => outcome.isIn(const ['win', 'loss', 'draw']),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BattleOutcome>($RobotBattlesTable.$converteroutcome);
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<int> rulesVersion = GeneratedColumn<int>(
    'rules_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengeMeta = const VerificationMeta(
    'challenge',
  );
  @override
  late final GeneratedColumn<bool> challenge = GeneratedColumn<bool>(
    'challenge',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("challenge" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    foughtAt,
    storedKind,
    opponentName,
    opponentCode,
    ownCode,
    seed,
    outcome,
    rulesVersion,
    challenge,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'robot_battles';
  @override
  VerificationContext validateIntegrity(
    Insertable<RobotBattle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fought_at')) {
      context.handle(
        _foughtAtMeta,
        foughtAt.isAcceptableOrUnknown(data['fought_at']!, _foughtAtMeta),
      );
    } else if (isInserting) {
      context.missing(_foughtAtMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _storedKindMeta,
        storedKind.isAcceptableOrUnknown(data['kind']!, _storedKindMeta),
      );
    } else if (isInserting) {
      context.missing(_storedKindMeta);
    }
    if (data.containsKey('opponent_name')) {
      context.handle(
        _opponentNameMeta,
        opponentName.isAcceptableOrUnknown(
          data['opponent_name']!,
          _opponentNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opponentNameMeta);
    }
    if (data.containsKey('opponent_code')) {
      context.handle(
        _opponentCodeMeta,
        opponentCode.isAcceptableOrUnknown(
          data['opponent_code']!,
          _opponentCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opponentCodeMeta);
    }
    if (data.containsKey('own_code')) {
      context.handle(
        _ownCodeMeta,
        ownCode.isAcceptableOrUnknown(data['own_code']!, _ownCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_ownCodeMeta);
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rulesVersionMeta);
    }
    if (data.containsKey('challenge')) {
      context.handle(
        _challengeMeta,
        challenge.isAcceptableOrUnknown(data['challenge']!, _challengeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RobotBattle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RobotBattle.fromDb(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      foughtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fought_at'],
      )!,
      storedKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      challenge: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}challenge'],
      )!,
      opponentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opponent_name'],
      )!,
      opponentCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opponent_code'],
      )!,
      ownCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}own_code'],
      )!,
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      )!,
      outcome: $RobotBattlesTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rules_version'],
      )!,
    );
  }

  @override
  $RobotBattlesTable createAlias(String alias) {
    return $RobotBattlesTable(attachedDatabase, alias);
  }

  static TypeConverter<BattleOutcome, String> $converteroutcome =
      const BattleOutcomeConverter();
}

class RobotBattlesCompanion extends UpdateCompanion<RobotBattle> {
  final Value<int> id;
  final Value<DateTime> foughtAt;
  final Value<String> storedKind;
  final Value<String> opponentName;
  final Value<String> opponentCode;
  final Value<String> ownCode;
  final Value<int> seed;
  final Value<BattleOutcome> outcome;
  final Value<int> rulesVersion;
  final Value<bool> challenge;
  const RobotBattlesCompanion({
    this.id = const Value.absent(),
    this.foughtAt = const Value.absent(),
    this.storedKind = const Value.absent(),
    this.opponentName = const Value.absent(),
    this.opponentCode = const Value.absent(),
    this.ownCode = const Value.absent(),
    this.seed = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.challenge = const Value.absent(),
  });
  RobotBattlesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime foughtAt,
    required String storedKind,
    required String opponentName,
    required String opponentCode,
    required String ownCode,
    required int seed,
    required BattleOutcome outcome,
    required int rulesVersion,
    this.challenge = const Value.absent(),
  }) : foughtAt = Value(foughtAt),
       storedKind = Value(storedKind),
       opponentName = Value(opponentName),
       opponentCode = Value(opponentCode),
       ownCode = Value(ownCode),
       seed = Value(seed),
       outcome = Value(outcome),
       rulesVersion = Value(rulesVersion);
  static Insertable<RobotBattle> custom({
    Expression<int>? id,
    Expression<DateTime>? foughtAt,
    Expression<String>? storedKind,
    Expression<String>? opponentName,
    Expression<String>? opponentCode,
    Expression<String>? ownCode,
    Expression<int>? seed,
    Expression<String>? outcome,
    Expression<int>? rulesVersion,
    Expression<bool>? challenge,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (foughtAt != null) 'fought_at': foughtAt,
      if (storedKind != null) 'kind': storedKind,
      if (opponentName != null) 'opponent_name': opponentName,
      if (opponentCode != null) 'opponent_code': opponentCode,
      if (ownCode != null) 'own_code': ownCode,
      if (seed != null) 'seed': seed,
      if (outcome != null) 'outcome': outcome,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (challenge != null) 'challenge': challenge,
    });
  }

  RobotBattlesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? foughtAt,
    Value<String>? storedKind,
    Value<String>? opponentName,
    Value<String>? opponentCode,
    Value<String>? ownCode,
    Value<int>? seed,
    Value<BattleOutcome>? outcome,
    Value<int>? rulesVersion,
    Value<bool>? challenge,
  }) {
    return RobotBattlesCompanion(
      id: id ?? this.id,
      foughtAt: foughtAt ?? this.foughtAt,
      storedKind: storedKind ?? this.storedKind,
      opponentName: opponentName ?? this.opponentName,
      opponentCode: opponentCode ?? this.opponentCode,
      ownCode: ownCode ?? this.ownCode,
      seed: seed ?? this.seed,
      outcome: outcome ?? this.outcome,
      rulesVersion: rulesVersion ?? this.rulesVersion,
      challenge: challenge ?? this.challenge,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (foughtAt.present) {
      map['fought_at'] = Variable<DateTime>(foughtAt.value);
    }
    if (storedKind.present) {
      map['kind'] = Variable<String>(storedKind.value);
    }
    if (opponentName.present) {
      map['opponent_name'] = Variable<String>(opponentName.value);
    }
    if (opponentCode.present) {
      map['opponent_code'] = Variable<String>(opponentCode.value);
    }
    if (ownCode.present) {
      map['own_code'] = Variable<String>(ownCode.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $RobotBattlesTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<int>(rulesVersion.value);
    }
    if (challenge.present) {
      map['challenge'] = Variable<bool>(challenge.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RobotBattlesCompanion(')
          ..write('id: $id, ')
          ..write('foughtAt: $foughtAt, ')
          ..write('storedKind: $storedKind, ')
          ..write('opponentName: $opponentName, ')
          ..write('opponentCode: $opponentCode, ')
          ..write('ownCode: $ownCode, ')
          ..write('seed: $seed, ')
          ..write('outcome: $outcome, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('challenge: $challenge')
          ..write(')'))
        .toString();
  }
}

class _$RobotBattleInsertable implements Insertable<RobotBattle> {
  RobotBattle _object;
  _$RobotBattleInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return RobotBattlesCompanion(
      id: Value(_object.id),
      foughtAt: Value(_object.foughtAt),
      storedKind: Value(_object.storedKind),
      opponentName: Value(_object.opponentName),
      opponentCode: Value(_object.opponentCode),
      ownCode: Value(_object.ownCode),
      seed: Value(_object.seed),
      outcome: Value(_object.outcome),
      rulesVersion: Value(_object.rulesVersion),
      challenge: Value(_object.challenge),
    ).toColumns(false);
  }
}

extension RobotBattleToInsertable on RobotBattle {
  _$RobotBattleInsertable toInsertable() {
    return _$RobotBattleInsertable(this);
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $PlansTable plans = $PlansTable(this);
  late final $PlanGroupsTable planGroups = $PlanGroupsTable(this);
  late final $PlanExercisesTable planExercises = $PlanExercisesTable(this);
  late final $PlanSchedulesTable planSchedules = $PlanSchedulesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SessionSupersetsTable sessionSupersets = $SessionSupersetsTable(
    this,
  );
  late final $SessionExercisesTable sessionExercises = $SessionExercisesTable(
    this,
  );
  late final $SetEntriesTable setEntries = $SetEntriesTable(this);
  late final $BodyWeightEntriesTable bodyWeightEntries =
      $BodyWeightEntriesTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $HeartRateSamplesTable heartRateSamples = $HeartRateSamplesTable(
    this,
  );
  late final $SessionHeartRatesTable sessionHeartRates =
      $SessionHeartRatesTable(this);
  late final $RobotTableTable robotTable = $RobotTableTable(this);
  late final $RobotBattlesTable robotBattles = $RobotBattlesTable(this);
  late final Index exercisesNameUnique = Index(
    'exercises_name_unique',
    'CREATE UNIQUE INDEX exercises_name_unique ON exercises (name COLLATE NOCASE)',
  );
  late final Index plansNameUnique = Index(
    'plans_name_unique',
    'CREATE UNIQUE INDEX plans_name_unique ON plans (name COLLATE NOCASE)',
  );
  late final Index planExercisesPlan = Index(
    'plan_exercises_plan',
    'CREATE INDEX plan_exercises_plan ON plan_exercises (plan_id, position)',
  );
  late final Index planExercisesExercise = Index(
    'plan_exercises_exercise',
    'CREATE INDEX plan_exercises_exercise ON plan_exercises (exercise_id)',
  );
  late final Index planGroupsPlan = Index(
    'plan_groups_plan',
    'CREATE INDEX plan_groups_plan ON plan_groups (plan_id)',
  );
  late final Index planSchedulesDay = Index(
    'plan_schedules_day',
    'CREATE UNIQUE INDEX plan_schedules_day ON plan_schedules (plan_id, weekday)',
  );
  late final Index sessionsStartedAt = Index(
    'sessions_started_at',
    'CREATE INDEX sessions_started_at ON sessions (started_at)',
  );
  late final Index sessionsSingleActive = Index(
    'sessions_single_active',
    'CREATE UNIQUE INDEX sessions_single_active ON sessions ((ended_at IS NULL)) WHERE ended_at IS NULL',
  );
  late final Index sessionExercisesSession = Index(
    'session_exercises_session',
    'CREATE INDEX session_exercises_session ON session_exercises (session_id, position)',
  );
  late final Index sessionExercisesExercise = Index(
    'session_exercises_exercise',
    'CREATE INDEX session_exercises_exercise ON session_exercises (exercise_id)',
  );
  late final Index sessionSupersetsSession = Index(
    'session_supersets_session',
    'CREATE INDEX session_supersets_session ON session_supersets (session_id)',
  );
  late final Index setEntriesSessionExercise = Index(
    'set_entries_session_exercise',
    'CREATE INDEX set_entries_session_exercise ON set_entries (session_exercise_id, set_index)',
  );
  late final Index heartRateSamplesSession = Index(
    'heart_rate_samples_session',
    'CREATE INDEX heart_rate_samples_session ON heart_rate_samples (session_id, recorded_at)',
  );
  late final ExercisesDao exercisesDao = ExercisesDao(this as AppDatabase);
  late final PlansDao plansDao = PlansDao(this as AppDatabase);
  late final SessionsDao sessionsDao = SessionsDao(this as AppDatabase);
  late final BodyWeightDao bodyWeightDao = BodyWeightDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final RobotDao robotDao = RobotDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exercises,
    plans,
    planGroups,
    planExercises,
    planSchedules,
    sessions,
    sessionSupersets,
    sessionExercises,
    setEntries,
    bodyWeightEntries,
    appSettingsTable,
    heartRateSamples,
    sessionHeartRates,
    robotTable,
    robotBattles,
    exercisesNameUnique,
    plansNameUnique,
    planExercisesPlan,
    planExercisesExercise,
    planGroupsPlan,
    planSchedulesDay,
    sessionsStartedAt,
    sessionsSingleActive,
    sessionExercisesSession,
    sessionExercisesExercise,
    sessionSupersetsSession,
    setEntriesSessionExercise,
    heartRateSamplesSession,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_groups', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_exercises', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_supersets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_supersets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_exercises', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('set_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('heart_rate_samples', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_heart_rates', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  Value<int> id,
  required String name,
  required ExerciseType type,
  Value<String?> legacyCategory,
  Value<double> incrementKg,
  Value<int?> restSec,
  required bool includeInStrengthIndex,
  Value<String> notes,
  Value<bool> archived,
  required DateTime createdAt,
  Value<StepMode> stepMode,
  Value<double> incrementLbs,
  Value<double?> levelKg,
  Value<bool> timerCountdown,
  Value<bool> restByHeartRate,
  Value<int?> hrTargetZone,
  Value<int?> hrTargetBpm,
  Value<int?> hrTargetMinutes,
  Value<ExerciseCategory?> category,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<ExerciseType> type,
  Value<String?> legacyCategory,
  Value<double> incrementKg,
  Value<int?> restSec,
  Value<bool> includeInStrengthIndex,
  Value<String> notes,
  Value<bool> archived,
  Value<DateTime> createdAt,
  Value<StepMode> stepMode,
  Value<double> incrementLbs,
  Value<double?> levelKg,
  Value<bool> timerCountdown,
  Value<bool> restByHeartRate,
  Value<int?> hrTargetZone,
  Value<int?> hrTargetBpm,
  Value<int?> hrTargetMinutes,
  Value<ExerciseCategory?> category,
});

final class $$ExercisesTableReferences
    extends BaseReferences<_$AppDatabase, $ExercisesTable, Exercise> {
  $$ExercisesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlanExercisesTable, List<PlanExercise>>
  _planExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planExercises,
    aliasName: 'exercises__id__plan_exercises__exercise_id',
  );

  $$PlanExercisesTableProcessedTableManager get planExercisesRefs {
    final manager = $$PlanExercisesTableTableManager(
      $_db,
      $_db.planExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_planExercisesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'exercises__id__session_exercises__exercise_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseType, ExerciseType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get legacyCategory => $composableBuilder(
    column: $table.legacyCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incrementKg => $composableBuilder(
    column: $table.incrementKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeInStrengthIndex => $composableBuilder(
    column: $table.includeInStrengthIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StepMode, StepMode, String> get stepMode =>
      $composableBuilder(
        column: $table.stepMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get incrementLbs => $composableBuilder(
    column: $table.incrementLbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get levelKg => $composableBuilder(
    column: $table.levelKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get timerCountdown => $composableBuilder(
    column: $table.timerCountdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restByHeartRate => $composableBuilder(
    column: $table.restByHeartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrTargetZone => $composableBuilder(
    column: $table.hrTargetZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrTargetBpm => $composableBuilder(
    column: $table.hrTargetBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrTargetMinutes => $composableBuilder(
    column: $table.hrTargetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseCategory?, ExerciseCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> planExercisesRefs(
    Expression<bool> Function($$PlanExercisesTableFilterComposer f) f,
  ) {
    final $$PlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.planExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legacyCategory => $composableBuilder(
    column: $table.legacyCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incrementKg => $composableBuilder(
    column: $table.incrementKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeInStrengthIndex => $composableBuilder(
    column: $table.includeInStrengthIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepMode => $composableBuilder(
    column: $table.stepMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incrementLbs => $composableBuilder(
    column: $table.incrementLbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get levelKg => $composableBuilder(
    column: $table.levelKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get timerCountdown => $composableBuilder(
    column: $table.timerCountdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restByHeartRate => $composableBuilder(
    column: $table.restByHeartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrTargetZone => $composableBuilder(
    column: $table.hrTargetZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrTargetBpm => $composableBuilder(
    column: $table.hrTargetBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrTargetMinutes => $composableBuilder(
    column: $table.hrTargetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExerciseType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get legacyCategory => $composableBuilder(
    column: $table.legacyCategory,
    builder: (column) => column,
  );

  GeneratedColumn<double> get incrementKg => $composableBuilder(
    column: $table.incrementKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  GeneratedColumn<bool> get includeInStrengthIndex => $composableBuilder(
    column: $table.includeInStrengthIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StepMode, String> get stepMode =>
      $composableBuilder(column: $table.stepMode, builder: (column) => column);

  GeneratedColumn<double> get incrementLbs => $composableBuilder(
    column: $table.incrementLbs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get levelKg =>
      $composableBuilder(column: $table.levelKg, builder: (column) => column);

  GeneratedColumn<bool> get timerCountdown => $composableBuilder(
    column: $table.timerCountdown,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get restByHeartRate => $composableBuilder(
    column: $table.restByHeartRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrTargetZone => $composableBuilder(
    column: $table.hrTargetZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrTargetBpm => $composableBuilder(
    column: $table.hrTargetBpm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrTargetMinutes => $composableBuilder(
    column: $table.hrTargetMinutes,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExerciseCategory?, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  Expression<T> planExercisesRefs<T extends Object>(
    Expression<T> Function($$PlanExercisesTableAnnotationComposer a) f,
  ) {
    final $$PlanExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.planExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTable,
          Exercise,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (Exercise, $$ExercisesTableReferences),
          Exercise,
          PrefetchHooks Function({
            bool planExercisesRefs,
            bool sessionExercisesRefs,
          })
        > {
  $$ExercisesTableTableManager(_$AppDatabase db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ExerciseType> type = const Value.absent(),
                Value<String?> legacyCategory = const Value.absent(),
                Value<double> incrementKg = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                Value<bool> includeInStrengthIndex = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<StepMode> stepMode = const Value.absent(),
                Value<double> incrementLbs = const Value.absent(),
                Value<double?> levelKg = const Value.absent(),
                Value<bool> timerCountdown = const Value.absent(),
                Value<bool> restByHeartRate = const Value.absent(),
                Value<int?> hrTargetZone = const Value.absent(),
                Value<int?> hrTargetBpm = const Value.absent(),
                Value<int?> hrTargetMinutes = const Value.absent(),
                Value<ExerciseCategory?> category = const Value.absent(),
              }) => ExercisesCompanion(
                id: id,
                name: name,
                type: type,
                legacyCategory: legacyCategory,
                incrementKg: incrementKg,
                restSec: restSec,
                includeInStrengthIndex: includeInStrengthIndex,
                notes: notes,
                archived: archived,
                createdAt: createdAt,
                stepMode: stepMode,
                incrementLbs: incrementLbs,
                levelKg: levelKg,
                timerCountdown: timerCountdown,
                restByHeartRate: restByHeartRate,
                hrTargetZone: hrTargetZone,
                hrTargetBpm: hrTargetBpm,
                hrTargetMinutes: hrTargetMinutes,
                category: category,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required ExerciseType type,
                Value<String?> legacyCategory = const Value.absent(),
                Value<double> incrementKg = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                required bool includeInStrengthIndex,
                Value<String> notes = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                Value<StepMode> stepMode = const Value.absent(),
                Value<double> incrementLbs = const Value.absent(),
                Value<double?> levelKg = const Value.absent(),
                Value<bool> timerCountdown = const Value.absent(),
                Value<bool> restByHeartRate = const Value.absent(),
                Value<int?> hrTargetZone = const Value.absent(),
                Value<int?> hrTargetBpm = const Value.absent(),
                Value<int?> hrTargetMinutes = const Value.absent(),
                Value<ExerciseCategory?> category = const Value.absent(),
              }) => ExercisesCompanion.insert(
                id: id,
                name: name,
                type: type,
                legacyCategory: legacyCategory,
                incrementKg: incrementKg,
                restSec: restSec,
                includeInStrengthIndex: includeInStrengthIndex,
                notes: notes,
                archived: archived,
                createdAt: createdAt,
                stepMode: stepMode,
                incrementLbs: incrementLbs,
                levelKg: levelKg,
                timerCountdown: timerCountdown,
                restByHeartRate: restByHeartRate,
                hrTargetZone: hrTargetZone,
                hrTargetBpm: hrTargetBpm,
                hrTargetMinutes: hrTargetMinutes,
                category: category,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, Exercise>(table),
                  $$ExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({planExercisesRefs = false, sessionExercisesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planExercisesRefs) db.planExercises,
                    if (sessionExercisesRefs) db.sessionExercises,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          PlanExercise,
                          $PlanExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._planExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).planExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (sessionExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          SessionExercise,
                          $SessionExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTable,
      Exercise,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (Exercise, $$ExercisesTableReferences),
      Exercise,
      PrefetchHooks Function({
        bool planExercisesRefs,
        bool sessionExercisesRefs,
      })
    >;
typedef $$PlansTableCreateCompanionBuilder = PlansCompanion Function({
  Value<int> id,
  required String name,
  required int position,
  required DateTime createdAt,
  Value<bool> active,
});
typedef $$PlansTableUpdateCompanionBuilder = PlansCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> position,
  Value<DateTime> createdAt,
  Value<bool> active,
});

final class $$PlansTableReferences
    extends BaseReferences<_$AppDatabase, $PlansTable, Plan> {
  $$PlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlanGroupsTable, List<PlanGroup>>
  _planGroupsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planGroups,
    aliasName: 'plans__id__plan_groups__plan_id',
  );

  $$PlanGroupsTableProcessedTableManager get planGroupsRefs {
    final manager = $$PlanGroupsTableTableManager(
      $_db,
      $_db.planGroups,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_planGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanExercisesTable, List<PlanExercise>>
  _planExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planExercises,
    aliasName: 'plans__id__plan_exercises__plan_id',
  );

  $$PlanExercisesTableProcessedTableManager get planExercisesRefs {
    final manager = $$PlanExercisesTableTableManager(
      $_db,
      $_db.planExercises,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_planExercisesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanSchedulesTable, List<PlanScheduleEntry>>
  _planSchedulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planSchedules,
    aliasName: 'plans__id__plan_schedules__plan_id',
  );

  $$PlanSchedulesTableProcessedTableManager get planSchedulesRefs {
    final manager = $$PlanSchedulesTableTableManager(
      $_db,
      $_db.planSchedules,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_planSchedulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'plans__id__sessions__plan_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTableTable, List<AppSettings>>
  _appSettingsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettingsTable,
    aliasName: 'plans__id__app_settings__last_selected_plan_id',
  );

  $$AppSettingsTableTableProcessedTableManager get appSettingsTableRefs {
    final manager =
        $$AppSettingsTableTableTableManager($_db, $_db.appSettingsTable).filter(
          (f) => f.lastSelectedPlanId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _appSettingsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlansTableFilterComposer extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> planGroupsRefs(
    Expression<bool> Function($$PlanGroupsTableFilterComposer f) f,
  ) {
    final $$PlanGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planGroups,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanGroupsTableFilterComposer(
            $db: $db,
            $table: $db.planGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planExercisesRefs(
    Expression<bool> Function($$PlanExercisesTableFilterComposer f) f,
  ) {
    final $$PlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExercises,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.planExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planSchedulesRefs(
    Expression<bool> Function($$PlanSchedulesTableFilterComposer f) f,
  ) {
    final $$PlanSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planSchedules,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.planSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appSettingsTableRefs(
    Expression<bool> Function($$AppSettingsTableTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettingsTable,
      getReferencedColumn: (t) => t.lastSelectedPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableTableFilterComposer(
            $db: $db,
            $table: $db.appSettingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlansTableOrderingComposer
    extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> planGroupsRefs<T extends Object>(
    Expression<T> Function($$PlanGroupsTableAnnotationComposer a) f,
  ) {
    final $$PlanGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planGroups,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.planGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planExercisesRefs<T extends Object>(
    Expression<T> Function($$PlanExercisesTableAnnotationComposer a) f,
  ) {
    final $$PlanExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExercises,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.planExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planSchedulesRefs<T extends Object>(
    Expression<T> Function($$PlanSchedulesTableAnnotationComposer a) f,
  ) {
    final $$PlanSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planSchedules,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.planSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appSettingsTableRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettingsTable,
      getReferencedColumn: (t) => t.lastSelectedPlanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlansTable,
          Plan,
          $$PlansTableFilterComposer,
          $$PlansTableOrderingComposer,
          $$PlansTableAnnotationComposer,
          $$PlansTableCreateCompanionBuilder,
          $$PlansTableUpdateCompanionBuilder,
          (Plan, $$PlansTableReferences),
          Plan,
          PrefetchHooks Function({
            bool planGroupsRefs,
            bool planExercisesRefs,
            bool planSchedulesRefs,
            bool sessionsRefs,
            bool appSettingsTableRefs,
          })
        > {
  $$PlansTableTableManager(_$AppDatabase db, $PlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => PlansCompanion(
                id: id,
                name: name,
                position: position,
                createdAt: createdAt,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int position,
                required DateTime createdAt,
                Value<bool> active = const Value.absent(),
              }) => PlansCompanion.insert(
                id: id,
                name: name,
                position: position,
                createdAt: createdAt,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlansTable, Plan>(table),
                  $$PlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planGroupsRefs = false,
                planExercisesRefs = false,
                planSchedulesRefs = false,
                sessionsRefs = false,
                appSettingsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planGroupsRefs) db.planGroups,
                    if (planExercisesRefs) db.planExercises,
                    if (planSchedulesRefs) db.planSchedules,
                    if (sessionsRefs) db.sessions,
                    if (appSettingsTableRefs) db.appSettingsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planGroupsRefs)
                        await $_getPrefetchedDataByColumns<
                          Plan,
                          $PlansTable,
                          PlanGroup,
                          $PlanGroupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableReferences
                              ._planGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planGroupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Plan,
                          $PlansTable,
                          PlanExercise,
                          $PlanExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableReferences
                              ._planExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planSchedulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Plan,
                          $PlansTable,
                          PlanScheduleEntry,
                          $PlanSchedulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableReferences
                              ._planSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planSchedulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Plan,
                          $PlansTable,
                          Session,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (appSettingsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Plan,
                          $PlansTable,
                          AppSettings,
                          $AppSettingsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableReferences
                              ._appSettingsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'last_selected_plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlansTable,
      Plan,
      $$PlansTableFilterComposer,
      $$PlansTableOrderingComposer,
      $$PlansTableAnnotationComposer,
      $$PlansTableCreateCompanionBuilder,
      $$PlansTableUpdateCompanionBuilder,
      (Plan, $$PlansTableReferences),
      Plan,
      PrefetchHooks Function({
        bool planGroupsRefs,
        bool planExercisesRefs,
        bool planSchedulesRefs,
        bool sessionsRefs,
        bool appSettingsTableRefs,
      })
    >;
typedef $$PlanGroupsTableCreateCompanionBuilder = PlanGroupsCompanion Function({
  Value<int> id,
  required int planId,
  required PlanGroupKind kind,
  Value<int?> restSec,
  Value<int> rotationEvery,
  Value<int?> rotationExerciseId,
  Value<int> rotationDone,
});
typedef $$PlanGroupsTableUpdateCompanionBuilder = PlanGroupsCompanion Function({
  Value<int> id,
  Value<int> planId,
  Value<PlanGroupKind> kind,
  Value<int?> restSec,
  Value<int> rotationEvery,
  Value<int?> rotationExerciseId,
  Value<int> rotationDone,
});

final class $$PlanGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $PlanGroupsTable, PlanGroup> {
  $$PlanGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlansTable _planIdTable(_$AppDatabase db) =>
      db.plans.createAlias('plan_groups__plan_id__plans__id');

  $$PlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<int>('plan_id')!;

    final manager = $$PlansTableTableManager(
      $_db,
      $_db.plans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlanExercisesTable, List<PlanExercise>>
  _planExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planExercises,
    aliasName: 'plan_groups__id__plan_exercises__group_id',
  );

  $$PlanExercisesTableProcessedTableManager get planExercisesRefs {
    final manager = $$PlanExercisesTableTableManager(
      $_db,
      $_db.planExercises,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_planExercisesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlanGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanGroupsTable> {
  $$PlanGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlanGroupKind, PlanGroupKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotationEvery => $composableBuilder(
    column: $table.rotationEvery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotationExerciseId => $composableBuilder(
    column: $table.rotationExerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotationDone => $composableBuilder(
    column: $table.rotationDone,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableFilterComposer get planId {
    final $$PlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableFilterComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> planExercisesRefs(
    Expression<bool> Function($$PlanExercisesTableFilterComposer f) f,
  ) {
    final $$PlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExercises,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.planExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanGroupsTable> {
  $$PlanGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotationEvery => $composableBuilder(
    column: $table.rotationEvery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotationExerciseId => $composableBuilder(
    column: $table.rotationExerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotationDone => $composableBuilder(
    column: $table.rotationDone,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableOrderingComposer get planId {
    final $$PlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableOrderingComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanGroupsTable> {
  $$PlanGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlanGroupKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  GeneratedColumn<int> get rotationEvery => $composableBuilder(
    column: $table.rotationEvery,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rotationExerciseId => $composableBuilder(
    column: $table.rotationExerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rotationDone => $composableBuilder(
    column: $table.rotationDone,
    builder: (column) => column,
  );

  $$PlansTableAnnotationComposer get planId {
    final $$PlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableAnnotationComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> planExercisesRefs<T extends Object>(
    Expression<T> Function($$PlanExercisesTableAnnotationComposer a) f,
  ) {
    final $$PlanExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExercises,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.planExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanGroupsTable,
          PlanGroup,
          $$PlanGroupsTableFilterComposer,
          $$PlanGroupsTableOrderingComposer,
          $$PlanGroupsTableAnnotationComposer,
          $$PlanGroupsTableCreateCompanionBuilder,
          $$PlanGroupsTableUpdateCompanionBuilder,
          (PlanGroup, $$PlanGroupsTableReferences),
          PlanGroup,
          PrefetchHooks Function({bool planId, bool planExercisesRefs})
        > {
  $$PlanGroupsTableTableManager(_$AppDatabase db, $PlanGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> planId = const Value.absent(),
                Value<PlanGroupKind> kind = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                Value<int> rotationEvery = const Value.absent(),
                Value<int?> rotationExerciseId = const Value.absent(),
                Value<int> rotationDone = const Value.absent(),
              }) => PlanGroupsCompanion(
                id: id,
                planId: planId,
                kind: kind,
                restSec: restSec,
                rotationEvery: rotationEvery,
                rotationExerciseId: rotationExerciseId,
                rotationDone: rotationDone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int planId,
                required PlanGroupKind kind,
                Value<int?> restSec = const Value.absent(),
                Value<int> rotationEvery = const Value.absent(),
                Value<int?> rotationExerciseId = const Value.absent(),
                Value<int> rotationDone = const Value.absent(),
              }) => PlanGroupsCompanion.insert(
                id: id,
                planId: planId,
                kind: kind,
                restSec: restSec,
                rotationEvery: rotationEvery,
                rotationExerciseId: rotationExerciseId,
                rotationDone: rotationDone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanGroupsTable, PlanGroup>(table),
                  $$PlanGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false, planExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (planExercisesRefs) db.planExercises,
              ],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$PlanGroupsTableReferences
                            ._planIdTable(db),
                        referencedColumn: $$PlanGroupsTableReferences
                            ._planIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (planExercisesRefs)
                    await $_getPrefetchedDataByColumns<
                      PlanGroup,
                      $PlanGroupsTable,
                      PlanExercise,
                      $PlanExercisesTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlanGroupsTableReferences
                          ._planExercisesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PlanGroupsTableReferences(
                            db,
                            table,
                            p0,
                          ).planExercisesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlanGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanGroupsTable,
      PlanGroup,
      $$PlanGroupsTableFilterComposer,
      $$PlanGroupsTableOrderingComposer,
      $$PlanGroupsTableAnnotationComposer,
      $$PlanGroupsTableCreateCompanionBuilder,
      $$PlanGroupsTableUpdateCompanionBuilder,
      (PlanGroup, $$PlanGroupsTableReferences),
      PlanGroup,
      PrefetchHooks Function({bool planId, bool planExercisesRefs})
    >;
typedef $$PlanExercisesTableCreateCompanionBuilder =
    PlanExercisesCompanion Function({
      Value<int> id,
      required int planId,
      required int exerciseId,
      required int position,
      required int targetSets,
      Value<int?> targetReps,
      Value<int?> targetDurationSec,
      Value<int?> restSec,
      Value<int?> groupId,
    });
typedef $$PlanExercisesTableUpdateCompanionBuilder =
    PlanExercisesCompanion Function({
      Value<int> id,
      Value<int> planId,
      Value<int> exerciseId,
      Value<int> position,
      Value<int> targetSets,
      Value<int?> targetReps,
      Value<int?> targetDurationSec,
      Value<int?> restSec,
      Value<int?> groupId,
    });

final class $$PlanExercisesTableReferences
    extends BaseReferences<_$AppDatabase, $PlanExercisesTable, PlanExercise> {
  $$PlanExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlansTable _planIdTable(_$AppDatabase db) =>
      db.plans.createAlias('plan_exercises__plan_id__plans__id');

  $$PlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<int>('plan_id')!;

    final manager = $$PlansTableTableManager(
      $_db,
      $_db.plans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('plan_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.planGroups.createAlias('plan_exercises__group_id__plan_groups__id');

  $$PlanGroupsTableProcessedTableManager? get groupId {
    final $_column = $_itemColumn<int>('group_id');
    if ($_column == null) return null;
    final manager = $$PlanGroupsTableTableManager(
      $_db,
      $_db.planGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanExercisesTable> {
  $$PlanExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableFilterComposer get planId {
    final $$PlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableFilterComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanGroupsTableFilterComposer get groupId {
    final $$PlanGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.planGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanGroupsTableFilterComposer(
            $db: $db,
            $table: $db.planGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanExercisesTable> {
  $$PlanExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableOrderingComposer get planId {
    final $$PlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableOrderingComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanGroupsTableOrderingComposer get groupId {
    final $$PlanGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.planGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.planGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanExercisesTable> {
  $$PlanExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  $$PlansTableAnnotationComposer get planId {
    final $$PlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableAnnotationComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanGroupsTableAnnotationComposer get groupId {
    final $$PlanGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.planGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.planGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanExercisesTable,
          PlanExercise,
          $$PlanExercisesTableFilterComposer,
          $$PlanExercisesTableOrderingComposer,
          $$PlanExercisesTableAnnotationComposer,
          $$PlanExercisesTableCreateCompanionBuilder,
          $$PlanExercisesTableUpdateCompanionBuilder,
          (PlanExercise, $$PlanExercisesTableReferences),
          PlanExercise,
          PrefetchHooks Function({bool planId, bool exerciseId, bool groupId})
        > {
  $$PlanExercisesTableTableManager(_$AppDatabase db, $PlanExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> planId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
                Value<int?> targetDurationSec = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
              }) => PlanExercisesCompanion(
                id: id,
                planId: planId,
                exerciseId: exerciseId,
                position: position,
                targetSets: targetSets,
                targetReps: targetReps,
                targetDurationSec: targetDurationSec,
                restSec: restSec,
                groupId: groupId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int planId,
                required int exerciseId,
                required int position,
                required int targetSets,
                Value<int?> targetReps = const Value.absent(),
                Value<int?> targetDurationSec = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
              }) => PlanExercisesCompanion.insert(
                id: id,
                planId: planId,
                exerciseId: exerciseId,
                position: position,
                targetSets: targetSets,
                targetReps: targetReps,
                targetDurationSec: targetDurationSec,
                restSec: restSec,
                groupId: groupId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanExercisesTable, PlanExercise>(table),
                  $$PlanExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({planId = false, exerciseId = false, groupId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$PlanExercisesTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$PlanExercisesTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$PlanExercisesTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$PlanExercisesTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$PlanExercisesTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$PlanExercisesTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PlanExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanExercisesTable,
      PlanExercise,
      $$PlanExercisesTableFilterComposer,
      $$PlanExercisesTableOrderingComposer,
      $$PlanExercisesTableAnnotationComposer,
      $$PlanExercisesTableCreateCompanionBuilder,
      $$PlanExercisesTableUpdateCompanionBuilder,
      (PlanExercise, $$PlanExercisesTableReferences),
      PlanExercise,
      PrefetchHooks Function({bool planId, bool exerciseId, bool groupId})
    >;
typedef $$PlanSchedulesTableCreateCompanionBuilder =
    PlanSchedulesCompanion Function({
      Value<int> id,
      required int planId,
      required int weekday,
      required int minuteOfDay,
    });
typedef $$PlanSchedulesTableUpdateCompanionBuilder =
    PlanSchedulesCompanion Function({
      Value<int> id,
      Value<int> planId,
      Value<int> weekday,
      Value<int> minuteOfDay,
    });

final class $$PlanSchedulesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PlanSchedulesTable, PlanScheduleEntry> {
  $$PlanSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlansTable _planIdTable(_$AppDatabase db) =>
      db.plans.createAlias('plan_schedules__plan_id__plans__id');

  $$PlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<int>('plan_id')!;

    final manager = $$PlansTableTableManager(
      $_db,
      $_db.plans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanSchedulesTable> {
  $$PlanSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableFilterComposer get planId {
    final $$PlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableFilterComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanSchedulesTable> {
  $$PlanSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableOrderingComposer get planId {
    final $$PlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableOrderingComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanSchedulesTable> {
  $$PlanSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  $$PlansTableAnnotationComposer get planId {
    final $$PlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableAnnotationComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanSchedulesTable,
          PlanScheduleEntry,
          $$PlanSchedulesTableFilterComposer,
          $$PlanSchedulesTableOrderingComposer,
          $$PlanSchedulesTableAnnotationComposer,
          $$PlanSchedulesTableCreateCompanionBuilder,
          $$PlanSchedulesTableUpdateCompanionBuilder,
          (PlanScheduleEntry, $$PlanSchedulesTableReferences),
          PlanScheduleEntry,
          PrefetchHooks Function({bool planId})
        > {
  $$PlanSchedulesTableTableManager(_$AppDatabase db, $PlanSchedulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> planId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
              }) => PlanSchedulesCompanion(
                id: id,
                planId: planId,
                weekday: weekday,
                minuteOfDay: minuteOfDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int planId,
                required int weekday,
                required int minuteOfDay,
              }) => PlanSchedulesCompanion.insert(
                id: id,
                planId: planId,
                weekday: weekday,
                minuteOfDay: minuteOfDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanSchedulesTable, PlanScheduleEntry>(table),
                  $$PlanSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$PlanSchedulesTableReferences
                            ._planIdTable(db),
                        referencedColumn: $$PlanSchedulesTableReferences
                            ._planIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlanSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanSchedulesTable,
      PlanScheduleEntry,
      $$PlanSchedulesTableFilterComposer,
      $$PlanSchedulesTableOrderingComposer,
      $$PlanSchedulesTableAnnotationComposer,
      $$PlanSchedulesTableCreateCompanionBuilder,
      $$PlanSchedulesTableUpdateCompanionBuilder,
      (PlanScheduleEntry, $$PlanSchedulesTableReferences),
      PlanScheduleEntry,
      PrefetchHooks Function({bool planId})
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<int?> planId,
  Value<String?> planNameSnapshot,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  Value<String> notes,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<int?> planId,
  Value<String?> planNameSnapshot,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<String> notes,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlansTable _planIdTable(_$AppDatabase db) =>
      db.plans.createAlias('sessions__plan_id__plans__id');

  $$PlansTableProcessedTableManager? get planId {
    final $_column = $_itemColumn<int>('plan_id');
    if ($_column == null) return null;
    final manager = $$PlansTableTableManager(
      $_db,
      $_db.plans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionSupersetsTable, List<SessionSuperset>>
  _sessionSupersetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionSupersets,
    aliasName: 'sessions__id__session_supersets__session_id',
  );

  $$SessionSupersetsTableProcessedTableManager get sessionSupersetsRefs {
    final manager = $$SessionSupersetsTableTableManager(
      $_db,
      $_db.sessionSupersets,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionSupersetsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'sessions__id__session_exercises__session_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HeartRateSamplesTable, List<HeartRateSample>>
  _heartRateSamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.heartRateSamples,
    aliasName: 'sessions__id__heart_rate_samples__session_id',
  );

  $$HeartRateSamplesTableProcessedTableManager get heartRateSamplesRefs {
    final manager = $$HeartRateSamplesTableTableManager(
      $_db,
      $_db.heartRateSamples,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _heartRateSamplesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionHeartRatesTable, List<SessionHeartRate>>
  _sessionHeartRatesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionHeartRates,
        aliasName: 'sessions__id__session_heart_rates__session_id',
      );

  $$SessionHeartRatesTableProcessedTableManager get sessionHeartRatesRefs {
    final manager = $$SessionHeartRatesTableTableManager(
      $_db,
      $_db.sessionHeartRates,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionHeartRatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planNameSnapshot => $composableBuilder(
    column: $table.planNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableFilterComposer get planId {
    final $$PlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableFilterComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionSupersetsRefs(
    Expression<bool> Function($$SessionSupersetsTableFilterComposer f) f,
  ) {
    final $$SessionSupersetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSupersets,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSupersetsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSupersets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> heartRateSamplesRefs(
    Expression<bool> Function($$HeartRateSamplesTableFilterComposer f) f,
  ) {
    final $$HeartRateSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.heartRateSamples,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeartRateSamplesTableFilterComposer(
            $db: $db,
            $table: $db.heartRateSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionHeartRatesRefs(
    Expression<bool> Function($$SessionHeartRatesTableFilterComposer f) f,
  ) {
    final $$SessionHeartRatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionHeartRates,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionHeartRatesTableFilterComposer(
            $db: $db,
            $table: $db.sessionHeartRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planNameSnapshot => $composableBuilder(
    column: $table.planNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableOrderingComposer get planId {
    final $$PlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableOrderingComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get planNameSnapshot => $composableBuilder(
    column: $table.planNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PlansTableAnnotationComposer get planId {
    final $$PlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableAnnotationComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionSupersetsRefs<T extends Object>(
    Expression<T> Function($$SessionSupersetsTableAnnotationComposer a) f,
  ) {
    final $$SessionSupersetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSupersets,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSupersetsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSupersets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> heartRateSamplesRefs<T extends Object>(
    Expression<T> Function($$HeartRateSamplesTableAnnotationComposer a) f,
  ) {
    final $$HeartRateSamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.heartRateSamples,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeartRateSamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.heartRateSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionHeartRatesRefs<T extends Object>(
    Expression<T> Function($$SessionHeartRatesTableAnnotationComposer a) f,
  ) {
    final $$SessionHeartRatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sessionHeartRates,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SessionHeartRatesTableAnnotationComposer(
                $db: $db,
                $table: $db.sessionHeartRates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool planId,
            bool sessionSupersetsRefs,
            bool sessionExercisesRefs,
            bool heartRateSamplesRefs,
            bool sessionHeartRatesRefs,
          })
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> planId = const Value.absent(),
                Value<String?> planNameSnapshot = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> notes = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                planId: planId,
                planNameSnapshot: planNameSnapshot,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> planId = const Value.absent(),
                Value<String?> planNameSnapshot = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> notes = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                planId: planId,
                planNameSnapshot: planNameSnapshot,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                sessionSupersetsRefs = false,
                sessionExercisesRefs = false,
                heartRateSamplesRefs = false,
                sessionHeartRatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionSupersetsRefs) db.sessionSupersets,
                    if (sessionExercisesRefs) db.sessionExercises,
                    if (heartRateSamplesRefs) db.heartRateSamples,
                    if (sessionHeartRatesRefs) db.sessionHeartRates,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$SessionsTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$SessionsTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionSupersetsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionSuperset,
                          $SessionSupersetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionSupersetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionSupersetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (sessionExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionExercise,
                          $SessionExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (heartRateSamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          HeartRateSample,
                          $HeartRateSamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._heartRateSamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).heartRateSamplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (sessionHeartRatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionHeartRate,
                          $SessionHeartRatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionHeartRatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionHeartRatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({
        bool planId,
        bool sessionSupersetsRefs,
        bool sessionExercisesRefs,
        bool heartRateSamplesRefs,
        bool sessionHeartRatesRefs,
      })
    >;
typedef $$SessionSupersetsTableCreateCompanionBuilder =
    SessionSupersetsCompanion Function({
      Value<int> id,
      required int sessionId,
      Value<int?> restSec,
    });
typedef $$SessionSupersetsTableUpdateCompanionBuilder =
    SessionSupersetsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int?> restSec,
    });

final class $$SessionSupersetsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionSupersetsTable, SessionSuperset> {
  $$SessionSupersetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('session_supersets__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'session_supersets__id__session_exercises__superset_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.supersetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionSupersetsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionSupersetsTable> {
  $$SessionSupersetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.supersetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionSupersetsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionSupersetsTable> {
  $$SessionSupersetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSupersetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionSupersetsTable> {
  $$SessionSupersetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.supersetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionSupersetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionSupersetsTable,
          SessionSuperset,
          $$SessionSupersetsTableFilterComposer,
          $$SessionSupersetsTableOrderingComposer,
          $$SessionSupersetsTableAnnotationComposer,
          $$SessionSupersetsTableCreateCompanionBuilder,
          $$SessionSupersetsTableUpdateCompanionBuilder,
          (SessionSuperset, $$SessionSupersetsTableReferences),
          SessionSuperset,
          PrefetchHooks Function({bool sessionId, bool sessionExercisesRefs})
        > {
  $$SessionSupersetsTableTableManager(
    _$AppDatabase db,
    $SessionSupersetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSupersetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSupersetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionSupersetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
              }) => SessionSupersetsCompanion(
                id: id,
                sessionId: sessionId,
                restSec: restSec,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                Value<int?> restSec = const Value.absent(),
              }) => SessionSupersetsCompanion.insert(
                id: id,
                sessionId: sessionId,
                restSec: restSec,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionSupersetsTable, SessionSuperset>(table),
                  $$SessionSupersetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionId = false, sessionExercisesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionExercisesRefs) db.sessionExercises,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$SessionSupersetsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$SessionSupersetsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionSuperset,
                          $SessionSupersetsTable,
                          SessionExercise,
                          $SessionExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionSupersetsTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionSupersetsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'superset_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionSupersetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionSupersetsTable,
      SessionSuperset,
      $$SessionSupersetsTableFilterComposer,
      $$SessionSupersetsTableOrderingComposer,
      $$SessionSupersetsTableAnnotationComposer,
      $$SessionSupersetsTableCreateCompanionBuilder,
      $$SessionSupersetsTableUpdateCompanionBuilder,
      (SessionSuperset, $$SessionSupersetsTableReferences),
      SessionSuperset,
      PrefetchHooks Function({bool sessionId, bool sessionExercisesRefs})
    >;
typedef $$SessionExercisesTableCreateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<int> id,
      required int sessionId,
      required int exerciseId,
      required int position,
      required int targetSets,
      Value<int?> targetReps,
      Value<int?> targetDurationSec,
      Value<int?> restSec,
      required SessionExerciseStatus status,
      Value<DateTime?> completedAt,
      Value<int?> supersetId,
      Value<int?> hrAvg,
      Value<int?> hrMax,
    });
typedef $$SessionExercisesTableUpdateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int> exerciseId,
      Value<int> position,
      Value<int> targetSets,
      Value<int?> targetReps,
      Value<int?> targetDurationSec,
      Value<int?> restSec,
      Value<SessionExerciseStatus> status,
      Value<DateTime?> completedAt,
      Value<int?> supersetId,
      Value<int?> hrAvg,
      Value<int?> hrMax,
    });

final class $$SessionExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionExercisesTable, SessionExercise> {
  $$SessionExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('session_exercises__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('session_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SessionSupersetsTable _supersetIdTable(_$AppDatabase db) => db
      .sessionSupersets
      .createAlias('session_exercises__superset_id__session_supersets__id');

  $$SessionSupersetsTableProcessedTableManager? get supersetId {
    final $_column = $_itemColumn<int>('superset_id');
    if ($_column == null) return null;
    final manager = $$SessionSupersetsTableTableManager(
      $_db,
      $_db.sessionSupersets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_supersetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SetEntriesTable, List<SetEntry>>
  _setEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.setEntries,
    aliasName: 'session_exercises__id__set_entries__session_exercise_id',
  );

  $$SetEntriesTableProcessedTableManager get setEntriesRefs {
    final manager = $$SetEntriesTableTableManager(
      $_db,
      $_db.setEntries,
    ).filter((f) => f.sessionExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_setEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    SessionExerciseStatus,
    SessionExerciseStatus,
    String
  >
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrAvg => $composableBuilder(
    column: $table.hrAvg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrMax => $composableBuilder(
    column: $table.hrMax,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionSupersetsTableFilterComposer get supersetId {
    final $$SessionSupersetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supersetId,
      referencedTable: $db.sessionSupersets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSupersetsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSupersets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> setEntriesRefs(
    Expression<bool> Function($$SetEntriesTableFilterComposer f) f,
  ) {
    final $$SetEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setEntries,
      getReferencedColumn: (t) => t.sessionExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetEntriesTableFilterComposer(
            $db: $db,
            $table: $db.setEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSec => $composableBuilder(
    column: $table.restSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrAvg => $composableBuilder(
    column: $table.hrAvg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrMax => $composableBuilder(
    column: $table.hrMax,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionSupersetsTableOrderingComposer get supersetId {
    final $$SessionSupersetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supersetId,
      referencedTable: $db.sessionSupersets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSupersetsTableOrderingComposer(
            $db: $db,
            $table: $db.sessionSupersets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SessionExerciseStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrAvg =>
      $composableBuilder(column: $table.hrAvg, builder: (column) => column);

  GeneratedColumn<int> get hrMax =>
      $composableBuilder(column: $table.hrMax, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionSupersetsTableAnnotationComposer get supersetId {
    final $$SessionSupersetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.supersetId,
      referencedTable: $db.sessionSupersets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSupersetsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionSupersets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> setEntriesRefs<T extends Object>(
    Expression<T> Function($$SetEntriesTableAnnotationComposer a) f,
  ) {
    final $$SetEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setEntries,
      getReferencedColumn: (t) => t.sessionExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.setEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionExercisesTable,
          SessionExercise,
          $$SessionExercisesTableFilterComposer,
          $$SessionExercisesTableOrderingComposer,
          $$SessionExercisesTableAnnotationComposer,
          $$SessionExercisesTableCreateCompanionBuilder,
          $$SessionExercisesTableUpdateCompanionBuilder,
          (SessionExercise, $$SessionExercisesTableReferences),
          SessionExercise,
          PrefetchHooks Function({
            bool sessionId,
            bool exerciseId,
            bool supersetId,
            bool setEntriesRefs,
          })
        > {
  $$SessionExercisesTableTableManager(
    _$AppDatabase db,
    $SessionExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
                Value<int?> targetDurationSec = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                Value<SessionExerciseStatus> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int?> supersetId = const Value.absent(),
                Value<int?> hrAvg = const Value.absent(),
                Value<int?> hrMax = const Value.absent(),
              }) => SessionExercisesCompanion(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                position: position,
                targetSets: targetSets,
                targetReps: targetReps,
                targetDurationSec: targetDurationSec,
                restSec: restSec,
                status: status,
                completedAt: completedAt,
                supersetId: supersetId,
                hrAvg: hrAvg,
                hrMax: hrMax,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required int exerciseId,
                required int position,
                required int targetSets,
                Value<int?> targetReps = const Value.absent(),
                Value<int?> targetDurationSec = const Value.absent(),
                Value<int?> restSec = const Value.absent(),
                required SessionExerciseStatus status,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int?> supersetId = const Value.absent(),
                Value<int?> hrAvg = const Value.absent(),
                Value<int?> hrMax = const Value.absent(),
              }) => SessionExercisesCompanion.insert(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                position: position,
                targetSets: targetSets,
                targetReps: targetReps,
                targetDurationSec: targetDurationSec,
                restSec: restSec,
                status: status,
                completedAt: completedAt,
                supersetId: supersetId,
                hrAvg: hrAvg,
                hrMax: hrMax,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionExercisesTable, SessionExercise>(table),
                  $$SessionExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                exerciseId = false,
                supersetId = false,
                setEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (setEntriesRefs) db.setEntries],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (supersetId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.supersetId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._supersetIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._supersetIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (setEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionExercise,
                          $SessionExercisesTable,
                          SetEntry,
                          $SetEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionExercisesTableReferences
                              ._setEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).setEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionExercisesTable,
      SessionExercise,
      $$SessionExercisesTableFilterComposer,
      $$SessionExercisesTableOrderingComposer,
      $$SessionExercisesTableAnnotationComposer,
      $$SessionExercisesTableCreateCompanionBuilder,
      $$SessionExercisesTableUpdateCompanionBuilder,
      (SessionExercise, $$SessionExercisesTableReferences),
      SessionExercise,
      PrefetchHooks Function({
        bool sessionId,
        bool exerciseId,
        bool supersetId,
        bool setEntriesRefs,
      })
    >;
typedef $$SetEntriesTableCreateCompanionBuilder = SetEntriesCompanion Function({
  Value<int> id,
  required int sessionExerciseId,
  required int setIndex,
  Value<double?> weightKg,
  Value<int?> reps,
  Value<int?> durationSec,
  Value<bool> isWarmup,
  required DateTime completedAt,
  Value<int?> hrAvg,
  Value<int?> hrPeak,
  Value<int?> hrTargetSec,
});
typedef $$SetEntriesTableUpdateCompanionBuilder = SetEntriesCompanion Function({
  Value<int> id,
  Value<int> sessionExerciseId,
  Value<int> setIndex,
  Value<double?> weightKg,
  Value<int?> reps,
  Value<int?> durationSec,
  Value<bool> isWarmup,
  Value<DateTime> completedAt,
  Value<int?> hrAvg,
  Value<int?> hrPeak,
  Value<int?> hrTargetSec,
});

final class $$SetEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $SetEntriesTable, SetEntry> {
  $$SetEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionExercisesTable _sessionExerciseIdTable(_$AppDatabase db) => db
      .sessionExercises
      .createAlias('set_entries__session_exercise_id__session_exercises__id');

  $$SessionExercisesTableProcessedTableManager get sessionExerciseId {
    final $_column = $_itemColumn<int>('session_exercise_id')!;

    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SetEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SetEntriesTable> {
  $$SetEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrAvg => $composableBuilder(
    column: $table.hrAvg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrPeak => $composableBuilder(
    column: $table.hrPeak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrTargetSec => $composableBuilder(
    column: $table.hrTargetSec,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionExercisesTableFilterComposer get sessionExerciseId {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SetEntriesTable> {
  $$SetEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrAvg => $composableBuilder(
    column: $table.hrAvg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrPeak => $composableBuilder(
    column: $table.hrPeak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrTargetSec => $composableBuilder(
    column: $table.hrTargetSec,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionExercisesTableOrderingComposer get sessionExerciseId {
    final $$SessionExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetEntriesTable> {
  $$SetEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isWarmup =>
      $composableBuilder(column: $table.isWarmup, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrAvg =>
      $composableBuilder(column: $table.hrAvg, builder: (column) => column);

  GeneratedColumn<int> get hrPeak =>
      $composableBuilder(column: $table.hrPeak, builder: (column) => column);

  GeneratedColumn<int> get hrTargetSec => $composableBuilder(
    column: $table.hrTargetSec,
    builder: (column) => column,
  );

  $$SessionExercisesTableAnnotationComposer get sessionExerciseId {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SetEntriesTable,
          SetEntry,
          $$SetEntriesTableFilterComposer,
          $$SetEntriesTableOrderingComposer,
          $$SetEntriesTableAnnotationComposer,
          $$SetEntriesTableCreateCompanionBuilder,
          $$SetEntriesTableUpdateCompanionBuilder,
          (SetEntry, $$SetEntriesTableReferences),
          SetEntry,
          PrefetchHooks Function({bool sessionExerciseId})
        > {
  $$SetEntriesTableTableManager(_$AppDatabase db, $SetEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionExerciseId = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int?> hrAvg = const Value.absent(),
                Value<int?> hrPeak = const Value.absent(),
                Value<int?> hrTargetSec = const Value.absent(),
              }) => SetEntriesCompanion(
                id: id,
                sessionExerciseId: sessionExerciseId,
                setIndex: setIndex,
                weightKg: weightKg,
                reps: reps,
                durationSec: durationSec,
                isWarmup: isWarmup,
                completedAt: completedAt,
                hrAvg: hrAvg,
                hrPeak: hrPeak,
                hrTargetSec: hrTargetSec,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionExerciseId,
                required int setIndex,
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSec = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                required DateTime completedAt,
                Value<int?> hrAvg = const Value.absent(),
                Value<int?> hrPeak = const Value.absent(),
                Value<int?> hrTargetSec = const Value.absent(),
              }) => SetEntriesCompanion.insert(
                id: id,
                sessionExerciseId: sessionExerciseId,
                setIndex: setIndex,
                weightKg: weightKg,
                reps: reps,
                durationSec: durationSec,
                isWarmup: isWarmup,
                completedAt: completedAt,
                hrAvg: hrAvg,
                hrPeak: hrPeak,
                hrTargetSec: hrTargetSec,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SetEntriesTable, SetEntry>(table),
                  $$SetEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionExerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionExerciseId,
                        referencedTable: $$SetEntriesTableReferences
                            ._sessionExerciseIdTable(db),
                        referencedColumn: $$SetEntriesTableReferences
                            ._sessionExerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SetEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SetEntriesTable,
      SetEntry,
      $$SetEntriesTableFilterComposer,
      $$SetEntriesTableOrderingComposer,
      $$SetEntriesTableAnnotationComposer,
      $$SetEntriesTableCreateCompanionBuilder,
      $$SetEntriesTableUpdateCompanionBuilder,
      (SetEntry, $$SetEntriesTableReferences),
      SetEntry,
      PrefetchHooks Function({bool sessionExerciseId})
    >;
typedef $$BodyWeightEntriesTableCreateCompanionBuilder =
    BodyWeightEntriesCompanion Function({
      Value<int> id,
      required LocalDate date,
      required double weightKg,
      required DateTime createdAt,
      Value<double?> musclePct,
      Value<double?> fatPct,
      Value<double?> waterPct,
      Value<double?> boneKg,
    });
typedef $$BodyWeightEntriesTableUpdateCompanionBuilder =
    BodyWeightEntriesCompanion Function({
      Value<int> id,
      Value<LocalDate> date,
      Value<double> weightKg,
      Value<DateTime> createdAt,
      Value<double?> musclePct,
      Value<double?> fatPct,
      Value<double?> waterPct,
      Value<double?> boneKg,
    });

class $$BodyWeightEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $BodyWeightEntriesTable> {
  $$BodyWeightEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get musclePct => $composableBuilder(
    column: $table.musclePct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatPct => $composableBuilder(
    column: $table.fatPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterPct => $composableBuilder(
    column: $table.waterPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get boneKg => $composableBuilder(
    column: $table.boneKg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyWeightEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyWeightEntriesTable> {
  $$BodyWeightEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get musclePct => $composableBuilder(
    column: $table.musclePct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatPct => $composableBuilder(
    column: $table.fatPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterPct => $composableBuilder(
    column: $table.waterPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get boneKg => $composableBuilder(
    column: $table.boneKg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyWeightEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyWeightEntriesTable> {
  $$BodyWeightEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<double> get musclePct =>
      $composableBuilder(column: $table.musclePct, builder: (column) => column);

  GeneratedColumn<double> get fatPct =>
      $composableBuilder(column: $table.fatPct, builder: (column) => column);

  GeneratedColumn<double> get waterPct =>
      $composableBuilder(column: $table.waterPct, builder: (column) => column);

  GeneratedColumn<double> get boneKg =>
      $composableBuilder(column: $table.boneKg, builder: (column) => column);
}

class $$BodyWeightEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyWeightEntriesTable,
          BodyWeightEntry,
          $$BodyWeightEntriesTableFilterComposer,
          $$BodyWeightEntriesTableOrderingComposer,
          $$BodyWeightEntriesTableAnnotationComposer,
          $$BodyWeightEntriesTableCreateCompanionBuilder,
          $$BodyWeightEntriesTableUpdateCompanionBuilder,
          (
            BodyWeightEntry,
            BaseReferences<
              _$AppDatabase,
              $BodyWeightEntriesTable,
              BodyWeightEntry
            >,
          ),
          BodyWeightEntry,
          PrefetchHooks Function()
        > {
  $$BodyWeightEntriesTableTableManager(
    _$AppDatabase db,
    $BodyWeightEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyWeightEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyWeightEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyWeightEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<double?> musclePct = const Value.absent(),
                Value<double?> fatPct = const Value.absent(),
                Value<double?> waterPct = const Value.absent(),
                Value<double?> boneKg = const Value.absent(),
              }) => BodyWeightEntriesCompanion(
                id: id,
                date: date,
                weightKg: weightKg,
                createdAt: createdAt,
                musclePct: musclePct,
                fatPct: fatPct,
                waterPct: waterPct,
                boneKg: boneKg,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required LocalDate date,
                required double weightKg,
                required DateTime createdAt,
                Value<double?> musclePct = const Value.absent(),
                Value<double?> fatPct = const Value.absent(),
                Value<double?> waterPct = const Value.absent(),
                Value<double?> boneKg = const Value.absent(),
              }) => BodyWeightEntriesCompanion.insert(
                id: id,
                date: date,
                weightKg: weightKg,
                createdAt: createdAt,
                musclePct: musclePct,
                fatPct: fatPct,
                waterPct: waterPct,
                boneKg: boneKg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyWeightEntriesTable, BodyWeightEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyWeightEntriesTable,
                    BodyWeightEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyWeightEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyWeightEntriesTable,
      BodyWeightEntry,
      $$BodyWeightEntriesTableFilterComposer,
      $$BodyWeightEntriesTableOrderingComposer,
      $$BodyWeightEntriesTableAnnotationComposer,
      $$BodyWeightEntriesTableCreateCompanionBuilder,
      $$BodyWeightEntriesTableUpdateCompanionBuilder,
      (
        BodyWeightEntry,
        BaseReferences<_$AppDatabase, $BodyWeightEntriesTable, BodyWeightEntry>,
      ),
      BodyWeightEntry,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<int> defaultSets,
      Value<int> defaultRestSec,
      Value<bool> restTimerEnabled,
      Value<bool> vibrationEnabled,
      Value<bool> keepScreenOn,
      Value<bool> autoActivateNext,
      Value<ThemePreference> themeMode,
      Value<int?> lastSelectedPlanId,
      Value<DateTime?> lastBackupAt,
      Value<int> backupReminderDays,
      Value<double> defaultStep,
      Value<WeightUnit> defaultStepUnit,
      Value<bool> notifyEvening,
      Value<int> eveningMinute,
      Value<bool> notifyBefore,
      Value<int> beforeMinutes,
      Value<bool> notifyRest,
      Value<bool> notifyOpenSession,
      Value<bool> notifyBackup,
      Value<bool> notifyStreak,
      Value<bool> checkUpdates,
      Value<String> bookingUrl,
      Value<DateTime?> lastUpdateCheckAt,
      Value<String?> latestVersion,
      Value<bool> notificationsAsked,
      Value<String?> hrDeviceId,
      Value<String?> hrDeviceName,
      Value<int?> hrMax,
      Value<int?> birthYear,
      Value<Sex?> sex,
      Value<int?> hrWarnBpm,
      Value<int?> hrPauseBpm,
      Value<int?> hrThreshold,
      Value<int> vibrationStrength,
      Value<TrainingLayout> trainingLayout,
      Value<bool> notifyRobot,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<int> defaultSets,
      Value<int> defaultRestSec,
      Value<bool> restTimerEnabled,
      Value<bool> vibrationEnabled,
      Value<bool> keepScreenOn,
      Value<bool> autoActivateNext,
      Value<ThemePreference> themeMode,
      Value<int?> lastSelectedPlanId,
      Value<DateTime?> lastBackupAt,
      Value<int> backupReminderDays,
      Value<double> defaultStep,
      Value<WeightUnit> defaultStepUnit,
      Value<bool> notifyEvening,
      Value<int> eveningMinute,
      Value<bool> notifyBefore,
      Value<int> beforeMinutes,
      Value<bool> notifyRest,
      Value<bool> notifyOpenSession,
      Value<bool> notifyBackup,
      Value<bool> notifyStreak,
      Value<bool> checkUpdates,
      Value<String> bookingUrl,
      Value<DateTime?> lastUpdateCheckAt,
      Value<String?> latestVersion,
      Value<bool> notificationsAsked,
      Value<String?> hrDeviceId,
      Value<String?> hrDeviceName,
      Value<int?> hrMax,
      Value<int?> birthYear,
      Value<Sex?> sex,
      Value<int?> hrWarnBpm,
      Value<int?> hrPauseBpm,
      Value<int?> hrThreshold,
      Value<int> vibrationStrength,
      Value<TrainingLayout> trainingLayout,
      Value<bool> notifyRobot,
    });

final class $$AppSettingsTableTableReferences
    extends BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettings> {
  $$AppSettingsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlansTable _lastSelectedPlanIdTable(_$AppDatabase db) =>
      db.plans.createAlias('app_settings__last_selected_plan_id__plans__id');

  $$PlansTableProcessedTableManager? get lastSelectedPlanId {
    final $_column = $_itemColumn<int>('last_selected_plan_id');
    if ($_column == null) return null;
    final manager = $$PlansTableTableManager(
      $_db,
      $_db.plans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lastSelectedPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultSets => $composableBuilder(
    column: $table.defaultSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultRestSec => $composableBuilder(
    column: $table.defaultRestSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restTimerEnabled => $composableBuilder(
    column: $table.restTimerEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vibrationEnabled => $composableBuilder(
    column: $table.vibrationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoActivateNext => $composableBuilder(
    column: $table.autoActivateNext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemePreference, ThemePreference, String>
  get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get backupReminderDays => $composableBuilder(
    column: $table.backupReminderDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultStep => $composableBuilder(
    column: $table.defaultStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WeightUnit, WeightUnit, String>
  get defaultStepUnit => $composableBuilder(
    column: $table.defaultStepUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get notifyEvening => $composableBuilder(
    column: $table.notifyEvening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eveningMinute => $composableBuilder(
    column: $table.eveningMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyBefore => $composableBuilder(
    column: $table.notifyBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beforeMinutes => $composableBuilder(
    column: $table.beforeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyRest => $composableBuilder(
    column: $table.notifyRest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyOpenSession => $composableBuilder(
    column: $table.notifyOpenSession,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyBackup => $composableBuilder(
    column: $table.notifyBackup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyStreak => $composableBuilder(
    column: $table.notifyStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkUpdates => $composableBuilder(
    column: $table.checkUpdates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookingUrl => $composableBuilder(
    column: $table.bookingUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdateCheckAt => $composableBuilder(
    column: $table.lastUpdateCheckAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsAsked => $composableBuilder(
    column: $table.notificationsAsked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hrDeviceId => $composableBuilder(
    column: $table.hrDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hrDeviceName => $composableBuilder(
    column: $table.hrDeviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrMax => $composableBuilder(
    column: $table.hrMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Sex?, Sex, String> get sex =>
      $composableBuilder(
        column: $table.sex,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get hrWarnBpm => $composableBuilder(
    column: $table.hrWarnBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrPauseBpm => $composableBuilder(
    column: $table.hrPauseBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hrThreshold => $composableBuilder(
    column: $table.hrThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vibrationStrength => $composableBuilder(
    column: $table.vibrationStrength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TrainingLayout, TrainingLayout, String>
  get trainingLayout => $composableBuilder(
    column: $table.trainingLayout,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get notifyRobot => $composableBuilder(
    column: $table.notifyRobot,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableFilterComposer get lastSelectedPlanId {
    final $$PlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastSelectedPlanId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableFilterComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultSets => $composableBuilder(
    column: $table.defaultSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultRestSec => $composableBuilder(
    column: $table.defaultRestSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restTimerEnabled => $composableBuilder(
    column: $table.restTimerEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vibrationEnabled => $composableBuilder(
    column: $table.vibrationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoActivateNext => $composableBuilder(
    column: $table.autoActivateNext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get backupReminderDays => $composableBuilder(
    column: $table.backupReminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultStep => $composableBuilder(
    column: $table.defaultStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultStepUnit => $composableBuilder(
    column: $table.defaultStepUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyEvening => $composableBuilder(
    column: $table.notifyEvening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eveningMinute => $composableBuilder(
    column: $table.eveningMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyBefore => $composableBuilder(
    column: $table.notifyBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beforeMinutes => $composableBuilder(
    column: $table.beforeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyRest => $composableBuilder(
    column: $table.notifyRest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyOpenSession => $composableBuilder(
    column: $table.notifyOpenSession,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyBackup => $composableBuilder(
    column: $table.notifyBackup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyStreak => $composableBuilder(
    column: $table.notifyStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkUpdates => $composableBuilder(
    column: $table.checkUpdates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookingUrl => $composableBuilder(
    column: $table.bookingUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdateCheckAt => $composableBuilder(
    column: $table.lastUpdateCheckAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsAsked => $composableBuilder(
    column: $table.notificationsAsked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hrDeviceId => $composableBuilder(
    column: $table.hrDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hrDeviceName => $composableBuilder(
    column: $table.hrDeviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrMax => $composableBuilder(
    column: $table.hrMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrWarnBpm => $composableBuilder(
    column: $table.hrWarnBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrPauseBpm => $composableBuilder(
    column: $table.hrPauseBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hrThreshold => $composableBuilder(
    column: $table.hrThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vibrationStrength => $composableBuilder(
    column: $table.vibrationStrength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingLayout => $composableBuilder(
    column: $table.trainingLayout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyRobot => $composableBuilder(
    column: $table.notifyRobot,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableOrderingComposer get lastSelectedPlanId {
    final $$PlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastSelectedPlanId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableOrderingComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get defaultSets => $composableBuilder(
    column: $table.defaultSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultRestSec => $composableBuilder(
    column: $table.defaultRestSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get restTimerEnabled => $composableBuilder(
    column: $table.restTimerEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vibrationEnabled => $composableBuilder(
    column: $table.vibrationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoActivateNext => $composableBuilder(
    column: $table.autoActivateNext,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ThemePreference, String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get backupReminderDays => $composableBuilder(
    column: $table.backupReminderDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultStep => $composableBuilder(
    column: $table.defaultStep,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<WeightUnit, String> get defaultStepUnit =>
      $composableBuilder(
        column: $table.defaultStepUnit,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get notifyEvening => $composableBuilder(
    column: $table.notifyEvening,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eveningMinute => $composableBuilder(
    column: $table.eveningMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyBefore => $composableBuilder(
    column: $table.notifyBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get beforeMinutes => $composableBuilder(
    column: $table.beforeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyRest => $composableBuilder(
    column: $table.notifyRest,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyOpenSession => $composableBuilder(
    column: $table.notifyOpenSession,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyBackup => $composableBuilder(
    column: $table.notifyBackup,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyStreak => $composableBuilder(
    column: $table.notifyStreak,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkUpdates => $composableBuilder(
    column: $table.checkUpdates,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookingUrl => $composableBuilder(
    column: $table.bookingUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUpdateCheckAt => $composableBuilder(
    column: $table.lastUpdateCheckAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsAsked => $composableBuilder(
    column: $table.notificationsAsked,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hrDeviceId => $composableBuilder(
    column: $table.hrDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hrDeviceName => $composableBuilder(
    column: $table.hrDeviceName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrMax =>
      $composableBuilder(column: $table.hrMax, builder: (column) => column);

  GeneratedColumn<int> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Sex?, String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get hrWarnBpm =>
      $composableBuilder(column: $table.hrWarnBpm, builder: (column) => column);

  GeneratedColumn<int> get hrPauseBpm => $composableBuilder(
    column: $table.hrPauseBpm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hrThreshold => $composableBuilder(
    column: $table.hrThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<int> get vibrationStrength => $composableBuilder(
    column: $table.vibrationStrength,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TrainingLayout, String> get trainingLayout =>
      $composableBuilder(
        column: $table.trainingLayout,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get notifyRobot => $composableBuilder(
    column: $table.notifyRobot,
    builder: (column) => column,
  );

  $$PlansTableAnnotationComposer get lastSelectedPlanId {
    final $$PlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastSelectedPlanId,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableAnnotationComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettings,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (AppSettings, $$AppSettingsTableTableReferences),
          AppSettings,
          PrefetchHooks Function({bool lastSelectedPlanId})
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> defaultSets = const Value.absent(),
                Value<int> defaultRestSec = const Value.absent(),
                Value<bool> restTimerEnabled = const Value.absent(),
                Value<bool> vibrationEnabled = const Value.absent(),
                Value<bool> keepScreenOn = const Value.absent(),
                Value<bool> autoActivateNext = const Value.absent(),
                Value<ThemePreference> themeMode = const Value.absent(),
                Value<int?> lastSelectedPlanId = const Value.absent(),
                Value<DateTime?> lastBackupAt = const Value.absent(),
                Value<int> backupReminderDays = const Value.absent(),
                Value<double> defaultStep = const Value.absent(),
                Value<WeightUnit> defaultStepUnit = const Value.absent(),
                Value<bool> notifyEvening = const Value.absent(),
                Value<int> eveningMinute = const Value.absent(),
                Value<bool> notifyBefore = const Value.absent(),
                Value<int> beforeMinutes = const Value.absent(),
                Value<bool> notifyRest = const Value.absent(),
                Value<bool> notifyOpenSession = const Value.absent(),
                Value<bool> notifyBackup = const Value.absent(),
                Value<bool> notifyStreak = const Value.absent(),
                Value<bool> checkUpdates = const Value.absent(),
                Value<String> bookingUrl = const Value.absent(),
                Value<DateTime?> lastUpdateCheckAt = const Value.absent(),
                Value<String?> latestVersion = const Value.absent(),
                Value<bool> notificationsAsked = const Value.absent(),
                Value<String?> hrDeviceId = const Value.absent(),
                Value<String?> hrDeviceName = const Value.absent(),
                Value<int?> hrMax = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                Value<Sex?> sex = const Value.absent(),
                Value<int?> hrWarnBpm = const Value.absent(),
                Value<int?> hrPauseBpm = const Value.absent(),
                Value<int?> hrThreshold = const Value.absent(),
                Value<int> vibrationStrength = const Value.absent(),
                Value<TrainingLayout> trainingLayout = const Value.absent(),
                Value<bool> notifyRobot = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                defaultSets: defaultSets,
                defaultRestSec: defaultRestSec,
                restTimerEnabled: restTimerEnabled,
                vibrationEnabled: vibrationEnabled,
                keepScreenOn: keepScreenOn,
                autoActivateNext: autoActivateNext,
                themeMode: themeMode,
                lastSelectedPlanId: lastSelectedPlanId,
                lastBackupAt: lastBackupAt,
                backupReminderDays: backupReminderDays,
                defaultStep: defaultStep,
                defaultStepUnit: defaultStepUnit,
                notifyEvening: notifyEvening,
                eveningMinute: eveningMinute,
                notifyBefore: notifyBefore,
                beforeMinutes: beforeMinutes,
                notifyRest: notifyRest,
                notifyOpenSession: notifyOpenSession,
                notifyBackup: notifyBackup,
                notifyStreak: notifyStreak,
                checkUpdates: checkUpdates,
                bookingUrl: bookingUrl,
                lastUpdateCheckAt: lastUpdateCheckAt,
                latestVersion: latestVersion,
                notificationsAsked: notificationsAsked,
                hrDeviceId: hrDeviceId,
                hrDeviceName: hrDeviceName,
                hrMax: hrMax,
                birthYear: birthYear,
                sex: sex,
                hrWarnBpm: hrWarnBpm,
                hrPauseBpm: hrPauseBpm,
                hrThreshold: hrThreshold,
                vibrationStrength: vibrationStrength,
                trainingLayout: trainingLayout,
                notifyRobot: notifyRobot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> defaultSets = const Value.absent(),
                Value<int> defaultRestSec = const Value.absent(),
                Value<bool> restTimerEnabled = const Value.absent(),
                Value<bool> vibrationEnabled = const Value.absent(),
                Value<bool> keepScreenOn = const Value.absent(),
                Value<bool> autoActivateNext = const Value.absent(),
                Value<ThemePreference> themeMode = const Value.absent(),
                Value<int?> lastSelectedPlanId = const Value.absent(),
                Value<DateTime?> lastBackupAt = const Value.absent(),
                Value<int> backupReminderDays = const Value.absent(),
                Value<double> defaultStep = const Value.absent(),
                Value<WeightUnit> defaultStepUnit = const Value.absent(),
                Value<bool> notifyEvening = const Value.absent(),
                Value<int> eveningMinute = const Value.absent(),
                Value<bool> notifyBefore = const Value.absent(),
                Value<int> beforeMinutes = const Value.absent(),
                Value<bool> notifyRest = const Value.absent(),
                Value<bool> notifyOpenSession = const Value.absent(),
                Value<bool> notifyBackup = const Value.absent(),
                Value<bool> notifyStreak = const Value.absent(),
                Value<bool> checkUpdates = const Value.absent(),
                Value<String> bookingUrl = const Value.absent(),
                Value<DateTime?> lastUpdateCheckAt = const Value.absent(),
                Value<String?> latestVersion = const Value.absent(),
                Value<bool> notificationsAsked = const Value.absent(),
                Value<String?> hrDeviceId = const Value.absent(),
                Value<String?> hrDeviceName = const Value.absent(),
                Value<int?> hrMax = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                Value<Sex?> sex = const Value.absent(),
                Value<int?> hrWarnBpm = const Value.absent(),
                Value<int?> hrPauseBpm = const Value.absent(),
                Value<int?> hrThreshold = const Value.absent(),
                Value<int> vibrationStrength = const Value.absent(),
                Value<TrainingLayout> trainingLayout = const Value.absent(),
                Value<bool> notifyRobot = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                defaultSets: defaultSets,
                defaultRestSec: defaultRestSec,
                restTimerEnabled: restTimerEnabled,
                vibrationEnabled: vibrationEnabled,
                keepScreenOn: keepScreenOn,
                autoActivateNext: autoActivateNext,
                themeMode: themeMode,
                lastSelectedPlanId: lastSelectedPlanId,
                lastBackupAt: lastBackupAt,
                backupReminderDays: backupReminderDays,
                defaultStep: defaultStep,
                defaultStepUnit: defaultStepUnit,
                notifyEvening: notifyEvening,
                eveningMinute: eveningMinute,
                notifyBefore: notifyBefore,
                beforeMinutes: beforeMinutes,
                notifyRest: notifyRest,
                notifyOpenSession: notifyOpenSession,
                notifyBackup: notifyBackup,
                notifyStreak: notifyStreak,
                checkUpdates: checkUpdates,
                bookingUrl: bookingUrl,
                lastUpdateCheckAt: lastUpdateCheckAt,
                latestVersion: latestVersion,
                notificationsAsked: notificationsAsked,
                hrDeviceId: hrDeviceId,
                hrDeviceName: hrDeviceName,
                hrMax: hrMax,
                birthYear: birthYear,
                sex: sex,
                hrWarnBpm: hrWarnBpm,
                hrPauseBpm: hrPauseBpm,
                hrThreshold: hrThreshold,
                vibrationStrength: vibrationStrength,
                trainingLayout: trainingLayout,
                notifyRobot: notifyRobot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettings>(table),
                  $$AppSettingsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lastSelectedPlanId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lastSelectedPlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lastSelectedPlanId,
                        referencedTable: $$AppSettingsTableTableReferences
                            ._lastSelectedPlanIdTable(db),
                        referencedColumn: $$AppSettingsTableTableReferences
                            ._lastSelectedPlanIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettings,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (AppSettings, $$AppSettingsTableTableReferences),
      AppSettings,
      PrefetchHooks Function({bool lastSelectedPlanId})
    >;
typedef $$HeartRateSamplesTableCreateCompanionBuilder =
    HeartRateSamplesCompanion Function({
      Value<int> id,
      required int sessionId,
      required DateTime recordedAt,
      required int bpm,
    });
typedef $$HeartRateSamplesTableUpdateCompanionBuilder =
    HeartRateSamplesCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<DateTime> recordedAt,
      Value<int> bpm,
    });

final class $$HeartRateSamplesTableReferences
    extends
        BaseReferences<_$AppDatabase, $HeartRateSamplesTable, HeartRateSample> {
  $$HeartRateSamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('heart_rate_samples__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HeartRateSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $HeartRateSamplesTable> {
  $$HeartRateSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeartRateSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartRateSamplesTable> {
  $$HeartRateSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeartRateSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartRateSamplesTable> {
  $$HeartRateSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeartRateSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartRateSamplesTable,
          HeartRateSample,
          $$HeartRateSamplesTableFilterComposer,
          $$HeartRateSamplesTableOrderingComposer,
          $$HeartRateSamplesTableAnnotationComposer,
          $$HeartRateSamplesTableCreateCompanionBuilder,
          $$HeartRateSamplesTableUpdateCompanionBuilder,
          (HeartRateSample, $$HeartRateSamplesTableReferences),
          HeartRateSample,
          PrefetchHooks Function({bool sessionId})
        > {
  $$HeartRateSamplesTableTableManager(
    _$AppDatabase db,
    $HeartRateSamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartRateSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartRateSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartRateSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> bpm = const Value.absent(),
              }) => HeartRateSamplesCompanion(
                id: id,
                sessionId: sessionId,
                recordedAt: recordedAt,
                bpm: bpm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required DateTime recordedAt,
                required int bpm,
              }) => HeartRateSamplesCompanion.insert(
                id: id,
                sessionId: sessionId,
                recordedAt: recordedAt,
                bpm: bpm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HeartRateSamplesTable, HeartRateSample>(table),
                  $$HeartRateSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$HeartRateSamplesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$HeartRateSamplesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HeartRateSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartRateSamplesTable,
      HeartRateSample,
      $$HeartRateSamplesTableFilterComposer,
      $$HeartRateSamplesTableOrderingComposer,
      $$HeartRateSamplesTableAnnotationComposer,
      $$HeartRateSamplesTableCreateCompanionBuilder,
      $$HeartRateSamplesTableUpdateCompanionBuilder,
      (HeartRateSample, $$HeartRateSamplesTableReferences),
      HeartRateSample,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$SessionHeartRatesTableCreateCompanionBuilder =
    SessionHeartRatesCompanion Function({
      Value<int> sessionId,
      required int avgBpm,
      required int maxBpm,
      required int minBpm,
      required int seconds,
      required String histogram,
      required String curve,
      Value<int?> recoveryBpm,
    });
typedef $$SessionHeartRatesTableUpdateCompanionBuilder =
    SessionHeartRatesCompanion Function({
      Value<int> sessionId,
      Value<int> avgBpm,
      Value<int> maxBpm,
      Value<int> minBpm,
      Value<int> seconds,
      Value<String> histogram,
      Value<String> curve,
      Value<int?> recoveryBpm,
    });

final class $$SessionHeartRatesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SessionHeartRatesTable,
          SessionHeartRate
        > {
  $$SessionHeartRatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('session_heart_rates__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionHeartRatesTableFilterComposer
    extends Composer<_$AppDatabase, $SessionHeartRatesTable> {
  $$SessionHeartRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get avgBpm => $composableBuilder(
    column: $table.avgBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxBpm => $composableBuilder(
    column: $table.maxBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minBpm => $composableBuilder(
    column: $table.minBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get histogram => $composableBuilder(
    column: $table.histogram,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get curve => $composableBuilder(
    column: $table.curve,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recoveryBpm => $composableBuilder(
    column: $table.recoveryBpm,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionHeartRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionHeartRatesTable> {
  $$SessionHeartRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get avgBpm => $composableBuilder(
    column: $table.avgBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxBpm => $composableBuilder(
    column: $table.maxBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minBpm => $composableBuilder(
    column: $table.minBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get histogram => $composableBuilder(
    column: $table.histogram,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get curve => $composableBuilder(
    column: $table.curve,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recoveryBpm => $composableBuilder(
    column: $table.recoveryBpm,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionHeartRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionHeartRatesTable> {
  $$SessionHeartRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get avgBpm =>
      $composableBuilder(column: $table.avgBpm, builder: (column) => column);

  GeneratedColumn<int> get maxBpm =>
      $composableBuilder(column: $table.maxBpm, builder: (column) => column);

  GeneratedColumn<int> get minBpm =>
      $composableBuilder(column: $table.minBpm, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<String> get histogram =>
      $composableBuilder(column: $table.histogram, builder: (column) => column);

  GeneratedColumn<String> get curve =>
      $composableBuilder(column: $table.curve, builder: (column) => column);

  GeneratedColumn<int> get recoveryBpm => $composableBuilder(
    column: $table.recoveryBpm,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionHeartRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionHeartRatesTable,
          SessionHeartRate,
          $$SessionHeartRatesTableFilterComposer,
          $$SessionHeartRatesTableOrderingComposer,
          $$SessionHeartRatesTableAnnotationComposer,
          $$SessionHeartRatesTableCreateCompanionBuilder,
          $$SessionHeartRatesTableUpdateCompanionBuilder,
          (SessionHeartRate, $$SessionHeartRatesTableReferences),
          SessionHeartRate,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SessionHeartRatesTableTableManager(
    _$AppDatabase db,
    $SessionHeartRatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionHeartRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionHeartRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionHeartRatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> sessionId = const Value.absent(),
                Value<int> avgBpm = const Value.absent(),
                Value<int> maxBpm = const Value.absent(),
                Value<int> minBpm = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<String> histogram = const Value.absent(),
                Value<String> curve = const Value.absent(),
                Value<int?> recoveryBpm = const Value.absent(),
              }) => SessionHeartRatesCompanion(
                sessionId: sessionId,
                avgBpm: avgBpm,
                maxBpm: maxBpm,
                minBpm: minBpm,
                seconds: seconds,
                histogram: histogram,
                curve: curve,
                recoveryBpm: recoveryBpm,
              ),
          createCompanionCallback:
              ({
                Value<int> sessionId = const Value.absent(),
                required int avgBpm,
                required int maxBpm,
                required int minBpm,
                required int seconds,
                required String histogram,
                required String curve,
                Value<int?> recoveryBpm = const Value.absent(),
              }) => SessionHeartRatesCompanion.insert(
                sessionId: sessionId,
                avgBpm: avgBpm,
                maxBpm: maxBpm,
                minBpm: minBpm,
                seconds: seconds,
                histogram: histogram,
                curve: curve,
                recoveryBpm: recoveryBpm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionHeartRatesTable, SessionHeartRate>(table),
                  $$SessionHeartRatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SessionHeartRatesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SessionHeartRatesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionHeartRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionHeartRatesTable,
      SessionHeartRate,
      $$SessionHeartRatesTableFilterComposer,
      $$SessionHeartRatesTableOrderingComposer,
      $$SessionHeartRatesTableAnnotationComposer,
      $$SessionHeartRatesTableCreateCompanionBuilder,
      $$SessionHeartRatesTableUpdateCompanionBuilder,
      (SessionHeartRate, $$SessionHeartRatesTableReferences),
      SessionHeartRate,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$RobotTableTableCreateCompanionBuilder = RobotTableCompanion Function({
  Value<int> id,
  Value<String> shortName,
  Value<String?> longName,
  required DateTime builtAt,
  Value<bool> named,
  Value<PaintJob?> paint,
  Value<List<RobotAction?>?> program,
  Value<Map<RobotRegion, AttackMod>> mods,
  Value<List<RobotModule>> passiveSlots,
  Value<List<RobotModule>> unlockedModules,
  Value<String?> challengeCode,
  Value<int?> challengeSessionId,
  Value<bool> challengeFought,
});
typedef $$RobotTableTableUpdateCompanionBuilder = RobotTableCompanion Function({
  Value<int> id,
  Value<String> shortName,
  Value<String?> longName,
  Value<DateTime> builtAt,
  Value<bool> named,
  Value<PaintJob?> paint,
  Value<List<RobotAction?>?> program,
  Value<Map<RobotRegion, AttackMod>> mods,
  Value<List<RobotModule>> passiveSlots,
  Value<List<RobotModule>> unlockedModules,
  Value<String?> challengeCode,
  Value<int?> challengeSessionId,
  Value<bool> challengeFought,
});

class $$RobotTableTableFilterComposer
    extends Composer<_$AppDatabase, $RobotTableTable> {
  $$RobotTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get longName => $composableBuilder(
    column: $table.longName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get builtAt => $composableBuilder(
    column: $table.builtAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get named => $composableBuilder(
    column: $table.named,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaintJob?, PaintJob, String> get paint =>
      $composableBuilder(
        column: $table.paint,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<
    List<RobotAction?>?,
    List<RobotAction>?,
    String
  >
  get program => $composableBuilder(
    column: $table.program,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<RobotRegion, AttackMod>,
    Map<RobotRegion, AttackMod>,
    String
  >
  get mods => $composableBuilder(
    column: $table.mods,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<RobotModule>, List<RobotModule>, String>
  get passiveSlots => $composableBuilder(
    column: $table.passiveSlots,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<RobotModule>, List<RobotModule>, String>
  get unlockedModules => $composableBuilder(
    column: $table.unlockedModules,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get challengeCode => $composableBuilder(
    column: $table.challengeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get challengeSessionId => $composableBuilder(
    column: $table.challengeSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get challengeFought => $composableBuilder(
    column: $table.challengeFought,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RobotTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RobotTableTable> {
  $$RobotTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get longName => $composableBuilder(
    column: $table.longName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get builtAt => $composableBuilder(
    column: $table.builtAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get named => $composableBuilder(
    column: $table.named,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paint => $composableBuilder(
    column: $table.paint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get program => $composableBuilder(
    column: $table.program,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mods => $composableBuilder(
    column: $table.mods,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passiveSlots => $composableBuilder(
    column: $table.passiveSlots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unlockedModules => $composableBuilder(
    column: $table.unlockedModules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get challengeCode => $composableBuilder(
    column: $table.challengeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get challengeSessionId => $composableBuilder(
    column: $table.challengeSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get challengeFought => $composableBuilder(
    column: $table.challengeFought,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RobotTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RobotTableTable> {
  $$RobotTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shortName =>
      $composableBuilder(column: $table.shortName, builder: (column) => column);

  GeneratedColumn<String> get longName =>
      $composableBuilder(column: $table.longName, builder: (column) => column);

  GeneratedColumn<DateTime> get builtAt =>
      $composableBuilder(column: $table.builtAt, builder: (column) => column);

  GeneratedColumn<bool> get named =>
      $composableBuilder(column: $table.named, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaintJob?, String> get paint =>
      $composableBuilder(column: $table.paint, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<RobotAction?>?, String> get program =>
      $composableBuilder(column: $table.program, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<RobotRegion, AttackMod>, String>
  get mods =>
      $composableBuilder(column: $table.mods, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<RobotModule>, String>
  get passiveSlots => $composableBuilder(
    column: $table.passiveSlots,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<RobotModule>, String>
  get unlockedModules => $composableBuilder(
    column: $table.unlockedModules,
    builder: (column) => column,
  );

  GeneratedColumn<String> get challengeCode => $composableBuilder(
    column: $table.challengeCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get challengeSessionId => $composableBuilder(
    column: $table.challengeSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get challengeFought => $composableBuilder(
    column: $table.challengeFought,
    builder: (column) => column,
  );
}

class $$RobotTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RobotTableTable,
          RobotState,
          $$RobotTableTableFilterComposer,
          $$RobotTableTableOrderingComposer,
          $$RobotTableTableAnnotationComposer,
          $$RobotTableTableCreateCompanionBuilder,
          $$RobotTableTableUpdateCompanionBuilder,
          (
            RobotState,
            BaseReferences<_$AppDatabase, $RobotTableTable, RobotState>,
          ),
          RobotState,
          PrefetchHooks Function()
        > {
  $$RobotTableTableTableManager(_$AppDatabase db, $RobotTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RobotTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RobotTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RobotTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> shortName = const Value.absent(),
                Value<String?> longName = const Value.absent(),
                Value<DateTime> builtAt = const Value.absent(),
                Value<bool> named = const Value.absent(),
                Value<PaintJob?> paint = const Value.absent(),
                Value<List<RobotAction?>?> program = const Value.absent(),
                Value<Map<RobotRegion, AttackMod>> mods = const Value.absent(),
                Value<List<RobotModule>> passiveSlots = const Value.absent(),
                Value<List<RobotModule>> unlockedModules = const Value.absent(),
                Value<String?> challengeCode = const Value.absent(),
                Value<int?> challengeSessionId = const Value.absent(),
                Value<bool> challengeFought = const Value.absent(),
              }) => RobotTableCompanion(
                id: id,
                shortName: shortName,
                longName: longName,
                builtAt: builtAt,
                named: named,
                paint: paint,
                program: program,
                mods: mods,
                passiveSlots: passiveSlots,
                unlockedModules: unlockedModules,
                challengeCode: challengeCode,
                challengeSessionId: challengeSessionId,
                challengeFought: challengeFought,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> shortName = const Value.absent(),
                Value<String?> longName = const Value.absent(),
                required DateTime builtAt,
                Value<bool> named = const Value.absent(),
                Value<PaintJob?> paint = const Value.absent(),
                Value<List<RobotAction?>?> program = const Value.absent(),
                Value<Map<RobotRegion, AttackMod>> mods = const Value.absent(),
                Value<List<RobotModule>> passiveSlots = const Value.absent(),
                Value<List<RobotModule>> unlockedModules = const Value.absent(),
                Value<String?> challengeCode = const Value.absent(),
                Value<int?> challengeSessionId = const Value.absent(),
                Value<bool> challengeFought = const Value.absent(),
              }) => RobotTableCompanion.insert(
                id: id,
                shortName: shortName,
                longName: longName,
                builtAt: builtAt,
                named: named,
                paint: paint,
                program: program,
                mods: mods,
                passiveSlots: passiveSlots,
                unlockedModules: unlockedModules,
                challengeCode: challengeCode,
                challengeSessionId: challengeSessionId,
                challengeFought: challengeFought,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RobotTableTable, RobotState>(table),
                  BaseReferences<_$AppDatabase, $RobotTableTable, RobotState>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RobotTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RobotTableTable,
      RobotState,
      $$RobotTableTableFilterComposer,
      $$RobotTableTableOrderingComposer,
      $$RobotTableTableAnnotationComposer,
      $$RobotTableTableCreateCompanionBuilder,
      $$RobotTableTableUpdateCompanionBuilder,
      (RobotState, BaseReferences<_$AppDatabase, $RobotTableTable, RobotState>),
      RobotState,
      PrefetchHooks Function()
    >;
typedef $$RobotBattlesTableCreateCompanionBuilder =
    RobotBattlesCompanion Function({
      Value<int> id,
      required DateTime foughtAt,
      required String storedKind,
      required String opponentName,
      required String opponentCode,
      required String ownCode,
      required int seed,
      required BattleOutcome outcome,
      required int rulesVersion,
      Value<bool> challenge,
    });
typedef $$RobotBattlesTableUpdateCompanionBuilder =
    RobotBattlesCompanion Function({
      Value<int> id,
      Value<DateTime> foughtAt,
      Value<String> storedKind,
      Value<String> opponentName,
      Value<String> opponentCode,
      Value<String> ownCode,
      Value<int> seed,
      Value<BattleOutcome> outcome,
      Value<int> rulesVersion,
      Value<bool> challenge,
    });

class $$RobotBattlesTableFilterComposer
    extends Composer<_$AppDatabase, $RobotBattlesTable> {
  $$RobotBattlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get foughtAt => $composableBuilder(
    column: $table.foughtAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storedKind => $composableBuilder(
    column: $table.storedKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opponentName => $composableBuilder(
    column: $table.opponentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opponentCode => $composableBuilder(
    column: $table.opponentCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownCode => $composableBuilder(
    column: $table.ownCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BattleOutcome, BattleOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get challenge => $composableBuilder(
    column: $table.challenge,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RobotBattlesTableOrderingComposer
    extends Composer<_$AppDatabase, $RobotBattlesTable> {
  $$RobotBattlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get foughtAt => $composableBuilder(
    column: $table.foughtAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storedKind => $composableBuilder(
    column: $table.storedKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opponentName => $composableBuilder(
    column: $table.opponentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opponentCode => $composableBuilder(
    column: $table.opponentCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownCode => $composableBuilder(
    column: $table.ownCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get challenge => $composableBuilder(
    column: $table.challenge,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RobotBattlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RobotBattlesTable> {
  $$RobotBattlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get foughtAt =>
      $composableBuilder(column: $table.foughtAt, builder: (column) => column);

  GeneratedColumn<String> get storedKind => $composableBuilder(
    column: $table.storedKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opponentName => $composableBuilder(
    column: $table.opponentName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opponentCode => $composableBuilder(
    column: $table.opponentCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownCode =>
      $composableBuilder(column: $table.ownCode, builder: (column) => column);

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BattleOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get challenge =>
      $composableBuilder(column: $table.challenge, builder: (column) => column);
}

class $$RobotBattlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RobotBattlesTable,
          RobotBattle,
          $$RobotBattlesTableFilterComposer,
          $$RobotBattlesTableOrderingComposer,
          $$RobotBattlesTableAnnotationComposer,
          $$RobotBattlesTableCreateCompanionBuilder,
          $$RobotBattlesTableUpdateCompanionBuilder,
          (
            RobotBattle,
            BaseReferences<_$AppDatabase, $RobotBattlesTable, RobotBattle>,
          ),
          RobotBattle,
          PrefetchHooks Function()
        > {
  $$RobotBattlesTableTableManager(_$AppDatabase db, $RobotBattlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RobotBattlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RobotBattlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RobotBattlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> foughtAt = const Value.absent(),
                Value<String> storedKind = const Value.absent(),
                Value<String> opponentName = const Value.absent(),
                Value<String> opponentCode = const Value.absent(),
                Value<String> ownCode = const Value.absent(),
                Value<int> seed = const Value.absent(),
                Value<BattleOutcome> outcome = const Value.absent(),
                Value<int> rulesVersion = const Value.absent(),
                Value<bool> challenge = const Value.absent(),
              }) => RobotBattlesCompanion(
                id: id,
                foughtAt: foughtAt,
                storedKind: storedKind,
                opponentName: opponentName,
                opponentCode: opponentCode,
                ownCode: ownCode,
                seed: seed,
                outcome: outcome,
                rulesVersion: rulesVersion,
                challenge: challenge,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime foughtAt,
                required String storedKind,
                required String opponentName,
                required String opponentCode,
                required String ownCode,
                required int seed,
                required BattleOutcome outcome,
                required int rulesVersion,
                Value<bool> challenge = const Value.absent(),
              }) => RobotBattlesCompanion.insert(
                id: id,
                foughtAt: foughtAt,
                storedKind: storedKind,
                opponentName: opponentName,
                opponentCode: opponentCode,
                ownCode: ownCode,
                seed: seed,
                outcome: outcome,
                rulesVersion: rulesVersion,
                challenge: challenge,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RobotBattlesTable, RobotBattle>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RobotBattlesTable,
                    RobotBattle
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RobotBattlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RobotBattlesTable,
      RobotBattle,
      $$RobotBattlesTableFilterComposer,
      $$RobotBattlesTableOrderingComposer,
      $$RobotBattlesTableAnnotationComposer,
      $$RobotBattlesTableCreateCompanionBuilder,
      $$RobotBattlesTableUpdateCompanionBuilder,
      (
        RobotBattle,
        BaseReferences<_$AppDatabase, $RobotBattlesTable, RobotBattle>,
      ),
      RobotBattle,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$PlansTableTableManager get plans =>
      $$PlansTableTableManager(_db, _db.plans);
  $$PlanGroupsTableTableManager get planGroups =>
      $$PlanGroupsTableTableManager(_db, _db.planGroups);
  $$PlanExercisesTableTableManager get planExercises =>
      $$PlanExercisesTableTableManager(_db, _db.planExercises);
  $$PlanSchedulesTableTableManager get planSchedules =>
      $$PlanSchedulesTableTableManager(_db, _db.planSchedules);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SessionSupersetsTableTableManager get sessionSupersets =>
      $$SessionSupersetsTableTableManager(_db, _db.sessionSupersets);
  $$SessionExercisesTableTableManager get sessionExercises =>
      $$SessionExercisesTableTableManager(_db, _db.sessionExercises);
  $$SetEntriesTableTableManager get setEntries =>
      $$SetEntriesTableTableManager(_db, _db.setEntries);
  $$BodyWeightEntriesTableTableManager get bodyWeightEntries =>
      $$BodyWeightEntriesTableTableManager(_db, _db.bodyWeightEntries);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$HeartRateSamplesTableTableManager get heartRateSamples =>
      $$HeartRateSamplesTableTableManager(_db, _db.heartRateSamples);
  $$SessionHeartRatesTableTableManager get sessionHeartRates =>
      $$SessionHeartRatesTableTableManager(_db, _db.sessionHeartRates);
  $$RobotTableTableTableManager get robotTable =>
      $$RobotTableTableTableManager(_db, _db.robotTable);
  $$RobotBattlesTableTableManager get robotBattles =>
      $$RobotBattlesTableTableManager(_db, _db.robotBattles);
}
