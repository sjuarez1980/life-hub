import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/capture/domain/repeat_choice.dart';
import 'package:life_hub/features/capture/widgets/editor_fields.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  // Thursday 10 December 2026: the 2nd Thursday of the month.
  final start = LocalDate(2026, 12, 10);

  /// Opens the picker and returns a getter for what it closed with.
  Future<RepeatChoice? Function()> open(
    WidgetTester tester, {
    RepeatChoice initial = RepeatChoice.never,
  }) async {
    RepeatChoice? result;
    await pumpThemed(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showDialog<RepeatChoice>(
            context: context,
            builder: (_) => RepeatPickerDialog(initial: initial, start: start),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  Future<void> choose(WidgetTester tester, String label) async {
    final chip = find.widgetWithText(ChoiceChip, label);
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> toggleDay(WidgetTester tester, String day) async {
    await tester.tap(find.widgetWithText(FilterChip, day));
    await tester.pumpAndSettle();
  }

  Future<void> done(WidgetTester tester) => tapText(tester, 'Done');

  testWidgets('every option is offered', (tester) async {
    await open(tester);
    for (final kind in RepeatKind.values) {
      expect(find.widgetWithText(ChoiceChip, kind.label), findsOneWidget);
    }
  });

  for (final (label, rule) in [
    ('Never', null),
    ('Daily', 'RRULE:FREQ=DAILY'),
    ('Weekdays', 'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR'),
    ('Weekly', 'RRULE:FREQ=WEEKLY;BYDAY=TH'),
    ('Monthly', 'RRULE:FREQ=MONTHLY;BYMONTHDAY=10'),
    ('Yearly', 'RRULE:FREQ=YEARLY'),
  ]) {
    testWidgets('$label writes $rule', (tester) async {
      final result = await open(
        tester,
        initial: const RepeatChoice(kind: RepeatKind.daily),
      );
      await choose(tester, label);
      await done(tester);
      expect(result()?.toRule(start), rule);
    });
  }

  testWidgets('Weekly on chosen days', (tester) async {
    final result = await open(tester);
    await choose(tester, 'Weekly');
    // Thursday starts chosen; add Monday, drop Thursday, add Friday.
    for (final day in ['Mon', 'Thu', 'Fri']) {
      await toggleDay(tester, day);
    }
    expect(find.text('Weekly on Mon, Fri'), findsOneWidget);
    await done(tester);
    expect(result()!.toRule(start), 'RRULE:FREQ=WEEKLY;BYDAY=MO,FR');
  });

  testWidgets('the last weekly day cannot be unchosen', (tester) async {
    final result = await open(tester);
    await choose(tester, 'Weekly');
    await toggleDay(tester, 'Thu');
    await done(tester);
    expect(result()!.toRule(start), 'RRULE:FREQ=WEEKLY;BYDAY=TH');
  });

  testWidgets('Monthly on the 2nd Thursday', (tester) async {
    final result = await open(tester);
    await choose(tester, 'Monthly');
    await tapText(tester, 'on the 2nd Thu');
    await done(tester);
    expect(result()!.toRule(start), 'RRULE:FREQ=MONTHLY;BYDAY=2TH');
  });

  testWidgets('Custom: every 2 weeks on Tue and Thu, 5 times', (tester) async {
    final result = await open(tester);
    await choose(tester, 'Custom');
    await tester.enterText(find.widgetWithText(TextField, 'Number'), '2');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<RepeatUnit>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('weeks').last);
    await tester.pumpAndSettle();
    await toggleDay(tester, 'Tue');
    await tapText(tester, 'After');
    await tester.enterText(find.widgetWithText(TextField, 'Times'), '5');
    await tester.pumpAndSettle();
    await done(tester);
    expect(
      result()!.toRule(start),
      'RRULE:FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH;COUNT=5',
    );
  });

  testWidgets('Custom with a bad number explains and cannot be saved', (
    tester,
  ) async {
    final result = await open(tester);
    await choose(tester, 'Custom');
    await tester.enterText(find.widgetWithText(TextField, 'Number'), '0');
    await tester.pumpAndSettle();
    expect(find.text('Repeat every 1 to 999.'), findsOneWidget);
    final doneButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Done'),
    );
    expect(doneButton.onPressed, isNull);
    await tapText(tester, 'Cancel');
    expect(result(), isNull);
  });

  testWidgets('an existing rule opens on its option', (tester) async {
    final result = await open(
      tester,
      initial: RepeatChoice.fromRule('RRULE:FREQ=MONTHLY;BYDAY=2TH', start),
    );
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Monthly'),
    );
    expect(chip.selected, isTrue);
    await done(tester);
    expect(result()!.toRule(start), 'RRULE:FREQ=MONTHLY;BYDAY=2TH');
  });
}
