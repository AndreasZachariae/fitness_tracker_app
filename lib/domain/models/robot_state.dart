import '../robot/actions.dart';
import '../robot/paint_jobs.dart';
import '../robot/regions.dart';
import 'enums.dart';

/// What the user chose for the robot (table `robot`, schema 12, 2.0.0;
/// docs/ROBOTER.md §8). Everything else about the robot is computed from
/// the training history.
final class RobotState {
  const RobotState({
    this.id = singletonId,
    this.name = defaultName,
    required this.builtAt,
    this.named = false,
    this.paint,
    this.program,
    this.mods = const {},
    this.passiveSlots = const [],
    this.unlockedModules = const [],
    this.challengeCode,
    this.challengeSessionId,
    this.challengeFought = false,
  });

  /// The row as stored (schema 13): names up to [maxShortName] characters
  /// in `name`, longer ones in full in `long_name` (the old column has a
  /// check of 12 that SQLite cannot change without rebuilding the table).
  const RobotState.fromDb({
    this.id = singletonId,
    required String shortName,
    String? longName,
    required this.builtAt,
    this.named = false,
    this.paint,
    this.program,
    this.mods = const {},
    this.passiveSlots = const [],
    this.unlockedModules = const [],
    this.challengeCode,
    this.challengeSessionId,
    this.challengeFought = false,
  }) : name = longName ?? shortName;

  static const singletonId = 1;
  static const defaultName = 'Robo';

  /// Up to 20 characters since the third phone test (12 before).
  static const maxNameLength = 20;

  /// What the column `name` holds (its check since schema 12).
  static const maxShortName = 12;

  /// Always [singletonId].
  final int id;
  final String name;

  /// [name] cut to [maxShortName] characters (column `name`).
  String get shortName {
    final runes = name.runes;
    return runes.length <= maxShortName
        ? name
        : String.fromCharCodes(runes.take(maxShortName));
  }

  /// The full [name] when it is longer than [maxShortName] (column
  /// `long_name`), otherwise null.
  String? get longName => name.runes.length > maxShortName ? name : null;

  /// UTC. Skill points count from this day on.
  final DateTime builtAt;

  /// The user gave the robot a name (the tab stops asking).
  final bool named;

  /// Chosen paint job; null: the best one unlocked.
  final PaintJob? paint;

  /// The battle program, null: the default program (follows the training).
  /// A null slot means "wait".
  final List<RobotAction?>? program;

  /// The combat module in the slot of each attack (schema 16, twelfth
  /// phone test; column `attack_mods`).
  final Map<RobotRegion, AttackMod> mods;

  /// Passive modules in the slots (at most [passiveSlots]).
  final List<RobotModule> passiveSlots;

  /// Modules bought with skill points, in the order they were unlocked
  /// (the module rack up to twice).
  final List<RobotModule> unlockedModules;

  /// The challenger after the last training (robot code; schema 15), null
  /// before the first one.
  final String? challengeCode;

  /// The training that brought the challenger.
  final int? challengeSessionId;

  /// The challenger was fought (one battle only, sixth phone test): no new
  /// one until the next training.
  final bool challengeFought;

  RobotState copyWith({
    String? name,
    bool? named,
    PaintJob? Function()? paint,
    List<RobotAction?>? Function()? program,
    Map<RobotRegion, AttackMod>? mods,
    List<RobotModule>? passiveSlots,
    List<RobotModule>? unlockedModules,
    String? Function()? challengeCode,
    int? Function()? challengeSessionId,
    bool? challengeFought,
  }) => RobotState(
    id: id,
    name: name ?? this.name,
    builtAt: builtAt,
    named: named ?? this.named,
    paint: paint == null ? this.paint : paint(),
    program: program == null ? this.program : program(),
    mods: mods ?? this.mods,
    passiveSlots: passiveSlots ?? this.passiveSlots,
    unlockedModules: unlockedModules ?? this.unlockedModules,
    challengeCode: challengeCode == null ? this.challengeCode : challengeCode(),
    challengeSessionId: challengeSessionId == null
        ? this.challengeSessionId
        : challengeSessionId(),
    challengeFought: challengeFought ?? this.challengeFought,
  );

