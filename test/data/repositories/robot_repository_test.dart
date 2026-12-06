import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/data/demo/demo_data.dart';
import 'package:gymlog/data/repositories/maintenance_repository.dart';
import 'package:gymlog/data/repositories/robot_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/robot/actions.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';

import '../../helpers/test_db.dart';

/// The robot's choices (2.0.0, schema 12).
void main() {
  late AppDatabase db;
  late RobotRepository repo;
  final built = DateTime.utc(2026, 12, 5, 17);

  setUp(() {
    db = newTestDatabase();
    repo = RobotRepository(db, FixedClock(built));
  });
  tearDown(() => db.close());

  Future<RobotState> current() => repo.watch().first;

  test('built on first use with the clock, then never again', () async {
    final r = await current();
    expect(r.builtAt, built);
    expect(r.name, RobotState.defaultName);
    expect(r.named, isFalse);
    expect(r.program, isNull);
    expect(r.paint, isNull);
    final later = RobotRepository(db, FixedClock(DateTime.utc(2027)));
    expect((await later.watch().first).builtAt, built);
  });

  test('name: trimmed, 1 to 20 characters, marks the robot named', () async {
    expect(await repo.rename('   '), isFalse);
    expect(await repo.rename('Einundzwanzig Zeichen'), isFalse);
    expect((await current()).named, isFalse);
    expect(await repo.rename('  Blechbüchse  '), isTrue);
    final r = await current();
    expect((r.name, r.named), ('Blechbüchse', true));
    // Longer than the old 12: kept in full (column long_name).
    expect(await repo.rename('Blechbüchsen-Armee 2'), isTrue);
    expect((await current()).name, 'Blechbüchsen-Armee 2');
  });

  test('program and paint are stored and can go back to automatic', () async {
    await repo.setProgram(const [
      RobotAction.tornadoKick,
      null,
      RobotAction.rocketFist,
    ]);
    expect((await current()).program, [
      RobotAction.tornadoKick,
      null,
      RobotAction.rocketFist,
    ]);
    await repo.setProgram(null);
    expect((await current()).program, isNull);
    await repo.setPaint(PaintJob.gold);
    expect((await current()).paint, PaintJob.gold);
    await repo.setPaint(null);
    expect((await current()).paint, isNull);
  });

  test('modules: unlock with enough points, two passive slots', () async {
    expect(await repo.unlock(RobotModule.emergencyReserve, 2), isFalse);
    expect(await repo.unlock(RobotModule.armorPlates, 2), isTrue);
    expect(await repo.unlock(RobotModule.armorPlates, 2), isFalse);
    expect(await repo.unlock(RobotModule.turboFan, 1), isTrue);
    expect(await repo.unlock(RobotModule.extraBattery, 5), isTrue);
    expect((await current()).unlockedModules, [
      RobotModule.armorPlates,
      RobotModule.turboFan,
      RobotModule.extraBattery,
    ]);
    expect(await repo.setSlot(0, RobotModule.armorPlates), isTrue);
    expect(await repo.setSlot(1, RobotModule.turboFan), isTrue);
    // Already in the other slot.
    expect(await repo.setSlot(0, RobotModule.turboFan), isFalse);
    expect(await repo.setSlot(1, RobotModule.extraBattery), isTrue);
    expect((await current()).passiveSlots, [
      RobotModule.armorPlates,
      RobotModule.extraBattery,
    ]);
    expect(await repo.setSlot(0, null), isTrue);
    expect((await current()).passiveSlots, [RobotModule.extraBattery]);
  });

  group('replacing all data', () {
    MaintenanceRepository maintenance() => MaintenanceRepository(db);

    test('demo data and old backups keep the robot and its battles', () async {
      await repo.rename('Blech');
      await db.robotDao.insertBattle(
        RobotBattlesCompanion.insert(
          foughtAt: built,
          kind: BattleKind.practice,
          opponentName: 'Rostlaube',
          opponentCode: 'a',
          ownCode: 'b',
          seed: 1,
          outcome: BattleOutcome.win,
          rulesVersion: 1,
        ),
      );
      await maintenance().replaceAll(generateDemoData(now: testNow));
      expect((await current()).name, 'Blech');
      expect(await db.select(db.robotBattles).get(), hasLength(1));
    });

    test('a backup with a robot replaces it; loadDataset has it', () async {
      await repo.rename('Blech');
      final data = await maintenance().loadDataset();
      expect(data.robot!.name, 'Blech');
      expect(data.robotBattles, isEmpty);
      await repo.rename('Anders');
      await maintenance().replaceAll(data);
      expect((await current()).name, 'Blech');
    });

    test('delete everything builds a new robot on next use', () async {
      await repo.rename('Blech');
      await maintenance().wipeAll();
      expect(await db.robotDao.get(), isNull);
      expect((await current()).name, RobotState.defaultName);
    });
  });
}
