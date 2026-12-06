import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/core/ids.dart';
import 'package:life_hub/core/sync/local_writer.dart';
import 'package:life_hub/features/household/domain/routine_logic.dart';

/// Reads and changes household routines and the days they were done.
/// Reads come only from the local database; changes go through
/// [LocalWriter], so they sync.
class RoutineRepository {
  RoutineRepository(this._db, this._writer);

  final AppDatabase _db;
  final LocalWriter _writer;

  /// The id of [routineId]'s completion on [day], worked out from both so
  /// a day is recorded once, whichever device ticks it.
  static String completionId(String routineId, LocalDate day) =>
      derivedId('routine-done:$routineId:$day');

  /// Every routine, in its order, then by name.
  Stream<List<RoutineRecord>> watchRoutines() =>
      (_db.select(_db.routines)
            ..where((r) => r.deleted.equals(false))
            ..orderBy([
              (r) => OrderingTerm.asc(r.sortOrder),
              (r) => OrderingTerm.asc(r.name),
              (r) => OrderingTerm.asc(r.id),
            ]))
          .watch();

  Future<RoutineRecord?> find(String id) => (_db.select(
    _db.routines,
  )..where((r) => r.id.equals(id) & r.deleted.equals(false))).getSingleOrNull();

  /// Every day any routine was done.
  Stream<List<RoutineCompletionRecord>> watchCompletions() =>
      (_db.select(_db.routineCompletions)..where((c) => c.deleted.equals(false))).watch();

  /// Adds a routine and returns its id. Needs a name; a weekly routine
  /// needs at least one day.
  Future<String> add(RoutinesCompanion values) async {
    final clean = _check(values, null);
    final last =
        await (_db.selectOnly(_db.routines)
              ..addColumns([_db.routines.sortOrder.max()])
              ..where(_db.routines.deleted.equals(false)))
            .map((row) => row.read(_db.routines.sortOrder.max()))
            .getSingle();
    return _writer.insert(_db.routines, clean.copyWith(sortOrder: Value((last ?? 0) + 1)));
  }

  /// Changes some fields of a routine.
  Future<void> edit(String id, RoutinesCompanion changes) async {
    final current = await find(id);
    if (current == null) throw StateError('No routine $id.');
    await _writer.update(_db.routines, id, _check(changes, current));
  }

  /// Deletes a routine and its history.
  Future<void> delete(String id) => _writer.transaction(() async {
    final done = await (_db.select(
      _db.routineCompletions,
    )..where((c) => c.routineId.equals(id) & c.deleted.equals(false))).get();
    for (final c in done) {
      await _writer.delete(_db.routineCompletions, c.id);
    }
    await _writer.delete(_db.routines, id);
  });

  /// Records that [routineId] was done on [day] (once per day).
  Future<void> complete(String routineId, LocalDate day) => _writer.put(
    _db.routineCompletions,
    completionId(routineId, day),
    RoutineCompletionsCompanion(routineId: Value(routineId), date: Value(day)),
  );

  /// Takes back [routineId]'s completion on [day], if there is one.
  Future<void> uncomplete(String routineId, LocalDate day) async {
    final id = completionId(routineId, day);
    final live = await (_db.select(
      _db.routineCompletions,
    )..where((c) => c.id.equals(id) & c.deleted.equals(false))).getSingleOrNull();
    if (live != null) await _writer.delete(_db.routineCompletions, id);
  }

  /// Ticks or unticks [routineId] on [day].
  Future<void> setDone(String routineId, LocalDate day, bool done) =>
      done ? complete(routineId, day) : uncomplete(routineId, day);

  /// [values] with the name trimmed, days and seasons tidied, and checked.
  /// [current] is the saved routine when editing.
  static RoutinesCompanion _check(RoutinesCompanion values, RoutineRecord? current) {
    var out = values;
    if (values.name.present || current == null) {
      final name = values.name.present ? values.name.value.trim() : '';
      if (name.isEmpty) throw ArgumentError('A routine needs a name.');
      out = out.copyWith(name: Value(name));
    }
    if (values.days.present) {
      out = out.copyWith(
        days: Value({...values.days.value.where((d) => d >= 1 && d <= 7)}.toList()..sort()),
      );
    }
    if (values.seasons.present) {
      final chosen = {for (final w in values.seasons.value) ?Season.fromWire(w)};
      out = out.copyWith(
        seasons: Value([
          for (final s in Season.values)
            if (chosen.contains(s)) s.wire,
        ]),
      );
    }
    if (values.dayOfMonth.present) {
      final day = values.dayOfMonth.value;
      if (day != null && (day < 1 || day > 31)) {
        throw ArgumentError('The day of the month must be 1 to 31.');
      }
    }
    final frequency = out.frequency.present
        ? out.frequency.value
        : current?.frequency ?? RoutineFrequency.daily;
    final days = out.days.present ? out.days.value : current?.days ?? const <int>[];
    if (frequency == RoutineFrequency.weekly && days.isEmpty) {
      throw ArgumentError('A weekly routine needs at least one day.');
    }
    return out;
  }
}
