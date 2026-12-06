import 'package:flutter/material.dart';

import '../../domain/robot/stat_symbol.dart';
import '../../domain/robot/stats.dart';

export '../../domain/robot/stat_symbol.dart';

// One symbol per battle value (2.0.0, wish of the human): used wherever the
// value appears – overview, details, battle program, battle text.

/// Pixel symbols, 12 × 12; `#` = the symbol's colour.
const _rasters = <StatSymbol, List<String>>{
  StatSymbol.hitPoints: [
    '............',
    '.###....###.',
    '#####..#####',
    '############',
    '############',
    '############',
    '.##########.',
    '..########..',
    '...######...',
    '....####....',
    '.....##.....',
    '............',
  ],
  StatSymbol.precision: [
    '.....##.....',
    '...######...',
    '..##.##.##..',
    '.##..##..##.',
    '.#........#.',
    '####....####',
    '####....####',
    '.#........#.',
    '.##..##..##.',
    '..##.##.##..',
    '...######...',
    '.....##.....',
  ],
  StatSymbol.luck: [
    '.###....###.',
    '#####..#####',
    '#####..#####',
    '.####..####.',
    '..###..###..',
    '............',
    '..###..###..',
    '.####..####.',
    '#####..#####',
    '#####.######',
    '.###...####.',
    '........##..',
  ],
  StatSymbol.initiative: [
    '.......####.',
    '......####..',
    '.....####...',
    '....####....',
    '...########.',
    '..########..',
    '......####..',
    '.....####...',
    '....####....',
    '...####.....',
    '..###.......',
    '.##.........',
  ],
  StatSymbol.streak: [
    '.....##.....',
    '....###.....',
    '....####....',
    '...#####..#.',
    '...######.#.',
    '..#########.',
    '.##########.',
    '.####..####.',
    '.###....###.',
    '.###....###.',
    '..###..###..',
    '...######...',
  ],
  StatSymbol.damage: [
    '.....##.....',
    '.#...##...#.',
    '..#..##..#..',
    '...######...',
    '...######...',
    '############',
    '############',
    '...######...',
    '...######...',
    '..#..##..#..',
    '.#...##...#.',
    '.....##.....',
  ],
  StatSymbol.heal: [
    '....####....',
    '....####....',
    '....####....',
    '....####....',
    '############',
    '############',
    '############',
    '############',
    '....####....',
    '....####....',
    '....####....',
    '....####....',
  ],
};

/// Colours of the symbols, the same in light and dark mode.
Color statColor(StatSymbol s, {BatteryStatus? battery}) => switch (s) {
  StatSymbol.hitPoints => const Color(0xFFE5483F),
  StatSymbol.battery => batteryColor(battery ?? _full),
  StatSymbol.precision => const Color(0xFF3B82D6),
  StatSymbol.luck => const Color(0xFF2FA65A),
  StatSymbol.initiative => const Color(0xFFE8A200),
  StatSymbol.streak => const Color(0xFFF26B1D),
  StatSymbol.damage => const Color(0xFFE0661A),
  StatSymbol.heal => const Color(0xFF2FA65A),
};

const _full = BatteryStatus(Battery.charged, batteryQuarters);

/// Green from ¾, yellow at ½, red below; grey before the first training.
Color batteryColor(BatteryStatus b) => b.phase == Battery.fresh
    ? const Color(0xFF9AA0A6)
    : b.level >= 3
    ? const Color(0xFF2FA65A)
    : b.level == 2
    ? const Color(0xFFE8A200)
    : const Color(0xFFE5483F);

class StatIcon extends StatelessWidget {
  const StatIcon(this.symbol, {this.size = 16, this.battery, super.key});

  final StatSymbol symbol;
  final double size;

  /// For [StatSymbol.battery]: its charge (colour and fill).
  final BatteryStatus? battery;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: symbol == StatSymbol.battery
          ? _BatteryPainter(
              (battery ?? _full).level / batteryQuarters,
              batteryColor(battery ?? _full),
              Theme.of(context).colorScheme.onSurfaceVariant,
            )
          : _RasterPainter(_rasters[symbol]!, statColor(symbol)),
    ),
  );
}

