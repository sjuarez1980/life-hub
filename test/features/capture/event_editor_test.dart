import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/data/event_repository.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 900,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(tester, width: width, height: height, database: db);
  }

  BuildContext appContext(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first);

  Future<String?> open(
    WidgetTester tester, {
    EventRecord? event,
    LocalDate? occurrenceDate,
  }) => showEventEditor(
    appContext(tester),
    event: event,
    occurrenceDate: occurrenceDate,
  );

  /// Runs [body] with the app's providers, outside the fake clock.
  Future<T> withProviders<T>(
    WidgetTester tester,
    Future<T> Function(ProviderContainer container) body,
  ) async => (await tester.runAsync(
    () => body(ProviderScope.containerOf(appContext(tester))),
  )) as T;

  Finder inEditor(Finder finder) =>
      find.descendant(of: find.byType(EventEditor), matching: finder);

  Finder field(String label) => inEditor(find.widgetWithText(TextField, label));

  Finder row(String label) => inEditor(find.widgetWithText(ListTile, label));

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tapIn(tester, find.widgetWithText(FilledButton, 'Save'));

  Future<void> pickDate(
    WidgetTester tester,
    String label,
    LocalDate date,
  ) async {
    await tapIn(tester, row(label));
    await tester.tap(find.byTooltip('Switch to input'));
    await tester.pumpAndSettle();
    final text =
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/${date.year}';
    await tester.enterText(find.byType(TextField).last, text);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  /// Picks a time; [pm] chooses the afternoon.
  Future<void> pickTime(
    WidgetTester tester,
    String label,
    int hour,
    int minute, {
    bool pm = false,
  }) async {
    await tapIn(tester, row(label));
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '$hour');
    await tester.enterText(fields.at(1), minute.toString().padLeft(2, '0'));
    await tester.tap(find.text(pm ? 'PM' : 'AM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  for (final (width, frame) in [
    (TestWidths.compact, BottomSheet),
    (TestWidths.medium, Dialog),
    (TestWidths.expanded, Dialog),
    (1920.0, Dialog),
  ]) {
    testWidgets(
      'at ${width}dp: opens as a ${frame == BottomSheet ? 'full-height sheet' : 'dialog'}; '
      'a title alone saves an all-day event today',
      (tester) async {
        await start(tester, width: width);
        final result = open(tester);
        await tester.pumpAndSettle();
        expect(find.text(EventEditor.newTitle), findsOneWidget);
        final frameFinder = find.ancestor(
          of: find.byType(EventEditor),
          matching: find.byType(frame),
        );
        expect(frameFinder, findsOneWidget);
        if (frame == BottomSheet) {
          expect(tester.getSize(frameFinder).height, greaterThan(800));
        } else {
          expect(
            tester.getSize(find.byType(EventEditor)).width,
            lessThanOrEqualTo(560),
          );
        }

        await tester.enterText(field('Title'), 'Book fair');
        await save(tester);
        expect(find.byType(EventEditor), findsNothing);
        final event = await db.select(db.calendarEvents).getSingle();
        expect(await result, event.id);
        expect(
          (
            event.title,
            event.startDate,
            event.endDate,
            event.allDay,
            event.startTime,
          ),
          ('Book fair', LocalDate.today(), null, true, null),
        );
        expect(event.recurrence, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('every field is saved', (tester) async {
    await start(tester, height: 1600);
    final taskId = await withProviders(
      tester,
      (c) => c
          .read(taskRepositoryProvider)
          .add(const TasksCompanion(title: Value('Pack bags'))),
    );
    final day = LocalDate.today().addDays(5);
    final result = open(tester);
    await tester.pumpAndSettle();

    await tester.enterText(field('Title'), 'Conference');
    await tapIn(tester, inEditor(find.text('All day')));
    await pickDate(tester, 'Starts', day);
    await pickTime(tester, 'Start time', 9, 0);
    await pickDate(tester, 'Ends', day.addDays(1));
    await pickTime(tester, 'End time', 5, 30, pm: true);

    await tapIn(tester, row('Time zone'));
    await tester.enterText(find.byType(TextField).last, 'London');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Europe/London'));
    await tester.pumpAndSettle();

    await tapIn(tester, row('Repeats'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Yearly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tapIn(tester, inEditor(find.widgetWithText(FilterChip, '1 day')));
    await tapIn(tester, inEditor(find.widgetWithText(FilterChip, '30 min')));
    await tapIn(tester, inEditor(find.widgetWithText(ChoiceChip, 'Work')));
    await tester.enterText(field('Location'), 'Hall B');

    await tapIn(
      tester,
      inEditor(find.byType(DropdownButtonFormField<String?>)),
    );
    await tester.tap(find.text('Pack bags').last);
    await tester.pumpAndSettle();

    await tester.enterText(field('Notes'), 'Badge at desk');
    await save(tester);

    final event = await db.select(db.calendarEvents).getSingle();
    expect(await result, event.id);
    final work = await (db.select(
      db.categories,
    )..where((c) => c.name.equals('Work'))).getSingle();
    expect(
      (
        event.title,
        event.startDate,
        event.endDate,
        event.allDay,
        event.startTime,
        event.endTime,
        event.timeZone,
        event.recurrence,
        event.category,
        event.location,
        event.linkedType,
        event.linkedId,
        event.notes,
      ),
      (
        'Conference',
        day,
        day.addDays(1),
        false,
        '09:00',
        '17:30',
        'Europe/London',
        'RRULE:FREQ=YEARLY',
        work.id,
        'Hall B',
        LinkedType.task,
        taskId,
        'Badge at desk',
      ),
    );
    expect(event.reminderMinutes, [30, 1440]);
  });

  testWidgets('moving the start keeps the length', (tester) async {
    await start(tester, height: 1400);
    final today = LocalDate.today();
    unawaited(open(tester));
    await tester.pumpAndSettle();
    await tester.enterText(field('Title'), 'Camp');
    await pickDate(tester, 'Ends', today.addDays(2));
    await pickDate(tester, 'Starts', today.addDays(10));
    await save(tester);
    final event = await db.select(db.calendarEvents).getSingle();
    expect(
      (event.startDate, event.endDate),
      (today.addDays(10), today.addDays(12)),
    );
  });

  group('validation', () {
    testWidgets('a title is required', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text(EventEditor.titleRequired), findsOneWidget);
      expect(await db.select(db.calendarEvents).get(), isEmpty);
    });

    testWidgets('a timed event needs a start time', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Dentist');
      await tapIn(tester, inEditor(find.text('All day')));
      await save(tester);
      expect(find.text(EventEditor.needsStartTime), findsOneWidget);
      expect(await db.select(db.calendarEvents).get(), isEmpty);
    });

    testWidgets('an event cannot end before it starts', (tester) async {
      await start(tester, height: 1400);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Dentist');
      await tapIn(tester, inEditor(find.text('All day')));
      await pickTime(tester, 'Start time', 10, 0);
      await pickTime(tester, 'End time', 9, 0);
      await save(tester);
      expect(find.text(EventEditor.endsBeforeStart), findsOneWidget);

      await pickDate(tester, 'Ends', LocalDate.today().addDays(-1));
      await save(tester);
      expect(find.text(EventEditor.endsBeforeStart), findsOneWidget);
      expect(await db.select(db.calendarEvents).get(), isEmpty);
    });
  });

  group('a repeating event', () {
    late EventRecord series;
    final today = LocalDate.today();

    Future<void> seed(WidgetTester tester) async {
      final id = await withProviders(
        tester,
        (c) => c
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: const Value('Choir'),
                startDate: Value(today),
                allDay: const Value(true),
                recurrence: const Value('RRULE:FREQ=WEEKLY'),
              ),
            ),
      );
      // Let the app's live queries catch up before reading outside them.
      await tester.pumpAndSettle();
      series = await withProviders(
        tester,
        (c) async => (await c.read(eventRepositoryProvider).find(id))!,
      );
    }

    testWidgets('a change to one occurrence asks and changes only that one', (
      tester,
    ) async {
      await start(tester);
      await seed(tester);
      final next = today.addDays(7);
      final result = open(tester, event: series, occurrenceDate: next);
      await tester.pumpAndSettle();
      expect(find.text(EventEditor.editTitle), findsOneWidget);
      expect(row('Starts'), findsOneWidget);
      await tester.enterText(field('Title'), 'Choir concert');
      await save(tester);
      expect(find.text('Change a repeating event'), findsOneWidget);
      await tester.tap(find.text(EditScope.thisOne.label));
      await tester.pumpAndSettle();

      expect(await result, series.id);
      final events = (await tester.runAsync(
        () => db.select(db.calendarEvents).get(),
      ))!;
      final original = events.singleWhere((e) => e.id == series.id);
      final changed = events.singleWhere((e) => e.id != series.id);
      expect(original.title, 'Choir');
      expect(
        (
          changed.title,
          changed.startDate,
          changed.seriesId,
          changed.originalDate,
        ),
        ('Choir concert', next, series.id, next),
      );
    });

    testWidgets('closing the scope question keeps the editor open', (
      tester,
    ) async {
      await start(tester);
      await seed(tester);
      unawaited(open(tester, event: series, occurrenceDate: today));
      await tester.pumpAndSettle();
      await tester.enterText(field('Title'), 'Choir practice');
      await save(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(EventEditor), findsOneWidget);
      expect((await db.select(db.calendarEvents).getSingle()).title, 'Choir');
    });

    testWidgets('deleting one occurrence asks and removes only that day', (
      tester,
    ) async {
      await start(tester);
      await seed(tester);
      final next = today.addDays(7);
      final result = open(tester, event: series, occurrenceDate: next);
      await tester.pumpAndSettle();
      await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
      expect(find.text('Delete a repeating event'), findsOneWidget);
      await tester.tap(find.text(EditScope.thisOne.label));
      await tester.pumpAndSettle();

      expect(find.byType(EventEditor), findsNothing);
      expect(await result, isNull);
      final row = (await tester.runAsync(
        () => db.select(db.calendarEvents).getSingle(),
      ))!;
      expect(row.deleted, isFalse);
      expect(row.exceptionDates, [next]);
    });

    testWidgets('saving with no change does not ask', (tester) async {
      await start(tester);
      await seed(tester);
      final result = open(tester, event: series, occurrenceDate: today);
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text('Change a repeating event'), findsNothing);
      expect(await result, series.id);
    });
  });

  group('delete', () {
    Future<EventRecord> seedOne(WidgetTester tester) async {
      final id = await withProviders(
        tester,
        (c) => c
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: const Value('Dentist'),
                startDate: Value(LocalDate.today().addDays(1)),
                allDay: const Value(true),
              ),
            ),
      );
      await tester.pumpAndSettle();
      return (await withProviders(
        tester,
        (c) async => (await c.read(eventRepositoryProvider).find(id))!,
      ));
    }

    testWidgets('a new event has no Delete button', (tester) async {
      await start(tester);
      unawaited(open(tester));
      await tester.pumpAndSettle();
      expect(find.byTooltip(EditorFrame.deleteLabel), findsNothing);
    });

    for (final width in [TestWidths.compact, TestWidths.expanded]) {
      testWidgets('asks, then deletes the event at ${width}dp', (tester) async {
        await start(tester, width: width);
        final event = await seedOne(tester);
        final result = open(tester, event: event);
        await tester.pumpAndSettle();

        await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
        expect(find.text(EventEditor.deleteTitle), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.byType(EventEditor), findsOneWidget);
        expect(
          (await db.select(db.calendarEvents).getSingle()).deleted,
          isFalse,
        );

        // Even with unsaved changes, Delete doesn't ask about discarding.
        await tester.enterText(field('Title'), 'Dentist (moved)');
        await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
        await tester.tap(
          find.widgetWithText(FilledButton, EditorFrame.deleteLabel),
        );
        await tester.pumpAndSettle();

        expect(find.text(EditorFrame.discardTitle), findsNothing);
        expect(find.byType(EventEditor), findsNothing);
        expect(await result, isNull);
        // Device-only mode removes it outright (signed in, it is marked
        // deleted and the deletion syncs; see the local writer tests).
        expect(await db.select(db.calendarEvents).get(), isEmpty);
      });
    }
  });

  testWidgets('closing after a change asks first', (tester) async {
    await start(tester, width: TestWidths.compact);
    final result = open(tester);
    await tester.pumpAndSettle();
    await tester.tap(inEditor(find.text('All day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text(EditorFrame.discardTitle), findsOneWidget);
    await tester.tap(find.text(EditorFrame.discard));
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(await db.select(db.calendarEvents).get(), isEmpty);
  });
}
