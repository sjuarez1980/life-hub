import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/routing/app_router.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/debug/calendar_debug_screen.dart';
import 'package:life_hub/features/settings/calendar_settings_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(registerPocketBaseFallbacks);

  Future<void> addEvent(
    WidgetTester tester,
    String title, {
    String time = '',
    DebugEventRepeat? repeat,
  }) async {
    await tester.enterText(find.widgetWithText(TextField, 'New event title (today)'), title);
    await tester.enterText(
      find.widgetWithText(TextField, 'Start time, HH:MM (empty = all day)'),
      time,
    );
    if (repeat != null) {
      await tester.tap(find.byType(DropdownButton<DebugEventRepeat>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repeats: ${repeat.label}').last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Add event'));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings links to it in debug builds', (tester) async {
    await pumpApp(tester, location: '/settings');
    await tester.ensureVisible(find.text('Calendar (debug)'));
    await tester.tap(find.text('Calendar (debug)'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDebugScreen), findsOneWidget);
  });

  for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded, 1920.0]) {
    testWidgets('an empty calendar says so, with the default zone, at ${width}dp', (tester) async {
      await pumpApp(tester, width: width, location: calendarDebugPath);
      expect(find.text(CalendarDebugScreen.nothingThisWeek), findsOneWidget);
      expect(find.textContaining('Time zone: America/Denver'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('overlapping events today show a conflict', (tester) async {
    await pumpApp(tester, width: TestWidths.expanded, height: 1600, location: calendarDebugPath);
    await addEvent(tester, 'Dentist', time: '09:00');
    await addEvent(tester, 'Soccer', time: '09:30');
    expect(find.text('Conflict: Dentist overlaps Soccer'), findsOneWidget);
    expect(find.textContaining('event · 09:00–10:00'), findsOneWidget);
  });

  testWidgets('a bad time is explained instead of saved', (tester) async {
    await pumpApp(tester, width: TestWidths.compact, location: calendarDebugPath);
    await addEvent(tester, 'Oops', time: '25:00');
    expect(find.textContaining('Use a time such as 09:30'), findsOneWidget);
    expect(find.text(CalendarDebugScreen.nothingThisWeek), findsOneWidget);
  });

  testWidgets('renaming one day of a daily event asks which ones, and changes only that', (
    tester,
  ) async {
    // A Wednesday, so the daily event has several days in the week shown
    // (the week starts on Monday; on a Sunday it would have only one).
    await pumpApp(
      tester,
      width: TestWidths.compact,
      height: 2400,
      location: calendarDebugPath,
      overrides: [clockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 9))],
    );
    await addEvent(tester, 'Walk', time: '07:00', repeat: DebugEventRepeat.daily);
    final before = find.text('Walk').evaluate().length;
    expect(before, greaterThan(0));

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Long walk',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    for (final scope in EditScope.values) {
      expect(find.text(scope.label), findsOneWidget);
    }
    await tester.tap(find.text(EditScope.thisOne.label));
    await tester.pumpAndSettle();
    expect(find.text('Long walk'), findsOneWidget);
    expect(find.text('Walk'), findsNWidgets(before - 1));
    expect(find.textContaining('changed occurrence'), findsOneWidget);

    // Deleting "all" removes the series and its changed day.
    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(EditScope.all.label));
    await tester.pumpAndSettle();
    expect(find.text('Walk'), findsNothing);
    expect(find.text('Long walk'), findsNothing);
    expect(find.text(CalendarDebugScreen.nothingThisWeek), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('turning on US holidays in Settings shows them on the calendar', (tester) async {
    await pumpApp(tester, width: TestWidths.expanded, location: '/settings');
    await tester.ensureVisible(find.text(CalendarSettingsCard.holidaysLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(CalendarSettingsCard.holidaysLabel));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, CalendarSettingsCard.holidaysLabel),
          )
          .value,
      isTrue,
    );
    unawaited(routerOf(tester).push(calendarDebugPath));
    await tester.pumpAndSettle();
    expect(find.textContaining('US holidays on'), findsOneWidget);
  });

  testWidgets('the time zone picker searches and saves', (tester) async {
    await pumpApp(tester, width: TestWidths.compact, location: '/settings');
    await tester.ensureVisible(find.text(CalendarSettingsCard.timeZoneLabel));
    await tester.pumpAndSettle();
    expect(find.text('America/Denver'), findsOneWidget);
    await tester.tap(find.text(CalendarSettingsCard.timeZoneLabel));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'new york');
    await tester.pumpAndSettle();
    await tester.tap(find.text('America/New York'));
    await tester.pumpAndSettle();
    expect(find.text('America/New York'), findsOneWidget);
    expect(find.byType(TimeZonePickerDialog), findsNothing);

    await tester.tap(find.text(CalendarSettingsCard.timeZoneLabel));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No time zone matches.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('America/New York'), findsOneWidget);
  });

  testWidgets('signed in: events and settings reach the server', (tester) async {
    final server = FakeServer()..acceptSignIn(testUser());
    final auth = fakeAuth(server: server);
    await auth.init();
    await auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'pw');
    final syncServer = FakeSyncServer();
    await pumpApp(tester, auth: auth, syncServer: syncServer, location: '/settings');
    await tester.ensureVisible(find.text(CalendarSettingsCard.holidaysLabel));
    await tester.tap(find.text(CalendarSettingsCard.holidaysLabel));
    await tester.pumpAndSettle();
    unawaited(routerOf(tester).push(calendarDebugPath));
    await tester.pumpAndSettle();
    await addEvent(tester, 'Recital', time: '18:00');
    await tester.tap(find.text('Sync now'));
    await tester.pumpAndSettle();
    expect(syncServer.live('events').map((e) => e['title']), ['Recital']);
    expect(syncServer.live('events').single['time_zone'], 'America/Denver');
    expect(syncServer.live('user_settings').single['show_us_holidays'], true);
  });
}
