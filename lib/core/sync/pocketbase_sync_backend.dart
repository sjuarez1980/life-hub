import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:life_hub/core/sync/sync_backend.dart';
import 'package:pocketbase/pocketbase.dart';

/// Syncs with the self-hosted PocketBase server, using the signed-in client
/// from AuthController.
class PocketBaseSyncBackend implements SyncBackend {
  PocketBaseSyncBackend(this._pb);

  final PocketBase _pb;
  final _unsubscribers = <UnsubscribeFunc>[];

  @override
  bool get tracksChanges => true;

  @override
  Future<PushResult> push(String collection, ServerRecord record) async {
    final service = _pb.collection(collection);
    final id = record['id'] as String;
    final body = Map<String, dynamic>.of(record)..remove('id');

    Future<PushResult> update() async =>
        Pushed((await service.update(id, body: body)).toJson());

    try {
      return await update();
    } on ClientException catch (error) {
      if (error.statusCode == 409) {
        return StaleWrite(await _current(collection, id, error));
      }
      if (error.statusCode != 404) return _failure(error);
    }

    // Not on the server yet: create it with the id made on the device.
    try {
      return Pushed(
        (await service.create(body: {...body, 'id': id})).toJson(),
      );
    } on ClientException catch (error) {
      // "Already exists": an earlier attempt got through but its answer was
      // lost. Update it instead, once.
      if (!_idTaken(error)) return _failure(error);
    }
    try {
      return await update();
    } on ClientException catch (error) {
      if (error.statusCode == 409) {
        return StaleWrite(await _current(collection, id, error));
      }
      return _failure(error);
    }
  }

  @override
  Future<PullPage> pull(
    String collection,
    SyncCursor? after, {
    int limit = 200,
  }) async {
    final filter = after == null
        ? ''
        : _pb.filter(
            'updated > {:updated} || (updated = {:updated} && id > {:id})',
            {'updated': after.updated, 'id': after.id},
          );
    try {
      final page = await _pb
          .collection(collection)
          .getList(
            perPage: limit,
            filter: filter,
            sort: 'updated,id',
            skipTotal: true,
          );
      return PullPage(
        [for (final item in page.items) item.toJson()],
        hasMore: page.items.length == limit,
      );
    } on ClientException catch (error) {
      throw _connectionError(error) ?? error;
    }
  }

  @override
  Stream<String> changes(List<String> collections) {
    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () async {
        for (final name in collections) {
          try {
            final unsubscribe = await _pb
                .collection(name)
                .subscribe('*', (_) => controller.add(name));
            if (controller.isClosed) {
              await unsubscribe();
            } else {
              _unsubscribers.add(unsubscribe);
            }
          } on ClientException catch (error) {
            if (!controller.isClosed) controller.addError(error);
          }
        }
      },
      onCancel: () async {
        await _unsubscribeAll();
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<ServerRecord> uploadFile(FileUpload file) async {
    try {
      final record = await _pb
          .collection(file.collection)
          .update(
            file.recordId,
            files: [
              http.MultipartFile.fromBytes(
                file.field,
                file.bytes,
                filename: file.fileName,
              ),
            ],
          );
      return record.toJson();
    } on ClientException catch (error) {
      throw _connectionError(error) ?? error;
    }
  }

  @override
  Future<Uint8List> downloadFile(
    String collection,
    String recordId,
    String fileName,
  ) async {
    try {
      final token = await _pb.files.getToken();
      final record = RecordModel({'id': recordId, 'collectionName': collection});
      final url = _pb.files.getURL(record, fileName, token: token);
      final client = _pb.httpClientFactory();
      try {
        final response = await client.get(url);
        if (response.statusCode != 200) {
          throw ClientException(url: url, statusCode: response.statusCode);
        }
        return response.bodyBytes;
      } finally {
        client.close();
      }
    } on ClientException catch (error) {
      throw _connectionError(error) ?? error;
    } on http.ClientException catch (error) {
      throw SyncOffline(error);
    }
  }

  @override
  Future<bool> hasAnyData(List<String> collections) async {
    for (final name in collections) {
      try {
        final page = await _pb
            .collection(name)
            .getList(perPage: 1, filter: 'deleted = false', skipTotal: true);
        if (page.items.isNotEmpty) return true;
      } on ClientException catch (error) {
        throw _connectionError(error) ?? error;
      }
    }
    return false;
  }

  @override
  Future<void> close() => _unsubscribeAll();

  Future<void> _unsubscribeAll() async {
    final all = List.of(_unsubscribers);
    _unsubscribers.clear();
    for (final unsubscribe in all) {
      try {
        await unsubscribe();
      } on Object {
        // Already disconnected.
      }
    }
  }

  Future<ServerRecord> _current(
    String collection,
    String id,
    ClientException original,
  ) async {
    try {
      return (await _pb.collection(collection).getOne(id)).toJson();
    } on ClientException catch (error) {
      throw _connectionError(error) ?? original;
    }
  }

  static bool _idTaken(ClientException error) {
    if (error.statusCode != 400) return false;
    final data = error.response['data'];
    return data is Map && data.containsKey('id');
  }

  /// Network trouble or an expired session become sync exceptions; other
  /// refusals become [Rejected].
  static PushResult _failure(ClientException error) {
    final connection = _connectionError(error);
    if (connection != null) throw connection;
    final message = error.response['message'];
    return Rejected(
      message is String && message.isNotEmpty
          ? message
          : 'The server refused this change (${error.statusCode}).',
    );
  }

  static Exception? _connectionError(ClientException error) {
    if (error.statusCode == 0 || error.isAbort) return SyncOffline(error);
    if (error.statusCode == 401) return const SyncUnauthorized();
    // Server overloaded or restarting: treat like being offline.
    if (error.statusCode >= 500 || error.statusCode == 429) {
      return SyncOffline(error);
    }
    return null;
  }
}
