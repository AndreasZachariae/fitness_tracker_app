import 'package:flutter_test/flutter_test.dart';
import 'package:gymlog/core/clock.dart';
import 'package:gymlog/core/l10n/strings_de.dart';
import 'package:gymlog/data/db/database.dart';
import 'package:gymlog/data/notifications/reminder_service.dart';
import 'package:gymlog/data/notifications/update_checker.dart';
import 'package:gymlog/data/repositories/plan_repository.dart';
import 'package:gymlog/data/repositories/repository_exceptions.dart';
import 'package:gymlog/data/repositories/session_repository.dart';
import 'package:gymlog/data/repositories/settings_repository.dart';
import 'package:gymlog/domain/models/models.dart';
import 'package:gymlog/domain/reminders.dart';

import '../../helpers/fake_device.dart';
import '../../helpers/test_db.dart';

/// testNow: Tue 3.11.2026, 18:20 local.
void main() {
  late AppDatabase db;
  late FixedClock clock;
  late FakeNotifications notifications;
  late PlanRepository plans;
  late SettingsRepository settings;
  late ReminderService service;

  setUp(() {
    db = newTestDatabase();
    clock = newTestClock();
    notifications = FakeNotifications();
    plans = PlanRepository(db, clock);
    settings = SettingsRepository(db);
    service = ReminderService(
      gateway: notifications,
      plans: plans,
      sessions: SessionRepository(db, clock),
      settings: settings,
      clock: clock,
    );
  });
  tearDown(() => db.close());

  group('training days in the repository', () {
    test('set, replace and validate training days; active flag', () async {
      final id = await plans.create('Oberkörper');
      await plans.setSchedule(id, {1: 18 * 60, 4: 18 * 60 + 30});
      var days = await plans.getSchedules(id);
      expect(
        [for (final d in days) (d.weekday, d.minuteOfDay)],
        [(1, 1080), (4, 1110)],
      );
      await plans.setSchedule(id, {5: 7 * 60});
      days = await plans.getSchedules(id);
      expect(days.single.weekday, 5);
      expect(
        () => plans.setSchedule(id, {8: 60}),
        throwsA(isA<InvalidValueException>()),
      );
      expect(
        () => plans.setSchedule(id, {1: 24 * 60}),
        throwsA(isA<InvalidValueException>()),
      );
      await plans.setActive(id, false);
      expect((await plans.findById(id))!.active, isFalse);
      await plans.rename(id, 'Push');
      expect((await plans.findById(id))!.active, isFalse, reason: 'kept');
    });

    test('deleting a plan deletes its training days', () async {
      final id = await plans.create('A');
      await plans.setSchedule(id, {1: 600});
      await plans.delete(id);
      expect(await plans.getAllSchedules(), isEmpty);
    });
  });

  group('sync', () {
    test('plans evening and before reminders with texts and button', () async {
      final id = await plans.create('Oberkörper');
      await plans.setSchedule(id, {DateTime.thursday: 18 * 60 + 30});
      await service.sync();
      final evening = notifications.scheduled.values.firstWhere(
        (n) => n.title == S.notifyEveningTitle('Oberkörper', '18:30'),
      );
      expect(evening.at, DateTime(2026, 11, 4, 20).toUtc());
      expect(evening.body, S.notifyEveningBody);
      expect(evening.buttons.single.id, NotificationPayloads.bookButton);
      final before = notifications.scheduled.values.firstWhere(
        (n) => n.title == S.notifyBeforeTitle(60, 'Oberkörper'),
      );
      expect(S.motivation, contains(before.body));
      expect(before.at, DateTime(2026, 11, 5, 17, 30).toUtc());
    });

    test('1.8.1: a new line for every reminder, in order, also without a '
        'training in between', () async {
      final id = await plans.create('Oberkörper');
      // Mon, Wed, Fri: several "before" reminders are planned ahead.
      await plans.setSchedule(id, {1: 18 * 60, 3: 18 * 60, 5: 7 * 60});
      await service.sync();
      List<String> bodies() {
        final before = [
          for (final n in notifications.scheduled.values)
            if (n.title == S.notifyBeforeTitle(60, 'Oberkörper')) n,
        ]..sort((a, b) => a.at!.compareTo(b.at!));
        return [for (final n in before) n.body];
      }

      int line(String body) => S.motivation.indexOf(body);
      final first = bodies();
      expect(first.length, greaterThan(2));
      // Each reminder the next line.
      for (var k = 1; k < first.length; k++) {
        expect(
          line(first[k]),
          (line(first[k - 1]) + 1) % S.motivation.length,
          reason: 'reminder $k',
        );
      }

      // A day later, without any training: the reminders keep their lines,
      // the next one after yesterday's is new.
      clock.advance(const Duration(days: 2));
      await service.sync();
      final later = bodies();
      expect(later.first, isNot(first.first));
      expect(first, contains(later.first));
    });

    test('1.8.1: plenty of different lines; the sequence counts all '
        'training times', () {
      expect(S.motivation.length, greaterThanOrEqualTo(60));
      expect(S.motivation.toSet(), hasLength(S.motivation.length));
      PlanScheduleEntry slot(int planId, int weekday, int minute) =>
          PlanScheduleEntry(
            id: weekday,
            planId: planId,
            weekday: weekday,
            minuteOfDay: minute,
          );
      Reminder at(int id, DateTime training, int planId) => Reminder(
        id: id,
        kind: ReminderKind.before,
        at: training.toUtc(),
        planId: planId,
        trainingAt: training,
      );
      // Mon 18:00 (plan 1) and Mon 18:00 (plan 2), Thu 7:00 (plan 1).
      final slots = [slot(1, 1, 1080), slot(2, 1, 1080), slot(1, 4, 420)];
      final lines = motivationLines(
        [
          at(1, DateTime(2026, 1, 5, 18), 1), // the very first training
          at(2, DateTime(2026, 1, 5, 18), 2),
          at(3, DateTime(2026, 1, 8, 7), 1),
          at(4, DateTime(2026, 1, 12, 18), 1),
        ],
        slots: slots,
        count: 64,
      );
      expect(lines, {1: 0, 2: 1, 3: 2, 4: 3});
      // Wraps around after the last line.
      expect(
        motivationLines(
          [at(5, DateTime(2026, 1, 12, 18), 1)],
          slots: slots,
          count: 3,
        ),
        {5: 0},
      );
    });

    test('a change replaces the planned reminders', () async {
      final id = await plans.create('Oberkörper');
      await plans.setSchedule(id, {DateTime.thursday: 18 * 60});
      await service.sync();
      expect(notifications.scheduled, isNotEmpty);
      await plans.setActive(id, false);
      await service.sync();
      expect(notifications.scheduled, isEmpty);
    });

    test('other notifications stay untouched', () async {
      notifications.scheduled[ReminderIds.update] = (
        id: ReminderIds.update,
        at: null,
        title: 'x',
        body: 'y',
        payload: null,
        buttons: const [],
      );
      await service.sync();
      expect(notifications.scheduled.keys, [ReminderIds.update]);
    });
  });

  group('update check', () {
    late FakeReleases releases;
    late UpdateChecker checker;

    setUp(() {
      releases = FakeReleases('1.3.0');
      checker = UpdateChecker(
        source: releases,
        settings: settings,
        gateway: notifications,
        clock: clock,
        installedVersion: () async => '1.2.0',
      );
    });

    test('a newer version is notified once and remembered', () async {
      final found = await checker.checkIfDue();
      expect(found?.version, '1.3.0', reason: 'new: the app shows its page');
      expect(notifications.shown.single.title, S.notifyUpdateTitle('1.3.0'));
      expect(notifications.shown.single.payload, NotificationPayloads.update);
      final s = await settings.get();
      expect((s.latestVersion, s.lastUpdateCheckAt), ('1.3.0', testNow));
      expect(checker.latest?.notes, contains('Etwas Neues'));

      // Back in the app within a minute: no request.
      clock.advance(const Duration(seconds: 30));
      expect(await checker.checkIfDue(), isNull);
      expect(releases.calls, 1);
      // A fresh start of the app always looks.
      expect(await checker.checkIfDue(force: true), isNull);
      expect(releases.calls, 2);

      // Later: same version, no second notification, page not again.
      clock.advance(const Duration(minutes: 2));
      expect(await checker.checkIfDue(), isNull);
      expect(releases.calls, 3);
      expect(notifications.shown, hasLength(1));

      // The known result without going online.
      expect(await checker.lastResult(), isA<UpdateAvailable>());
      expect(releases.calls, 3);
    });

    test('DEV app: the counter of the pre-release decides (1.2.2)', () async {
      var installed = '1.2.1-dev.30';
      checker = UpdateChecker(
        source: releases..version = '1.2.2-dev.31',
        settings: settings,
        gateway: notifications,
        clock: clock,
        installedVersion: () async => installed,
      );
      expect((await checker.checkIfDue())?.version, '1.2.2-dev.31');
      // After installing it: up to date, the notes stay readable.
      installed = '1.2.2-dev.31';
      final result = await checker.checkNow();
      expect(result, isA<UpToDate>());
      expect((result as UpToDate).release.version, '1.2.2-dev.31');
      expect((await settings.get()).latestVersion, isNull);
    });

    test('offline, same version or switched off: no notification', () async {
      releases.version = null;
      await checker.checkIfDue();
      expect((await settings.get()).lastUpdateCheckAt, isNull);
      releases.version = '1.2.0';
      await checker.checkIfDue();
      expect((await settings.get()).latestVersion, isNull);
      await settings.update((s) => s.copyWith(checkUpdates: false));
      clock.advance(const Duration(days: 2));
      releases.version = '2.0.0';
      await checker.checkIfDue();
      expect(notifications.shown, isEmpty);
      expect(releases.calls, 2);
    });
  });

  test('settings: booking address must be https or empty', () async {
    expect(
      () => settings.update((s) => s.copyWith(bookingUrl: 'http://x.de')),
      throwsA(isA<InvalidValueException>()),
    );
    await settings.update((s) => s.copyWith(bookingUrl: ''));
    expect((await settings.get()).bookingUrl, '');
    await settings.update(
      (s) => s.copyWith(bookingUrl: ' https://buchen.example/termin '),
    );
    expect((await settings.get()).bookingUrl, 'https://buchen.example/termin');
  });
}
