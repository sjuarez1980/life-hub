import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/features/settings/calendar_settings_card.dart';

import '../../helpers/fake_sync_backend.dart';
import '../../helpers/pump_app.dart';

void main() {
  test('hours read as people say them', () {
    expect(CalendarSettingsCard.hourLabel(0), 'Midnight');
    expect(CalendarSettingsCard.hourLabel(6), '6 AM');
    expect(CalendarSettingsCard.hourLabel(12), 'Noon');
    expect(CalendarSettingsCard.hourLabel(22), '10 PM');
    expect(CalendarSettingsCard.hourLabel(24), 'Midnight');
  });

  testWidgets('the daily schedule hours are chosen in Settings', (
    tester,
  ) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(
      tester,
      width: TestWidths.compact,
      height: 1200,
      database: db,
      location: '/settings',
    );
    await tester.ensureVisible(find.text(CalendarSettingsCard.dayHoursLabel));
    await tester.pumpAndSettle();
    expect(find.text('6 AM'), findsOneWidget);
    expect(find.text('10 PM'), findsOneWidget);

    await tester.tap(find.text('6 AM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8 AM').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 PM').last);
    await tester.pumpAndSettle();

    final row = (await tester.runAsync(
      () => db.select(db.userSettings).getSingle(),
    ))!;
    expect((row.dayStart, row.dayEnd), ('08:00', '18:00'));
    expect(find.text('8 AM'), findsOneWidget);
    expect(find.text('6 PM'), findsOneWidget);
  });
}
