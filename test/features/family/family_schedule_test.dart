import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/activity_editor.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';
import 'package:life_hub/features/family/family_calendar_view.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/activity_seasons.dart';
import 'package:life_hub/features/family/widgets/family_tasks.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  /// Saturday 5 December 2026, midday.
  final now = DateTime(2026, 12, 5, 12);

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 1000,
    String location = '/family',
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: location,
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<T> run<T>(WidgetTester tester, Future<T> Function(ProviderContainer c) body) async {
    final result = await tester.runAsync(() => body(container(tester)));
    await settle(tester);
    return result as T;
  }

  Future<String> addMember(WidgetTester tester, String name, {LocalDate? birthday}) => run(
    tester,
    (c) => c
        .read(familyRepositoryProvider)
        .add(
          FamilyMembersCompanion(
            name: Value(name),
            birthday: Value(birthday),
            showAge: Value(birthday != null),
          ),
        ),
  );

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder tab(String name) => find.descendant(of: find.byType(TabBar), matching: find.text(name));

  Future<List<EventRecord>> liveEvents(WidgetTester tester) async => (await tester.runAsync(
    () => (db.select(db.calendarEvents)..where((e) => e.deleted.equals(false))).get(),
  ))!;

  group('Family Calendar', () {
    Future<(String, String)> seed(WidgetTester tester) async {
      final corbin = await addMember(tester, 'Corbin', birthday: LocalDate(2016, 12, 10));
      final avery = await addMember(tester, 'Avery');
      await run(
        tester,
        (c) => c
            .read(activityRepositoryProvider)
            .add(
              ActivitiesCompanion(
                personId: Value(corbin),
                name: const Value('Basketball'),
                seasonStart: Value(LocalDate(2026, 12, 1)),
                seasonEnd: Value(LocalDate(2027, 2, 28)),
                schedule: const Value([
                  ScheduleSlot(id: 'slot1', kind: SlotKind.practice, days: [DateTime.wednesday]),
                ]),
              ),
            ),
      );
      await run(
        tester,
        (c) => c
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: const Value('Dentist'),
                startDate: Value(LocalDate(2026, 12, 8)),
                personId: Value(avery),
                eventType: const Value(EventType.appointment),
              ),
            ),
      );
      await run(
        tester,
        (c) => c
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: const Value('Board meeting'),
                startDate: Value(LocalDate(2026, 12, 9)),
              ),
            ),
      );
      return (corbin, avery);
    }

    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: opens from the Family page with its chips', (
        tester,
      ) async {
        await start(tester, width: width);
        await seed(tester);
        await tapIn(
          tester,
          find.descendant(
            of: find.byType(SegmentedButton<bool>),
            matching: find.text(FamilyPage.calendarLabel),
          ),
        );
        expect(currentPath(tester), FamilyPage.calendarPath);
        expect(find.byType(FamilyCalendarView), findsOneWidget);
        final chips = find.byType(FamilyFilterChips);
        for (final label in ['Corbin', 'Avery', FamilyEventKind.birthdays.label]) {
          expect(find.descendant(of: chips, matching: find.text(label)), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('agenda: family items only, filtered by person and type', (tester) async {
      await start(tester, location: '/family/calendar');
      final (corbin, _) = await seed(tester);
      await tapIn(
        tester,
        find.descendant(
          of: find.byType(SegmentedButton<CalendarView>),
          matching: find.text('Agenda'),
        ),
      );
      bool shows(String title) => find.text(title).evaluate().isNotEmpty;
      expect(shows('Basketball practice'), isTrue);
      expect(shows('Dentist'), isTrue);
      expect(shows('Corbin turns 10'), isTrue);
      expect(shows('Board meeting'), isFalse, reason: 'not for anyone in the family');

      final chips = find.byType(FamilyFilterChips);
      await tapIn(tester, find.descendant(of: chips, matching: find.text('Corbin')));
      expect(container(tester).read(familyCalendarFiltersProvider).people, {corbin});
      expect(shows('Basketball practice'), isTrue);
      expect(shows('Corbin turns 10'), isTrue);
      expect(shows('Dentist'), isFalse);

      await tapIn(
        tester,
        find.descendant(of: chips, matching: find.text(FamilyEventKind.birthdays.label)),
      );
      expect(shows('Corbin turns 10'), isTrue);
      expect(shows('Basketball practice'), isFalse);

      await tapIn(tester, find.descendant(of: chips, matching: find.text(FamilyFilterChips.all)));
      expect(shows('Dentist'), isTrue);

      // A birthday opens the profile.
      await tapIn(tester, find.text('Corbin turns 10').first);
      expect(currentPath(tester), FamilyPage.pathOf(corbin));
    });

    testWidgets('birthdays show on the Monthly page too', (tester) async {
      await start(tester, location: '/monthly');
      await addMember(tester, 'Corbin', birthday: LocalDate(2016, 12, 10));
      expect(find.text('Corbin turns 10'), findsWidgets);
    });
  });

  group('seasons', () {
    testWidgets('adding, renaming and deleting a season keeps one event per weekly time', (
      tester,
    ) async {
      await start(tester, height: 1400);
      final id = await addMember(tester, 'Corbin');
      await tapIn(tester, find.byType(FamilyCard));
      await tapIn(tester, tab('Activities'));
      expect(find.text(ActivitySeasonsCard.empty), findsOneWidget);

      await tapIn(tester, find.text(ActivitySeasonsCard.addLabel));
      expect(find.byType(ActivityEditor), findsOneWidget);
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(ActivityEditor.nameRequired), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Activity'), 'Baseball');
      await tapIn(tester, find.text(ActivityEditor.addTime));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(ActivityEditor.needsDay), findsOneWidget);
      await tapIn(tester, find.byTooltip('Tuesday'));
      await tapIn(tester, find.byTooltip('Thursday'));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.byType(ActivityEditor), findsNothing);

      var events = await liveEvents(tester);
      expect(events, hasLength(1));
      expect(
        (events.single.title, events.single.personId, events.single.eventType),
        ('Baseball practice', id, EventType.practice),
      );
      expect(events.single.recurrence, contains('BYDAY=TU,TH'));
      expect(find.byType(SeasonTile), findsOneWidget);
      expect(find.text(SeasonTile.current), findsOneWidget);

      await tapIn(tester, find.byType(SeasonTile));
      await tester.enterText(find.widgetWithText(TextField, 'Activity'), 'Softball');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      events = await liveEvents(tester);
      expect(events.map((e) => e.title), ['Softball practice'], reason: 'updated, not copied');

      await tapIn(tester, find.byType(SeasonTile));
      await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
      await tapIn(tester, find.widgetWithText(FilledButton, EditorFrame.deleteLabel));
      expect(await liveEvents(tester), isEmpty);
      expect(find.text(ActivitySeasonsCard.empty), findsOneWidget);
    });
  });

  group('family tasks', () {
    testWidgets('show on the profile with person, due date, status and reminder', (tester) async {
      await start(tester, height: 1400);
      final id = await addMember(tester, 'Corbin');
      await run(
        tester,
        (c) => c
            .read(taskRepositoryProvider)
            .add(
              TasksCompanion(
                title: const Value('Buy cleats'),
                personId: Value(id),
                dueDate: Value(LocalDate(2026, 12, 7)),
                dueTime: const Value('16:00'),
                reminderMinutes: const Value([60]),
              ),
            ),
      );
      await run(
        tester,
        (c) => c
            .read(taskRepositoryProvider)
            .add(TasksCompanion(title: const Value('Permission slip'), personId: Value(id))),
      );
      await tapIn(tester, find.byType(FamilyCard));
      await tapIn(tester, tab('Calendar'));

      final cleats = find.widgetWithText(FamilyTaskTile, 'Buy cleats');
      Finder inTile(Finder tile, Finder f) => find.descendant(of: tile, matching: f);
      expect(inTile(cleats, find.text('For Corbin')), findsOneWidget);
      expect(inTile(cleats, find.textContaining('Dec 7')), findsOneWidget);
      expect(inTile(cleats, find.text(taskStatusLabel(TaskStatus.notStarted))), findsOneWidget);
      expect(inTile(cleats, find.text('1 hour before')), findsOneWidget);
      final slip = find.widgetWithText(FamilyTaskTile, 'Permission slip');
      expect(inTile(slip, find.text('No due date')), findsOneWidget);
      // Dated first, undated last.
      expect(tester.getTopLeft(cleats).dy, lessThan(tester.getTopLeft(slip).dy));

      await tapIn(tester, inTile(cleats, find.byType(Checkbox)));
      expect(find.widgetWithText(FamilyTaskTile, 'Buy cleats'), findsNothing);
      expect(find.text('${FamilyTasksCard.showDone} (1)'), findsOneWidget);
      await tapIn(tester, find.text('${FamilyTasksCard.showDone} (1)'));
      expect(find.widgetWithText(FamilyTaskTile, 'Buy cleats'), findsOneWidget);
    });
  });

  testWidgets('the event editor saves a type', (tester) async {
    await start(tester, location: '/', height: 1400);
    showEventEditor(tester.element(find.byType(Navigator).first)).ignore();
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(EventEditor),
        matching: find.widgetWithText(TextField, 'Title'),
      ),
      'Big game',
    );
    await tapIn(tester, find.widgetWithText(DropdownButtonFormField<EventType?>, 'None'));
    await tapIn(tester, find.text('Game').last);
    await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
    final saved = await liveEvents(tester);
    expect((saved.single.title, saved.single.eventType), ('Big game', EventType.game));
  });
}
