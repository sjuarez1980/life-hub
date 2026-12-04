import 'dart:ui' show CheckedState;

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/widgets/category_dot.dart';
import 'package:life_hub/app/widgets/checklist_row.dart';
import 'package:life_hub/core/domain/priority.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('tapping the row toggles the value', (tester) async {
    bool? changed;
    await pumpThemed(
      tester,
      ChecklistRow(
        label: 'Call the dentist',
        checked: false,
        onChanged: (v) => changed = v,
      ),
    );
    await tester.tap(find.text('Call the dentist'));
    expect(changed, isTrue);
  });

  testWidgets('tapping the checkbox toggles the value', (tester) async {
    bool? changed;
    await pumpThemed(
      tester,
      ChecklistRow(
        label: 'Done item',
        checked: true,
        onChanged: (v) => changed = v,
      ),
    );
    await tester.tap(find.byType(Checkbox));
    expect(changed, isFalse);
  });

  testWidgets('checked items are struck through', (tester) async {
    await pumpThemed(
      tester,
      ChecklistRow(label: 'Finished', checked: true, onChanged: (_) {}),
    );
    final text = tester.widget<Text>(find.text('Finished'));
    expect(text.style!.decoration, TextDecoration.lineThrough);
  });

  testWidgets('shows optional time and priority dot', (tester) async {
    await pumpThemed(
      tester,
      ChecklistRow(
        label: 'Practice',
        checked: false,
        time: '5:00 PM',
        priority: Priority.high,
        onChanged: (_) {},
      ),
    );
    expect(find.text('5:00 PM'), findsOneWidget);
    expect(find.byType(PriorityDot), findsOneWidget);
  });

  testWidgets('screen readers hear label, priority and checked state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpThemed(
      tester,
      ChecklistRow(
        label: 'Pay bill',
        checked: false,
        priority: Priority.high,
        onChanged: (_) {},
      ),
    );
    final node = tester.getSemantics(find.byType(ChecklistRow));
    expect(node.label, contains('Pay bill'));
    expect(node.label, contains('High priority'));
    expect(
      node.getSemanticsData().flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    handle.dispose();
  });

  testWidgets('disabled when onChanged is null', (tester) async {
    await pumpThemed(
      tester,
      const ChecklistRow(label: 'Read only', checked: false, onChanged: null),
    );
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
  });
}
