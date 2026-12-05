/// Fitting a pixel sprite into a circle (2.0.0, app icon): as large as
/// possible so that every filled pixel stays inside the circle with a small
/// margin. Pure Dart.
library;

import 'dart:math' as math;

import 'pixel_grid.dart';

/// Size of one sprite pixel and the top left corner of the sprite, in the
/// units of the circle's [diameter].
typedef SpriteFit = ({double unit, double left, double top});

///
/// With [anchor] (a point in sprite pixels) that point sits exactly in the
/// centre of the circle, e.g. the face of the robot; the sprite gets as
/// large as it can around it.
SpriteFit fitInCircle(
  List<String> rows, {
  required double diameter,
  required double margin,
  (double, double)? anchor,
}) {
  final cols = rows.first.length;
  final radius = diameter / 2 - margin;
  if (anchor != null) {
    final (ax, ay) = anchor;
    var far = 0.0;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < cols; x++) {
        if (rows[y][x] == Px.empty) continue;
        for (final (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)]) {
          final cx = x + dx - ax;
          final cy = y + dy - ay;
          far = math.max(far, math.sqrt(cx * cx + cy * cy));
        }
      }
    }
    final unit = radius / far;
    return (
      unit: unit,
      left: diameter / 2 - ax * unit,
      top: diameter / 2 - ay * unit,
    );
  }
  // Corners of all filled pixels relative to the sprite's centre, in pixels.
  final corners = <(double, double)>[];
  for (var y = 0; y < rows.length; y++) {
    for (var x = 0; x < cols; x++) {
      if (rows[y][x] == Px.empty) continue;
      for (final (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)]) {
        corners.add((x + dx - cols / 2, y + dy - rows.length / 2));
      }
    }
  }
  // Best vertical shift (in pixels) and the unit it allows.
  var best = (unit: 0.0, shift: 0.0);
  for (var shift = -rows.length / 4; shift <= rows.length / 4; shift += 0.5) {
    var far = 0.0;
    for (final (cx, cy) in corners) {
      far = math.max(far, math.sqrt(cx * cx + (cy + shift) * (cy + shift)));
    }
    final unit = radius / far;
    if (unit > best.unit) best = (unit: unit, shift: shift);
  }
  final unit = best.unit;
  return (
    unit: unit,
    left: diameter / 2 - cols / 2 * unit,
    top: diameter / 2 - (rows.length / 2 - best.shift) * unit,
  );
}
