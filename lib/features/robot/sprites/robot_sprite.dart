/// The pixel robot (2.0.0, docs/ROBOTER.md §6): 48 × 64 pixels, put
/// together from six body parts with three stages each, a fixed head with
/// faces and the battery/rust state. Pure Dart; `robot_painter.dart` paints
/// the colour roles.
library;

import '../../../domain/robot/regions.dart';
import 'pixel_grid.dart';

const spriteWidth = 48;
const spriteHeight = 64;

/// Faces on the head screen.
enum RobotMood { happy, neutral, tired, sleeping, damaged }

/// Everything that decides how the robot looks.
final class RobotLook {
  const RobotLook({
    this.stages = const {},
    this.mood = RobotMood.neutral,
    this.rust = 0,
    this.antennaOn = true,
    this.bob = false,
  });

  /// Stage 1–3 per region; missing regions are stage 1.
  final Map<RobotRegion, int> stages;
  final RobotMood mood;

  /// 0 none, 1 half rusty (charging), 2 rusty (emergency power).
  final int rust;

  /// Antenna light on (blinks in the idle animation).
  final bool antennaOn;

  /// Second idle frame: head and arms one pixel lower.
  final bool bob;

  int stage(RobotRegion r) => (stages[r] ?? 1).clamp(1, 3);
}

/// Regions' anchor points on the sprite (pixel coordinates) for the lines
/// of the labels. Left-hand labels point at the robot's right side.
const regionAnchors = <RobotRegion, (int, int)>{
  RobotRegion.shoulders: (9, 21),
  RobotRegion.arms: (9, 38),
  RobotRegion.legs: (18, 55),
  RobotRegion.back: (33, 19),
  RobotRegion.chest: (28, 26),
  RobotRegion.core: (26, 37),
};

/// The colour roles of the whole robot, one string per row.
List<String> composeRobot(RobotLook look) {
  final out = PixelGrid(spriteWidth, spriteHeight);
  final bob = look.bob ? 1 : 0;
  for (final layer in [
    _back(look.stage(RobotRegion.back)),
    _legs(look.stage(RobotRegion.legs)),
    _pelvis(),
    _core(look.stage(RobotRegion.core)),
    _yoke(),
    _chest(look.stage(RobotRegion.chest)),
    _neck(),
    _arms(look.stage(RobotRegion.arms), bob),
    _shoulders(look.stage(RobotRegion.shoulders), bob),
    _head(look.mood, look.antennaOn, bob),
  ]) {
    layer.drawOnto(out);
  }
  if (look.rust > 0) _rust(out, look.rust);
  return out.rows();
}

// ---------------------------------------------------------------------------
// Layers. Symmetric parts draw the robot's right side (left on screen) and
// mirror it before outline and shading, so light falls the same way.

PixelGrid _layer() => PixelGrid(spriteWidth, spriteHeight);

PixelGrid _symmetric(void Function(PixelGrid g) left) {
  final g = _layer();
  left(g);
  g.mirrored().drawOnto(g);
  return g;
}

PixelGrid _finish(PixelGrid g, [void Function(PixelGrid g)? details]) {
  g.outlineAndShade();
  details?.call(g);
  return g;
}

void _mirrorStamp(PixelGrid g, int x, int y, List<String> rows) {
  g.stamp(x, y, rows);
  final w = rows.fold(0, (m, r) => r.length > m ? r.length : m);
  g.stamp(spriteWidth - x - w, y, [
    for (final r in rows) r.padRight(w, '.').split('').reversed.join(),
  ]);
}

/// Back: nothing → small backpack → generator with exhaust pipes.
PixelGrid _back(int stage) {
  if (stage == 1) return _layer();
  final g = _symmetric((g) {
    if (stage == 2) {
      g.roundRect(12, 21, 23, 37, Px.body);
      g.rect(14, 17, 16, 21, Px.metal); // handle posts
    } else {
      g.roundRect(9, 18, 23, 39, Px.body);
      g.rect(11, 6, 14, 18, Px.metal); // exhaust pipes
    }
  });
  return _finish(g, (g) {
    if (stage == 3) {
      _mirrorStamp(g, 11, 6, ['oooo', 'oKKo']);
      _mirrorStamp(g, 10, 30, ['oo', 'GG', 'oo']);
    } else {
      g.rect(14, 17, 33, 17, Px.outline);
      g.rect(15, 17, 32, 17, Px.metal);
    }
  });
}

