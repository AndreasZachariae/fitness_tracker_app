/// The pixel robot (2.0.0, docs/ROBOTER.md §6): 72 × 96 pixels, put
/// together from six body parts with three stages each (bolts, cables,
/// pistons, fingers, grilles, warning stripes), a fixed head with faces and
/// the battery/rust state. Pure Dart; `robot_painter.dart` paints the colour
/// roles. 05.12.2026: the detailed version replaced the first one with
/// 48 × 64 pixels (wish of the human).
library;

import '../../../domain/robot/regions.dart';
import 'pixel_grid.dart';

const spriteWidth = 72;
const spriteHeight = 96;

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
    this.powered = true,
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

  /// False on emergency power: every light (reactor, motors) is off.
  final bool powered;

  int stage(RobotRegion r) => (stages[r] ?? 1).clamp(1, 3);
}

/// Regions' anchor points on the sprite (pixel coordinates) for the lines
/// of the labels. Left-hand labels point at the robot's right side.
const regionAnchors = <RobotRegion, (int, int)>{
  RobotRegion.shoulders: (13, 31),
  RobotRegion.arms: (14, 57),
  RobotRegion.legs: (27, 82),
  RobotRegion.back: (50, 29),
  RobotRegion.chest: (42, 40),
  RobotRegion.core: (40, 55),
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
  if (!look.powered) _powerOff(out);
  if (look.rust > 0) _rust(out, look.rust);
  return out.rows();
}

/// Size of [composeLifter]: the robot 16 pixels lower and 12 to the right,
/// a barbell across the top that reaches past the fists.
const lifterHeight = spriteHeight + _lift;
const lifterWidth = spriteWidth + 2 * _side;
const _lift = 16;
const _side = 12;

/// The robot lifting a barbell over its head (app icon, 2.0.0): the arms
/// of the robot's stage raised, a heavy barbell with two big plates, a
/// medium one and a collar per side. Same parts and colours as
/// [composeRobot].
List<String> composeLifter(RobotLook look) {
  final out = PixelGrid(lifterWidth, lifterHeight);
  void put(PixelGrid layer) => layer.drawOntoShifted(out, _lift, dx: _side);
  for (final layer in [
    _back(look.stage(RobotRegion.back)),
    _legs(look.stage(RobotRegion.legs)),
    _pelvis(),
    _core(look.stage(RobotRegion.core)),
    _yoke(),
    _chest(look.stage(RobotRegion.chest)),
    _neck(),
  ]) {
    put(layer);
  }
  _barbell().drawOnto(out);
  _raisedArms(look.stage(RobotRegion.arms)).drawOntoShifted(out, 0, dx: _side);
  put(_shoulders(look.stage(RobotRegion.shoulders), 0));
  put(_head(look.mood, look.antennaOn, 0));
  if (!look.powered) _powerOff(out);
  if (look.rust > 0) _rust(out, look.rust);
  return out.rows();
}

/// The hanging arms flipped up around the shoulder (y 31 + lift): the fists
/// end at the barbell. Light and shade are swapped back after the flip.
PixelGrid _raisedArms(int stage) {
  final hanging = _arms(stage, 0);
  final raised = PixelGrid(spriteWidth, lifterHeight);
  const swap = {
    Px.bodyLight: Px.bodyDark,
    Px.bodyDark: Px.bodyLight,
    Px.bodyShine: Px.bodyDeep,
    Px.bodyDeep: Px.bodyShine,
    Px.metalLight: Px.metalDark,
    Px.metalDark: Px.metalLight,
    Px.metalShine: Px.metalDark,
  };
  const pivot = 31 + _lift + 31; // y' = pivot − y
  for (var y = 31; y < spriteHeight; y++) {
    for (var x = 0; x < spriteWidth; x++) {
      final role = hanging.at(x, y);
      if (role == Px.empty) continue;
      raised.set(x, pivot - y, swap[role] ?? role);
    }
  }
  return raised;
}

/// A heavy barbell across the whole width.
PixelGrid _barbell() {
  final g = PixelGrid(lifterWidth, lifterHeight)
    ..rect(0, 9, lifterWidth ~/ 2, 13, Px.metal)
    ..roundRect(1, 0, 5, 22, Px.red)
    ..roundRect(6, 0, 10, 22, Px.red)
    ..roundRect(11, 4, 13, 18, Px.metalDark)
    ..rect(14, 7, 16, 15, Px.metal);
  g.mirrored().drawOnto(g);
  g.outlineAndShade();
  for (final x in [2, 7]) {
    g.set(x, 2, Px.white);
    g.set(lifterWidth - 1 - x, 2, Px.white);
  }
  return g;
}

