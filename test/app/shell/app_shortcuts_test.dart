import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/shell/app_shortcuts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late int searches;
  late int newItems;
  late TextEditingController text;

  Future<void> pump(WidgetTester tester) async {
    searches = 0;
    newItems = 0;
    text = TextEditingController();
    addTearDown(text.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: AppShortcuts(
          onSearch: () => searches++,
          onNewItem: () => newItems++,
          child: Scaffold(body: TextField(controller: text)),
        ),
      ),
    );
  }

  testWidgets('N creates a new item when nothing is being typed', (
    tester,
  ) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    expect(newItems, 1);
  });

  testWidgets('N types into a focused text field instead', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    expect(newItems, 0);
  });

  testWidgets('Ctrl+K and Cmd+K open search, even while typing', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();

    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(modifier);
    }
    expect(searches, 2);
  });
}
