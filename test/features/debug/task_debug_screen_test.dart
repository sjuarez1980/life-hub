import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/debug/task_debug_screen.dart';
import 'package:life_hub/features/tasks/domain/recurrence.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  Future<void> addTask(WidgetTester tester, String title, {DebugRepeat? repeat}) async {
    await tester.enterText(find.widgetWithText(TextField, 'New task title'), title);
    if (repeat != null) {
      await tester.tap(find.byType(DropdownButton<DebugRepeat>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repeats: ${repeat.label}').last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings links to it in debug builds', (tester) async {
    await pumpApp(tester, location: '/settings');
    await tester.ensureVisible(find.text('Tasks (debug)'));
    await tester.tap(find.text('Tasks (debug)'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskDebugScreen), findsOneWidget);
  });

  for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded, 1920.0]) {
    testWidgets('a new planner shows the default categories and no tasks at ${width}dp', (
      tester,
    ) async {
      await pumpApp(tester, width: width, location: taskDebugPath);
      for (final name in ['Work', 'Family', 'Finance', 'Home']) {
        expect(find.widgetWithText(Chip, name), findsOneWidget);
      }
      expect(find.text(TaskDebugScreen.noTasks), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('add a repeating task, complete it, and the next one appears', (tester) async {
    await pumpApp(tester, width: TestWidths.compact, height: 1600, location: taskDebugPath);

    await addTask(tester, 'Water plants', repeat: DebugRepeat.daily);
    expect(find.text('Due today (1)'), findsOneWidget);
    expect(find.text('All tasks (1)'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Complete Water plants').first);
    await tester.pumpAndSettle();
    expect(find.text('All tasks (2)'), findsOneWidget);
    final tomorrow = LocalDate.today().addDays(1);
    expect(find.textContaining('due $tomorrow · repeats · not started'), findsOneWidget);

    // Completing again (reopen, complete) makes no third task.
    await tester.tap(find.bySemanticsLabel('Reopen Water plants').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Complete Water plants').first);
    await tester.pumpAndSettle();
    expect(find.text('All tasks (2)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("star puts a task on today's focus; delete removes it", (tester) async {
    await pumpApp(tester, width: TestWidths.expanded, height: 1600, location: taskDebugPath);
    await addTask(tester, 'Call the bank');

    await tester.tap(find.byTooltip("Add Call the bank to today's focus").first);
    await tester.pumpAndSettle();
    expect(find.text("Today's focus (1)"), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Call the bank').first);
    await tester.pumpAndSettle();
    expect(find.text(TaskDebugScreen.noTasks), findsOneWidget);
    expect(find.textContaining("Today's focus"), findsNothing);
  });

  testWidgets('signed in: tasks and the default categories reach the server', (tester) async {
    final server = FakeServer()..acceptSignIn(testUser());
    final auth = fakeAuth(server: server);
    await auth.init();
    await auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');
    final syncServer = FakeSyncServer();
    await pumpApp(tester, auth: auth, syncServer: syncServer, location: taskDebugPath);
    expect(find.widgetWithText(Chip, 'Work'), findsOneWidget);

    await addTask(tester, 'To the server');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(syncServer.live('tasks').single['title'], 'To the server');
    expect(syncServer.live('categories'), hasLength(10));
    expect(find.textContaining('waiting to sync'), findsNothing);
  });

  testWidgets('signed in: completing a repeating task syncs both tasks', (tester) async {
    final server = FakeServer()..acceptSignIn(testUser());
    final auth = fakeAuth(server: server);
    await auth.init();
    await auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');
    final syncServer = FakeSyncServer();
    await pumpApp(
      tester,
      auth: auth,
      syncServer: syncServer,
      height: 1600,
      location: taskDebugPath,
    );
    await addTask(tester, 'Water plants', repeat: DebugRepeat.daily);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Complete Water plants').first);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(syncServer.live('tasks').map((t) => t['status']), unorderedEquals([
      'completed',
      'not_started',
    ]));
    expect(find.textContaining("Couldn't sync"), findsNothing);
    expect(find.textContaining('waiting to sync'), findsNothing);
  });

  test('repeat choices make valid rules for any day', () {
    for (var d = LocalDate(2026, 1, 1); d.year == 2026; d = d.addDays(1)) {
      for (final repeat in DebugRepeat.values) {
        final rule = repeat.ruleFor(d);
        if (rule != null) expect(Recurrence.next(rule, d), isNotNull, reason: '$repeat $d');
      }
    }
  });
}
