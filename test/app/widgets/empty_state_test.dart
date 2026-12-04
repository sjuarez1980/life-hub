import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/app/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_themed.dart';

void main() {
  testWidgets('shows icon, message and action', (tester) async {
    var taps = 0;
    await pumpThemed(
      tester,
      EmptyState(
        icon: Icons.event_note,
        message: 'No events yet.',
        actionLabel: 'Add event',
        onAction: () => taps++,
      ),
    );
    expect(find.byIcon(Icons.event_note), findsOneWidget);
    expect(find.text('No events yet.'), findsOneWidget);
    await tester.tap(find.text('Add event'));
    expect(taps, 1);
  });

  testWidgets('action is optional', (tester) async {
    await pumpThemed(
      tester,
      const EmptyState(icon: Icons.notes, message: 'Nothing here.'),
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  test('label without callback is rejected', () {
    expect(
      () => EmptyState(icon: Icons.notes, message: 'x', actionLabel: 'Add'),
      throwsAssertionError,
    );
  });
}