  @override
  bool operator ==(Object other) =>
      other is RobotState &&
      other.name == name &&
      other.builtAt == builtAt &&
      other.named == named &&
      other.paint == paint &&
      _listEquals(other.program, program) &&
      other.mods.length == mods.length &&
      mods.entries.every((e) => other.mods[e.key] == e.value) &&
      _listEquals(other.passiveSlots, passiveSlots) &&
      _listEquals(other.unlockedModules, unlockedModules) &&
      other.challengeCode == challengeCode &&
      other.challengeSessionId == challengeSessionId &&
      other.challengeFought == challengeFought;

  @override
  int get hashCode => Object.hash(
    name,
    builtAt,
    named,
    paint,
    program == null ? null : Object.hashAll(program!),
    Object.hashAll([for (final e in mods.entries) (e.key, e.value)]),
    Object.hashAll(passiveSlots),
    Object.hashAll(unlockedModules),
    challengeCode,
    challengeSessionId,
    challengeFought,
  );

  @override
  String toString() => 'RobotState($name, $builtAt)';
}

bool _listEquals<T>(List<T>? a, List<T>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// How a battle came about.
enum BattleKind implements Coded {
  practice('practice'),
  nfc('nfc'),
  qr('qr'),

  /// Text code pasted from a messenger.
  textCode('code'),

  /// The challenger after a training (fifth phone test). Stored as
  /// "practice" with the column `challenge` (the CHECK of `kind` cannot
  /// learn a new value without rebuilding the table).
  challenge('challenge');

  const BattleKind(this.code);

  @override
  final String code;

  static BattleKind fromCode(String code) => byCode(values, code);
}

enum BattleOutcome implements Coded {
  win('win'),
  loss('loss'),
  draw('draw');

  const BattleOutcome(this.code);

  @override
  final String code;

  static BattleOutcome fromCode(String code) => byCode(values, code);
}

/// One fought battle (table `robot_battles`, schema 12): enough to play it
/// again – both robot codes, the seed and the rules version.
final class RobotBattle {
  const RobotBattle({
    required this.id,
    required this.foughtAt,
    required this.kind,
    required this.opponentName,
    required this.opponentCode,
    required this.ownCode,
    required this.seed,
    required this.outcome,
    required this.rulesVersion,
  });

  /// The row as stored (schema 15): [BattleKind.challenge] is the kind
  /// "practice" with `challenge` set.
  RobotBattle.fromDb({
    required this.id,
    required this.foughtAt,
    required String storedKind,
    bool challenge = false,
    required this.opponentName,
    required this.opponentCode,
    required this.ownCode,
    required this.seed,
    required this.outcome,
    required this.rulesVersion,
  }) : kind = challenge
           ? BattleKind.challenge
           : BattleKind.fromCode(storedKind);

  /// The column `kind`.
  String get storedKind =>
      kind == BattleKind.challenge ? BattleKind.practice.code : kind.code;

  /// The column `challenge`.
  bool get challenge => kind == BattleKind.challenge;

  final int id;

  /// UTC.
  final DateTime foughtAt;
  final BattleKind kind;
  final String opponentName;
  final String opponentCode;
  final String ownCode;
  final int seed;
  final BattleOutcome outcome;
  final int rulesVersion;

  @override
  bool operator ==(Object other) =>
      other is RobotBattle &&
      other.id == id &&
      other.foughtAt == foughtAt &&
      other.kind == kind &&
      other.opponentName == opponentName &&
      other.opponentCode == opponentCode &&
      other.ownCode == ownCode &&
      other.seed == seed &&
      other.outcome == outcome &&
      other.rulesVersion == rulesVersion;

  @override
  int get hashCode => Object.hash(
    id,
    foughtAt,
    kind,
    opponentName,
    opponentCode,
    ownCode,
    seed,
    outcome,
    rulesVersion,
  );
}
