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
Color statColor(StatSymbol s, {Battery? battery}) => switch (s) {
  StatSymbol.hitPoints => const Color(0xFFE5483F),
  StatSymbol.battery => batteryColor(battery ?? Battery.full),
  StatSymbol.precision => const Color(0xFF3B82D6),
  StatSymbol.luck => const Color(0xFF2FA65A),
  StatSymbol.initiative => const Color(0xFFE8A200),
  StatSymbol.damage => const Color(0xFFE0661A),
  StatSymbol.heal => const Color(0xFF2FA65A),
};

Color batteryColor(Battery b) => switch (b) {
  Battery.full => const Color(0xFF2FA65A),
  Battery.half || Battery.fresh || Battery.charging => const Color(0xFFE8A200),
  Battery.low || Battery.emergency => const Color(0xFFE5483F),
};

/// How full the battery is drawn.
double batteryLevel(Battery b) => switch (b) {
  Battery.full => 1,
  Battery.half || Battery.fresh => 0.5,
  Battery.charging => 0.6,
  Battery.low => 0.2,
  Battery.emergency => 0,
};

class StatIcon extends StatelessWidget {
  const StatIcon(this.symbol, {this.size = 16, this.battery, super.key});

  final StatSymbol symbol;
  final double size;

  /// For [StatSymbol.battery]: its state (colour and fill).
  final Battery? battery;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: symbol == StatSymbol.battery
          ? _BatteryPainter(
              batteryLevel(battery ?? Battery.full),
              batteryColor(battery ?? Battery.full),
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
  final Battery? battery;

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
InlineSpan statSpan(StatSymbol symbol, {double size = 14, Battery? battery}) =>
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: StatIcon(symbol, size: size, battery: battery),
      ),
    );
