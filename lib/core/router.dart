import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/models.dart' show BattleKind;
import '../features/body/body_entries_page.dart';
import '../features/body/body_page.dart';
import '../features/history/session_detail_page.dart';
import '../features/robot/battle_log_page.dart';
import '../features/robot/battle_page.dart';
import '../features/robot/duel_page.dart';
import '../features/robot/exchange_pages.dart';
import '../features/robot/fight_page.dart';
import '../features/robot/program_editor.dart';
import '../features/robot/robot_customize.dart';
import '../features/robot/robot_page.dart';
import '../features/robot/upgrades_page.dart';
import '../features/settings/about_page.dart';
import '../features/settings/appearance_settings_page.dart';
import '../features/settings/booking_settings_page.dart';
import '../features/settings/data/data_settings_page.dart';
import '../features/settings/exercises/exercise_archive_page.dart';
import '../features/settings/exercises/exercise_list_page.dart';
import '../features/settings/feedback_page.dart';
import '../features/settings/heart_rate_settings_page.dart';
import '../features/settings/notification_settings.dart';
import '../features/settings/plans/plan_list_page.dart';
import '../features/settings/plans/plan_page.dart';
import '../features/settings/settings_page.dart';
import '../features/settings/training_settings_page.dart';
import '../features/settings/update_page.dart';
import '../features/stats/stats_page.dart';
import '../features/training/summary/summary_page.dart';
import '../features/training/training_page.dart';
import '../widgets/home_shell.dart';

/// Route paths of the app.
abstract final class AppRoutes {
  static const training = '/training';

  /// 2.0.0: the robot took the second tab; the history moved into the
  /// statistics.
  static const robot = '/robot';
  static const battleLog = '/robot/battles';

  /// Battles with another phone (2.0.0, stage 6).
  static const robotNfc = '/robot/nfc';
  static const robotCode = '/robot/code';

  /// Preview of another phone's robot (2.0.0); `extra` is
  /// `({String code, BattleKind kind})`.
  static const robotOpponent = '/robot/opponent';

  /// The coin flip before a practice or challenger battle (2.1.0); `extra`
  /// is a DuelSetup.
  static const robotDuel = '/robot/duel';

  /// The robot's own pages (2.0.0, one-screen tab): battle program,
  /// unlocking modules, name and paint.
  static const robotProgram = '/robot/program';
  static const robotUpgrades = '/robot/upgrades';
  static const robotCustomize = '/robot/customize';

  /// "Kämpfen": challenger, friends, practice robots (2.0.0).
  static const robotFight = '/robot/fight';

  /// A battle, full screen above the shell; `extra` is a BattleRequest.
  static const battle = '/battle';
  static const stats = '/stats';

  /// One finished session (SPEC §6.4), opened from Statistik › Verlauf.
  static String statsSession(int sessionId) => '/stats/session/$sessionId';
  static const body = '/body';
  static const bodyEntries = '/body/entries';

  /// Settings live above the shell (no navigation bar).
  static const settings = '/settings';
  static const exercises = '/settings/exercises';
  static const exerciseArchive = '/settings/exercises/archive';
  static const plans = '/settings/plans';
  static const trainingSettings = '/settings/training';
  static const notificationSettings = '/settings/notifications';
  static const bookingSettings = '/settings/booking';
  static const appearanceSettings = '/settings/appearance';
  static const dataSettings = '/settings/data';
  static const about = '/settings/about';
  static const heartRateSettings = '/settings/heart-rate';
  static const feedback = '/settings/feedback';

  /// One plan: name, active, training days, duplicate, delete (1.2.1).
  static String plan(int planId) => '/plan/$planId';

  /// A new version: news, download and install (1.2.2).
  static const update = '/update';

  /// Full-screen summary after a session (SPEC §6.3).
  static String summary(int sessionId) => '/summary/$sessionId';
}

/// Builds the app router: a [StatefulShellRoute] with one branch per tab and
/// the settings route on the root navigator.
GoRouter createRouter({String initialLocation = AppRoutes.training}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.training,
                builder: (context, state) => const TrainingPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.robot,
                builder: (context, state) => const RobotPage(),
                routes: [
                  GoRoute(
                    path: 'battles',
                    builder: (context, state) => const BattleLogPage(),
                  ),
                  GoRoute(
                    path: 'nfc',
                    builder: (context, state) => const NfcExchangePage(),
                  ),
                  GoRoute(
                    path: 'code',
                    builder: (context, state) => const RobotCodePage(),
                  ),
                  GoRoute(
                    path: 'duel',
                    builder: (context, state) =>
                        DuelPrepPage(setup: state.extra! as DuelSetup),
                  ),
                  GoRoute(
                    path: 'opponent',
                    builder: (context, state) {
                      final extra =
                          state.extra! as ({String code, BattleKind kind});
                      return OpponentPage(code: extra.code, kind: extra.kind);
                    },
                  ),
                  GoRoute(
                    path: 'program',
                    builder: (context, state) => const ProgramPage(),
                  ),
                  GoRoute(
                    path: 'upgrades',
                    builder: (context, state) => const UpgradesPage(),
                  ),
                  GoRoute(
                    path: 'customize',
                    builder: (context, state) => const CustomizePage(),
                  ),
                  GoRoute(
                    path: 'fight',
                    builder: (context, state) => const FightPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                builder: (context, state) => const StatsPage(),
                routes: [
                  GoRoute(
                    path: 'session/:id',
                    builder: (context, state) => SessionDetailPage(
                      sessionId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.body,
                builder: (context, state) => const BodyPage(),
                routes: [
                  GoRoute(
                    path: 'entries',
                    builder: (context, state) => const BodyEntriesPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/summary/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            SummaryPage(sessionId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsPage(),
        routes: [
          GoRoute(
            path: 'exercises',
            builder: (context, state) => const ExerciseListPage(),
            routes: [
              GoRoute(
                path: 'archive',
                builder: (context, state) => const ExerciseArchivePage(),
              ),
            ],
          ),
          GoRoute(
            path: 'plans',
            builder: (context, state) => const PlanListPage(),
          ),
          GoRoute(
            path: 'training',
            builder: (context, state) => const TrainingSettingsPage(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (context, state) => const NotificationSettingsPage(),
          ),
          GoRoute(
            path: 'booking',
            builder: (context, state) => const BookingSettingsPage(),
          ),
          GoRoute(
            path: 'appearance',
            builder: (context, state) => const AppearanceSettingsPage(),
          ),
          GoRoute(
            path: 'data',
            builder: (context, state) => const DataSettingsPage(),
          ),
          GoRoute(
            path: 'about',
            builder: (context, state) => const AboutPage(),
          ),
          GoRoute(
            path: 'feedback',
            builder: (context, state) => const FeedbackPage(),
          ),
          GoRoute(
            path: 'heart-rate',
            builder: (context, state) => const HeartRateSettingsPage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.battle,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            BattlePage(request: state.extra! as BattleRequest),
      ),
      GoRoute(
        path: AppRoutes.update,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const UpdatePage(),
      ),
      GoRoute(
        path: '/plan/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            PlanPage(planId: int.parse(state.pathParameters['id']!)),
      ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});
