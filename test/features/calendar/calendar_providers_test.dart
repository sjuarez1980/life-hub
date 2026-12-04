import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/tasks/task_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  late ProviderContainer container;
  final range = (from: LocalDate(2026, 12, 21), to: LocalDate(2026, 12, 27));

  setUp(() async {
    final auth = await deviceOnlyAuth();
    addTearDown(auth.dispose);
    container = ProviderContainer.test(
      overrides: [syncControllerProvider.overrideWithValue(testSyncController(auth))],
    );
  });

  /// The occurrences for [range] once everything they need has loaded.
  Future<List<Occurrence>> occurrences() async {
    final sub = container.listen(occurrencesProvider(range), (_, _) {});
    addTearDown(sub.close);
    for (var i = 0; i < 50; i++) {
      final value = container.read(occurrencesProvider(range));
      if (value.hasValue) return value.value!;
      await Future<void>.delayed(Duration.zero);
    }
    throw StateError('Occurrences never loaded');
  }

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('events, dated tasks and (when turned on) holidays, in the planner\'s zone', () async {
    await container
        .read(eventRepositoryProvider)
        .add(
          CalendarEventsCompanion(
            title: const Value('Carols'),
            startDate: Value(LocalDate(2026, 12, 24)),
            startTime: const Value('19:00'),
            endTime: const Value('20:00'),
          ),
        );
    await container
        .read(taskRepositoryProvider)
        .add(
          TasksCompanion(title: const Value('Wrap gifts'), dueDate: Value(LocalDate(2026, 12, 23))),
        );

    var list = await occurrences();
    expect(list.map((o) => o.title), ['Wrap gifts', 'Carols']);
    expect(list.last.start!.hour, 19);

    await container.read(userSettingsRepositoryProvider).setShowUsHolidays(true);
    await container.read(userSettingsRepositoryProvider).setTimeZone('America/New_York');
    await settle();
    list = await occurrences();
    expect(list.map((o) => o.title), ['Wrap gifts', 'Christmas Eve', 'Carols', 'Christmas Day']);
    // Written in Denver, shown in New York: two hours later.
    expect(list.firstWhere((o) => o.title == 'Carols').start!.hour, 21);
  });

  test('conflicts follow the events', () async {
    final repo = container.read(eventRepositoryProvider);
    for (final (title, time) in [('Party', '18:00'), ('Dinner', '18:30')]) {
      await repo.add(
        CalendarEventsCompanion(
          title: Value(title),
          startDate: Value(LocalDate(2026, 12, 26)),
          startTime: Value(time),
        ),
      );
    }
    await occurrences();
    await settle();
    final conflicts = container.read(conflictsProvider(range));
    expect(conflicts.map((c) => (c.day, c.first.title, c.second.title)), [
      (LocalDate(2026, 12, 26), 'Party', 'Dinner'),
    ]);
  });

  test('the settings provider starts with the defaults', () async {
    final sub = container.listen(plannerSettingsProvider, (_, _) {});
    addTearDown(sub.close);
    final settings = await container.read(plannerSettingsProvider.future);
    expect((settings.timeZone, settings.showUsHolidays), ('America/Denver', false));
  });
}
