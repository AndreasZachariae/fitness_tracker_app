import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/strings_de.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/regions.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/stats.dart';
import 'robot_icons.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// The face that fits the battery.
RobotMood moodFor(Battery phase) => switch (phase) {
  Battery.charged => RobotMood.happy,
  Battery.fresh || Battery.waiting => RobotMood.neutral,
  Battery.atRisk || Battery.draining => RobotMood.tired,
  Battery.rusted => RobotMood.sleeping,
};

/// Rust level of the sprite: rusty when empty, a little on the battery.
int rustFor(Battery phase) => switch (phase) {
  Battery.rusted => 2,
  Battery.draining => 1,
  _ => 0,
};

/// The robot in the middle with a label and a line for every region, like
/// the Vault Boy in Fallout (2.0.0, docs/ROBOTER.md §7). Idles in two
/// frames (antenna blinks, one pixel bob) unless animations are off.
class RobotStage extends StatefulWidget {
  const RobotStage({
    required this.robot,
    required this.paint,
    required this.onRegion,
    this.maxHeight,
    super.key,
  });

  final RobotStatus robot;
  final PaintJob paint;
  final ValueChanged<RobotRegion> onRegion;

  /// The robot is not drawn taller than this (one-screen layout).
  final double? maxHeight;

  /// Regions on the left (pointing to the robot's right side) and right.
  static const left = [
    RobotRegion.shoulders,
    RobotRegion.arms,
    RobotRegion.legs,
  ];
  static const right = [RobotRegion.back, RobotRegion.chest, RobotRegion.core];

  @override
  State<RobotStage> createState() => _RobotStageState();
}

class _RobotStageState extends State<RobotStage> {
  Timer? _timer;
  int _frame = 0;

  /// False while the tab is not shown (offstage branch): no idling then.
  bool _active = true;

