import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';

/// One of the categories a new planner starts with.
typedef DefaultCategory = ({
  PlannerCategory color,
  String icon,
  String? section,
});

/// Adds the default categories (Work, Family, ... Home) to a new planner.
///
/// "New" means: in device-only mode, a planner this device hasn't set up
/// before; with a server, an account the server has never had a category
/// for (deleted ones count, so deleting them all doesn't bring them back).
///
/// Never duplicated across devices: each default category's id is worked
/// out from the owner and its name, so two devices seeding one new account
/// make the same records, and syncing merges them. They carry the fixed
/// [generatedRecordTime], so any rename or deletion a person made wins.
class DefaultCategories implements PlannerSetup {
  const DefaultCategories();

  /// The defaults, in order. Each uses its theme category color.
  static const List<DefaultCategory> all = [
    (color: PlannerCategory.work, icon: 'work', section: 'work'),
    (color: PlannerCategory.family, icon: 'family_restroom', section: 'family'),
    (color: PlannerCategory.appointments, icon: 'event', section: null),
    (color: PlannerCategory.sports, icon: 'sports_soccer', section: null),
    (color: PlannerCategory.personal, icon: 'person', section: 'personal'),
    (color: PlannerCategory.school, icon: 'school', section: null),
    (color: PlannerCategory.holidays, icon: 'celebration', section: null),
    (color: PlannerCategory.health, icon: 'favorite', section: null),
    (color: PlannerCategory.finance, icon: 'savings', section: null),
    (color: PlannerCategory.home, icon: 'home', section: 'home'),
  ];

  /// Remembers which owner this device has set up (device-only mode).
  static const seededKey = 'default_categories_owner';

  /// The id of a default category for [owner].
  static String idFor(String owner, PlannerCategory category) =>
      derivedId('default-category:$owner:${category.name}');

  @override
  Future<void> plannerReady(PlannerReady ready) => ready.writer.transaction(() async {
    final db = ready.db;
    final owner = ready.ownerId;
    if (await db.readMeta(seededKey) == owner) return;
    final hasAny = await db.categories.count().getSingle() > 0;
    final isNew = !hasAny && !(ready.server && await ready.serverEverHad('categories'));
    if (isNew) {
      for (final (index, category) in all.indexed) {
        final id = idFor(owner, category.color);
        final exists =
            await (db.select(db.categories)..where((c) => c.id.equals(id)))
                .getSingleOrNull();
        if (exists != null) continue;
        await ready.writer.insert(
          db.categories,
          CategoriesCompanion(
            name: Value(category.color.label),
            color: Value(category.color.name),
            icon: Value(category.icon),
            section: Value(category.section),
            sort: Value(index),
          ),
          id: id,
          clientUpdated: generatedRecordTime,
        );
      }
    }
    await db.writeMeta(seededKey, owner);
  });

  /// A device-only planner moving to an account: its default categories
  /// take the ids they would have had in that account, so merging into an
  /// account that has its own defaults doesn't make two of each. Tasks
  /// follow their category to the new id.
  @override
  Future<void> ownerChanged(
    AppDatabase db, {
    required String from,
    required String to,
  }) async {
    for (final category in all) {
      final oldId = idFor(from, category.color);
      final newId = idFor(to, category.color);
      await db.customUpdate(
        'UPDATE categories SET id = ? WHERE id = ?',
        variables: [Variable<String>(newId), Variable<String>(oldId)],
        updates: {db.categories},
        updateKind: UpdateKind.update,
      );
      await db.customUpdate(
        'UPDATE tasks SET category = ? WHERE category = ?',
        variables: [Variable<String>(newId), Variable<String>(oldId)],
        updates: {db.tasks},
        updateKind: UpdateKind.update,
      );
    }
    if (await db.readMeta(seededKey) == from) await db.writeMeta(seededKey, to);
  }
}
