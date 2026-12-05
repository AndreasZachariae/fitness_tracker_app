import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/features/robot/sprites/pixel_grid.dart';
import 'package:gymlog/features/robot/sprites/robot_sprite.dart';
import 'package:gymlog/features/robot/sprites/sprite_fit.dart';

/// App icon: the robot as large as possible in the circle (2.0.0).
void main() {
  final rows = iconLifter();

  double farthest(SpriteFit fit, double centre) {
    var far = 0.0;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows.first.length; x++) {
        if (rows[y][x] == Px.empty) continue;
        for (final (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)]) {
          final px = fit.left + (x + dx) * fit.unit - centre;
          final py = fit.top + (y + dy) * fit.unit - centre;
          far = math.max(far, math.sqrt(px * px + py * py));
        }
      }
    }
    return far;
  }

  test('the motif is cut above the hips', () {
    expect(rows, hasLength(lifterIconRows));
    expect(rows.first, hasLength(lifterWidth));
  });

  test('every pixel stays inside with the margin; the face is centred', () {
    const d = 108.0;
    const margin = 4.0;
    final free = fitInCircle(rows, diameter: d, margin: margin);
    final face = fitInCircle(
      rows,
      diameter: d,
      margin: margin,
      anchor: iconFaceCenter,
    );
    for (final fit in [free, face]) {
      expect(farthest(fit, d / 2), lessThanOrEqualTo(d / 2 - margin + 1e-9));
      // As large as possible: the farthest pixel touches the margin.
      expect(farthest(fit, d / 2), closeTo(d / 2 - margin, 0.6));
    }
    final (ax, ay) = iconFaceCenter;
    expect(face.left + ax * face.unit, closeTo(d / 2, 1e-9));
    expect(face.top + ay * face.unit, closeTo(d / 2, 1e-9));
    // Centring the face costs some size.
    expect(face.unit, lessThan(free.unit));
    // The face centre lies on the screen of the head.
    expect(
      rows[ay.floor()][ax.floor()],
      anyOf(Px.screen, Px.screenLine, Px.glow),
    );
  });
}
