/// The battle values that have their own symbol (2.0.0): used wherever the
/// value appears. Pure Dart; the pixel symbols are in
/// `lib/features/robot/stat_icons.dart`.
library;

enum StatSymbol {
  hitPoints,
  battery,
  precision,
  luck,
  initiative,
  streak,
  damage,
  heal,
}

/// One line of an effect: an optional symbol and the text after it.
typedef EffectLine = ({StatSymbol? symbol, String text});
