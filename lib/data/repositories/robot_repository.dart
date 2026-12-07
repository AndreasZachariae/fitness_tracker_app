import 'package:drift/drift.dart' show Value;

import '../../core/clock.dart';
import '../../domain/models/models.dart';
import '../../domain/names.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/regions.dart';
import '../db/database.dart';
import '../db/storage_time.dart';

/// The user's choices for the robot (2.0.0). Every change is written at
/// once.
class RobotRepository {
  RobotRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// The robot; built on first use if the database has none yet.
  Stream<RobotState> watch() async* {
    await _db.robotDao.ensureRow(storageTime(_clock.now()));
    yield* _db.robotDao.watch().where((r) => r != null).cast<RobotState>();
  }

  /// The robot now (built if there is none yet).
  Future<RobotState> get() => _get();

  Future<RobotState> _get() async {
    await _db.robotDao.ensureRow(storageTime(_clock.now()));
    return (await _db.robotDao.get())!;
  }

  Future<void> _update(RobotState? Function(RobotState) change) =>
      _db.transaction(() async {
        final next = change(await _get());
        if (next != null) await _db.robotDao.write(next);
      });

  /// Sets the name (trimmed, 1–12 characters); returns false otherwise.
  Future<bool> rename(String name) async {
    final clean = cleanName(name);
    if (clean.isEmpty || clean.length > RobotState.maxNameLength) return false;
    await _update((r) => r.copyWith(name: clean, named: true));
    return true;
  }

  /// [paint] null: always the best paint job unlocked.
  Future<void> setPaint(PaintJob? paint) =>
      _update((r) => r.copyWith(paint: () => paint));

  /// [program] null: back to the default program (and no combat modules).
  Future<void> setProgram(List<RobotAction?>? program) => _update(
    (r) => r.copyWith(
      program: () => program,
      mods: program == null ? const {} : null,
    ),
  );

  /// The program with [program] and the combat modules [mods] at once
  /// (twelfth phone test: a hotswap frees the module of its attack).
  Future<void> setProgramAndMods(
    List<RobotAction?> program,
    Map<RobotRegion, AttackMod> mods,
  ) => _update((r) => r.copyWith(program: () => program, mods: mods));

  /// Unlocks [module] with [available] skill points; false when they do not
  /// suffice.
  Future<bool> unlock(RobotModule module, int available) async {
    var done = false;
    await _update((r) {
      final next = unlockModule(r, module, available);
      done = next != null;
      return next;
    });
    return done;
  }

  /// Puts [module] into passive slot [index] (null: empties it).
  Future<bool> setSlot(int index, RobotModule? module) async {
    var done = false;
    await _update((r) {
      final next = setPassiveSlot(r, index, module);
      done = next != null;
      return next;
    });
    return done;
  }

  /// A new challenger after training [sessionId] (robot [code]).
  Future<void> setChallenge(String code, int sessionId) => _update(
    (r) => r.copyWith(
      challengeCode: () => code,
      challengeSessionId: () => sessionId,
      challengeFought: false,
    ),
  );

  /// The challenger of [code] was fought, whatever the outcome (an older
  /// one changes nothing).
  Future<void> challengeFought(String code) => _update(
    (r) => r.challengeCode == code ? r.copyWith(challengeFought: true) : null,
  );

  Stream<List<RobotBattle>> watchBattles() => _db.robotDao.watchBattles();

  /// Writes a fought battle into the log, right when it starts – leaving
  /// the battle screen early does not undo it.
  Future<void> addBattle({
    required BattleKind kind,
    required String opponentName,
    required String opponentCode,
    required String ownCode,
    required int seed,
    required BattleOutcome outcome,
    required int rulesVersion,
  }) => _db.robotDao.insertBattle(
    RobotBattlesCompanion.insert(
      foughtAt: storageTime(_clock.now()),
      storedKind: kind == BattleKind.challenge
          ? BattleKind.practice.code
          : kind.code,
      challenge: Value(kind == BattleKind.challenge),
      opponentName: opponentName,
      opponentCode: opponentCode,
      ownCode: ownCode,
      seed: seed,
      outcome: outcome,
      rulesVersion: rulesVersion,
    ),
  );
}
