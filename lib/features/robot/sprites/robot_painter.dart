import 'package:flutter/widgets.dart';

import '../../../core/theme/palette.dart';
import '../../../domain/robot/paint_jobs.dart';
import '../../../domain/robot/stats.dart';
import 'pixel_grid.dart';

/// Colours of the robot's roles (2.0.0): the paint job colours the body,
/// the battery the six-pack cells. Pixel art has its own fixed colours in
/// both themes, like a picture.
final class RobotColors {
  const RobotColors({
    required this.body,
    required this.bodyLight,
    required this.bodyDark,
    required this.cell,
  });

  /// [level] (0–4) and [phase] colour the battery cells.
  factory RobotColors.of(
    PaintJob paint, {
    int level = batteryQuarters,
    Battery phase = Battery.charged,
  }) {
    final (body, light, dark) = switch (paint) {
      PaintJob.steel => (
        const Color(0xFF9AA4AE),
        const Color(0xFFCAD1D8),
        const Color(0xFF65707B),
      ),
      PaintJob.blue => (
        Palette.plateBlue,
        const Color(0xFF5A8FE0),
        const Color(0xFF15428A),
      ),
      PaintJob.red => (
        const Color(0xFFC8322E),
        const Color(0xFFE66A62),
        const Color(0xFF8A1F1C),
      ),
      PaintJob.gold => (
        const Color(0xFFD9A520),
        const Color(0xFFF4CF62),
        const Color(0xFF9C7110),
      ),
      PaintJob.carbon => (
        const Color(0xFF353B41),
        const Color(0xFF59626B),
        const Color(0xFF22272B),
      ),
    };
    final cell = phase == Battery.rusted
        ? const Color(0xFF2B3036)
        : phase == Battery.fresh || level == 2
        ? Palette.plateYellow
        : level >= 3
        ? const Color(0xFF3FBF6E)
        : const Color(0xFFE5483F);
    return RobotColors(
      body: body,
      bodyLight: light,
      bodyDark: dark,
      cell: cell,
    );
  }

  final Color body;
  final Color bodyLight;
  final Color bodyDark;
  final Color cell;

  static const outline = Palette.iron;

  /// Rim around the sprite on a dark background.
  static const darkRim = Color(0xFF59616A);
  static const metal = Color(0xFF7E868E);
  static const metalLight = Color(0xFFADB4BA);
  static const metalDark = Color(0xFF4B5258);
  static const glow = Color(0xFF5CC8F0);
  static const white = Color(0xFFF4F7FA);
  static const screen = Color(0xFF13222B);
  static const red = Color(0xFFE5483F);
  static const rust = Color(0xFFA5582C);
  static const rustDark = Color(0xFF6B3A1E);

  Color? of(String role) => switch (role) {
    Px.outline => outline,
    Px.body => body,
    Px.bodyLight => bodyLight,
    Px.bodyDark => bodyDark,
    Px.metal => metal,
    Px.metalLight => metalLight,
    Px.metalDark => metalDark,
    Px.glow => glow,
    Px.white => white,
    Px.screen => screen,
    Px.red => red,
    Px.cell => cell,
    Px.rust => rust,
    Px.rustDark => rustDark,
    Px.bodyDeep => Color.lerp(bodyDark, outline, 0.45),
    Px.bodyShine => Color.lerp(bodyLight, white, 0.55),
    Px.metalShine => const Color(0xFFD5DADF),
    Px.screenLine => const Color(0xFF1A2E39),
    Px.yellow => const Color(0xFFF2B705),
    Px.cable => const Color(0xFF2E3338),
    _ => null,
  };
}

/// Paints a role raster with square, crisp pixels, centred in the canvas.
/// Runs of the same colour in a row are one rectangle.
class RolePainter extends CustomPainter {
  RolePainter(this.rows, this.colors, {this.flash = false, this.rim});

  final List<String> rows;
  final RobotColors colors;

  /// Colour of a 1-pixel rim around the sprite, so the dark outline stays
  /// visible on a dark background; null: none.
  final Color? rim;

  /// Hit in a battle: every pixel white for a moment.
  final bool flash;

  /// Size of one sprite pixel for [size].
  static double unitFor(Size size, int cols, int rows) {
    final u = size.width / cols < size.height / rows
        ? size.width / cols
        : size.height / rows;
    return u;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cols = rows.first.length;
    final unit = unitFor(size, cols, rows.length);
    final dx = (size.width - unit * cols) / 2;
    final dy = (size.height - unit * rows.length) / 2;
    final paint = Paint()..isAntiAlias = false;
    if (rim != null) {
      bool filled(int x, int y) =>
          y >= 0 &&
          y < rows.length &&
          x >= 0 &&
          x < cols &&
          rows[y][x] != Px.empty;
      paint.color = rim!;
      for (var y = -1; y <= rows.length; y++) {
        for (var x = -1; x <= cols; x++) {
          if (filled(x, y)) continue;
          if (filled(x - 1, y) ||
              filled(x + 1, y) ||
              filled(x, y - 1) ||
              filled(x, y + 1)) {
            canvas.drawRect(
              Rect.fromLTWH(
                dx + x * unit,
                dy + y * unit,
                unit + 0.5,
                unit + 0.5,
              ),
              paint,
            );
          }
        }
      }
    }
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      var x = 0;
      while (x < cols) {
        final role = row[x];
        final start = x;
        while (x < cols && row[x] == role) {
          x++;
        }
        var color = colors.of(role);
        if (color == null) continue;
        if (flash && role != Px.outline) color = RobotColors.white;
        paint.color = color;
        // A hair wider and taller so neighbouring runs leave no seams.
        canvas.drawRect(
          Rect.fromLTWH(
            dx + start * unit,
            dy + y * unit,
            (x - start) * unit + 0.5,
            unit + 0.5,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(RolePainter old) =>
      !identical(old.rows, rows) ||
      old.colors.body != colors.body ||
      old.colors.cell != colors.cell ||
      old.flash != flash ||
      old.rim != rim;
}