/// The app icon motif (2.0.0): the lifter of stage 2 down to the belly,
/// cut above the hips so no gap between the legs shows.
List<String> iconLifter() => composeLifter(
  RobotLook(
    stages: {for (final r in RobotRegion.values) r: 2},
    mood: RobotMood.happy,
  ),
).sublist(0, lifterIconRows);

/// Rows of the lifter in the app icon: barbell to belly.
const lifterIconRows = 76;

/// Centre of the face screen in [iconLifter] (sprite pixels): the app icon
/// puts it in the middle of the circle (wish of the human).
const iconFaceCenter = (lifterWidth / 2, 18.0 + _lift);

/// The head of the robot (antenna to chin, with the ear bolts) – the robot
/// tab symbol (2.0.0).
List<String> robotHead({RobotMood mood = RobotMood.happy}) => [
  for (final row in composeRobot(RobotLook(mood: mood)).sublist(0, 27))
    row.substring(16, 56),
];

/// Emergency power: lights go dark.
void _powerOff(PixelGrid g) {
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < spriteWidth; x++) {
      final role = g.at(x, y);
      if (role == Px.glow) g.set(x, y, Px.metalDark);
      if (role == Px.white) g.set(x, y, Px.metal);
    }
  }
}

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

/// Stamps [rows] at (x, y) and mirrored on the other side.
void _both(PixelGrid g, int x, int y, List<String> rows) {
  g.stamp(x, y, rows);
  final w = rows.fold(0, (m, r) => r.length > m ? r.length : m);
  g.stamp(spriteWidth - x - w, y, [
    for (final r in rows) r.padRight(w, '.').split('').reversed.join(),
  ]);
}

/// Diagonal warning stripes in a band.
void _stripes(PixelGrid g, int x0, int x1, int y0, int y1) {
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      g.set(x, y, (x + y) % 4 < 2 ? Px.yellow : Px.outline);
    }
  }
}

// ---------------------------------------------------------------------------

PixelGrid _back(int stage) {
  if (stage == 1) return _layer();
  final g = _symmetric((g) {
    if (stage == 2) {
      g.roundRect(18, 31, 35, 57, Px.body);
      g.rect(21, 23, 25, 31, Px.metal);
    } else {
      g.roundRect(12, 27, 35, 59, Px.body);
      g.rect(15, 8, 21, 27, Px.metal);
    }
  });
  return _finish(g, (g) {
    if (stage == 2) {
      _both(g, 21, 22, ['ooooo']);
      _both(g, 19, 42, ['K', 'K', 'K', 'K', 'K', 'K', 'K', 'K']);
      _both(g, 21, 42, ['K', 'K', 'K', 'K', 'K', 'K', 'K', 'K']);
    } else {
      // Exhaust pipes with rings and glowing tops.
      _both(g, 15, 6, ['ooooooo', 'oRRRRRo', 'ooooooo']);
      for (final y in [14, 21]) {
        _both(g, 15, y, ['ooooooo']);
      }
      // Cooling fins on the generator.
      for (var y = 32; y <= 55; y += 3) {
        _both(g, 13, y, ['ooooo']);
      }
      _both(g, 13, 44, ['GG']);
    }
  });
}