class _RasterPainter extends CustomPainter {
  _RasterPainter(this.rows, this.color);

  final List<String> rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / rows.first.length;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      var x = 0;
      final row = rows[y];
      while (x < row.length) {
        if (row[x] != '#') {
          x++;
          continue;
        }
        final start = x;
        while (x < row.length && row[x] == '#') {
          x++;
        }
        canvas.drawRect(
          Rect.fromLTWH(start * unit, y * unit, (x - start) * unit, unit),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RasterPainter old) =>
      old.color != color || !identical(old.rows, rows);
}

/// A battery lying on its side, filled by [level].
class _BatteryPainter extends CustomPainter {
  _BatteryPainter(this.level, this.color, this.frame);

  final double level;
  final Color color;
  final Color frame;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Rect.fromLTWH(0, h * 0.25, w * 0.86, h * 0.5);
    canvas
      ..drawRect(
        body.deflate(w * 0.04),
        Paint()
          ..color = frame
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.08,
      )
      ..drawRect(
        Rect.fromLTWH(w * 0.86, h * 0.38, w * 0.12, h * 0.24),
        Paint()..color = frame,
      );
    if (level > 0) {
      final inner = body.deflate(w * 0.14);
      canvas.drawRect(
        Rect.fromLTWH(inner.left, inner.top, inner.width * level, inner.height),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_BatteryPainter old) =>
      old.level != level || old.color != color || old.frame != frame;
}

/// Text with a symbol in front, e.g. "❤ 12/13".
class StatLabel extends StatelessWidget {
  const StatLabel(
    this.symbol,
    this.text, {
    this.style,
    this.battery,
    super.key,
  });

  final StatSymbol symbol;
  final String text;
  final TextStyle? style;
  final BatteryStatus? battery;

  @override
  Widget build(BuildContext context) {
    final s = style ?? Theme.of(context).textTheme.labelLarge;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StatIcon(symbol, size: (s?.fontSize ?? 14) * 1.05, battery: battery),
        const SizedBox(width: 4),
        Text(text, style: s),
      ],
    );
  }
}

/// A [StatIcon] inside running text.
InlineSpan statSpan(
  StatSymbol symbol, {
  double size = 14,
  BatteryStatus? battery,
}) => WidgetSpan(
  alignment: PlaceholderAlignment.middle,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: StatIcon(symbol, size: size, battery: battery),
  ),
);

/// Two crossed swords (2.0.0, wish of the human: the symbol of "Kämpfen"),
/// drawn like a Material symbol in the colour of the surrounding icon theme.
class SwordsIcon extends StatelessWidget {
  const SwordsIcon({this.size, super.key});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    return SizedBox.square(
      dimension: s,
      child: CustomPaint(
        painter: _SwordsPainter(theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

class _SwordsPainter extends CustomPainter {
  _SwordsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..strokeWidth = s * 0.09
      ..strokeCap = StrokeCap.round;
    void sword(bool mirrored) {
      Offset p(double x, double y) => Offset((mirrored ? 1 - x : x) * s, y * s);
      // Blade: a long narrow triangle from the tip to the guard.
      canvas.drawPath(
        Path()
          ..moveTo(p(0.10, 0.10).dx, p(0.10, 0.10).dy)
          ..lineTo(p(0.68, 0.60).dx, p(0.68, 0.60).dy)
          ..lineTo(p(0.60, 0.68).dx, p(0.60, 0.68).dy)
          ..close(),
        fill,
      );
      // Guard across the blade, grip and pommel.
      canvas
        ..drawLine(p(0.52, 0.76), p(0.76, 0.52), line)
        ..drawLine(p(0.66, 0.66), p(0.82, 0.82), line)
        ..drawCircle(p(0.87, 0.87), s * 0.065, fill);
    }

    sword(false);
    sword(true);
  }

  @override
  bool shouldRepaint(_SwordsPainter old) => old.color != color;
}