/// Legs: rods with ball joints → pistons → hydraulic legs.
PixelGrid _legs(int stage) {
  final g = _symmetric((g) {
    switch (stage) {
      case 1:
        g.rect(17, 45, 19, 53, Px.metal);
        g.ellipse(18, 54, 2.2, 2.2, Px.metal);
        g.rect(17, 55, 19, 60, Px.metal);
        g.roundRect(14, 60, 21, 63, Px.body);
      case 2:
        g.roundRect(15, 44, 21, 53, Px.body);
        g.ellipse(18, 54, 2.6, 2.6, Px.metal);
        g.rect(16, 55, 20, 60, Px.metal);
        g.roundRect(12, 59, 22, 63, Px.body);
      default:
        g.roundRect(12, 43, 22, 53, Px.body);
        g.ellipse(17.5, 54, 3.6, 3.2, Px.metal);
        g.roundRect(13, 56, 22, 60, Px.body);
        g.roundRect(9, 59, 23, 63, Px.body);
    }
  });
  return _finish(g, (g) {
    switch (stage) {
      case 2:
        _mirrorStamp(g, 17, 46, ['K', 'N', 'N', 'N', 'K']); // piston
      case 3:
        _mirrorStamp(g, 14, 45, ['KK', 'NN', 'NN', 'NN', 'NN', 'KK']);
        _mirrorStamp(g, 17, 53, ['G']); // knee motor light
        _mirrorStamp(g, 19, 45, ['o', '.', 'o']); // rivets
      default:
        break;
    }
  });
}

PixelGrid _pelvis() {
  final g = _layer()..roundRect(16, 41, 31, 46, Px.metal);
  return _finish(g, (g) => g.rect(23, 42, 24, 45, Px.metalDark));
}

/// Core: spine → segmented belly → six battery cells.
PixelGrid _core(int stage) {
  final g = _layer();
  switch (stage) {
    case 1:
      g.rect(21, 31, 26, 42, Px.metal);
    case 2:
      g.roundRect(18, 31, 29, 42, Px.body);
    default:
      g.roundRect(16, 31, 31, 43, Px.body);
  }
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        for (final y in [33, 36, 39]) {
          g.rect(22, y, 25, y, Px.metalDark);
        }
      case 2:
        for (final y in [34, 38]) {
          g.rect(19, y, 28, y, Px.outline);
        }
      default:
        for (var row = 0; row < 3; row++) {
          for (final x in [18, 24]) {
            final y = 33 + row * 3;
            g.rect(x, y, x + 5, y + 1, Px.outline);
            g.rect(x + 1, y, x + 4, y + 1, Px.cell);
          }
        }
    }
  });
}

/// Chest: flat plate → broad plate → armour with reactor.
PixelGrid _chest(int stage) {
  final g = _layer();
  switch (stage) {
    case 1:
      g.roundRect(17, 20, 30, 31, Px.body);
    case 2:
      g.roundRect(15, 20, 32, 32, Px.body);
    default:
      g.roundRect(12, 19, 35, 33, Px.body);
  }
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        g.stamp(19, 22, ['o']);
        g.stamp(28, 22, ['o']);
      case 2:
        g.rect(16, 27, 31, 27, Px.outline);
        _mirrorStamp(g, 17, 23, ['KKK', '...', 'KKK']); // vents
      default:
        g.ellipse(23.5, 25.5, 3.5, 3.5, Px.outline);
        g.ellipse(23.5, 25.5, 2.5, 2.5, Px.glow);
        g.stamp(23, 24, ['WW']);
        _mirrorStamp(g, 14, 21, ['o']);
        _mirrorStamp(g, 14, 31, ['o']);
        g.rect(13, 29, 18, 29, Px.outline);
        g.rect(29, 29, 34, 29, Px.outline);
    }
  });
}

/// Shoulder bar from the chest to the shoulder joints, so thin arms do not
/// float.
PixelGrid _yoke() {
  final g = _layer()..roundRect(9, 19, 38, 22, Px.metal);
  return _finish(g);
}

PixelGrid _neck() {
  final g = _layer()..rect(21, 17, 26, 20, Px.metal);
  return _finish(g);
}