  static const _labelHeight = 44.0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (mounted && _active) setState(() => _frame++);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _active = TickerMode.valuesOf(context).enabled;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final animate = !MediaQuery.disableAnimationsOf(context);
    final battery = widget.robot.battery;
    final sleeping = battery.phase == Battery.rusted;
    final look = RobotLook(
      stages: widget.robot.stages,
      mood: moodFor(battery.phase),
      rust: rustFor(battery.phase),
      powered: !sleeping,
      // Asleep: slow breathing; awake: bob and a blinking antenna.
      bob: animate && (sleeping ? _frame % 4 >= 2 : _frame.isOdd),
      antennaOn: !animate || _frame % 4 != 3,
    );
    final colors = RobotColors.of(
      widget.paint,
      level: battery.level,
      phase: battery.phase,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // A whole number of physical pixels per sprite pixel keeps the
        // pixels crisp (about 7 on a phone with 2.75 × density).
        final ratio = MediaQuery.devicePixelRatioOf(context);
        // Up to 15 % bigger than the first layout (wish of the human), then
        // down to whole device pixels.
        var fit = width * 0.56 * 1.15 / spriteWidth;
        if (widget.maxHeight case final h?) {
          fit = fit < h / spriteHeight ? fit : h / spriteHeight;
        }
        // Room for the labels with the attack symbols at full size
        // (fourteenth phone test: they had shrunk to 85 %); the robot gets
        // smaller instead. Only very big fonts scale the labels down.
        final labelWidth = _labelWidth(context);
        final roomWidth = _labelWidth(context, maxScale: _maxRoomScale);
        // Label, its padding and a small gap to the robot on each side.
        final room = (width - 2 * (roomWidth + 4 + _gap)) / spriteWidth;
        if (room > 0 && room < fit) fit = room;
        final unit = (fit * ratio).floorToDouble().clamp(2.0, 16.0) / ratio;
        final spriteW = spriteWidth * unit;
        final spriteH = spriteHeight * unit;
        final spriteLeft =
            ((width - spriteW) / 2 * ratio).roundToDouble() / ratio;
        final column = spriteLeft - _gap;
        Offset anchor(RobotRegion r) {
          final (x, y) = regionAnchors[r]!;
          return Offset(spriteLeft + (x + 0.5) * unit, (y + 0.5) * unit);
        }

        // Three slots per side; the lines run at an angle to the parts.
        double labelTop(RobotRegion r) {
          final side = RobotStage.left.contains(r)
              ? RobotStage.left
              : RobotStage.right;
          const centers = [0.17, 0.5, 0.83];
          final center = spriteH * centers[side.indexOf(r)];
          return (center - _labelHeight / 2).clamp(0, spriteH - _labelHeight);
        }

        final lines = <(Offset, Offset)>[
          for (final r in RobotStage.left)
            (Offset(column + 2, labelTop(r) + _labelHeight / 2), anchor(r)),
          for (final r in RobotStage.right)
            (
              Offset(width - column - 2, labelTop(r) + _labelHeight / 2),
              anchor(r),
            ),
        ];
        return SizedBox(
          height: spriteH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: spriteLeft,
                top: 0,
                width: spriteW,
                height: spriteH,
                child: Semantics(
                  image: true,
                  label: S.tabRobot,
                  child: CustomPaint(
                    key: const ValueKey('robot-sprite'),
                    painter: RolePainter(
                      composeRobot(look),
                      colors,
                      rim: theme.brightness == Brightness.dark
                          ? RobotColors.darkRim
                          : null,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _LinesPainter(
                      lines,
                      theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              if (sleeping)
                Positioned(
                  left: spriteLeft + 50 * unit,
                  top: (_frame % 2 == 0 ? 0 : -unit * 2),
                  child: Text(
                    S.robotZzz,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final r in RobotStage.left)
                Positioned(
                  left: 0,
                  width: column,
                  top: labelTop(r),
                  height: _labelHeight,
                  child: _RegionLabel(
                    region: r,
                    robot: widget.robot,
                    alignEnd: true,
                    width: labelWidth,
                    onTap: () => widget.onRegion(r),
                  ),
                ),
              for (final r in RobotStage.right)
                Positioned(
                  right: 0,
                  width: column,
                  top: labelTop(r),
                  height: _labelHeight,
                  child: _RegionLabel(
                    region: r,
                    robot: widget.robot,
                    alignEnd: false,
                    width: labelWidth,
                    onTap: () => widget.onRegion(r),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The natural width of the widest label (name with the attack symbol), so
/// all six labels shrink alike when the room is tight (thirteenth phone
/// test: "Schultern" alone got smaller).
double _labelWidth(BuildContext context, {double? maxScale}) {
  final scaler = MediaQuery.textScalerOf(context);
  final style = _nameStyle(context);
  var widest = 0.0;
  for (final r in RobotRegion.values) {
    final painter = TextPainter(
      text: TextSpan(text: S.category(r.category), style: style),
      textDirection: TextDirection.ltr,
      // Up to a little bigger fonts the robot makes room; beyond, the
      // labels scale down (1.5 × need not look good, wish of the human).
      textScaler: maxScale == null
          ? scaler
          : scaler.clamp(maxScaleFactor: maxScale),
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  // The symbol and its gap; the row with percent and pips is shorter.
  final width = widest + _iconSize + 4;
  return width < 84 ? 84 : width;
}

/// Room between the labels and the robot.
const _gap = 3.0;

/// Font scale up to which the labels keep their full size.
const _maxRoomScale = 1.15;

/// Size of the attack symbol next to a region's name.
const _iconSize = 16.0;

TextStyle? _nameStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600);

class _RegionLabel extends StatelessWidget {
  const _RegionLabel({
    required this.region,
    required this.robot,
    required this.alignEnd,
    required this.width,
    required this.onTap,
  });

  final RobotRegion region;
  final RobotStatus robot;
  final bool alignEnd;

  /// The width every label is laid out with before it scales down.
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strength = robot.strengths[region]!;
    final cap = robot.battery.strengthCap;
    final name = S.category(region.category);
    final percent = robot.shares.percent(region);
    final attackIcon = Icon(
      actionIcon(RobotAction.attackOf(region)),
      size: _iconSize,
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Semantics(
      button: true,
      label:
          '${S.robotRegionLabel(name, percent)}, ${S.robotStrength(strength)}'
          '${cap < maxStrength ? ', ${S.robotStrengthCap(cap)}' : ''}',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('robot-label-${region.code}'),
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: alignEnd
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  // The symbol of its attack on the outer side of the name
                  // (thirteenth phone test), so labels and attacks match up.
                  Row(
                    key: ValueKey('robot-label-icon-${region.code}'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (alignEnd) ...[attackIcon, const SizedBox(width: 4)],
                      Text(name, style: _nameStyle(context)),
                      if (!alignEnd) ...[const SizedBox(width: 4), attackIcon],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!alignEnd) ...[
                        StrengthPips(strength: strength, cap: cap, size: 10),
                        const SizedBox(width: 6),
                      ],
                      Text('$percent %', style: theme.textTheme.labelLarge),
                      if (alignEnd) ...[
                        const SizedBox(width: 6),
                        StrengthPips(strength: strength, cap: cap, size: 10),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ●●⊗ – strength 1–3 of an attack (the stage of its body part). Pips above [cap] (what the battery
/// allows) are grey and crossed out in red: out of reach for now.
class StrengthPips extends StatelessWidget {
  const StrengthPips({
    required this.strength,
    this.cap = maxStrength,
    this.size = 9,
    super.key,
  });

  final int strength;
  final int cap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < maxStrength; i++)
          Container(
            key: i >= cap ? ValueKey('pip-blocked-$i') : null,
            width: size,
            height: size,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < strength ? scheme.primary : null,
              border: Border.all(
                color: i < cap ? scheme.primary : scheme.outlineVariant,
                width: 1.5,
              ),
            ),
            child: i < cap
                ? null
                : CustomPaint(painter: _CrossPainter(const Color(0xFFE5483F))),
          ),
      ],
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.round;
    final a = size.width * 0.05;
    final b = size.width * 0.95;
    canvas
      ..drawLine(Offset(a, a), Offset(b, b), paint)
      ..drawLine(Offset(b, a), Offset(a, b), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}

class _LinesPainter extends CustomPainter {
  _LinesPainter(this.lines, this.color);

  final List<(Offset, Offset)> lines;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final dot = Paint()..color = color;
    for (final (from, to) in lines) {
      canvas.drawLine(from, to, line);
      canvas.drawCircle(to, 3, dot);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.color != color ||
      old.lines.length != lines.length ||
      !_same(old.lines, lines);

  static bool _same(List<(Offset, Offset)> a, List<(Offset, Offset)> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
