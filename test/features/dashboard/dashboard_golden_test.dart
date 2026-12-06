@Tags(['golden'])
library;

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/dashboard/dashboard_page.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/dashboard/data/weather_service.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

/// Pixel snapshots of the whole Dashboard at each window size, with
/// nothing saved and with a typical week. Made on Windows; regenerate with:
///   flutter test --update-goldens --tags golden
void main() {
  // A Wednesday morning; the week (from Sunday) is Dec 6 to 12.
  final now = DateTime(2026, 12, 9, 9);
  final today = LocalDate(2026, 12, 9);
  final sunday = LocalDate(2026, 12, 6);

  final weather = WeatherService(
    MockClient(
      (_) async => http.Response(
        jsonEncode({
          'current': {'temperature_2m': 38.2, 'weather_code': 2, 'is_day': 1},
        }),
        200,
      ),
    ),
    clock: () => DateTime.utc(2026, 12, 9, 16, 5),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  /// A typical week: tasks, focus, events, groceries, priorities, links.
  /// One write per step: the app's live queries must catch up between
  /// writes, or the database lock is never released in a widget test.
  UserSettingsRepository settings(ProviderContainer c) => c.read(userSettingsRepositoryProvider);
  final seed = <Future<void> Function(ProviderContainer)>[
    (c) => settings(c).setDisplayName('Sam'),
    (c) => settings(c).setWeatherCity(const WeatherCity('Denver, Colorado', 39.74, -104.99)),
    (c) => settings(c).setDashboardLayout(
      const DashboardLayout(
        quickLinks: [
          QuickLink(id: 'link0000000001', label: 'Notes', icon: 'note', target: '/notes'),
          QuickLink(id: 'link0000000002', label: 'This week', icon: 'week', target: '/weekly'),
          QuickLink(id: 'link0000000003', label: 'Lists', icon: 'list', target: '/lists'),
        ],
      ),
    ),
    for (final (title, due, focus, done) in [
      ('Pay rent', today, null, false),
      ('Call the plumber', today, today, false),
      ('Plan the menu', null, today, true),
      ('Dentist', today.addDays(1), null, false),
      ('Library books', today.addDays(3), null, false),
    ])
      (c) => c
          .read(taskRepositoryProvider)
          .add(
            TasksCompanion(
              title: Value(title),
              dueDate: Value(due),
              focusDate: Value(focus),
              status: Value(done ? TaskStatus.completed : TaskStatus.notStarted),
            ),
          ),
    for (final (title, day, time) in [
      ('Yoga', sunday.addDays(1), '07:30'),
      ('Book club', today, '19:00'),
      ('Recital', today.addDays(3), null),
      ('Family dinner', LocalDate(2026, 12, 19), null),
    ])
      (c) => c
          .read(eventRepositoryProvider)
          .add(
            CalendarEventsCompanion(
              title: Value(title),
              startDate: Value(day),
              startTime: Value(time),
              allDay: Value(time == null),
            ),
          ),
    (c) => c.read(listRepositoryProvider).activeGroceryList(),
    for (final item in ['Milk', 'Eggs', 'Apples', 'Coffee'])
      (c) => c.read(listRepositoryProvider).quickAdd(c.read(dashboardGroceryListIdProvider), item),
    (c) => c
        .read(weeklyPlanRepositoryProvider)
        .setPriority(sunday, 0, const WeeklyPriority('Finish the report')),
    (c) => c
        .read(weeklyPlanRepositoryProvider)
        .setPriority(sunday, 1, const WeeklyPriority('Walk three times', done: true)),
    (c) => c
        .read(weeklyPlanRepositoryProvider)
        .setPriority(sunday, 2, const WeeklyPriority('Call Grandma')),
    (c) => c.read(weeklyPlanRepositoryProvider).setFocus(sunday, 'Slow down and enjoy it.'),
  ];

  for (final (size, width, height) in [
    ('compact', TestWidths.compact, 3000.0),
    ('medium', TestWidths.medium, 2200.0),
    ('expanded', TestWidths.expanded, 1300.0),
  ]) {
    for (final filled in [false, true]) {
      final data = filled ? 'fixture' : 'empty';
      testWidgets('$size, $data', (tester) async {
        final db = memoryDatabase();
        addTearDown(db.close);
        await pumpApp(
          tester,
          width: width,
          height: height,
          database: db,
          overrides: [
            clockProvider.overrideWithValue(() => now),
            weatherServiceProvider.overrideWithValue(weather),
          ],
        );
        await settle(tester);
        if (filled) {
          final c = ProviderScope.containerOf(tester.element(find.byType(DashboardPage)));
          for (final step in seed) {
            await tester.runAsync(() => step(c));
            await settle(tester);
          }
        }
        // Let the artwork decode.
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            final image = element.widget as Image;
            await precacheImage(image.image, element);
          }
        });
        await settle(tester);
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(DashboardPage),
          matchesGoldenFile('goldens/dashboard_${size}_$data.png'),
        );
      });
    }
  }
}