/// Arms: thin rods → motor housing on the forearm → huge servo forearms.
PixelGrid _arms(int stage, int bob) {
  final g = _symmetric((g) {
    switch (stage) {
      case 1:
        g.rect(9, 22 + bob, 11, 32 + bob, Px.metal);
        g.ellipse(10, 33 + bob.toDouble(), 2.2, 2.2, Px.metal);
        g.rect(9, 34 + bob, 11, 41 + bob, Px.metal);
        g.roundRect(8, 41 + bob, 12, 45 + bob, Px.body);
      case 2:
        g.rect(8, 22 + bob, 12, 32 + bob, Px.metal);
        g.ellipse(10, 33 + bob.toDouble(), 2.6, 2.6, Px.metal);
        g.roundRect(6, 34 + bob, 13, 43 + bob, Px.body);
        g.roundRect(7, 43 + bob, 13, 47 + bob, Px.body);
      default:
        g.roundRect(7, 21 + bob, 13, 31 + bob, Px.body);
        g.ellipse(10, 32 + bob.toDouble(), 3.2, 3.0, Px.metal);
        g.roundRect(2, 33 + bob, 15, 46 + bob, Px.body);
        g.roundRect(4, 46 + bob, 14, 51 + bob, Px.body);
    }
  });
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        _mirrorStamp(g, 9, 44 + bob, ['o.o']); // claw
      case 2:
        _mirrorStamp(g, 8, 37 + bob, ['KKKK', 'NNNN', 'KKKK']); // motor
        _mirrorStamp(g, 9, 46 + bob, ['o.o']);
      default:
        _mirrorStamp(g, 4, 35 + bob, ['o.......o']);
        _mirrorStamp(g, 4, 44 + bob, ['o.......o']);
        _mirrorStamp(g, 6, 38 + bob, ['KKKKKK', 'NNNNNN', 'NNNNNN', 'KKKKKK']);
        _mirrorStamp(g, 6, 48 + bob, ['o.o.o']); // knuckles
    }
  });
}

/// Shoulders: ball joints → caps → armoured pads with vents.
PixelGrid _shoulders(int stage, int bob) {
  final g = _symmetric((g) {
    switch (stage) {
      case 1:
        g.ellipse(10, 21 + bob.toDouble(), 3, 3, Px.metal);
      case 2:
        g.roundRect(5, 18 + bob, 15, 25 + bob, Px.body);
      default:
        g.roundRect(1, 15 + bob, 17, 27 + bob, Px.body);
    }
  });
  return _finish(g, (g) {
    switch (stage) {
      case 2:
        _mirrorStamp(g, 7, 20 + bob, ['o']);
      case 3:
        _mirrorStamp(g, 4, 19 + bob, ['KKKKKK', '......', 'KKKKKK']);
        _mirrorStamp(g, 4, 23 + bob, ['KKKKKK']);
        _mirrorStamp(g, 14, 17 + bob, ['o']);
      default:
        break;
    }
  });
}

const _faces = <RobotMood, List<String>>{
  RobotMood.happy: [
    '............',
    '..G......G..',
    '.G.G....G.G.',
    '............',
    '...G....G...',
    '....GGGG....',
  ],
  RobotMood.neutral: [
    '............',
    '..GG....GG..',
    '..GW....GW..',
    '............',
    '....GGGG....',
    '............',
  ],
  RobotMood.tired: [
    '............',
    '............',
    '.GGG....GGG.',
    '............',
    '....GGGG....',
    '............',
  ],
  RobotMood.sleeping: [
    '............',
    '............',
    '............',
    '.KKK....KKK.',
    '............',
    '.....KK.....',
  ],
  RobotMood.damaged: [
    '.G.G....G.G.',
    '..G......G..',
    '.G.G....G.G.',
    '............',
    '....GGGG....',
    '...G....G...',
  ],
};

/// Head: screen face, bolts at the sides, antenna with light.
PixelGrid _head(RobotMood mood, bool antennaOn, int bob) {
  final g = _layer()
    ..roundRect(15, 5 + bob, 32, 17 + bob, Px.body)
    ..rect(13, 9 + bob, 14, 12 + bob, Px.metal)
    ..rect(33, 9 + bob, 34, 12 + bob, Px.metal);
  return _finish(g, (g) {
    g.roundRect(17, 7 + bob, 30, 15 + bob, Px.outline);
    g.rect(18, 8 + bob, 29, 14 + bob, Px.screen);
    g.stamp(18, 8 + bob, _faces[mood]!);
    final light = antennaOn && mood != RobotMood.sleeping
        ? Px.red
        : Px.metalDark;
    g.stamp(22, bob, ['.oo.', 'o$light${light}o', '.oo.', '.KK.', '.KK.']);
  });
}

/// Rust spots on the body colour; [level] 1 = a few, 2 = many. A fixed
/// pattern, so it does not flicker.
void _rust(PixelGrid g, int level) {
  for (var y = 0; y < spriteHeight; y++) {
    for (var x = 0; x < spriteWidth; x++) {
      final role = g.at(x, y);
      if (role != Px.body && role != Px.bodyLight && role != Px.bodyDark) {
        continue;
      }
      final h = (x * 73856093) ^ (y * 19349663);
      final m = h.abs() % (level == 2 ? 7 : 13);
      if (m == 0) g.set(x, y, Px.rust);
      if (m == 1 && level == 2) g.set(x, y, Px.rustDark);
    }
  }
}
