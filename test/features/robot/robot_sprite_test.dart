import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/domain/robot/paint_jobs.dart';
import 'package:gymlog/domain/robot/regions.dart';
import 'package:gymlog/features/robot/sprites/pixel_grid.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';

/// The pixel robot (2.0.0, docs/ROBOTER.md §6).
void main() {
  Map<RobotRegion, int> all(int s) => {
    for (final r in RobotRegion.values) r: s,
  };

  int filled(List<String> rows) => rows.fold(
    0,
    (n, r) => n + r.split('').where((c) => c != Px.empty).length,
  );

  test('all 729 builds are 72 × 96 pixels of known colour roles', () {
    for (var i = 0; i < 729; i++) {
      final stages = <RobotRegion, int>{};
      var n = i;
      for (final r in RobotRegion.values) {
        stages[r] = n % 3 + 1;
        n ~/= 3;
      }
      final rows = composeRobot(RobotLook(stages: stages));
      expect(rows, hasLength(spriteHeight));
      for (final row in rows) {
        expect(row, hasLength(spriteWidth));
        for (final c in row.split('')) {
          expect(Px.all.contains(c), isTrue, reason: 'role $c');
        }
      }
    }
  });

  test('the body is symmetric (below the face)', () {
    for (final s in [1, 2, 3]) {
      for (final bob in [false, true]) {
        final rows = composeRobot(RobotLook(stages: all(s), bob: bob));
        for (var y = 29; y < spriteHeight; y++) {
          final row = rows[y].split('');
          // Light comes from the same side for both halves: compare shapes.
          final shape = [for (final c in row) c == Px.empty ? 0 : 1];
          expect(shape.reversed.toList(), shape, reason: 'stage $s, row $y');
        }
      }
    }
  });

  test('every region grows visibly with its stage', () {
    for (final r in RobotRegion.values) {
      final sizes = [
        for (final s in [1, 2, 3]) composeRobot(RobotLook(stages: {r: s})),
      ];
      expect(sizes[0], isNot(equals(sizes[1])), reason: '$r 1 → 2');
      expect(sizes[1], isNot(equals(sizes[2])), reason: '$r 2 → 3');
      if (r != RobotRegion.chest && r != RobotRegion.core) {
        expect(filled(sizes[2]), greaterThan(filled(sizes[0])), reason: '$r');
      }
    }
  });

  test('faces, antenna, rust and battery cells', () {
    final faces = {
      for (final m in RobotMood.values)
        m: composeRobot(RobotLook(mood: m)).sublist(12, 24).join(),
    };
    expect(faces.values.toSet(), hasLength(RobotMood.values.length));

    final on = composeRobot(const RobotLook());
    final off = composeRobot(const RobotLook(antennaOn: false));
    expect(on[1], contains(Px.red));
    expect(off[1], isNot(contains(Px.red)));

    String joined(int rust) =>
        composeRobot(RobotLook(stages: all(3), rust: rust)).join();
    final rust0 = Px.rust.allMatches(joined(0)).length;
    final rust1 = Px.rust.allMatches(joined(1)).length;
    final rust2 = Px.rust.allMatches(joined(2)).length;
    expect(rust0, 0);
    expect(rust1, greaterThan(0));
    expect(rust2, greaterThan(rust1));

    // Six battery cells only on the massive core.
    expect(composeRobot(RobotLook(stages: all(3))).join(), contains(Px.cell));
    expect(
      composeRobot(RobotLook(stages: all(2))).join(),
      isNot(contains(Px.cell)),
    );
  });

  test('the massive core is a six-pack under every chest', () {
    for (final chest in [1, 2, 3]) {
      final rows = composeRobot(
        RobotLook(
          stages: {...all(1), RobotRegion.core: 3, RobotRegion.chest: chest},
        ),
      );
      var shines = 0;
      for (var y = 50; y < 64; y++) {
        shines += Px.white.allMatches(rows[y].substring(24, 48)).length;
      }
      expect(shines, 6, reason: 'chest $chest');
    }
  });

  test('emergency power turns every light off', () {
    final rows = composeRobot(
      RobotLook(stages: all(3), mood: RobotMood.sleeping, powered: false),
    ).join();
    expect(rows, isNot(contains(Px.glow)));
    expect(rows, isNot(contains(Px.white)));
    expect(composeRobot(RobotLook(stages: all(3))).join(), contains(Px.glow));
  });

  test('anchors of the labels lie on the robot', () {
    for (final s in [1, 3]) {
      final rows = composeRobot(RobotLook(stages: all(s)));
      for (final MapEntry(key: r, value: (x, y)) in regionAnchors.entries) {
        expect(rows[y][x], isNot(Px.empty), reason: '$r, stage $s');
      }
    }
  });

  test('paint jobs unlock with trainings', () {
    expect(PaintJob.bestFor(0), PaintJob.steel);
    expect(PaintJob.bestFor(9), PaintJob.steel);
    expect(PaintJob.bestFor(10), PaintJob.blue);
    expect(PaintJob.bestFor(49), PaintJob.red);
    expect(PaintJob.bestFor(50), PaintJob.gold);
    expect(PaintJob.bestFor(250), PaintJob.carbon);
    for (final p in PaintJob.values) {
      expect(PaintJob.fromCode(p.code), p);
    }
  });

  test('lifting pose for the app icon: wider, symmetric, heavy barbell', () {
    for (final stage in [1, 2, 3]) {
      final rows = composeLifter(
        RobotLook(stages: all(stage), mood: RobotMood.happy),
      );
      expect(rows, hasLength(lifterHeight));
      for (final row in rows) {
        expect(row, hasLength(lifterWidth));
        final shape = [for (final c in row.split('')) c == Px.empty ? 0 : 1];
        expect(shape.reversed.toList(), shape, reason: 'stage $stage');
      }
      // Red plates at both ends of the bar, the bar between the fists.
      expect(rows[10][3], Px.red);
      expect(rows[10][lifterWidth - 4], Px.red);
      expect(rows[11][18], isNot(Px.empty));
      // The head sits below the bar.
      expect(rows.sublist(24, 44).join(), contains(Px.screen));
    }
  });
}
