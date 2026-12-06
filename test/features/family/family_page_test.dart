import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/capture/event_editor.dart';
import 'package:life_hub/features/capture/task_editor.dart';
import 'package:life_hub/features/capture/widgets/editor_frame.dart';
import 'package:life_hub/features/family/data/family_repository.dart';
import 'package:life_hub/features/family/family_page.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/member_detail.dart';
import 'package:life_hub/features/family/member_editor.dart';
import 'package:life_hub/features/family/widgets/family_hub_card.dart';
import 'package:life_hub/features/family/widgets/member_avatar.dart';
import 'package:life_hub/features/family/widgets/person_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  /// Saturday 5 December 2026, midday.
  final now = DateTime(2026, 12, 5, 12);

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.compact,
    String location = '/family',
    // Tall enough that the people grid below the Family Hub header is built.
    double height = 2600,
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

  Future<T> act<T>(
    WidgetTester tester,
    Future<T> Function(FamilyRepository family) change,
  ) async {
    final result = await tester.runAsync(
      () => change(container(tester).read(familyRepositoryProvider)),
    );
    await settle(tester);
    return result as T;
  }

  Future<String> add(
    WidgetTester tester,
    String name, {
    FamilyMembersCompanion extra = const FamilyMembersCompanion(),
  }) => act(tester, (f) => f.add(extra.copyWith(name: Value(name))));

  Future<FamilyMemberRecord?> stored(WidgetTester tester, String id) =>
      tester.runAsync<FamilyMemberRecord?>(
        () => (db.select(
          db.familyMembers,
        )..where((m) => m.id.equals(id))).getSingleOrNull(),
      );

  Finder tab(String name) =>
      find.descendant(of: find.byType(TabBar), matching: find.text(name));

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  group('family page', () {
    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: empty state, then a grid', (
        tester,
      ) async {
        await start(tester, width: width);
        expect(find.text(FamilyPage.addLabel), findsOneWidget);
        expect(find.byType(FamilyCard), findsNothing);
        for (final name in ['Corbin', 'Avery', 'Ellie', 'Mom']) {
          await add(
            tester,
            name,
            extra: const FamilyMembersCompanion(
              activities: Value(['Soccer', 'Piano', 'Scouts', 'Swim team']),
            ),
          );
        }
        expect(find.byType(FamilyCard), findsNWidgets(4));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('adding someone opens their profile; back returns', (
      tester,
    ) async {
      await start(tester);
      await tapIn(tester, find.text(FamilyPage.addLabel));
      expect(find.byType(MemberEditor), findsOneWidget);
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(MemberEditor.nameRequired), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Corbin');
      await tester.enterText(
        find.widgetWithText(TextField, 'Nickname'),
        'Boob',
      );
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      final members = await tester.runAsync(
        () => db.select(db.familyMembers).get(),
      );
      final id = members!.single.id;
      expect(members.single.nickname, 'Boob');
      expect(currentPath(tester), FamilyPage.pathOf(id));
      for (final name in MemberDetail.tabs) {
        expect(tab(name), findsOneWidget);
      }

      await tapIn(tester, find.byTooltip(MemberDetail.backTooltip));
      expect(currentPath(tester), '/family');
      expect(find.byType(FamilyCard), findsOneWidget);
      expect(find.textContaining('"Boob"'), findsOneWidget);
    });

    testWidgets('a profile can be deleted from its editor', (tester) async {
      await start(tester);
      final id = await add(tester, 'Corbin');
      await tapIn(tester, find.byType(FamilyCard));
      await tapIn(tester, find.byTooltip(MemberEditor.editTitle));
      await tapIn(tester, find.byTooltip(EditorFrame.deleteLabel));
      expect(find.text(MemberEditor.deleteTitle), findsOneWidget);
      await tapIn(tester, find.widgetWithText(FilledButton, 'Delete'));
      // Device-only mode removes it outright.
      expect(await stored(tester, id), isNull);
      expect(find.text(MemberDetail.gone), findsOneWidget);
    });
  });

  group('age', () {
    const withAge = FamilyMembersCompanion(showAge: Value(true));

    testWidgets('turns a year older on the birthday, not the day before', (
      tester,
    ) async {
      await start(tester);
      await add(
        tester,
        'Corbin',
        extra: withAge.copyWith(birthday: Value(LocalDate(2016, 12, 5))),
      );
      await add(
        tester,
        'Avery',
        extra: withAge.copyWith(birthday: Value(LocalDate(2016, 12, 6))),
      );
      expect(find.text('Age 10'), findsOneWidget);
      expect(find.text('Age 9'), findsOneWidget);
    });

    testWidgets('is hidden unless asked for', (tester) async {
      await start(tester);
      await add(
        tester,
        'Corbin',
        extra: FamilyMembersCompanion(birthday: Value(LocalDate(2016, 3, 9))),
      );
      expect(find.textContaining('Age'), findsNothing);
    });

    testWidgets('the profile counts down to the next birthday', (tester) async {
      await start(tester);
      final id = await add(
        tester,
        'Avery',
        extra: withAge.copyWith(birthday: Value(LocalDate(2016, 12, 6))),
      );
      await tapIn(tester, find.byType(FamilyCard));
      expect(currentPath(tester), FamilyPage.pathOf(id));
      expect(find.textContaining('turns 10 tomorrow'), findsOneWidget);
    });
  });

  group('profile tabs', () {
    testWidgets('dashboard switches save which details show', (tester) async {
      await start(tester);
      final id = await add(tester, 'Corbin');
      await tapIn(tester, find.byType(FamilyCard));

      SwitchListTile tile(String label) => tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, label),
      );
      // The defaults: photo and activities.
      expect(tile(DashboardField.photo.label).value, isTrue);
      expect(tile(DashboardField.activities.label).value, isTrue);
      expect(tile(DashboardField.grade.label).value, isFalse);
      expect(find.widgetWithText(SwitchListTile, 'Notes'), findsNothing);

      await tapIn(
        tester,
        find.widgetWithText(SwitchListTile, DashboardField.grade.label),
      );
      await tapIn(
        tester,
        find.widgetWithText(SwitchListTile, DashboardField.photo.label),
      );
      expect((await stored(tester, id))!.dashboardFields, {
        DashboardField.grade,
        DashboardField.activities,
      });
      expect(tile(DashboardField.grade.label).value, isTrue);
      expect(tile(DashboardField.photo.label).value, isFalse);
    });

    testWidgets('activities, contacts, notes and milestones', (tester) async {
      await start(tester, width: TestWidths.expanded);
      final id = await add(tester, 'Corbin');
      await tapIn(tester, find.byType(FamilyCard));

      await tapIn(tester, tab('Activities'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Add an activity'),
        'Soccer',
      );
      await tapIn(tester, find.widgetWithText(FilledButton, 'Add'));
      expect((await stored(tester, id))!.activities, ['Soccer']);
      expect(find.widgetWithText(InputChip, 'Soccer'), findsOneWidget);

      await tapIn(tester, tab('Contacts'));
      await tapIn(tester, find.text('Add contact').last);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextField, 'Name'),
        ),
        'Coach Lee',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Phone'),
        '555-0100',
      );
      await tapIn(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Save'),
        ),
      );
      expect((await stored(tester, id))!.contacts, [
        const FamilyContact(name: 'Coach Lee', role: '', phone: '555-0100'),
      ]);
      expect(find.text('Coach Lee'), findsOneWidget);

      await tapIn(tester, tab('Milestones'));
      expect(find.textContaining('once Memories is added'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('"For" picker', () {
    testWidgets('is hidden until the family has someone', (tester) async {
      await start(tester, location: '/');
      showTaskEditor(tester.element(find.byType(Navigator).first)).ignore();
      await settle(tester);
      expect(find.byType(PersonPicker), findsOneWidget);
      expect(find.text(PersonPicker.label), findsNothing);
    });

    testWidgets('a task saves who it is for', (tester) async {
      await start(tester, location: '/', height: 1400);
      final id = await add(tester, 'Corbin');
      showTaskEditor(tester.element(find.byType(Navigator).first)).ignore();
      await settle(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Cleats');
      await tapIn(tester, find.widgetWithText(ChoiceChip, 'Corbin'));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      final task = await tester.runAsync(() => db.select(db.tasks).getSingle());
      expect(task!.personId, id);
    });

    testWidgets('an event from a profile starts with that person', (
      tester,
    ) async {
      await start(tester, width: TestWidths.expanded);
      final id = await add(tester, 'Corbin');
      await add(tester, 'Avery');
      await tapIn(tester, find.widgetWithText(FamilyCard, 'Corbin'));
      await tapIn(tester, tab('Calendar'));
      await tapIn(tester, find.textContaining('Add event'));
      expect(find.byType(EventEditor), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Corbin'),
      );
      expect(chip.selected, isTrue);
      await tester.enterText(
        find.descendant(
          of: find.byType(EventEditor),
          matching: find.widgetWithText(TextField, 'Title'),
        ),
        'Soccer game',
      );
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      final event = await tester.runAsync(
        () => db.select(db.calendarEvents).getSingle(),
      );
      expect(event!.personId, id);
      expect(find.text('Soccer game'), findsWidgets);
    });

    testWidgets('changing an event to no one clears it', (tester) async {
      await start(tester, location: '/');
      final id = await add(tester, 'Corbin');
      await tester.runAsync(
        () => container(tester)
            .read(eventRepositoryProvider)
            .add(
              CalendarEventsCompanion(
                title: const Value('Dentist'),
                startDate: Value(LocalDate(2026, 12, 7)),
                personId: Value(id),
              ),
            ),
      );
      final event = await tester.runAsync(
        () => db.select(db.calendarEvents).getSingle(),
      );
      showEventEditor(
        tester.element(find.byType(Navigator).first),
        event: event,
      ).ignore();
      await settle(tester);
      await tapIn(tester, find.widgetWithText(ChoiceChip, PersonPicker.noOne));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      final saved = await tester.runAsync(
        () => db.select(db.calendarEvents).getSingle(),
      );
      expect(saved!.personId, isNull);
    });
  });

  group('Family Hub card on the Dashboard', () {
    Finder hubRow(String name) => find.widgetWithText(FamilyHubRow, name);

    testWidgets('shows only the details chosen on the profile', (tester) async {
      await start(tester, location: '/', width: TestWidths.expanded);
      expect(find.text(FamilyHubCard.empty), findsOneWidget);
      final id = await add(
        tester,
        'Corbin',
        extra: FamilyMembersCompanion(
          birthday: Value(LocalDate(2016, 3, 9)),
          showAge: const Value(true),
          grade: const Value('4th'),
          activities: const Value(['Soccer']),
          notes: const Value('Peanut allergy'),
          contacts: const Value([
            FamilyContact(name: 'Coach Lee', role: 'Coach', phone: '555-0100'),
          ]),
        ),
      );
      Finder inRow(Finder f) =>
          find.descendant(of: hubRow('Corbin'), matching: f);
      // The defaults: name, photo (initials here) and activities.
      expect(inRow(find.text('Soccer')), findsOneWidget);
      expect(inRow(find.byType(MemberAvatar)), findsOneWidget);
      expect(inRow(find.textContaining('4th')), findsNothing);
      expect(inRow(find.textContaining('yrs')), findsNothing);

      await act(
        tester,
        (f) => f.setDashboardFields(id, {
          DashboardField.age,
          DashboardField.grade,
        }),
      );
      expect(inRow(find.text('10 yrs • 4th')), findsOneWidget);
      expect(inRow(find.text('Soccer')), findsNothing);
      expect(inRow(find.byType(MemberAvatar)), findsNothing);
      // Contacts and notes never reach the Dashboard.
      expect(find.textContaining('Peanut'), findsNothing);
      expect(find.textContaining('Coach Lee'), findsNothing);

      await tapIn(tester, hubRow('Corbin'));
      expect(currentPath(tester), FamilyPage.pathOf(id));
    });
  });
}
