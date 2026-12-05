import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/core/sync/planner_setup.dart';

/// Reads and saves daily notes: one record per day, worked out from the
/// owner and the date, so two devices writing the same day write the same
/// record (the newer edit wins). Nothing is saved until something is
/// written for the day.
class DailyNoteRepository {
  DailyNoteRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// The longest a reminder for tomorrow may be.
  static const reminderMaxLength = 200;

  /// The id of [owner]'s notes for [date].
  static String idFor(String owner, LocalDate date) =>
      derivedId('daily-note:$owner:$date');

  /// The notes for [date], or null when nothing is written for it.
  Stream<DailyNoteRecord?> watch(LocalDate date) =>
      _query(date).watchSingleOrNull();

  Future<DailyNoteRecord?> find(LocalDate date) =>
      _query(date).getSingleOrNull();

  // Newest first, in case two records ever exist for one day.
  SimpleSelectStatement<$DailyNotesTable, DailyNoteRecord> _query(
    LocalDate date,
  ) => _db.select(_db.dailyNotes)
    ..where((n) => n.date.equals(date.toString()) & n.deleted.equals(false))
    ..orderBy([
      (n) => OrderingTerm.desc(n.clientUpdated),
      (n) => OrderingTerm.asc(n.id),
    ])
    ..limit(1);

  Future<void> setIntention(LocalDate date, String intention) =>
      _save(date, DailyNotesCompanion(intention: Value(_text(intention))));

  Future<void> setNotes(LocalDate date, String notes) =>
      _save(date, DailyNotesCompanion(notes: Value(_text(notes))));

  /// Adds a reminder for the day after [date]. Blank text adds nothing.
  Future<void> addReminder(LocalDate date, String text) {
    final reminder = text.trim();
    if (reminder.isEmpty) return Future.value();
    if (reminder.length > reminderMaxLength) {
      throw ArgumentError(
        'A reminder can be at most $reminderMaxLength characters.',
      );
    }
    return _writer.transaction(() async {
      final current = (await find(date))?.tomorrowReminders ?? const <String>[];
      await _save(
        date,
        DailyNotesCompanion(tomorrowReminders: Value([...current, reminder])),
      );
    });
  }

  /// Removes the reminder at [index] from the ones written on [date].
  Future<void> removeReminder(LocalDate date, int index) => _writer.transaction(
    () async {
      final current = (await find(date))?.tomorrowReminders ?? const <String>[];
      if (index < 0 || index >= current.length) return;
      await _save(
        date,
        DailyNotesCompanion(
          tomorrowReminders: Value([...current]..removeAt(index)),
        ),
      );
    },
  );

  static String? _text(String value) =>
      value.trim().isEmpty ? null : value.trim();

  Future<void> _save(LocalDate date, DailyNotesCompanion changes) =>
      _writer.transaction(() async {
        final existing = await find(date);
        if (existing != null) {
          await _writer.update(_db.dailyNotes, existing.id, changes);
        } else {
          await _writer.put(
            _db.dailyNotes,
            idFor(_writer.ownerId, date),
            changes.copyWith(date: Value(date)),
          );
        }
      });
}

/// Keeps daily note ids in step with their owner when a device-only
/// planner moves to an account (see DailyNoteRepository.idFor).
class DailyNoteSetup implements PlannerSetup {
  const DailyNoteSetup();

  @override
  Future<void> plannerReady(PlannerReady ready) async {}

  @override
  Future<void> ownerChanged(
    AppDatabase db, {
    required String from,
    required String to,
  }) async {
    for (final note in await db.select(db.dailyNotes).get()) {
      final oldId = DailyNoteRepository.idFor(from, note.date);
      if (note.id != oldId) continue;
      await db.customUpdate(
        'UPDATE daily_notes SET id = ? WHERE id = ?',
        variables: [
          Variable<String>(DailyNoteRepository.idFor(to, note.date)),
          Variable<String>(oldId),
        ],
        updates: {db.dailyNotes},
        updateKind: UpdateKind.update,
      );
    }
  }
}
