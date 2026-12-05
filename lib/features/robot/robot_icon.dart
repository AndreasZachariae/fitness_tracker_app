import 'package:flutter/widgets.dart';

/// The robot head as a small pixel icon (2.0.0): the symbol of the robot tab
/// in the navigation bar. Takes colour and size from the [IconTheme] like an
/// [Icon], so the navigation bar can tint it.
///
/// [filled] is the selected look (solid head, eyes and mouth cut out); the
/// unselected one is the outline with eyes and mouth.
class RobotIcon extends StatelessWidget {
  const RobotIcon({this.filled = false, this.size, this.color, super.key});

  final bool filled;
  final double? size;
  final Color? color;

  /// 16 × 16 pixels (2.0.0, chosen by the human): head with antenna, ear
  /// bolts, eyes and mouth; `#` = colour, `.` = transparent.
  static const filledPixels = [
    '......####......',
    '......####......',
    '.......##.......',
    '..############..',
    '..############..',
    '..############..',
    '..##..####..##..',
    '####..####..####',
    '################',
    '################',
    '..############..',
    '..###......###..',
    '..############..',
    '..############..',
    '..############..',
    '................',
  ];

  static const outlinePixels = [
    '......####......',
    '......####......',
    '.......##.......',
    '..############..',
    '..#..........#..',
    '..#..........#..',
    '..#.##....##.#..',
    '###.##....##.###',
    '###..........###',
    '###..........###',
    '..#..........#..',
    '..#..######..#..',
    '..#..........#..',
    '..#..........#..',
    '..############..',
    '................',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: PixelPainter(
          filled ? filledPixels : outlinePixels,
          color ?? theme.color ?? const Color(0xFF000000),
        ),
      ),
    );
  }
}

/// Paints a pixel raster (`#` = [color]) into the whole canvas, scaled to
/// square pixels and centred. Runs of a row are drawn as one rectangle so
/// neighbouring pixels have no seams.
class PixelPainter extends CustomPainter {
  PixelPainter(this.pixels, this.color);

  final List<String> pixels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = pixels.length;
    final cols = pixels.first.length;
    final unit = (size.width / cols) < (size.height / rows)
        ? size.width / cols
        : size.height / rows;
    final dx = (size.width - unit * cols) / 2;
    final dy = (size.height - unit * rows) / 2;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < rows; y++) {
      final row = pixels[y];
      var x = 0;
      while (x < cols) {
        if (row[x] != '#') {
          x++;
          continue;
        }
        final start = x;
        while (x < cols && row[x] == '#') {
          x++;
        }
        canvas.drawRect(
          Rect.fromLTWH(
            dx + start * unit,
            dy + y * unit,
            (x - start) * unit,
            unit,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PixelPainter old) =>
      old.color != color || !identical(old.pixels, pixels);
}
