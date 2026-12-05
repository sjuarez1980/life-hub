@Tags(['server'])
library;

import 'package:test/test.dart';

import 'support/pb.dart';

/// Note attachments are protected files: only their owner, signed in, can
/// download them. Another account, or someone with no session, can't fetch
/// the file even with its exact URL.
void main() {
  const records = '/api/collections/note_attachments/records';
  final photo = List<int>.generate(2048, (i) => i % 251);

  late Pb superuser;
  late TestUser a;
  late TestUser b;
  late String id;
  late String fileName;

  String now() => DateTime.now().toUtc().toIso8601String();

  /// A short-lived file token for [user]'s own session.
  Future<String> fileToken(TestUser user) async {
    final res = await user.client.post('/api/files/token', {});
    expect(res.status, 200, reason: '$res');
    return res.json['token']! as String;
  }

  String fileUrl() => '/api/files/note_attachments/$id/$fileName';

  setUpAll(() async {
    superuser = await Pb.superuser(PbConfig.load());
    a = await TestUser.create(superuser, 'files-a');
    b = await TestUser.create(superuser, 'files-b');
    final made = await a.client.upload(
      'POST',
      records,
      {
        'owner': a.id,
        'client_updated': now(),
        'note_id': 'noteaaaaaaaaaa1',
        'name': 'receipt.png',
        'mime_type': 'image/png',
        'size': '${photo.length}',
      },
      fileField: 'file',
      fileName: 'receipt.png',
      bytes: photo,
    );
    expect(made.status, 200, reason: '$made');
    id = made.json['id']! as String;
    fileName = made.json['file']! as String;
    expect(fileName, isNotEmpty);
  });

  tearDownAll(() async {
    await a.delete(superuser);
    await b.delete(superuser);
  });

  test('the owner downloads the file with their file token', () async {
    final (status, bytes) = await a.client.anonymous.download(fileUrl(), {
      'token': await fileToken(a),
    });
    expect(status, 200);
    expect(bytes, photo);
  });

  test('without a token the file is refused, even to the owner', () async {
    final (anonymous, _) = await a.client.anonymous.download(fileUrl());
    expect(anonymous, isNot(200));
    final (signedIn, _) = await a.client.download(fileUrl());
    expect(signedIn, isNot(200), reason: 'protected files need a file token');
  });

  test("another account can't fetch the file with its own token", () async {
    final (status, bytes) = await b.client.anonymous.download(fileUrl(), {
      'token': await fileToken(b),
    });
    expect(status, isNot(200));
    expect(bytes, isNot(photo));
  });

  test("another account can't see or change the record", () async {
    final list = await b.client.get(records);
    expect(list.items.map((r) => r['id']), isNot(contains(id)));
    expect((await b.client.get('$records/$id')).status, 404);
    final replaced = await b.client.upload(
      'PATCH',
      '$records/$id',
      {'client_updated': now()},
      fileField: 'file',
      fileName: 'swap.png',
      bytes: [1, 2, 3],
    );
    expect(replaced.status, 404);
  });

  test('a file over 20 MB is refused', () async {
    final res = await a.client.upload(
      'POST',
      records,
      {
        'owner': a.id,
        'client_updated': now(),
        'note_id': 'noteaaaaaaaaaa1',
        'name': 'huge.bin',
      },
      fileField: 'file',
      fileName: 'huge.bin',
      bytes: List<int>.filled(20 * 1024 * 1024 + 1, 0),
    );
    expect(res.status, 400);
  });

  test('a deleted attachment loses its file', () async {
    final res = await a.client.patch('$records/$id', {
      'deleted': true,
      'client_updated': now(),
    });
    expect(res.status, 200, reason: '$res');
    expect(res.json['file'], '');
    final (status, _) = await a.client.anonymous.download(fileUrl(), {
      'token': await fileToken(a),
    });
    expect(status, isNot(200));
  });

  test('notes keep their links as JSON', () async {
    final links = [
      {'type': 'task', 'id': 'taskaaaaaaaaaa1'},
      {'type': 'event', 'id': 'evntaaaaaaaaaa1'},
    ];
    final res = await a.client.post('/api/collections/notes/records', {
      'owner': a.id,
      'client_updated': now(),
      'title': 'Plumber quote',
      'links': links,
    });
    expect(res.status, 200, reason: '$res');
    expect(res.json['links'], links);
  });
}
