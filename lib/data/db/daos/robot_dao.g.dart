// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'robot_dao.dart';

// ignore_for_file: type=lint
mixin _$RobotDaoMixin on DatabaseAccessor<AppDatabase> {
  $RobotTableTable get robotTable => attachedDatabase.robotTable;
  $RobotBattlesTable get robotBattles => attachedDatabase.robotBattles;
  RobotDaoManager get managers => RobotDaoManager(this);
}

class RobotDaoManager {
  final _$RobotDaoMixin _db;
  RobotDaoManager(this._db);
  $$RobotTableTableTableManager get robotTable =>
      $$RobotTableTableTableManager(_db.attachedDatabase, _db.robotTable);
  $$RobotBattlesTableTableManager get robotBattles =>
      $$RobotBattlesTableTableManager(_db.attachedDatabase, _db.robotBattles);
}
