import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:life_hub/app/widgets/planner_card.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/reminders/reminder_scheduler.dart';
import 'package:life_hub/features/settings/calendar_settings_card.dart';
import 'package:life_hub/features/settings/data/city_geocoder.dart';
import 'package:life_hub/features/settings/domain/settings_options.dart';
import 'package:life_hub/features/settings/settings_sections.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

/// A real 1×1 PNG, so the avatar can be drawn.
final onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late AppDatabase db;
  late FakeReminderScheduler phone;
  PickedFile? nextPick;

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  final geocoder = CityGeocoder(
    MockClient(
      (_) async => http.Response(
        jsonEncode({
          'results': [
            {
              'name': 'Denver',
              'admin1': 'Colorado',
              'country': 'United States',
              'latitude': 39.74,
              'longitude': -104.98,
            },
          ],
        }),
        200,
      ),
    ),
  );

  Future<void> start(WidgetTester tester, {double width = TestWidths.expanded}) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: 1000,
      database: db,
      location: '/settings',
      reminders: phone,
      overrides: [
        cityGeocoderProvider.overrideWithValue(geocoder),
        noteFilePickerProvider.overrideWithValue(({required image}) async => nextPick),
      ],
    );
  }

  Future<UserSettingsRecord> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.userSettings).getSingle()))!;

  Future<void> tapText(WidgetTester tester, String text, {bool last = false}) async {
    final finder = last ? find.text(text).last : find.text(text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> choose(WidgetTester tester, String current, String choice) async {
    await tapText(tester, current);
    await tapText(tester, choice, last: true);
  }

  setUp(() {
    phone = FakeReminderScheduler(permissionNow: ReminderPermission.granted);
    nextPick = null;
  });

  for (final width in [TestWidths.compact, TestWidths.medium, TestWidths.expanded, 1920.0]) {
    testWidgets('every section shows at ${width}dp', (tester) async {
      await start(tester, width: width);
      for (final title in [
        'Profile',
        'Appearance',
        'Calendar',
        'Notifications',
        'Data and privacy',
        'About',
      ]) {
        // The card with that title (the bottom bar has a Calendar tab too).
        final card = find.widgetWithText(PlannerCard, title).first;
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        expect(card, findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('profile: name, date format and photo are saved', (tester) async {
    await start(tester);
    await tester.enterText(find.widgetWithText(TextField, ProfileCard.nameLabel), 'Sam');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect((await saved(tester)).displayName, 'Sam');

    await choose(tester, 'Dec 4, 2026', '4 Dec 2026');
    expect((await saved(tester)).dateFormat, 'dmy');

    nextPick = (name: 'me.png', bytes: onePixelPng, mimeType: 'image/png');
    await tapText(tester, ProfileCard.addPhoto);
    final row = await saved(tester);
    expect(row.avatar, 'me.png');
    final pending = (await tester.runAsync(() => db.select(db.pendingFiles).get()))!;
    expect([for (final p in pending) (p.collection, p.field)], [('user_settings', 'avatar')]);
    expect(find.text(ProfileCard.changePhoto), findsOneWidget);

    await tapText(tester, ProfileCard.removePhoto);
    expect((await saved(tester)).avatar, '');
    expect(find.text(ProfileCard.addPhoto), findsOneWidget);
  });

  testWidgets('profile: the weather city is found and saved', (tester) async {
    await start(tester);
    await tapText(tester, ProfileCard.weatherLabel);
    expect(find.text(CitySearchDialog.privacyNote), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Denver');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tapText(tester, 'Colorado, United States');
    final row = await saved(tester);
    expect(
      (row.weatherCity, row.weatherLat, row.weatherLon),
      ('Denver, Colorado, United States', 39.74, -104.98),
    );
    expect(find.text('Denver, Colorado, United States'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear city'));
    await settle(tester);
    expect((await saved(tester)).weatherCity, isNull);
    expect(find.text(ProfileCard.noCity), findsOneWidget);
  });

  testWidgets('appearance: theme and text size apply straight away', (tester) async {
    await start(tester);
    await choose(tester, 'Match device', 'Dark');
    expect((await saved(tester)).themeMode, 'dark');
    expect(Theme.of(tester.element(find.text('Appearance'))).brightness, Brightness.dark);

    await choose(tester, 'Normal', 'Large');
    expect((await saved(tester)).fontSize, 'large');
    expect(MediaQuery.textScalerOf(tester.element(find.text('Appearance'))).scale(10), 11.5);
  });

  testWidgets('appearance: the Dashboard quote is saved; blank brings back the default', (
    tester,
  ) async {
    await start(tester);
    final field = find.widgetWithText(TextField, AppearanceCard.quoteLabel);
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'One day at a time.');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect((await saved(tester)).dashboardQuote, 'One day at a time.');

    await tester.enterText(field, '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect((await saved(tester)).dashboardQuote, '');
    expect(find.text(AppearanceCard.dashboardNote), findsOneWidget);
  });

  testWidgets('calendar: default view and default reminders are saved', (tester) async {
    await start(tester);
    await choose(tester, 'Month', 'Week');
    expect((await saved(tester)).defaultCalendarView, 'weekly');

    await tapText(tester, '30 min before');
    await tapText(tester, '1 day before');
    expect((await saved(tester)).defaultReminderMinutes, [30, 1440]);
    await tapText(tester, '30 min before');
    expect((await saved(tester)).defaultReminderMinutes, [1440]);
    expect(find.text(CalendarSettingsCard.defaultRemindersLabel), findsOneWidget);
  });

  testWidgets('notifications: each kind can be turned off and on', (tester) async {
    await start(tester);
    await tapText(tester, ReminderKind.bill.label);
    await tapText(tester, ReminderKind.dailyPlanning.label);
    final prefs = jsonDecode((await saved(tester)).notifications) as Map<String, dynamic>;
    expect(prefs['bill'], isFalse);
    expect(prefs['daily_planning'], isTrue);
    expect(find.text('Phone reminders are on.'), findsOneWidget);
  });

  testWidgets('notifications: reminders can be turned on from Settings', (tester) async {
    phone = FakeReminderScheduler();
    await start(tester);
    await tapText(tester, 'Turn on');
    expect(find.text('Turn on reminders?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(phone.requests, 1);
    expect(find.text('Phone reminders are on.'), findsOneWidget);
  });

  testWidgets('data and privacy: privacy mode is saved; export and delete come later', (
    tester,
  ) async {
    await start(tester);
    await tapText(tester, DataPrivacyCard.privacyLabel);
    expect((await saved(tester)).privacyMode, isTrue);
    expect(find.text(DataPrivacyCard.exportLabel), findsOneWidget);
    expect(find.text(DataPrivacyCard.deleteLabel), findsOneWidget);
    expect(find.text(DataPrivacyCard.later), findsNWidgets(2));
  });

  testWidgets('about: version and where the planner is kept', (tester) async {
    await start(tester);
    await tester.ensureVisible(find.text(AboutCard.versionLabel));
    await tester.pumpAndSettle();
    expect(find.textContaining('The Life Hub '), findsOneWidget);
    expect(find.text(AboutCard.noServer), findsOneWidget);
    // Device-only: nobody to sign out.
    expect(find.widgetWithText(OutlinedButton, 'Sign out'), findsNothing);
  });
}
