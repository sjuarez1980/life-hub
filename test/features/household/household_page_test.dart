import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/daily/daily_page.dart';
import 'package:life_hub/features/household/domain/project_logic.dart';
import 'package:life_hub/features/household/household_page.dart';
import 'package:life_hub/features/household/household_providers.dart';
import 'package:life_hub/features/household/project_detail.dart';
import 'package:life_hub/features/household/project_editor.dart';
import 'package:life_hub/features/household/project_views.dart';
import 'package:life_hub/features/household/widgets/project_materials.dart';
import 'package:life_hub/features/household/widgets/project_photos.dart';
import 'package:life_hub/features/household/widgets/project_tasks.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;

  /// Saturday 5 December 2026, midday.
  final now = DateTime(2026, 12, 5, 12);
  final today = LocalDate(2026, 12, 5);
  PickedFile? nextPick;

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.expanded,
    double height = 1200,
    String location = '/household/projects',
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: location,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        noteFilePickerProvider.overrideWithValue(({required image}) async => nextPick),
      ],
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

  Future<String> addProject(
    WidgetTester tester,
    String name, {
    String? area,
    ProjectStatus status = ProjectStatus.idea,
  }) => act(
    tester,
    (c) => c
        .read(homeProjectRepositoryProvider)
        .add(HomeProjectsCompanion(name: Value(name), area: Value(area), status: Value(status))),
  );

  Future<HomeProjectRecord> stored(WidgetTester tester, String id) async => (await tester.runAsync(
    () => (db.select(db.homeProjects)..where((p) => p.id.equals(id))).getSingle(),
  ))!;

  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder column(ProjectStatus status) =>
      find.byWidgetPredicate((w) => w is BoardColumn && w.status == status);

  Finder inColumn(ProjectStatus status, Finder f) =>
      find.descendant(of: column(status), matching: f);

  group('Home & Household page', () {
    for (final width in [400.0, 700.0, 1280.0, 1920.0]) {
      testWidgets('at ${width.toInt()}px: empty state, then list and board', (tester) async {
        await start(tester, width: width);
        expect(find.text(HouseholdPage.addLabel), findsOneWidget);
        expect(find.byType(ProjectCard), findsNothing);
        await addProject(tester, 'Backsplash', area: 'Kitchen', status: ProjectStatus.planned);
        await addProject(tester, 'Deck stain', area: 'Yard', status: ProjectStatus.inProgress);
        await addProject(tester, 'Smoke alarms', status: ProjectStatus.done);
        expect(find.text('Kitchen (1)'), findsOneWidget);
        expect(find.text('$noArea (1)'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tapIn(tester, find.text(HouseholdPage.boardLabel));
        expect(find.byType(BoardColumn), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a new project from the editor opens on its own page', (tester) async {
      await start(tester);
      await tapIn(tester, find.text(HouseholdPage.addLabel));
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(ProjectEditor.nameRequired), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, ProjectEditor.nameLabel), 'Backsplash');
      await tester.enterText(find.widgetWithText(TextField, ProjectEditor.areaLabel), 'Kitchen');
      await tester.enterText(find.widgetWithText(TextField, ProjectEditor.budgetLabel), 'lots');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text(ProjectEditor.badBudget), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, ProjectEditor.budgetLabel), '1,250.50');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Save'));

      final saved = (await tester.runAsync(() => db.select(db.homeProjects).getSingle()))!;
      expect(
        (saved.name, saved.area, saved.budgetCents, saved.status),
        ('Backsplash', 'Kitchen', 125050, ProjectStatus.idea),
      );
      expect(currentPath(tester), projectPath(saved.id));
      expect(find.text(r'Budget $1,250.50'), findsOneWidget);

      await tapIn(tester, find.byTooltip(ProjectDetail.backTooltip));
      expect(currentPath(tester), '/household/projects');
      expect(find.widgetWithText(ProjectCard, 'Backsplash'), findsOneWidget);
    });

    testWidgets('the list groups by room or by status', (tester) async {
      await start(tester);
      await addProject(tester, 'Backsplash', area: 'Kitchen', status: ProjectStatus.planned);
      await addProject(tester, 'Cabinets', area: 'Kitchen', status: ProjectStatus.idea);
      await addProject(tester, 'Deck', area: 'Yard', status: ProjectStatus.planned);
      expect(find.text('Kitchen (2)'), findsOneWidget);
      expect(find.text('Yard (1)'), findsOneWidget);

      await tapIn(tester, find.text(ProjectGrouping.status.label));
      expect(find.text('Planned (2)'), findsOneWidget);
      expect(find.text('Idea (1)'), findsOneWidget);
      expect(find.text('Kitchen (2)'), findsNothing);
    });
  });

  group('board moves', () {
    testWidgets('on a wide window a card drags to another column', (tester) async {
      await start(tester, width: 1600);
      final id = await addProject(tester, 'Deck', status: ProjectStatus.planned);
      await tapIn(tester, find.text(HouseholdPage.boardLabel));
      expect(inColumn(ProjectStatus.planned, find.text('Deck')), findsOneWidget);

      final from = tester.getCenter(inColumn(ProjectStatus.planned, find.text('Deck')));
      final to = tester.getCenter(column(ProjectStatus.inProgress));
      // Tests run as Android, where a card drags after a long press.
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(seconds: 1));
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await settle(tester);

      expect((await stored(tester, id)).status, ProjectStatus.inProgress);
      expect(inColumn(ProjectStatus.inProgress, find.text('Deck')), findsOneWidget);
      expect(inColumn(ProjectStatus.planned, find.text('Deck')), findsNothing);
    });

    testWidgets('a drop back on its own column changes nothing', (tester) async {
      await start(tester, width: 1600);
      final id = await addProject(tester, 'Deck', status: ProjectStatus.planned);
      await tapIn(tester, find.text(HouseholdPage.boardLabel));
      final card = inColumn(ProjectStatus.planned, find.text('Deck'));
      await tester.drag(card, const Offset(0, 40));
      await settle(tester);
      expect((await stored(tester, id)).status, ProjectStatus.planned);
    });

    testWidgets('on a phone the "Move to" menu moves a card, and nothing drags', (tester) async {
      await start(tester, width: TestWidths.compact);
      final id = await addProject(tester, 'Deck', status: ProjectStatus.planned);
      await tapIn(tester, find.text(HouseholdPage.boardLabel));
      expect(find.byType(Draggable<HomeProjectRecord>), findsNothing);
      expect(find.byType(LongPressDraggable<HomeProjectRecord>), findsNothing);

      await tapIn(tester, find.byTooltip('${ProjectCard.moveTooltip}… (Deck)'));
      // The menu offers every other status.
      expect(find.text('${ProjectCard.moveTooltip} ${ProjectStatus.planned.label}'), findsNothing);
      await tapIn(tester, find.text('${ProjectCard.moveTooltip} ${ProjectStatus.done.label}'));
      expect((await stored(tester, id)).status, ProjectStatus.done);
    });
  });

  group('project page', () {
    testWidgets('tasks and subtasks drive the progress', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen');
      routerOf(tester).go(projectPath(id));
      await settle(tester);
      expect(find.text('No tasks yet'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, ProjectTasksCard.addHint), 'Paint');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      await tester.enterText(find.widgetWithText(TextField, ProjectTasksCard.addHint), 'Hang art');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(find.text('0 of 2 tasks done'), findsOneWidget);

      await tapIn(tester, find.byTooltip('More for Paint'));
      await tapIn(tester, find.text(ProjectTasksCard.addSubtask));
      await tester.enterText(find.widgetWithText(TextField, 'Task'), 'Tape edges');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Add'));
      await tapIn(tester, find.byTooltip('More for Paint'));
      await tapIn(tester, find.text(ProjectTasksCard.addSubtask));
      await tester.enterText(find.widgetWithText(TextField, 'Task'), 'Prime');
      await tapIn(tester, find.widgetWithText(FilledButton, 'Add'));
      // Paint now counts as its two steps.
      expect(find.text('0 of 3 tasks done'), findsOneWidget);

      await tapIn(tester, find.bySemanticsLabel('Mark Tape edges done'));
      expect(find.text('1 of 3 tasks done'), findsOneWidget);
      expect(find.text('33%'), findsOneWidget);

      // Finishing Paint finishes its steps (Tape, Prime); Hang art is open.
      await tapIn(tester, find.bySemanticsLabel('Mark Paint done'));
      expect(find.text('2 of 3 tasks done'), findsOneWidget);
      expect(find.text('66%'), findsOneWidget);
      final tasks = await tester.runAsync(() => db.select(db.tasks).get());
      expect({for (final t in tasks!) t.projectId}, {id});
      expect({for (final t in tasks) t.section}, {'home'});
    });

    testWidgets('a project task with a date shows on the Daily page', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen');
      await act(
        tester,
        (c) => c.read(homeProjectRepositoryProvider).addTask(id, 'Buy paint', dueDate: today),
      );
      await act(tester, (c) => c.read(homeProjectRepositoryProvider).addTask(id, 'Someday sand'));
      routerOf(tester).go('/daily');
      await settle(tester);
      expect(find.byType(DailyPage), findsOneWidget);
      expect(find.text('Buy paint'), findsWidgets);
      expect(find.text('Someday sand'), findsNothing);
    });

    testWidgets('photos: before and after, compare with a slider', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen');
      routerOf(tester).go(projectPath(id));
      await settle(tester);
      expect(find.text(ProjectPhotosCard.empty), findsOneWidget);

      for (final label in [PhotoLabel.before, PhotoLabel.after]) {
        nextPick = (
          name: '${label.wire}.png',
          bytes: Uint8List.fromList(List.generate(32, (i) => i)),
          mimeType: 'image/png',
        );
        await tapIn(tester, find.text(ProjectPhotosCard.addLabel));
        await tapIn(tester, find.widgetWithText(SimpleDialogOption, label.label));
      }
      final photos = await tester.runAsync(() => db.select(db.projectPhotos).get());
      expect({for (final p in photos!) p.label}, {PhotoLabel.before, PhotoLabel.after});
      expect(find.byType(PhotoTile), findsNWidgets(2));

      await tapIn(tester, find.text(ProjectPhotosCard.compareLabel));
      final slider = tester.state<BeforeAfterSliderState>(find.byType(BeforeAfterSlider));
      expect(slider.split, 0.5);
      final frame = find
          .descendant(of: find.byType(BeforeAfterSlider), matching: find.byType(GestureDetector))
          .first;
      final box = tester.getRect(frame);
      await tester.tapAt(Offset(box.left + box.width * 0.2, box.center.dy));
      await tester.pump();
      expect(slider.split, closeTo(0.2, 0.02));
    });

    testWidgets('picking nothing adds no photo', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen');
      routerOf(tester).go(projectPath(id));
      await settle(tester);
      nextPick = null;
      await tapIn(tester, find.text(ProjectPhotosCard.addLabel));
      expect(find.byType(SimpleDialog), findsNothing);
      expect(await tester.runAsync(() => db.select(db.projectPhotos).get()), isEmpty);
    });

    testWidgets('materials: start the list, add and check items', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen');
      routerOf(tester).go(projectPath(id));
      await settle(tester);
      await tapIn(tester, find.text(ProjectMaterialsCard.startLabel));
      await tester.enterText(
        find.widgetWithText(TextField, ProjectMaterialsCard.addHint),
        'Paint rollers',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      await tapIn(tester, find.widgetWithText(CheckboxListTile, 'Paint rollers'));
      final item = (await tester.runAsync(() => db.select(db.listItems).getSingle()))!;
      expect((item.name, item.checked), ('Paint rollers', true));
      expect(item.listId, (await stored(tester, id)).materialsListId);

      await tapIn(tester, find.text(ProjectMaterialsCard.openLabel));
      expect(currentPath(tester), '/lists/${item.listId}');
    });

    testWidgets('the status menu moves it; Spending waits for Finances', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen', status: ProjectStatus.planned);
      routerOf(tester).go(projectPath(id));
      await settle(tester);
      expect(find.text(ProjectSpendingCard.later), findsOneWidget);
      expect(find.text('No budget estimate'), findsOneWidget);
      await tapIn(tester, find.byTooltip(ProjectDetail.statusTooltip));
      await tapIn(tester, find.text(ProjectStatus.onHold.label).last);
      expect((await stored(tester, id)).status, ProjectStatus.onHold);
    });

    testWidgets('deleting a project from its editor', (tester) async {
      await start(tester);
      final id = await addProject(tester, 'Kitchen');
      routerOf(tester).go(projectPath(id));
      await settle(tester);
      await tapIn(tester, find.byTooltip(ProjectEditor.editTitle));
      await tapIn(tester, find.byTooltip('Delete'));
      expect(find.text(ProjectEditor.deleteTitle), findsOneWidget);
      await tapIn(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text(ProjectDetail.gone), findsOneWidget);
    });
  });
}
