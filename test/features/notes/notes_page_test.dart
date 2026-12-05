import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/utils/autosaver.dart';
import 'package:life_hub/features/capture/capture_providers.dart';
import 'package:life_hub/features/capture/quick_add.dart';
import 'package:life_hub/features/notes/data/note_repository.dart';
import 'package:life_hub/features/notes/note_attachments_view.dart';
import 'package:life_hub/features/notes/note_editor.dart';
import 'package:life_hub/features/notes/note_links_view.dart';
import 'package:life_hub/features/notes/notes_list.dart';
import 'package:life_hub/features/notes/notes_page.dart';
import 'package:life_hub/features/notes/notes_providers.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  late AppDatabase db;
  PickedFile? nextPick;

  /// Runs one change through the app's providers, then lets the app catch up.
  Future<T> act<T>(
    WidgetTester tester,
    Future<T> Function(ProviderContainer c) change,
  ) async {
    final result = await tester.runAsync(
      () => change(
        ProviderScope.containerOf(tester.element(find.byType(NotesPage))),
      ),
    );
    await tester.pumpAndSettle();
    return result as T;
  }

  Future<String> addNote(
    WidgetTester tester,
    String title, {
    String? content,
  }) => act(
    tester,
    (c) => c
        .read(noteRepositoryProvider)
        .add(NotesCompanion(title: Value(title), content: Value(content))),
  );

  Future<void> start(
    WidgetTester tester, {
    double width = TestWidths.compact,
    double height = 900,
    String location = '/notes',
  }) async {
    db = memoryDatabase();
    addTearDown(db.close);
    nextPick = null;
    await pumpApp(
      tester,
      width: width,
      height: height,
      database: db,
      location: location,
      overrides: [
        noteFilePickerProvider.overrideWithValue(
          ({required image}) async => nextPick,
        ),
      ],
    );
  }

  Future<List<NoteRecord>> notes(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.notes).get()))!;

  Finder tile(String id) => find.byKey(ValueKey('note-$id'));
  Finder titleField() => find.widgetWithText(TextField, NoteEditor.titleHint);
  Finder contentField() =>
      find.widgetWithText(TextField, NoteEditor.contentHint);

  /// Lets the autosave pause pass and the save finish.
  Future<void> letItSave(WidgetTester tester) async {
    await tester.pump(Autosaver.defaultDelay);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  group('layout', () {
    test('side by side only on expanded windows', () {
      expect(NotesPage.sideBySide(400), isFalse);
      expect(NotesPage.sideBySide(700), isFalse);
      expect(NotesPage.sideBySide(840), isTrue);
      expect(NotesPage.sideBySide(1920), isTrue);
    });

    testWidgets('compact: a note opens as its own screen; back returns', (
      tester,
    ) async {
      await start(tester);
      final id = await addNote(
        tester,
        'Gate code',
        content: 'The side gate is 4321',
      );
      expect(
        find.text('The side gate is 4321'),
        findsOneWidget,
        reason: 'snippet',
      );
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      expect(currentPath(tester), NotesPage.pathOf(id));
      expect(find.byType(NotesList), findsNothing);
      expect(find.byType(NoteEditor), findsOneWidget);
      await tester.tap(find.byTooltip(NoteEditor.back));
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/notes');
      expect(find.byType(NoteEditor), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a narrow phone fits the filter row', (tester) async {
      await start(tester, width: 320);
      await addNote(tester, 'Gate code');
      expect(find.byTooltip(NotesList.newNote), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('medium: also one screen at a time', (tester) async {
      await start(tester, width: TestWidths.medium);
      final id = await addNote(tester, 'Gate code');
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      expect(find.byType(NotesList), findsNothing);
      expect(find.byType(NoteEditor), findsOneWidget);
    });

    for (final width in [TestWidths.expanded, 1920.0]) {
      testWidgets('expanded at $width: the list beside the open note', (
        tester,
      ) async {
        await start(tester, width: width);
        expect(find.text(NotesPage.pickOne), findsOneWidget);
        final a = await addNote(tester, 'Gate code');
        final b = await addNote(tester, 'Plumber');
        await tester.tap(tile(a));
        await tester.pumpAndSettle();
        expect(find.byType(NotesList), findsOneWidget);
        expect(find.byType(NoteEditor), findsOneWidget);
        expect(tester.widget<ListTile>(tile(a)).selected, isTrue);
        expect(find.byTooltip(NoteEditor.back), findsNothing);
        await tester.tap(tile(b));
        await tester.pumpAndSettle();
        expect(currentPath(tester), NotesPage.pathOf(b));
        expect(
          tester.widget<TextField>(titleField()).controller!.text,
          'Plumber',
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('empty states', () {
    testWidgets('no notes, no matches, nothing archived', (tester) async {
      await start(tester);
      expect(find.text(NotesList.noNotes), findsOneWidget);
      await addNote(tester, 'Gate code');
      await tester.enterText(
        find.widgetWithText(TextField, NotesList.searchHint),
        'zebra',
      );
      await tester.pumpAndSettle();
      expect(find.text(NotesList.noMatch('zebra')), findsOneWidget);
      await tester.tap(find.byTooltip(NotesList.clearSearch));
      await tester.pumpAndSettle();
      expect(find.text('Gate code'), findsOneWidget);
      await tester.tap(find.text(NotesList.archivedLabel));
      await tester.pumpAndSettle();
      expect(find.text(NotesList.noArchived), findsOneWidget);
    });
  });

  group('autosave', () {
    testWidgets('typing saves on its own shortly after it pauses', (
      tester,
    ) async {
      await start(tester, width: TestWidths.expanded);
      await tester.tap(find.text(NotesList.newNote).first);
      await tester.pumpAndSettle();
      expect((await notes(tester)).single.title, NoteRepository.untitled);

      await tester.enterText(titleField(), 'Gate code');
      await tester.enterText(contentField(), 'The side gate is 4321');
      await tester.pump();
      expect(find.text(NoteEditor.saving), findsOneWidget);
      expect(
        (await notes(tester)).single.title,
        NoteRepository.untitled,
        reason: 'not yet',
      );
      await letItSave(tester);
      final n = (await notes(tester)).single;
      expect((n.title, n.content), ('Gate code', 'The side gate is 4321'));
      expect(find.text(NoteEditor.saved), findsOneWidget);
      // The list shows it too.
      expect(
        find.descendant(
          of: find.byType(NotesList),
          matching: find.text('Gate code'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('leaving straight after typing still saves', (tester) async {
      await start(tester);
      final id = await addNote(tester, 'Gate code');
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      await tester.enterText(contentField(), 'Typed and gone');
      await tester.tap(find.byTooltip(NoteEditor.back));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      expect((await notes(tester)).single.content, 'Typed and gone');
    });

    testWidgets('the toolbar formats the text as markdown', (tester) async {
      await start(tester, width: TestWidths.expanded);
      final id = await addNote(tester, 'List', content: 'Milk');
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(contentField());
      field.controller!.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 4,
      );
      await tester.tap(find.byTooltip(NoteEditor.bold));
      await tester.pump();
      expect(field.controller!.text, '**Milk**');
      await tester.tap(find.byTooltip(NoteEditor.checklist));
      await tester.pump();
      expect(field.controller!.text, '- [ ] **Milk**');
      await letItSave(tester);
      expect((await notes(tester)).single.content, '- [ ] **Milk**');
    });
  });

  group('pin, archive, search and sort', () {
    testWidgets('a pinned note moves to the top of the list', (tester) async {
      await start(tester, width: TestWidths.expanded);
      final a = await addNote(tester, 'Older');
      await addNote(tester, 'Newer');
      double top(String text) => tester.getTopLeft(find.text(text).first).dy;
      expect(top('Newer'), lessThan(top('Older')));
      await tester.tap(tile(a));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(NoteEditor.pin));
      await tester.pumpAndSettle();
      expect((await notes(tester)).firstWhere((n) => n.id == a).pinned, isTrue);
      expect(top('Older'), lessThan(top('Newer')));
      expect(
        find.descendant(of: tile(a), matching: find.byIcon(Icons.push_pin)),
        findsOneWidget,
      );
      expect(find.byTooltip(NoteEditor.unpin), findsOneWidget);
    });

    testWidgets('archiving moves a note to the archive and back', (
      tester,
    ) async {
      await start(tester, width: TestWidths.expanded);
      final id = await addNote(tester, 'Old lease');
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(NoteEditor.archive));
      await tester.pumpAndSettle();
      expect(tile(id), findsNothing);
      expect(find.text(NoteEditor.archivedNotice), findsOneWidget);
      await tester.tap(find.text(NotesList.archivedLabel));
      await tester.pumpAndSettle();
      expect(tile(id), findsOneWidget);
      await tester.tap(find.byTooltip(NoteEditor.unarchive));
      await tester.pumpAndSettle();
      expect(tile(id), findsNothing);
      expect((await notes(tester)).single.archived, isFalse);
    });

    testWidgets('search narrows the list as you type', (tester) async {
      await start(tester);
      await addNote(tester, 'Gate code', content: '4321');
      await addNote(tester, 'Plumber', content: 'Joe, fix the gate latch');
      await addNote(tester, 'Groceries');
      await tester.enterText(
        find.widgetWithText(TextField, NotesList.searchHint),
        'GATE',
      );
      await tester.pumpAndSettle();
      expect(find.text('Gate code'), findsOneWidget);
      expect(find.text('Plumber'), findsOneWidget);
      expect(find.text('Groceries'), findsNothing);
    });

    testWidgets('sorting by category', (tester) async {
      await start(tester);
      final work = await act(
        tester,
        (c) => c
            .read(categoryRepositoryProvider)
            .add(
              const CategoriesCompanion(
                name: Value('Work'),
                color: Value('work'),
              ),
            ),
      );
      await addNote(tester, 'Loose');
      final report = await addNote(tester, 'Report');
      await act(
        tester,
        (c) => c.read(noteRepositoryProvider).setCategory(report, work),
      );
      await addNote(tester, 'Newest loose');
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Newest loose'), lessThan(top('Report')));
      await tester.tap(find.byTooltip(NotesList.sortTooltip));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Category').last);
      await tester.pumpAndSettle();
      expect(top('Report'), lessThan(top('Newest loose')));
      expect(top('Newest loose'), lessThan(top('Loose')));
    });
  });

  group('attachments and links', () {
    testWidgets('attaching a photo shows it; a too-large file is refused', (
      tester,
    ) async {
      await start(tester, width: TestWidths.expanded, height: 1200);
      final id = await addNote(tester, 'Receipt');
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      expect(find.text(NoteAttachmentsView.none), findsOneWidget);

      nextPick = (
        name: 'receipt.png',
        bytes: Uint8List.fromList(List.filled(10, 1)),
        mimeType: 'image/png',
      );
      await tester.ensureVisible(
        find.byTooltip(NoteAttachmentsView.attachPhoto),
      );
      await tester.tap(find.byTooltip(NoteAttachmentsView.attachPhoto));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(NoteAttachmentsView.attached('receipt.png')),
        findsOneWidget,
      );
      expect(find.text('receipt.png'), findsOneWidget);
      expect(find.text('10 B'), findsOneWidget);
      final rows = (await tester.runAsync(
        () => db.select(db.noteAttachments).get(),
      ))!;
      expect((rows.single.noteId, rows.single.name), (id, 'receipt.png'));

      nextPick = (
        name: 'movie.mov',
        bytes: Uint8List(NoteRepository.maxAttachmentBytes + 1),
        mimeType: null,
      );
      await tester.tap(find.byTooltip(NoteAttachmentsView.attachFile));
      await tester.pumpAndSettle();
      expect(find.text(NoteAttachmentsView.tooLarge), findsOneWidget);
      expect(
        (await tester.runAsync(() => db.select(db.noteAttachments).get()))!,
        hasLength(1),
      );
    });

    testWidgets('linking a note to a task shows the task', (tester) async {
      await start(tester, width: TestWidths.expanded, height: 1200);
      final taskId = await act(
        tester,
        (c) => c
            .read(taskRepositoryProvider)
            .add(const TasksCompanion(title: Value('Call the plumber'))),
      );
      final id = await addNote(tester, 'Plumber quote');
      await tester.tap(tile(id));
      await tester.pumpAndSettle();
      expect(find.text(NoteLinksView.none), findsOneWidget);
      await tester.ensureVisible(find.text(NoteLinksView.add));
      await tester.tap(find.text(NoteLinksView.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Call the plumber'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect((await notes(tester)).single.links, [
        NoteLink(NoteLinkType.task, taskId),
      ]);
      expect(
        find.widgetWithText(InputChip, 'Call the plumber'),
        findsOneWidget,
      );
      await tester.tap(
        find.byTooltip(NoteLinksView.remove('Call the plumber')),
      );
      await tester.pumpAndSettle();
      expect((await notes(tester)).single.links, isEmpty);
    });
  });

  group('quick capture', () {
    testWidgets('the + button starts on Note here; "Open" goes to the note', (
      tester,
    ) async {
      await start(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, CaptureType.note.label),
      );
      expect(chip.selected, isTrue);
      await tester.enterText(
        find.widgetWithText(TextField, CaptureType.note.hint),
        'Gate code',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text(CaptureType.note.added), findsOneWidget);
      await tester.tap(find.text(QuickAdd.openNote));
      await tester.pumpAndSettle();
      final id = (await notes(tester)).single.id;
      expect(currentPath(tester), NotesPage.pathOf(id));
      expect(
        tester.widget<TextField>(titleField()).controller!.text,
        'Gate code',
      );
    });

    testWidgets('"More details" saves the note and opens it', (tester) async {
      await start(tester, location: '/');
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, CaptureType.note.label));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, CaptureType.note.hint),
        'Packing ideas',
      );
      await tester.tap(find.text(QuickAdd.moreDetails));
      await tester.pumpAndSettle();
      final id = (await notes(tester)).single.id;
      expect(currentPath(tester), NotesPage.pathOf(id));
      expect(find.byType(NoteEditor), findsOneWidget);
    });
  });

  testWidgets('deleting a note asks first', (tester) async {
    await start(tester);
    final id = await addNote(tester, 'Old');
    await tester.tap(tile(id));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(NoteEditor.delete));
    await tester.pumpAndSettle();
    expect(find.text(NoteEditor.deleteTitle), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/notes');
    expect(
      await notes(tester),
      everyElement(predicate<NoteRecord>((n) => n.deleted)),
    );
    expect(find.text(NotesList.noNotes), findsOneWidget);
  });
}
