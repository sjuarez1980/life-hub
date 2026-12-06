import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/app/providers.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/features/family/data/activity_repository.dart';
import 'package:life_hub/features/family/data/family_repository.dart';

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
    files: ref.watch(fileStoreProvider),
  ),
);

/// Everyone in the family, in their order.
final familyMembersProvider =
    StreamProvider.autoDispose<List<FamilyMemberRecord>>(
      (ref) => ref.watch(familyRepositoryProvider).watchMembers(),
    );

final familyMemberProvider = StreamProvider.autoDispose
    .family<FamilyMemberRecord?, String>(
      (ref, id) => ref.watch(familyRepositoryProvider).watchMember(id),
    );

/// A member's photo bytes, by (member id, stored photo name): a new photo
/// has a new name, so it is fetched again. Null when there is none or it
/// can't be fetched right now.
final familyPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List?, (String, String)>((ref, key) async {
      final (id, photo) = key;
      if (photo.isEmpty) return null;
      final member = await ref.read(familyRepositoryProvider).find(id);
      return member == null
          ? null
          : ref.read(familyRepositoryProvider).photoBytes(member);
    });

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => ActivityRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(localWriterProvider),
  ),
);

/// One person's activity seasons, latest first.
final personActivitiesProvider = StreamProvider.autoDispose
    .family<List<ActivityRecord>, String>(
      (ref, personId) =>
          ref.watch(activityRepositoryProvider).watchForPerson(personId),
    );
