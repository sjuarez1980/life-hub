import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/sync/sync_backend.dart';

/// Columns that exist only on the device and are never sent.
const localOnlyColumns = {'server_updated', 'sync_state'};

/// A local record: column name to Dart value (String, int, double, bool,
/// DateTime in UTC, or null).
typedef LocalRecord = Map<String, Object?>;

/// Moves records between a synced table and the server's JSON, for any
/// table that follows the OwnedRecord convention. Local column names are
/// the server's field names, so no per-table code is needed.
class RecordCodec {
  const RecordCodec(this._db);

  final AppDatabase _db;

  /// The row with [id] in [table], or null.
  Future<LocalRecord?> read(TableInfo<Table, Object?> table, String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM ${_quote(table.actualTableName)} WHERE id = ?',
          variables: [Variable<String>(id)],
          readsFrom: {table},
        )
        .get();
    if (rows.isEmpty) return null;
    final row = rows.single;
    return {
      for (final column in table.$columns)
        column.name: row.readNullableWithType(column.type, column.name),
    };
  }

  /// The JSON to send for [local]: without device-only columns, and without
  /// file fields (files go up separately, see SyncBackend.uploadFile). An
  /// empty file field is sent, so removing a file removes it on the server.
  ServerRecord toServer(TableInfo<Table, Object?> table, LocalRecord local) {
    final files = AppDatabase.fileFields[table.actualTableName] ?? const {};
    final json = AppDatabase.jsonFields[table.actualTableName] ?? const {};
    return {
      for (final column in table.$columns)
        if (!localOnlyColumns.contains(column.name) &&
            !(files.contains(column.name) && (local[column.name] ?? '') != '') &&
            column.type != DriftSqlType.blob)
          column.name: json.contains(column.name)
              ? _decodeJson(local[column.name])
              : _toJson(local[column.name]),
    };
  }

  /// The local values for a server [record], marked as synced.
  LocalRecord fromServer(TableInfo<Table, Object?> table, ServerRecord record) {
    final serverUpdated = parseServerTime(record['updated']);
    final json = AppDatabase.jsonFields[table.actualTableName] ?? const {};
    final values = <String, Object?>{};
    for (final column in table.$columns) {
      final name = column.name;
      if (localOnlyColumns.contains(name) || !record.containsKey(name)) continue;
      values[name] = json.contains(name)
          ? _encodeJson(column, record[name])
          : _fromJson(column, record[name]);
    }
    // A record made outside the app (for example in the PocketBase
    // dashboard) may have no client_updated; use the server's time.
    values['client_updated'] ??= serverUpdated;
    values['server_updated'] = serverUpdated;
    values['sync_state'] = SyncState.synced.name;
    return values;
  }

  /// Inserts [values] into [table], or updates the row with the same id.
  Future<void> write(TableInfo<Table, Object?> table, LocalRecord values) {
    final names = values.keys.toList();
    final quoted = names.map(_quote).join(', ');
    final marks = List.filled(names.length, '?').join(', ');
    final updates = names
        .where((n) => n != 'id')
        .map((n) => '${_quote(n)} = excluded.${_quote(n)}')
        .join(', ');
    return _db.customUpdate(
      'INSERT INTO ${_quote(table.actualTableName)} ($quoted) VALUES ($marks) '
      'ON CONFLICT(id) DO UPDATE SET $updates',
      variables: [for (final n in names) Variable<Object>(values[n])],
      updates: {table},
      updateKind: UpdateKind.insert,
    );
  }

  /// Updates columns of the row with [id]. Returns how many rows changed.
  Future<int> update(
    TableInfo<Table, Object?> table,
    String id,
    LocalRecord values,
  ) {
    final names = values.keys.toList();
    return _db.customUpdate(
      'UPDATE ${_quote(table.actualTableName)} SET '
      '${names.map((n) => '${_quote(n)} = ?').join(', ')} WHERE id = ?',
      variables: [
        for (final n in names) Variable<Object>(values[n]),
        Variable<String>(id),
      ],
      updates: {table},
      updateKind: UpdateKind.update,
    );
  }

  /// Deletes the row with [id].
  Future<int> deleteRow(TableInfo<Table, Object?> table, String id) =>
      _db.customUpdate(
        'DELETE FROM ${_quote(table.actualTableName)} WHERE id = ?',
        variables: [Variable<String>(id)],
        updates: {table},
        updateKind: UpdateKind.delete,
      );

  static String _quote(String name) => '"${name.replaceAll('"', '""')}"';

  static GeneratedColumn<String> idColumn(TableInfo<Table, Object?> table) =>
      table.columnsByName['id']! as GeneratedColumn<String>;

  static GeneratedColumn<bool> deletedColumn(TableInfo<Table, Object?> table) =>
      table.columnsByName['deleted']! as GeneratedColumn<bool>;

  static Object? _toJson(Object? value) => switch (value) {
    DateTime() => formatServerTime(value),
    _ => value,
  };

  /// Local JSON text to the value the server expects.
  static Object? _decodeJson(Object? value) =>
      value is String && value.isNotEmpty ? jsonDecode(value) : null;

  /// A server JSON value to local JSON text. The server sends null for an
  /// empty JSON field; a non-null column gets its default instead.
  static Object? _encodeJson(GeneratedColumn<Object> column, Object? value) {
    if (value != null) return jsonEncode(value);
    if (column.$nullable) return null;
    final fallback = column.defaultValue;
    return fallback is Constant<String> ? fallback.value : 'null';
  }

  static Object? _fromJson(GeneratedColumn<Object> column, Object? value) {
    switch (column.type) {
      case DriftSqlType.dateTime:
        return parseServerTime(value);
      case DriftSqlType.bool:
        return value == true;
      case DriftSqlType.int:
      case DriftSqlType.bigInt:
        return value is num ? value.toInt() : (column.$nullable ? null : 0);
      case DriftSqlType.double:
        return value is num ? value.toDouble() : (column.$nullable ? null : 0.0);
      case DriftSqlType.string:
        // File fields with one file arrive as a name; empty as ''.
        final text = value is List
            ? (value.isEmpty ? '' : value.first.toString())
            : value?.toString() ?? '';
        // The server keeps an empty text field as ''; a nullable local
        // column means "none" with null. (Sent back, null becomes ''.)
        return column.$nullable && text.isEmpty ? null : text;
      default:
        return value;
    }
  }
}

/// A server time ("2026-12-04 10:20:00.123Z") as a UTC DateTime; null for
/// empty values.
DateTime? parseServerTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.parse(value).toUtc();
}

/// A UTC timestamp in the form the server accepts, to the millisecond.
String formatServerTime(DateTime time) => time.toUtc().toIso8601String();
