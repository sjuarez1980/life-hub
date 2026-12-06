import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/dashboard/customize_dashboard.dart';
import 'package:life_hub/features/dashboard/dashboard_cards.dart';
import 'package:life_hub/features/family/domain/family_calendar.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/family_hub_card.dart';
import 'package:life_hub/features/family/widgets/family_hub_settings.dart';
import 'package:life_hub/features/family/widgets/family_overview.dart';
import 'package:life_hub/features/family/widgets/family_tools.dart';
import 'package:life_hub/features/lists/data/list_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  /// Saturday 5 December 2026, midday.
  final now = DateTime(2026, 12, 5, 12);
  final today = LocalDate(2026, 12, 5);

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 2600,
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

  Future<T> act<T>(WidgetTester tester, Future<T> Function(ProviderContainer c) change) async {
    final result = await tester.runAsync(() => change(container(tester)));
    await settle(tester);
    return result as T;
  }

  Future<String> addMember(
    WidgetTester tester,
    String name, {
    FamilyMembersCompanion extra = const FamilyMembersCompanion(),
  }) => act(tester, (c) => c.read(familyRepositoryProvider).add(extra.copyWith(name: Value(name))));

  Future<String> addEvent(
    WidgetTester tester,
    String title,
    LocalDate day, {
    String? personId,
    EventType? type,
  }) => act(
    tester,
    (c) => c
        .read(eventRepositoryProvider)
        .add(
          CalendarEventsCompanion(
            title: Value(title),
            startDate: Value(day),
            allDay: const Value(true),
            personId: Value(personId),
            eventType: Value(type),
          ),
        ),
  );

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<FamilyMemberRecord> stored(WidgetTester tester, String id) async => (await tester.runAsync(
    () => (db.select(db.familyMembers)..where((m) => m.id.equals(id))).getSingle(),
  ))!;

  Finder inCard<T extends Widget>(Finder f) => find.descendant(of: find.byType(T), matching: f);

  group('Family page header', () {
    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: this week, birthdays and important dates', (
        tester,
      ) async {
        await start(tester, width: width);
        final corbin = await addMember(
          tester,
          'Corbin',
          extra: FamilyMembersCompanion(
            birthday: Value(LocalDate(2016, 12, 20)),
            showAge: const Value(true),
          ),
        );
        await addEvent(tester, 'Baseball game', today, personId: corbin);
        await addEvent(tester, 'Board meeting', today);
        await addEvent(tester, 'No school', today.addDays(10), type: EventType.school);
        await addEvent(tester, 'Spring break', today.addDays(120), type: EventType.school);

        expect(inCard<FamilyWeekCard>(find.text('Baseball game')), findsOneWidget);
        expect(inCard<FamilyWeekCard>(find.text('Board meeting')), findsNothing);
        expect(inCard<UpcomingBirthdaysCard>(find.text('Corbin turns 10')), findsOneWidget);
        expect(inCard<UpcomingBirthdaysCard>(find.textContaining('In 15 days')), findsOneWidget);
        expect(inCard<ImportantDatesCard>(find.text('No school')), findsOneWidget);
        expect(inCard<ImportantDatesCard>(find.text('Spring break')), findsNothing);
        expect(find.byType(FamilyToolsCard), findsOneWidget);
        expect(find.byType(SchoolInfoCard), findsOneWidget);
        expect(find.byType(FamilyCard), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('empty cards say so; Open week opens the Family Calendar week', (tester) async {
      await start(tester);
      await addMember(tester, 'Corbin');
      expect(find.text(FamilyWeekCard.empty), findsOneWidget);
      expect(find.text(UpcomingBirthdaysCard.empty), findsOneWidget);
      expect(find.text(ImportantDatesCard.empty), findsOneWidget);
      expect(find.text(SchoolInfoCard.empty), findsOneWidget);

      await tapIn(tester, find.text(FamilyWeekCard.openLabel));
      expect(currentPath(tester), FamilyPage.calendarPath);
      final view = container(tester).read(familyCalendarViewProvider);
      expect((view.view, view.selected), (CalendarView.week, today));
    });

    testWidgets('a birthday opens the profile', (tester) async {
      await start(tester);
      final id = await addMember(
        tester,
        'Avery',
        extra: FamilyMembersCompanion(birthday: Value(LocalDate(2019, 12, 6))),
      );
      await tapIn(tester, inCard<UpcomingBirthdaysCard>(find.text("Avery's birthday")));
      expect(currentPath(tester), FamilyPage.pathOf(id));
    });
  });

  group('tools', () {
    testWidgets('gift and outing ideas open their list, made once', (tester) async {
      await start(tester);
      await addMember(tester, 'Corbin');
      await tapIn(tester, find.text(FamilyToolsCard.giftsLabel));
      final gifts = ListRepository.familyListId(
        container(tester).read(localWriterProvider).ownerId,
        ListType.giftIdeas,
      );
      expect(currentPath(tester), '/lists/$gifts');

      routerOf(tester).go('/family');
      await settle(tester);
      await tapIn(tester, find.text(FamilyToolsCard.outingsLabel));
      expect(currentPath(tester), startsWith('/lists/'));
      final lists = await tester.runAsync(() => db.select(db.plannerLists).get());
      expect([
        for (final l in lists!)
          if (ListRepository.familyLists.containsKey(l.listType)) l.listType,
      ], unorderedEquals([ListType.giftIdeas, ListType.outingIdeas]));
    });

    testWidgets('packing lists show as chips; New packing list makes one', (tester) async {
      await start(tester);
      await addMember(tester, 'Corbin');
      final beach = await act(
        tester,
        (c) => c.read(listRepositoryProvider).addList('Beach trip', type: ListType.packing),
      );
      await act(tester, (c) => c.read(listRepositoryProvider).addList('Errands'));
      expect(inCard<FamilyToolsCard>(find.text('Beach trip')), findsOneWidget);
      expect(inCard<FamilyToolsCard>(find.text('Errands')), findsNothing);

      await tapIn(tester, find.text(FamilyToolsCard.newPacking));
      await tester.enterText(find.byType(TextField).last, 'Baseball bag');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Create'));
      final made = await tester.runAsync(
        () => (db.select(db.plannerLists)..where((l) => l.name.equals('Baseball bag'))).getSingle(),
      );
      expect(made!.listType, ListType.packing);
      expect(currentPath(tester), '/lists/${made.id}');
      expect(beach, isNot(made.id));
    });

    testWidgets('school information: add, edit and clear', (tester) async {
      await start(tester);
      final id = await addMember(tester, 'Corbin');
      await tapIn(tester, inCard<SchoolInfoCard>(find.text(SchoolInfoCard.addLabel)));
      await tester.enterText(find.widgetWithText(TextField, SchoolEditor.gradeLabel), '4th grade');
      await tester.enterText(
        find.widgetWithText(TextField, SchoolEditor.teacherLabel),
        'Ms. Rivera',
      );
      await tester.enterText(
        find.widgetWithText(TextField, SchoolEditor.hoursLabel),
        '8:15 – 3:05',
      );
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));

      var member = await stored(tester, id);
      expect(member.grade, '4th grade');
      expect(member.schoolInfo, const SchoolInfo(teacher: 'Ms. Rivera', hours: '8:15 – 3:05'));
      expect(inCard<SchoolInfoCard>(find.text('Teacher: Ms. Rivera')), findsOneWidget);
      // Everyone has school details now, so there is no one left to add.
      expect(inCard<SchoolInfoCard>(find.text(SchoolInfoCard.addLabel)), findsNothing);

      await tapIn(tester, find.byType(SchoolTile));
      for (final label in [
        SchoolEditor.gradeLabel,
        SchoolEditor.teacherLabel,
        SchoolEditor.hoursLabel,
      ]) {
        await tester.enterText(find.widgetWithText(TextField, label), '');
      }
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      member = await stored(tester, id);
      expect((member.grade, member.schoolInfo), (null, null));
      expect(find.text(SchoolInfoCard.empty), findsOneWidget);
    });
  });

  group('Dashboard', () {
    testWidgets('Family Activities counts the next 7 days and opens the Family Calendar', (
      tester,
    ) async {
      await start(tester, location: '/');
      final corbin = await addMember(
        tester,
        'Corbin',
        extra: FamilyMembersCompanion(birthday: Value(LocalDate(2016, 12, 8))),
      );
      await addEvent(tester, 'Baseball game', today, personId: corbin);
      await addEvent(tester, 'Recital', today.addDays(6), personId: corbin);
      await addEvent(tester, 'Tournament', today.addDays(7), personId: corbin);
      await addEvent(tester, 'Board meeting', today);
      // Game, recital and the birthday on the 8th.
      expect(find.bySemanticsLabel('3 ${SummaryCards.familyActivities}'), findsOneWidget);

      await tapIn(tester, find.text(SummaryCards.familyActivities));
      expect(currentPath(tester), FamilyPage.calendarPath);
      expect(container(tester).read(familyCalendarViewProvider).view, CalendarView.agenda);
    });

    testWidgets('View Family Calendar and the chevron rows', (tester) async {
      await start(tester, location: '/');
      final id = await addMember(tester, 'Corbin');
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
      await tapIn(tester, find.text(FamilyHubCard.calendarLabel));
      expect(currentPath(tester), FamilyPage.calendarPath);
      routerOf(tester).go('/');
      await settle(tester);
      await tapIn(tester, find.widgetWithText(FamilyHubRow, 'Corbin'));
      expect(currentPath(tester), FamilyPage.pathOf(id));
    });
  });

  group('field controls', () {
    Finder inDialog(Finder f) =>
        find.descendant(of: find.byType(CustomizeDashboardDialog), matching: f);

    testWidgets('Customize chooses who shows and which details', (tester) async {
      await start(tester, location: '/');
      final corbin = await addMember(
        tester,
        'Corbin',
        extra: const FamilyMembersCompanion(grade: Value('4th Grade'), activities: Value(['BJJ'])),
      );
      await addMember(tester, 'Avery');
      expect(find.byType(FamilyHubRow), findsNWidgets(2));

      await tapIn(tester, find.byTooltip(CustomizeButton.tooltip));
      expect(inDialog(find.byType(FamilyHubSettings)), findsOneWidget);
      // The defaults: photo and activities on, contacts and notes never offered.
      FilterChip chip(String label) =>
          tester.widget<FilterChip>(inDialog(find.widgetWithText(FilterChip, label)).first);
      expect(chip(DashboardField.photo.label).selected, isTrue);
      expect(chip(DashboardField.grade.label).selected, isFalse);
      expect(inDialog(find.widgetWithText(FilterChip, 'Notes')), findsNothing);

      await tapIn(
        tester,
        inDialog(find.widgetWithText(FilterChip, DashboardField.grade.label)).first,
      );
      expect((await stored(tester, corbin)).dashboardFields, {
        DashboardField.photo,
        DashboardField.grade,
        DashboardField.activities,
      });

      await tapIn(tester, inDialog(find.widgetWithText(SwitchListTile, 'Avery')));
      final settings = await tester.runAsync(
        () => container(tester).read(userSettingsRepositoryProvider).read(),
      );
      expect(settings!.dashboardLayout.hiddenMembers, hasLength(1));
      // Avery's details are hidden with her row; Corbin's stay.
      expect(inDialog(find.byType(DashboardFieldChips)), findsOneWidget);

      await tapIn(tester, find.widgetWithText(FilledButton, 'Done'));
      expect(find.byType(FamilyHubRow), findsOneWidget);
      expect(find.widgetWithText(FamilyHubRow, '4th Grade'), findsOneWidget);
      expect(find.widgetWithText(FamilyHubRow, 'BJJ'), findsOneWidget);
    });

    testWidgets('with everyone hidden the card says how to bring them back', (tester) async {
      await start(tester, location: '/');
      final id = await addMember(tester, 'Corbin');
      await act(
        tester,
        (c) => c
            .read(userSettingsRepositoryProvider)
            .updateDashboardLayout((l) => l.withMemberShown(id, false)),
      );
      expect(find.text(FamilyHubCard.everyoneHidden), findsOneWidget);
      expect(find.byType(FamilyHubRow), findsNothing);
    });

    testWidgets('the profile switch hides them from the card too', (tester) async {
      await start(tester, location: '/');
      final id = await addMember(tester, 'Corbin');
      routerOf(tester).go(FamilyPage.pathOf(id));
      await settle(tester);
      const label = 'Show Corbin on the Family Hub card';
      expect(
        tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, label)).value,
        isTrue,
      );
      await tapIn(tester, find.widgetWithText(SwitchListTile, label));
      expect(
        tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, label)).value,
        isFalse,
      );
      // The detail switches go with it.
      expect(find.widgetWithText(SwitchListTile, DashboardField.photo.label), findsNothing);
      routerOf(tester).go('/');
      await settle(tester);
      expect(find.byType(FamilyHubRow), findsNothing);
    });
  });
}
