/// Robot codes in pasted text (2.0.0): a code copied together with other
/// text still works. Pure Dart.
library;

import 'robot_code.dart' show decodeRobot;

final _code = RegExp(r'BF\d+-[A-Za-z0-9_-]+');

/// The first robot code in [text], or null. Codes of any format version are
/// found; whether one can be read decides [decodeRobot].
String? findRobotCode(String text) => _code.firstMatch(text)?.group(0);
