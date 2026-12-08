import '../../core/clock.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/notifications.dart';
import '../../domain/models/models.dart';
import '../../domain/reminders.dart';
import '../../domain/robot/challenger.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/robot_code.dart';
import '../../domain/robot/snapshot.dart';
import '../repositories/robot_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/stats_repository.dart';
import 'reminder_service.dart';

/// A new challenger after every finished training (2.0.0, fifth phone
/// test): as many stages and skill points as the user's robot has now,
/// spread differently; stored with the robot and announced by a
/// notification.
class ChallengeService {
  ChallengeService(
    this._stats,
    this._robot,
    this._notifications,
    this._clock,
    this._settings,
  );

  final StatsRepository _stats;
  final RobotRepository _robot;
  final NotificationGateway _notifications;
  final Clock _clock;
  final SettingsRepository _settings;

  /// Creates the challenger of training [sessionId]; returns it, or null
  /// when it failed (the training itself is never touched).
  Future<RobotSnapshot?> afterTraining(int sessionId) async {
    try {
      final data = await _stats.load();
      final state = await _robot.get();
      if (state.challengeSessionId == sessionId) return null;
      final status = robotStatus(
        data,
        today: LocalDate.fromDateTime(_clock.now()),
        builtOn: LocalDate.fromDateTime(state.builtAt),
      );
      final loadout = loadoutOf(status, state);
      final own = snapshotOf(status, loadout, state);
      final challenger = makeChallenger(
        own: own,
        skillPoints:
            loadout.availablePoints + spentSkillPoints(state.unlockedModules),
        seed: sessionId,
      );
      await _robot.setChallenge(encodeRobot(challenger), sessionId);
      // The challenger always comes; the notification only with the
      // switch on (2.1.1).
      if (!(await _settings.get()).notifyRobot) return challenger;
      await _notifications.show(
        id: ReminderIds.challenge,
        title: S.challengeNotificationTitle,
        body: S.challengeNotificationBody(challenger.name),
        payload: NotificationPayloads.challenge,
      );
      return challenger;
    } on Object {
      return null;
    }
  }
}