PixelGrid _legs(int stage) {
  final g = _symmetric((g) {
    switch (stage) {
      case 1:
        g.rect(25, 67, 29, 79, Px.metal);
        g.ellipse(27, 81, 3.4, 3.4, Px.metal);
        g.rect(25, 83, 29, 89, Px.metal);
        g.roundRect(20, 89, 33, 95, Px.body);
      case 2:
        g.roundRect(22, 66, 31, 79, Px.body);
        g.ellipse(27, 81, 4.2, 4.2, Px.metal);
        g.rect(24, 84, 30, 89, Px.metal);
        g.roundRect(18, 89, 34, 95, Px.body);
      default:
        g.roundRect(18, 64, 34, 79, Px.body);
        g.ellipse(26, 81, 5.4, 5.0, Px.metal);
        g.roundRect(19, 85, 33, 90, Px.body);
        g.roundRect(13, 89, 34, 95, Px.body);
    }
  });
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        _both(g, 27, 81, ['o']);
        _both(g, 21, 94, ['EEEEEEEEEEEE']);
        _both(g, 26, 72, ['N', 'N', 'N']);
      case 2:
        // Piston on the thigh, bolt in the knee, cable down the shin.
        _both(g, 25, 68, ['oKKo', 'oNJo', 'oNNo', 'oNNo', 'oNNo', 'oKKo']);
        _both(g, 26, 80, ['oo', 'oo']);
        _both(g, 31, 70, ['P', 'P', 'P', 'P', 'P', 'P', 'P', 'P']);
        _both(g, 19, 94, ['EEEEEEEEEEEEEE']);
        _both(g, 25, 92, ['o', 'o']);
      default:
        // Twin hydraulics, panel line, rivets, glowing knee motor.
        _both(g, 20, 66, [
          'oKKo.oKKo',
          'oNJo.oNJo',
          'oNNo.oNNo',
          'oNNo.oNNo',
          'oKKo.oKKo',
        ]);
        _both(g, 19, 73, ['oooooooooooooooo']);
        _both(g, 20, 76, ['o..o..o..o..o']);
        _both(g, 24, 79, ['.ooo.', 'oGGGo', 'oGWGo', 'oGGGo', '.ooo.']);
        _stripes(g, 20, 32, 87, 88);
        _stripes(g, 39, 51, 87, 88);
        _both(g, 19, 91, ['o', 'o', 'o']);
        _both(g, 26, 91, ['o', 'o', 'o']);
        _both(g, 14, 94, ['EEEEEEEEEEEEEEEEEEEE']);
    }
  });
}

PixelGrid _pelvis() {
  final g = _layer()..roundRect(24, 61, 47, 69, Px.metal);
  return _finish(g, (g) {
    g.hline(25, 46, 63, Px.metalDark);
    g.stamp(32, 62, ['oooooooo', 'oYYYYYYo', 'oYKKKKYo', 'oooooooo']);
    _both(g, 26, 64, ['.oo.', 'oJNo', 'oNKo', '.oo.']);
  });
}

PixelGrid _core(int stage) {
  final g = _layer();
  switch (stage) {
    case 1:
      g.rect(31, 46, 40, 62, Px.metal);
    case 2:
      g.roundRect(27, 46, 44, 63, Px.body);
    default:
      g.roundRect(24, 46, 47, 66, Px.body);
  }
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        for (final y in [49, 53, 57]) {
          g.hline(32, 39, y, Px.outline);
          g.hline(32, 39, y + 1, Px.metalDark);
        }
        // Cables along the spine.
        _both(g, 28, 46, [for (var i = 0; i < 16; i++) 'oP']);
      case 2:
        for (final y in [51, 57]) {
          g.hline(28, 43, y, Px.outline);
          g.hline(28, 43, y + 1, Px.bodyLight);
        }
        _both(g, 29, 48, ['o']);
        _both(g, 29, 54, ['o']);
        _both(g, 29, 60, ['o']);
      default:
        // A real six-pack: two smaller cells on top, four big ones below,
        // with gaps between them; low enough to show under every chest.
        for (final x in [29, 37]) {
          g.stamp(x, 52, ['oooooo', 'oWCCCo', 'oooooo']);
        }
        for (final y in [56, 61]) {
          for (final x in [27, 37]) {
            g.stamp(x, y, ['oooooooo', 'oWCCCCCo', 'oCCCCCCo', 'oooooooo']);
          }
        }
    }
  });
}

PixelGrid _yoke() {
  final g = _layer()..roundRect(13, 28, 58, 33, Px.metal);
  return _finish(g, (g) => _both(g, 20, 30, ['o']));
}

PixelGrid _chest(int stage) {
  final g = _layer();
  switch (stage) {
    case 1:
      g.roundRect(25, 30, 46, 46, Px.body);
    case 2:
      g.roundRect(22, 30, 49, 48, Px.body);
    default:
      g.roundRect(17, 28, 54, 51, Px.body);
  }
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        _both(g, 27, 32, ['o']);
        _both(g, 27, 44, ['o']);
        g.stamp(30, 35, [
          'oooooooooooo',
          'oSGSSYSSRSSo',
          'oSSSSSSSSSSo',
          'oooooooooooo',
        ]);
        g.hline(26, 45, 41, Px.bodyDark);
      case 2:
        g.hline(23, 48, 41, Px.outline);
        g.hline(23, 48, 42, Px.bodyLight);
        _both(g, 25, 33, ['KKKKK', '.....', 'KKKKK', '.....', 'KKKKK']);
        _both(g, 24, 46, ['o']);
        g.stamp(33, 33, ['.oooo.', 'oGWGGo', 'oGGGGo', '.oooo.']);
      default:
        g.ellipse(35.5, 39, 6.6, 6.6, Px.outline);
        g.ellipse(35.5, 39, 5.4, 5.4, Px.metalDark);
        g.ellipse(35.5, 39, 4.0, 4.0, Px.glow);
        g.ellipse(35.5, 39, 1.8, 1.8, Px.white);
        // Armour plates with rivets.
        _both(g, 24, 29, [for (var i = 0; i < 21; i++) 'o']);
        _both(g, 18, 45, ['ooooooo']);
        _both(g, 20, 31, ['o']);
        _both(g, 20, 49, ['o']);
        _both(g, 27, 49, ['o']);
        _both(g, 19, 36, ['KKKK', '....', 'KKKK', '....', 'KKKK']);
    }
  });
}

