@Tags(['golden'])
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/calendar/calendar_providers.dart';
import 'package:life_hub/features/family/domain/family_hub.dart';
import 'package:life_hub/features/family/family_providers.dart';
import 'package:life_hub/features/family/widgets/family_hub_card.dart';
import 'package:life_hub/features/settings/data/user_settings_repository.dart';
import 'package:life_hub/features/tasks/task_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/calendar_fixtures.dart';
import '../../helpers/pump_themed.dart';

/// Pixel snapshots of the Dashboard's Family Hub card at the width it gets
/// in each window size (one, two and three Dashboard columns). Made on
/// Windows; regenerate with:
///   flutter test --update-goldens --tags golden
void main() {
  final today = LocalDate(2026, 12, 1);

  final corbin =
      testMember(
        id: 'person000000001',
        name: 'Corbin',
        birthday: LocalDate(2017, 3, 9),
        showAge: true,
      ).copyWith(
        nickname: const Value('Boob'),
        grade: const Value('4th Grade'),
        activities: ['BJJ'],
        dashboardFields: const Value({
          DashboardField.photo,
          DashboardField.nickname,
          DashboardField.age,
          DashboardField.grade,
          DashboardField.activities,
        }),
      );
  final avery =
      testMember(
        id: 'person000000002',
        name: 'Avery',
        birthday: LocalDate(2019, 6, 2),
        showAge: true,
      ).copyWith(
        nickname: const Value('Aves'),
        grade: const Value('2nd Grade'),
        activities: ['Cheer', 'BJJ'],
        dashboardFields: const Value({
          DashboardField.photo,
          DashboardField.nickname,
          DashboardField.age,
          DashboardField.grade,
          DashboardField.activities,
        }),
      );
  // A season under way adds "Baseball" to Corbin's activities.
  final baseball = ActivityRecord(
    id: 'actbaseball0001',
    owner: 'user00000000001',
    deleted: false,
    clientUpdated: DateTime.utc(2026, 11),
    syncState: SyncState.synced,
    personId: corbin.id,
    name: 'Baseball',
    seasonStart: LocalDate(2026, 11, 1),
    seasonEnd: LocalDate(2027, 1, 31),
    schedule: const [],
    reminderMinutes: const [],
  );

  // The card's width on a 400px phone, in two columns at 700px and in
  // three columns on a wide window.
  for (final (size, width) in [('compact', 368.0), ('medium', 322.0), ('expanded', 420.0)]) {
    testWidgets('Family Hub card, $size', (tester) async {
      tester.view.physicalSize = Size(width + 32, 520);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpThemed(
        tester,
        ProviderScope(
          overrides: [
            todayProvider.overrideWithValue(today),
            familyMembersProvider.overrideWith((ref) => Stream.value([corbin, avery])),
            allActivitiesProvider.overrideWith((ref) => Stream.value([baseball])),
            plannerSettingsProvider.overrideWith((ref) => Stream.value(const PlannerSettings())),
          ],
          child: SizedBox(
            width: width,
            child: const RepaintBoundary(key: Key('golden'), child: FamilyHubCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Corbin (Boob)'), findsOneWidget);
      expect(find.text('9 yrs • 4th Grade'), findsOneWidget);
      expect(find.text('BJJ • Baseball'), findsOneWidget);
      await expectLater(
        find.byKey(const Key('golden')),
        matchesGoldenFile('goldens/family_hub_card_$size.png'),
      );
    });
  }
}
