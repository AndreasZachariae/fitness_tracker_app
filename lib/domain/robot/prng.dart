/// Deterministic random numbers for battles (2.0.0, docs/ROBOTER.md §4.2):
/// the same seed gives the same battle on every phone and app version –
/// `dart:math Random` makes no such promise. Pure Dart.
library;

import 'dart:convert';

/// Mulberry32: small, fast, good enough for dice; all arithmetic in 32 bits.
final class BattleRandom {
  BattleRandom(int seed) : _state = seed & _mask;

  static const _mask = 0xFFFFFFFF;
  int _state;

  /// The next number in 0 … 2³² − 1.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & _mask;
    return (t ^ (t >>> 14)) & _mask;
  }

  /// In [0, 1).
  double nextDouble() => nextUint32() / 4294967296.0;

  /// True with [percent] % probability.
  bool chance(double percent) => nextDouble() * 100 < percent;

  static int _imul(int a, int b) => (a * b) & _mask;
}

/// FNV-1a over the UTF-8 bytes of [text], 32 bits.
int fnv1a(String text) {
  var hash = 0x811C9DC5;
  for (final byte in utf8.encode(text)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
