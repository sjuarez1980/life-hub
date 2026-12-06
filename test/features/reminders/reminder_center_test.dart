import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/time_zones.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/reminders/reminder_center.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;
  late FakeReminderScheduler phone;
  // Friday Dec 4 2026, 8:00 AM in Denver (the planner's default zone).
  final now = tz.TZDateTime(TimeZones.location(TimeZones.defaultZone), 2026, 12, 4, 8);
  final dec3 = LocalDate(2026, 12, 3);
  final dec5 = LocalDate(2026, 12, 5);

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    ReminderScheduler? scheduler,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      database: db,
      reminders: scheduler ?? phone,
      overrides: [
        clockProvider.overrideWithValue(() => now),
      ],
    );
  }

  /// [matching] inside the reminder center (the Dashboard behind it shows
  /// the same tasks).
  Finder inCenter(Finder matching) =>
      find.descendant(of: find.byType(ReminderCenter), matching: matching);

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<String> addTask(
    WidgetTester tester,
    String title, {
    LocalDate? due,
    String? time,
    List<int> reminders = const [],
  }) async {
    final id = (await tester.runAsync(
      () => container(tester)
          .read(taskRepositoryProvider)
          .add(
            TasksCompanion(
              title: Value(title),
              dueDate: Value(due),
              dueTime: Value(time),
              reminderMinutes: Value(reminders),
            ),
          ),
    ))!;
    await settle(tester);
    // Let the reminder scope's settle time pass.
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    return id;
  }

  Future<void> openCenter(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await settle(tester);
  }

  setUp(() => phone = FakeReminderScheduler(permissionNow: ReminderPermission.granted));

  group('reminder center', () {
    for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded, 1920.0]) {
      testWidgets('lists overdue and upcoming items at ${width}dp', (tester) async {
        await start(tester, width: width);
        await addTask(tester, 'Renew passport', due: dec3);
        await addTask(tester, 'Call the bank', due: dec5, time: '10:00', reminders: [30]);
        await addTask(tester, 'No reminder', due: dec5);

        // The badge counts the overdue task.
        expect(find.byTooltip('Reminders, 1 overdue'), findsOneWidget);
        await openCenter(tester);
        expect(find.text('Overdue (1)'), findsOneWidget);
        expect(inCenter(find.text('Renew passport')), findsOneWidget);
        expect(inCenter(find.text('Was due Thu, Dec 3, 2026')), findsOneWidget);
        expect(find.text('Coming up'), findsOneWidget);
        expect(inCenter(find.text('Call the bank')), findsOneWidget);
        expect(inCenter(find.text('Due tomorrow at 10:00 AM')), findsOneWidget);
        expect(inCenter(find.text('Reminder 9:30 AM')), findsOneWidget);
        expect(find.text('No reminder'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shows a friendly empty state', (tester) async {
      await start(tester);
      expect(find.byTooltip('Reminders'), findsOneWidget);
      await openCenter(tester);
      expect(find.textContaining('Nothing coming up this week'), findsOneWidget);
    });

    testWidgets('tapping an item opens it', (tester) async {
      await start(tester);
      await addTask(tester, 'Call the bank', due: dec5, time: '10:00', reminders: [30]);
      await openCenter(tester);
      await tester.tap(inCenter(find.text('Call the bank')));
      await settle(tester);
      expect(find.byType(TaskEditor), findsOneWidget);
    });

    testWidgets('on the web it says reminders show here', (tester) async {
      await start(tester, scheduler: const NoReminderScheduler());
      await addTask(tester, 'Call the bank', due: dec5, time: '10:00', reminders: [30]);
      await openCenter(tester);
      expect(find.textContaining('Phone notifications work in the Android app'), findsOneWidget);
      expect(inCenter(find.text('Call the bank')), findsOneWidget);
    });

    testWidgets('offers exact timing when the phone delays reminders', (tester) async {
      phone.exact = false;
      await start(tester);
      await openCenter(tester);
      expect(find.textContaining('a few minutes late'), findsOneWidget);
      await tester.tap(find.text('Allow exact timing'));
      await settle(tester);
      expect(phone.exactRequests, 1);
    });
  });

  group('scheduling in the app', () {
    testWidgets('adding, completing and deleting tasks keeps the phone in step', (tester) async {
      await start(tester);
      final call = await addTask(tester, 'Call', due: dec5, time: '10:00', reminders: [30]);
      final pay = await addTask(tester, 'Pay rent', due: dec5, reminders: [0]);
      expect(phone.heldKeys, ['task:$call:2026-12-05:30', 'task:$pay:2026-12-05:0']..sort());

      await tester.runAsync(
        () => container(tester).read(taskRepositoryProvider).setStatus(call, TaskStatus.completed),
      );
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(phone.heldKeys, ['task:$pay:2026-12-05:0']);

      await tester.runAsync(() => container(tester).read(taskRepositoryProvider).delete(pay));
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(phone.held, isEmpty);
    });

    testWidgets('turning privacy mode on schedules again with details hidden', (tester) async {
      await start(tester);
      await addTask(tester, 'Call', due: dec5, time: '10:00', reminders: [30]);
      expect(phone.held.values.single.private, isFalse);
      await tester.runAsync(
        () => container(tester).read(userSettingsRepositoryProvider).setPrivacyMode(true),
      );
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(phone.held.values.single.private, isTrue);
    });
  });

  group('asking for permission', () {
    testWidgets('explains first, then asks; approving schedules reminders', (tester) async {
      phone = FakeReminderScheduler();
      await start(tester);
      // Nothing to remind about yet: no question.
      expect(find.text('Turn on reminders?'), findsNothing);

      await addTask(tester, 'Call', due: dec5, time: '10:00', reminders: [30]);
      expect(find.text('Turn on reminders?'), findsOneWidget);
      expect(phone.requests, 0, reason: 'the explanation comes before Android asks');
      await tester.tap(find.text('Continue'));
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(phone.requests, 1);
      expect(phone.held, hasLength(1));
    });

    testWidgets('denying keeps reminders in the reminder center only', (tester) async {
      phone = FakeReminderScheduler(answer: ReminderPermission.denied);
      await start(tester);
      await addTask(tester, 'Call', due: dec5, time: '10:00', reminders: [30]);
      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(phone.requests, 1);
      expect(find.text(deniedMessage), findsOneWidget);
      await tester.pump(const Duration(seconds: 5)); // Snack bar goes.
      await settle(tester);
      expect(phone.held, isEmpty);

      // Not asked again on its own.
      await addTask(tester, 'Another', due: dec5, time: '11:00', reminders: [0]);
      expect(find.text('Turn on reminders?'), findsNothing);

      // The reminder center still lists them, and says reminders are off.
      await openCenter(tester);
      expect(find.text('Call'), findsOneWidget);
      expect(find.text(deniedMessage), findsOneWidget);
    });

    testWidgets('"Not now" asks nothing and remembers it', (tester) async {
      phone = FakeReminderScheduler();
      await start(tester);
      await addTask(tester, 'Call', due: dec5, time: '10:00', reminders: [30]);
      await tester.tap(find.text('Not now'));
      await settle(tester);
      expect(phone.requests, 0);
      expect(phone.asked, isTrue);
      expect(phone.held, isEmpty);
    });

    testWidgets('the web never asks', (tester) async {
      await start(tester, scheduler: const NoReminderScheduler());
      await addTask(tester, 'Call', due: dec5, time: '10:00', reminders: [30]);
      expect(find.text('Turn on reminders?'), findsNothing);
    });
  });
}
