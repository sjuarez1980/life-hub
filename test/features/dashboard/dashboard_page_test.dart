import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:life_hub/app/layout/breakpoints.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/app/widgets/stat_card.dart';
import 'package:life_hub/core/auth/auth_controller.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/calendar/monthly/calendar_layout.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';
import 'package:life_hub/features/calendar/monthly/day_agenda.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/daily/daily_providers.dart';
import 'package:life_hub/features/dashboard/customize_dashboard.dart';
import 'package:life_hub/features/dashboard/dashboard_cards.dart';
import 'package:life_hub/features/dashboard/dashboard_header.dart';
import 'package:life_hub/features/dashboard/dashboard_page.dart';
import 'package:life_hub/features/dashboard/dashboard_providers.dart';
import 'package:life_hub/features/dashboard/data/weather_service.dart';
import 'package:life_hub/features/dashboard/quick_links_card.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:life_hub/features/weekly/weekly_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_pocketbase.dart';
import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;
  // A Wednesday morning. The week (from Sunday) is Dec 6 to 12.
  final now = DateTime(2026, 12, 9, 9);
  final today = LocalDate(2026, 12, 9);
  final sunday = LocalDate(2026, 12, 6);
  const denver = WeatherCity('Denver, Colorado, United States', 39.74, -104.99);

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  /// Runs one change through the app's providers, then lets the app catch up.
  Future<T> act<T>(
    WidgetTester tester,
    Future<T> Function(ProviderContainer c) change,
  ) async {
    final result = await tester.runAsync(() => change(container(tester)));
    await settle(tester);
    return result as T;
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 1600,
    List<Override> overrides = const [],
    AuthController? auth,
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      auth: auth,
      overrides: [clockProvider.overrideWithValue(() => now), ...overrides],
    );
    await settle(tester);
  }

  UserSettingsRepository settings(ProviderContainer c) =>
      c.read(userSettingsRepositoryProvider);

  Future<String> addTask(
    WidgetTester tester,
    String title, {
    LocalDate? due,
    LocalDate? focus,
    TaskStatus status = TaskStatus.notStarted,
  }) => act(
    tester,
    (c) => c
        .read(taskRepositoryProvider)
        .add(
          TasksCompanion(
            title: Value(title),
            dueDate: Value(due),
            focusDate: Value(focus),
            status: Value(status),
          ),
        ),
  );

  Future<String> addEvent(WidgetTester tester, String title, LocalDate day) =>
      act(
        tester,
        (c) => c
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: Value(title),
                startDate: Value(day),
                allDay: const Value(true),
              ),
            ),
      );

  Finder inCard<T>(Finder matching) =>
      find.descendant(of: find.byType(T), matching: matching);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  /// The number shown on the summary card labelled [label].
  String summary(WidgetTester tester, String label) =>
      tester.widget<StatCard>(find.widgetWithText(StatCard, label)).value;

  group('header', () {
    testWidgets('greets by time of day, with the name once one is saved', (
      tester,
    ) async {
      await start(tester);
      expect(find.text('Good morning!'), findsOneWidget);
      expect(find.text(DashboardTagline.text), findsOneWidget);
      expect(find.byType(MountainArtwork), findsOneWidget);
      await act(tester, (c) => settings(c).setDisplayName('Sam'));
      expect(find.text('Good morning, Sam!'), findsOneWidget);
    });

    testWidgets(
      'signed in, it greets by the first name on the account until one is saved',
      (tester) async {
        registerPocketBaseFallbacks();
        final server = FakeServer();
        final auth = fakeAuth(server: server);
        await auth.init();
        server.acceptSignIn(testUser(name: 'Steve Juarez'));
        await auth.signIn(
          serverUrl: testServer,
          email: 'alex@example.com',
          password: 'pw-123456',
        );
        await start(tester, auth: auth);
        expect(find.text('Good morning, Steve!'), findsOneWidget);
        await act(tester, (c) => settings(c).setDisplayName('Stevie'));
        expect(find.text('Good morning, Stevie!'), findsOneWidget);
      },
    );

    testWidgets('the date picker moves the whole Dashboard; Today comes back', (
      tester,
    ) async {
      await start(tester);
      await addTask(tester, 'Pay rent', due: LocalDate(2026, 12, 15));
      expect(summary(tester, SummaryCards.tasksToday), '0');
      expect(find.text(DashboardDateButton.todayLabel), findsNothing);

      await tap(
        tester,
        inCard<DashboardDateButton>(find.byType(OutlinedButton)),
      );
      await tester.tap(inCard<DatePickerDialog>(find.text('15')));
      await tester.tap(find.text('OK'));
      await settle(tester);

      expect(
        container(tester).read(dashboardDateProvider),
        LocalDate(2026, 12, 15),
      );
      expect(summary(tester, SummaryCards.tasksDue), '1');
      await tap(tester, find.text(DashboardDateButton.todayLabel));
      expect(container(tester).read(dashboardDateProvider), today);
      expect(summary(tester, SummaryCards.tasksToday), '0');
    });

    testWidgets(
      'privacy mode blurs the numbers and hides them from screen readers',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await start(tester);
        await addTask(tester, 'Pay rent', due: today);
        expect(inCard<SummaryCards>(find.byType(ImageFiltered)), findsNothing);
        expect(find.bySemanticsLabel('1 Tasks Today'), findsOneWidget);

        await tap(tester, find.byTooltip(PrivacyToggle.hideTooltip));
        expect(
          inCard<SummaryCards>(find.byType(ImageFiltered)),
          findsNWidgets(3),
        );
        expect(find.bySemanticsLabel('Hidden Tasks Today'), findsOneWidget);
        expect(find.bySemanticsLabel('1 Tasks Today'), findsNothing);
        expect(
          (await tester.runAsync(() => settings(container(tester)).read()))!
              .privacyMode,
          isTrue,
        );

        await tap(tester, find.byTooltip(PrivacyToggle.showTooltip));
        expect(inCard<SummaryCards>(find.byType(ImageFiltered)), findsNothing);
        semantics.dispose();
      },
    );
  });

  group('weather', () {
    // Whether the fake weather server answers.
    var online = true;
    setUp(() => online = true);

    http.Response sunny() => http.Response(
      jsonEncode({
        'current': {'temperature_2m': 41.6, 'weather_code': 0, 'is_day': 1},
      }),
      200,
    );

    Override fakeWeather() => weatherServiceProvider.overrideWithValue(
      WeatherService(
        MockClient((_) async => online ? sunny() : http.Response('down', 503)),
        clock: () => DateTime.utc(2026, 12, 9, 16, 5),
      ),
    );

    testWidgets('hidden until a city is chosen, then temperature and sky', (
      tester,
    ) async {
      await start(tester, overrides: [fakeWeather()]);
      expect(find.textContaining('°F'), findsNothing);
      expect(find.text('Weather…'), findsNothing);

      await act(tester, (c) => settings(c).setWeatherCity(denver));
      expect(find.text('42°F'), findsOneWidget);
      expect(find.text('Sunny'), findsOneWidget);
      expect(find.textContaining('Updated '), findsOneWidget);
    });

    testWidgets('a failed fetch says so and can be tried again', (
      tester,
    ) async {
      await start(tester, overrides: [fakeWeather()]);
      online = false;
      await act(tester, (c) => settings(c).setWeatherCity(denver));
      expect(find.text(WeatherCard.unavailable), findsOneWidget);
      online = true;

      await tap(tester, find.byTooltip('Try again'));
      expect(find.text('42°F'), findsOneWidget);
    });
  });

  group('summary cards', () {
    testWidgets('Tasks Today counts open tasks due today and opens the day', (
      tester,
    ) async {
      await start(tester);
      await addTask(tester, 'Pay rent', due: today);
      await addTask(
        tester,
        'Done already',
        due: today,
        status: TaskStatus.completed,
      );
      await addTask(tester, 'Tomorrow', due: today.addDays(1));
      expect(summary(tester, SummaryCards.tasksToday), '1');

      await tap(tester, find.widgetWithText(StatCard, SummaryCards.tasksToday));
      expect(currentPath(tester), '/daily');
      expect(container(tester).read(shownDayProvider), today);
    });

    testWidgets(
      'Upcoming Events counts the next seven days and opens their agenda',
      (tester) async {
        await start(tester);
        await addEvent(tester, 'Lunch', today.addDays(1));
        await addEvent(tester, 'Party', today.addDays(6));
        await addEvent(tester, 'Too far', today.addDays(7));
        expect(summary(tester, SummaryCards.upcomingEvents), '2');

        await tap(
          tester,
          find.widgetWithText(StatCard, SummaryCards.upcomingEvents),
        );
        expect(currentPath(tester), '/monthly');
        final view = container(tester).read(calendarViewProvider);
        expect((view.view, view.selected), (CalendarView.agenda, today));
      },
    );
  });

  group('cards', () {
    testWidgets('with nothing saved every card has a friendly empty state', (
      tester,
    ) async {
      await start(tester);
      for (final message in [
        CalendarCard.emptyMonth,
        FocusCard.empty,
        ThisWeekCard.empty,
        GroceryCard.empty,
        PrioritiesCard.empty,
        QuickLinksCard.empty,
      ]) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      expect(summary(tester, SummaryCards.tasksToday), '0');
      expect(summary(tester, SummaryCards.upcomingEvents), '0');
      expect(find.text(PlannerSettings.defaultQuote), findsOneWidget);
    });

    testWidgets('Calendar: a day opens its agenda; arrows and View month', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await start(tester);
      await addEvent(tester, 'Recital', LocalDate(2026, 12, 15));
      expect(find.text(CalendarCard.emptyMonth), findsNothing);
      expect(inCard<CalendarCard>(find.text('December 2026')), findsOneWidget);

      await tap(
        tester,
        find.bySemanticsLabel(
          RegExp('^${CalendarLayout.dayTitle(LocalDate(2026, 12, 15))}'),
        ),
      );
      expect(find.byType(DayAgenda), findsOneWidget);
      expect(inCard<DayAgenda>(find.text('Recital')), findsOneWidget);
      Navigator.of(tester.element(find.byType(DayAgenda))).pop();
      await settle(tester);
      expect(find.byType(DayAgenda), findsNothing);

      await tap(tester, find.byTooltip('Next month'));
      expect(inCard<CalendarCard>(find.text('January 2027')), findsOneWidget);
      await tap(tester, find.byTooltip('Previous month'));
      expect(inCard<CalendarCard>(find.text('December 2026')), findsOneWidget);

      await tap(tester, inCard<CalendarCard>(find.text('View month')));
      expect(currentPath(tester), '/monthly');
      expect(
        container(tester).read(calendarViewProvider).view,
        CalendarView.month,
      );
      semantics.dispose();
    });

    testWidgets("Today's Focus: add, tick off, then all done; Open day", (
      tester,
    ) async {
      await start(tester);
      await tester.enterText(
        inCard<FocusCard>(find.byType(TextField)),
        'Call Mom',
      );
      await tap(tester, inCard<FocusCard>(find.byTooltip(FocusCard.addHint)));

      final saved = (await tester.runAsync(
        () => db.select(db.tasks).getSingle(),
      ))!;
      expect((saved.title, saved.focusDate), ('Call Mom', today));
      expect(inCard<FocusCard>(find.text('Call Mom')), findsOneWidget);
      expect(
        find.textContaining(FocusCard.message(0, 1), findRichText: true),
        findsOneWidget,
      );

      await tap(tester, inCard<FocusCard>(find.byType(Checkbox)));
      expect(
        find.textContaining(FocusCard.message(1, 1), findRichText: true),
        findsOneWidget,
      );
      expect(FocusCard.message(1, 1), startsWith(FocusCard.allDone));

      await tap(tester, inCard<FocusCard>(find.text('Open day')));
      expect(currentPath(tester), '/daily');
    });

    test('the focus message cheers progress along', () {
      expect(FocusCard.message(0, 0), '');
      expect(FocusCard.message(0, 3), "You've got this!");
      expect(FocusCard.message(2, 3), "You're doing amazing! 2 of 3 done");
      expect(FocusCard.message(3, 3), 'All done! You finished all 3.');
    });

    testWidgets('This Week: a row per day; tapping one opens that week', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, inCard<ThisWeekCard>(find.text('Plan your week')));
      expect(currentPath(tester), '/weekly');
      routerOf(tester).go('/');
      await settle(tester);

      await addTask(tester, 'Dentist', due: LocalDate(2026, 12, 10));
      await addEvent(tester, 'Recital', LocalDate(2026, 12, 12));
      expect(
        inCard<ThisWeekCard>(find.text(ThisWeekCard.free)),
        findsNWidgets(5),
      );
      expect(inCard<ThisWeekCard>(find.text('Dentist')), findsOneWidget);

      await tap(tester, inCard<ThisWeekCard>(find.text('Recital')));
      expect(currentPath(tester), '/weekly');
      expect(
        container(tester).read(shownWeekProvider),
        LocalDate(2026, 12, 12),
      );
    });

    test('short day names follow the date order', () {
      expect(shortDay(LocalDate(2026, 12, 7), DateOrder.mdy), 'Mon 12/7');
      expect(shortDay(LocalDate(2026, 12, 7), DateOrder.dmy), 'Mon 7/12');
      expect(shortDay(LocalDate(2026, 12, 7), DateOrder.ymd), 'Mon 12-07');
    });

    testWidgets('Grocery List: add an item, check it off, View list', (
      tester,
    ) async {
      await start(tester);
      await tester.enterText(
        inCard<GroceryCard>(find.byType(TextField)),
        'Milk',
      );
      await tap(
        tester,
        inCard<GroceryCard>(find.byTooltip(GroceryCard.addHint)),
      );
      expect(inCard<GroceryCard>(find.text('Milk')), findsOneWidget);
      expect(find.text(GroceryCard.empty), findsNothing);

      await tap(tester, inCard<GroceryCard>(find.byType(Checkbox)));
      final item = (await tester.runAsync(
        () => db.select(db.listItems).getSingle(),
      ))!;
      expect((item.name, item.checked), ('Milk', true));
      expect(find.text(GroceryCard.empty), findsOneWidget);

      await tap(tester, inCard<GroceryCard>(find.text('View list')));
      expect(currentPath(tester), '/lists/${item.listId}');
    });

    testWidgets(
      'Top Priorities: the week\'s three, ticked off here; View week',
      (tester) async {
        await start(tester);
        await act(
          tester,
          (c) => c
              .read(weeklyPlanRepositoryProvider)
              .setPriority(sunday, 0, const WeeklyPriority('Finish report')),
        );
        await act(
          tester,
          (c) => c
              .read(weeklyPlanRepositoryProvider)
              .setFocus(sunday, 'Rest well'),
        );
        expect(
          inCard<PrioritiesCard>(find.text('Finish report')),
          findsOneWidget,
        );
        expect(inCard<PrioritiesCard>(find.text('Rest well')), findsOneWidget);
        expect(inCard<PrioritiesCard>(find.text('1')), findsOneWidget);

        await tap(tester, inCard<PrioritiesCard>(find.byType(Checkbox)));
        final plan = (await tester.runAsync(
          () => db.select(db.weeklyPlans).getSingle(),
        ))!;
        expect(plan.topPriorities.first.done, isTrue);

        await tap(tester, inCard<PrioritiesCard>(find.text('View week')));
        expect(currentPath(tester), '/weekly');
        expect(container(tester).read(shownWeekProvider), sunday);
      },
    );
  });

  group('quick links', () {
    const notes = QuickLink(
      id: 'link0000000001',
      label: 'Notes',
      icon: 'note',
      target: '/notes',
    );
    const lists = QuickLink(
      id: 'link0000000002',
      label: 'Lists',
      icon: 'list',
      target: '/lists',
    );

    Future<List<QuickLink>> saved(WidgetTester tester) async =>
        (await tester.runAsync(() => settings(container(tester)).read()))!
            .dashboardLayout
            .quickLinks;

    testWidgets('add one from the empty card, with an icon, then open it', (
      tester,
    ) async {
      await start(tester);
      await tap(
        tester,
        inCard<QuickLinksCard>(find.text(QuickLinksCard.addLabel)),
      );
      await tap(tester, find.byType(DropdownButtonFormField<String>));
      await tap(tester, find.text('Notes').last);
      // The name follows the destination.
      expect(find.widgetWithText(TextField, 'Notes'), findsOneWidget);
      await tap(tester, find.byTooltip('Icon: book'));
      await tap(tester, find.text('Save'));

      final links = await saved(tester);
      expect(links.single.label, 'Notes');
      expect((links.single.icon, links.single.target), ('book', '/notes'));
      await tap(tester, inCard<QuickLinksCard>(find.text('Notes')));
      expect(currentPath(tester), '/notes');
    });

    testWidgets('lists can be destinations', (tester) async {
      await start(tester);
      final id = await act(
        tester,
        (c) => c.read(listRepositoryProvider).activeGroceryList(),
      );
      await tap(
        tester,
        inCard<QuickLinksCard>(find.text(QuickLinksCard.addLabel)),
      );
      await tap(tester, find.byType(DropdownButtonFormField<String>));
      await tap(tester, find.textContaining('List: ').last);
      await tap(tester, find.text('Save'));
      expect((await saved(tester)).single.target, '/lists/$id');
    });

    testWidgets('Edit: rename, reorder and remove', (tester) async {
      await start(tester);
      await act(
        tester,
        (c) => settings(
          c,
        ).setDashboardLayout(const DashboardLayout(quickLinks: [notes, lists])),
      );
      await tap(
        tester,
        inCard<QuickLinksCard>(find.text(QuickLinksCard.editLabel)),
      );
      expect(find.text(QuickLinksEditor.title), findsOneWidget);

      await tap(tester, find.byTooltip('Edit Notes'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes'),
        'Journal',
      );
      await tap(tester, find.text('Save'));
      expect((await saved(tester)).first.label, 'Journal');

      final editor = tester.widget<ReorderableListView>(
        find.descendant(
          of: find.byType(QuickLinksEditor),
          matching: find.byType(ReorderableListView),
        ),
      );
      editor.onReorderItem?.call(1, 0);
      await settle(tester);
      expect((await saved(tester)).map((l) => l.label), ['Lists', 'Journal']);

      await tap(tester, find.byTooltip('Remove Lists'));
      expect((await saved(tester)).map((l) => l.label), ['Journal']);
      await tap(tester, find.text('Done'));
      expect(inCard<QuickLinksCard>(find.text('Journal')), findsOneWidget);
      expect(inCard<QuickLinksCard>(find.text('Lists')), findsNothing);
    });
  });

  group('customize', () {
    Future<DashboardLayout> layout(WidgetTester tester) async =>
        (await tester.runAsync(() => settings(container(tester)).read()))!
            .dashboardLayout;

    testWidgets('hide, reorder and reset cards; saved to settings', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.byTooltip(CustomizeButton.tooltip));
      expect(find.text(CustomizeDashboardDialog.title), findsOneWidget);

      await tap(
        tester,
        find.widgetWithText(SwitchListTile, DashboardCard.grocery.label),
      );
      expect((await layout(tester)).isVisible(DashboardCard.grocery), isFalse);
      expect(find.byType(GroceryCard), findsNothing);

      final list = tester.widget<ReorderableListView>(
        find.descendant(
          of: find.byType(CustomizeDashboardDialog),
          matching: find.byType(ReorderableListView),
        ),
      );
      list.onReorderItem?.call(DashboardCard.values.length - 1, 0);
      await settle(tester);
      expect((await layout(tester)).order.first, DashboardCard.quickLinks);

      await tap(tester, find.text(CustomizeDashboardDialog.resetLabel));
      expect(await layout(tester), const DashboardLayout());
      await tap(tester, find.text('Done'));
      expect(find.byType(GroceryCard), findsOneWidget);
    });

    testWidgets('with every card hidden, a hint says how to bring them back', (
      tester,
    ) async {
      await start(tester);
      await act(
        tester,
        (c) => settings(c).updateDashboardLayout(
          (l) => DashboardCard.values.fold(
            l,
            (l, card) => l.withVisible(card, false),
          ),
        ),
      );
      expect(find.text(DashboardGrid.nothingShown), findsOneWidget);
      expect(find.byType(CalendarCard), findsNothing);
    });

    testWidgets('the footer quote comes from Settings', (tester) async {
      await start(tester);
      await act(
        tester,
        (c) => settings(c).setDashboardQuote('One day at a time.'),
      );
      expect(find.text('One day at a time.'), findsOneWidget);
      expect(find.text(PlannerSettings.defaultQuote), findsNothing);
    });
  });

  group('layout', () {
    test('three columns expanded, two medium, one compact', () {
      expect(DashboardPage.columnsFor(WindowSize.expanded), 3);
      expect(DashboardPage.columnsFor(WindowSize.medium), 2);
      expect(DashboardPage.columnsFor(WindowSize.compact), 1);
    });

    for (final (name, width, sideBySide) in [
      ('compact', TestWidths.compact, false),
      ('medium', TestWidths.medium, true),
      ('expanded', TestWidths.expanded, true),
      ('1920px', 1920.0, true),
    ]) {
      testWidgets(
        '$name: cards fit${sideBySide ? ', Calendar and Focus side by side' : ', one column'}',
        (tester) async {
          await start(tester, width: width, height: 3000);
          final calendar = tester.getRect(find.byType(CalendarCard));
          final focus = tester.getRect(find.byType(FocusCard));
          if (sideBySide) {
            expect(focus.top, calendar.top);
            expect(focus.left, greaterThan(calendar.right));
          } else {
            expect(focus.left, calendar.left);
            expect(focus.top, greaterThan(calendar.bottom));
          }
          for (final card in [
            ThisWeekCard,
            GroceryCard,
            PrioritiesCard,
            QuickLinksCard,
          ]) {
            expect(find.byType(card), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
