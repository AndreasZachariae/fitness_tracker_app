import 'package:flutter/foundation.dart';

/// Whether this is the DEV app (`de.gymlog.app.dev`).
///
/// Debug and profile builds are installed as the DEV app (see
/// android/app/build.gradle.kts); so is the release-mode "beta" build that
/// is distributed over GitHub (1.2.2, `--dart-define=GYMLOG_DEV=true`).
/// Only release builds are the real app. Dev-only features (demo data,
/// delete all data, the DEV update channel) are gated by this.
const bool isDevBuild = !kReleaseMode || bool.fromEnvironment('GYMLOG_DEV');

/// Address of the web app for the iPhone on GitHub Pages (2.2.0). Never
/// change it (CLAUDE.md rule 7): the data on the iPhones belongs to it.
const webAppReleaseUrl =
    'https://andreaszachariae.github.io/fitness_tracker_app/';

/// The address of this build: the DEV web app lives below `dev/`.
const webAppUrl = isDevBuild ? '${webAppReleaseUrl}dev/' : webAppReleaseUrl;
