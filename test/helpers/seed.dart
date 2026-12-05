import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/data/repositories/exercise_repository.dart';
import 'package:gymlog/data/repositories/plan_repository.dart';
import 'package:gymlog/data/repositories/session_repository.dart';
import 'package:gymlog/domain/models/models.dart';

import 'test_db.dart';

/// Repositories on [db] with the fixed test clock.
final class Repos {
  Repos(AppDatabase db)
    : exercises = ExerciseRepository(db, newTestClock()),
      plans = PlanRepository(db, newTestClock()),
      sessions = SessionRepository(db, newTestClock());

  final ExerciseRepository exercises;
  final PlanRepository plans;
  final SessionRepository sessions;
}

/// Runs real database work inside a widget test.
Future<T> dbWork<T>(WidgetTester tester, Future<T> Function() work) async =>
    (await tester.runAsync(work)) as T;

/// Lets pending database streams deliver, then settles the UI.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Statistik › Verlauf: since 2.0.0 the history is a tab of the statistics
/// (the robot took its place in the navigation bar).
Future<void> openHistoryTab(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(S.tabStats),
    ),
  );
  await settle(tester);
  await tester.tap(find.text(S.statsTabHistory));
  await settle(tester);
}

Future<int> addExercise(
  Repos r,
  String name, [
  ExerciseType type = ExerciseType.weightReps,
  ExerciseCategory? category,
]) => r.exercises.create(
  ExerciseDraft(name: name, type: type, category: category),
);

/// Leaves the page on top with its back button, e.g. the plan page that
/// opens after creating a plan (1.2.1).
Future<void> leavePage(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).last);
  await settle(tester);
}