PixelGrid _neck() {
  final g = _layer()..rect(31, 25, 40, 31, Px.metal);
  return _finish(g, (g) {
    for (final y in [27, 29]) {
      g.hline(32, 39, y, Px.metalDark);
    }
  });
}

PixelGrid _arms(int stage, int bob) {
  final b = bob;
  final g = _symmetric((g) {
    switch (stage) {
      case 1:
        g.rect(13, 31 + b, 17, 48 + b, Px.metal);
        g.ellipse(15, 50.0 + b, 3.4, 3.4, Px.metal);
        g.rect(13, 52 + b, 17, 61 + b, Px.metal);
        g.roundRect(11, 61 + b, 19, 67 + b, Px.body);
      case 2:
        g.rect(12, 31 + b, 18, 48 + b, Px.metal);
        g.ellipse(15, 50.0 + b, 4.2, 4.2, Px.metal);
        g.roundRect(9, 52 + b, 20, 64 + b, Px.body);
        g.roundRect(10, 64 + b, 20, 70 + b, Px.body);
      default:
        g.roundRect(10, 30 + b, 21, 47 + b, Px.body);
        g.ellipse(15.5, 48.5 + b, 5.0, 4.6, Px.metal);
        g.roundRect(3, 50 + b, 23, 69 + b, Px.body);
        g.roundRect(6, 69 + b, 21, 78 + b, Px.body);
    }
  });
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        _both(g, 15, 50 + b, ['o']);
        _both(g, 15, 36 + b, ['J', 'N', 'N']);
        _both(g, 12, 67 + b, ['o.o.o.o', 'o.o.o.o']);
      case 2:
        _both(g, 14, 33 + b, ['oKo', 'oJo', 'oNo', 'oNo', 'oNo', 'oNo', 'oKo']);
        _both(g, 14, 49 + b, ['oo', 'oo']);
        _both(g, 11, 55 + b, [
          'oooooooo',
          'oJNNNNNo',
          'oKKKKKKo',
          'oNNNNNNo',
          'oooooooo',
        ]);
        _both(g, 11, 61 + b, ['o.o.o.o.o']);
        _both(g, 11, 70 + b, ['o.o.o.o.o', 'o.o.o.o.o']);
      default:
        _both(g, 11, 38 + b, ['oooooooooo']);
        _both(g, 12, 33 + b, ['o......o']);
        _both(g, 12, 44 + b, ['o......o']);
        _both(g, 13, 46 + b, ['.ooo.', 'oGGGo', 'oGWGo', 'oGGGo', '.ooo.']);
        // Twin pistons, rivet rows, warning stripes.
        _both(g, 6, 53 + b, [
          'oKKo..oKKo',
          'oJNo..oJNo',
          'oNNo..oNNo',
          'oNNo..oNNo',
          'oKKo..oKKo',
        ]);
        _both(g, 5, 52 + b, ['o..o..o..o..o..o..o'.substring(0, 17)]);
        _both(g, 5, 66 + b, ['o..o..o..o..o..o..o'.substring(0, 17)]);
        _stripes(g, 4, 22, 60 + b, 62 + b);
        _stripes(g, 49, 67, 60 + b, 62 + b);
        for (final x in [9, 12, 15, 18]) {
          _both(g, x, 70 + b, ['o', 'o', 'o']);
        }
        _both(g, 7, 75 + b, ['EEEEEEEEEEEEEE']);
    }
  });
}

