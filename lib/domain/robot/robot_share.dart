/// Sharing robots as a message (2.0.0, before the release): finding a robot
/// code in a text that was shared to the app. Pure Dart.
library;

import 'robot_code.dart';

final _code = RegExp(r'BF\d+-[A-Za-z0-9_-]+');

/// The first robot code in [text] (e.g. a WhatsApp message shared to the
/// app), or null. Codes of any format version are found; whether one can
/// be read decides [decodeRobot].
String? findRobotCode(String text) => _code.firstMatch(text)?.group(0);

/// Whether [code] has the prefix of this app's format.
bool isCurrentRobotCode(String code) => code.startsWith(robotCodePrefix);
