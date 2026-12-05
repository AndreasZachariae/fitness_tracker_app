/// A small pixel raster of colour roles for the robot sprite (2.0.0,
/// docs/ROBOTER.md §6). Pure Dart: shapes are filled into a layer, the
/// layer gets a 1-pixel outline and simple shading, then layers are stacked
/// back to front. The result is a list of strings, one letter per pixel.
library;

/// Colour roles; the painter maps them to colours (paint job, battery).
abstract final class Px {
  static const empty = '.';
  static const outline = 'o';
  static const body = 'B';
  static const bodyLight = 'H';
  static const bodyDark = 'D';
  static const metal = 'M';
  static const metalLight = 'N';
  static const metalDark = 'K';
  static const glow = 'G';
  static const white = 'W';
  static const screen = 'S';
  static const red = 'R';

  /// Battery cells of the six-pack: their colour shows the battery.
  static const cell = 'C';
  static const rust = 'U';
  static const rustDark = 'V';

  static const all = '.oBHDMNKGWSRCUV';
}

final class PixelGrid {
  PixelGrid(this.width, this.height)
    : _px = List.generate(height, (_) => List.filled(width, Px.empty));

  final int width;
  final int height;
  final List<List<String>> _px;

  String at(int x, int y) =>
      x < 0 || y < 0 || x >= width || y >= height ? Px.empty : _px[y][x];

  void set(int x, int y, String role) {
    if (x < 0 || y < 0 || x >= width || y >= height) return;
    _px[y][x] = role;
  }

  /// Rectangle from (x0, y0) to (x1, y1), both included.
  void rect(int x0, int y0, int x1, int y1, String role) {
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        set(x, y, role);
      }
    }
  }

  /// Rectangle with the four corner pixels cut off.
  void roundRect(int x0, int y0, int x1, int y1, String role) {
    rect(x0, y0, x1, y1, role);
    for (final (x, y) in [(x0, y0), (x1, y0), (x0, y1), (x1, y1)]) {
      set(x, y, Px.empty);
    }
  }

  /// Filled ellipse around the pixel centre (cx, cy) with radii rx, ry.
  void ellipse(double cx, double cy, double rx, double ry, String role) {
    for (var y = (cy - ry).floor(); y <= (cy + ry).ceil(); y++) {
      for (var x = (cx - rx).floor(); x <= (cx + rx).ceil(); x++) {
        final dx = (x - cx) / rx;
        final dy = (y - cy) / ry;
        if (dx * dx + dy * dy <= 1.0) set(x, y, role);
      }
    }
  }

  /// Draws [rows] with its top left at (x, y); '.' leaves pixels as they
  /// are.
  void stamp(int x, int y, List<String> rows) {
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final role = rows[r][c];
        if (role != Px.empty) set(x + c, y + r, role);
      }
    }
  }

  /// Turns the border pixels of every shape into the outline (inner
  /// outline: the shape keeps its size) and shades fills: top row light,
  /// bottom row and right column dark.
  void outlineAndShade() {
    bool filled(int x, int y) => at(x, y) != Px.empty;
    final border = <(int, int)>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (!filled(x, y)) continue;
        if (!filled(x - 1, y) ||
            !filled(x + 1, y) ||
            !filled(x, y - 1) ||
            !filled(x, y + 1)) {
          border.add((x, y));
        }
      }
    }
    for (final (x, y) in border) {
      set(x, y, Px.outline);
    }
    final shaded = <(int, int, String)>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final role = at(x, y);
        final light = switch (role) {
          Px.body => Px.bodyLight,
          Px.metal => Px.metalLight,
          _ => null,
        };
        if (light == null) continue;
        final dark = role == Px.body ? Px.bodyDark : Px.metalDark;
        if (at(x, y - 1) == Px.outline) {
          shaded.add((x, y, light));
        } else if (at(x, y + 1) == Px.outline || at(x + 1, y) == Px.outline) {
          shaded.add((x, y, dark));
        }
      }
    }
    for (final (x, y, role) in shaded) {
      set(x, y, role);
    }
  }

  /// Copies this layer onto [target]; empty pixels stay transparent.
  void drawOnto(PixelGrid target) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final role = _px[y][x];
        if (role != Px.empty) target.set(x, y, role);
      }
    }
  }

  /// This layer mirrored left to right.
  PixelGrid mirrored() {
    final m = PixelGrid(width, height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        m._px[y][width - 1 - x] = _px[y][x];
      }
    }
    return m;
  }

  List<String> rows() => [for (final row in _px) row.join()];
}
