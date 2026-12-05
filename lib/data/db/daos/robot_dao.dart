import 'package:drift/drift.dart';

import '../../../domain/models/models.dart';
import '../database.dart';
import '../tables.dart';

part 'robot_dao.g.dart';

/// The robot row and the battle log (schema 12, 2.0.0).
@DriftAccessor(tables: [RobotTable, RobotBattles])
class RobotDao extends DatabaseAccessor<AppDatabase> with _$RobotDaoMixin {
  RobotDao(super.attachedDatabase);

  SimpleSelectStatement<$RobotTableTable, RobotState> _row() =>
      select(robotTable)..where((r) => r.id.equals(RobotState.singletonId));

  Stream<RobotState?> watch() => _row().watchSingleOrNull();

  Future<RobotState?> get() => _row().getSingleOrNull();

  Future<void> write(RobotState robot) =>
      into(robotTable).insertOnConflictUpdate(robot.toInsertable());

  /// Builds the robot at [now] if there is none yet; never overwrites.
  Future<void> ensureRow(DateTime now) => into(robotTable).insert(
    RobotState(builtAt: now).toInsertable(),
    mode: InsertMode.insertOrIgnore,
  );

  Stream<List<RobotBattle>> watchBattles() => (select(
    robotBattles,
  )..orderBy([(b) => OrderingTerm.desc(b.foughtAt)])).watch();

  Future<int> insertBattle(RobotBattlesCompanion battle) =>
      into(robotBattles).insert(battle);
}