PixelGrid _shoulders(int stage, int bob) {
  final b = bob;
  final g = _symmetric((g) {
    switch (stage) {
      case 1:
        g.ellipse(15, 31.0 + b, 4.4, 4.4, Px.metal);
      case 2:
        g.roundRect(8, 26 + b, 23, 37 + b, Px.body);
      default:
        g.roundRect(1, 21 + b, 26, 40 + b, Px.body);
    }
  });
  return _finish(g, (g) {
    switch (stage) {
      case 1:
        _both(g, 14, 30 + b, ['oo', 'oo']);
      case 2:
        _both(g, 9, 33 + b, ['oooooooooooooo']);
        _both(g, 11, 29 + b, ['o.......o']);
        _both(g, 9, 34 + b, ['HHHHHHHHHHHHHH']);
      default:
        for (final y in [25, 28, 31]) {
          _both(g, 5, y + b, ['KKKKKKKKKKKK']);
        }
        _stripes(g, 3, 24, 35 + b, 37 + b);
        _stripes(g, 47, 68, 35 + b, 37 + b);
        _both(g, 3, 23 + b, ['o${'.' * 19}o']);
        _both(g, 20, 26 + b, ['oo', 'oR', 'oo']);
    }
  });
}

const _faces = <RobotMood, List<String>>{
  RobotMood.happy: [
    '....................',
    '....................',
    '...GGG........GGG...',
    '..G...G......G...G..',
    '.G.....G....G.....G.',
    '....................',
    '....................',
    '.....G........G.....',
    '......GG....GG......',
    '........GGGG........',
    '....................',
    '....................',
  ],
  RobotMood.neutral: [
    '....................',
    '....................',
    '...GGGG......GGGG...',
    '...GWWG......GWWG...',
    '...GGGG......GGGG...',
    '...GGGG......GGGG...',
    '....................',
    '....................',
    '.......GGGGGG.......',
    '....................',
    '....................',
    '....................',
  ],
  RobotMood.tired: [
    '....................',
    '....................',
    '....................',
    '....................',
    '..GGGGGG....GGGGGG..',
    '...GGGG......GGGG...',
    '....................',
    '....................',
    '.......GGGGGG.......',
    '....................',
    '....................',
    '....................',
  ],
  RobotMood.sleeping: [
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '..KKKKKK....KKKKKK..',
    '....................',
    '....................',
    '........KKKK........',
    '....................',
    '....................',
    '....................',
  ],
  RobotMood.damaged: [
    '....................',
    '...G...G....G...G...',
    '....G.G......G.G....',
    '.....G........G.....',
    '....G.G......G.G....',
    '...G...G....G...G...',
    '....................',
    '....................',
    '.......GGGGGG.......',
    '......G......G......',
    '....................',
    '....................',
  ],
};

PixelGrid _head(RobotMood mood, bool antennaOn, int bob) {
  final b = bob;
  final g = _layer()
    ..roundRect(22, 8 + b, 49, 27 + b, Px.body)
    ..roundRect(18, 13 + b, 21, 21 + b, Px.metal)
    ..roundRect(50, 13 + b, 53, 21 + b, Px.metal);
  return _finish(g, (g) {
    g.roundRect(25, 11 + b, 46, 24 + b, Px.outline);
    g.rect(26, 12 + b, 45, 23 + b, Px.screen);
    for (var y = 12; y <= 23; y += 2) {
      g.hline(26, 45, y + b, Px.screenLine);
    }
    g.stamp(26, 12 + b, _faces[mood]!);
    _both(g, 19, 16 + b, ['oo', 'NN', 'oo']);
    _both(g, 23, 9 + b, ['o']);
    _both(g, 23, 25 + b, ['o']);
    g.stamp(31, 25 + b, ['o.o.oo.o.o']);
    final on = antennaOn && mood != RobotMood.sleeping;
    final l = on ? Px.red : Px.metalDark;
    final shine = on ? Px.white : l;
    g.stamp(33, b, [
      '.oooo.',
      'o$l$shine$l${l}o',
      'o$l$l$l${l}o',
      '.oooo.',
      '..KK..',
      '..KK..',
      '..KK..',
      '.oooo.',
    ]);
  });
}

void _rust(PixelGrid g, int level) {
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < spriteWidth; x++) {
      final role = g.at(x, y);
      if (role != Px.body &&
          role != Px.bodyLight &&
          role != Px.bodyDark &&
          role != Px.bodyDeep &&
          role != Px.bodyShine) {
        continue;
      }
      final h = (x * 73856093) ^ (y * 19349663);
      final m = h.abs() % (level == 2 ? 7 : 13);
      if (m == 0) g.set(x, y, Px.rust);
      if (m == 1 && level == 2) g.set(x, y, Px.rustDark);
    }
  }
}
