import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Settings for the local server, from environment variables or, failing
/// that, the gitignored `backend/.env.local` file.
class PbConfig {
  PbConfig({
    required this.url,
    required this.superuserEmail,
    required this.superuserPassword,
  });

  factory PbConfig.load() {
    final file = File('../.env.local');
    final fromFile = <String, String>{};
    if (file.existsSync()) {
      for (final line in file.readAsLinesSync()) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final eq = trimmed.indexOf('=');
        if (eq > 0) {
          fromFile[trimmed.substring(0, eq)] = trimmed.substring(eq + 1);
        }
      }
    }
    String? read(String key) => Platform.environment[key] ?? fromFile[key];

    final email = read('PB_SUPERUSER_EMAIL');
    final password = read('PB_SUPERUSER_PASSWORD');
    if (email == null || password == null) {
      throw StateError(
        'Set PB_SUPERUSER_EMAIL and PB_SUPERUSER_PASSWORD (environment or '
        'backend/.env.local; see backend/.env.example).',
      );
    }
    return PbConfig(
      url: read('PB_URL') ?? 'http://127.0.0.1:8090',
      superuserEmail: email,
      superuserPassword: password,
    );
  }

  final String url;
  final String superuserEmail;
  final String superuserPassword;
}

/// A response: status code plus decoded JSON body (empty map when none).
class PbResponse {
  PbResponse(this.status, this.json);

  final int status;
  final Map<String, Object?> json;

  bool get ok => status >= 200 && status < 300;

  /// The `items` of a list response.
  List<Map<String, Object?>> get items =>
      (json['items']! as List<Object?>).cast<Map<String, Object?>>();

  @override
  String toString() => 'PbResponse($status, $json)';
}

/// A minimal PocketBase REST client, signed in as one identity (or none).
class Pb {
  Pb(this.baseUrl, {this.token});

  final String baseUrl;
  final String? token;

  /// A client with no credentials.
  Pb get anonymous => Pb(baseUrl);

  static Future<Pb> superuser(PbConfig config) async {
    final res = await Pb(config.url).post(
      '/api/collections/_superusers/auth-with-password',
      {'identity': config.superuserEmail, 'password': config.superuserPassword},
    );
    if (!res.ok) {
      throw StateError('Superuser sign-in failed: $res');
    }
    return Pb(config.url, token: res.json['token']! as String);
  }

  Future<Pb> signInAsUser(String email, String password) async {
    final res = await post(
      '/api/collections/users/auth-with-password',
      {'identity': email, 'password': password},
    );
    if (!res.ok) throw StateError('User sign-in failed: $res');
    return Pb(baseUrl, token: res.json['token']! as String);
  }

  Future<PbResponse> get(String path, [Map<String, String>? query]) =>
      _send('GET', path, query: query);

  Future<PbResponse> post(String path, Map<String, Object?> body) =>
      _send('POST', path, body: body);

  Future<PbResponse> patch(String path, Map<String, Object?> body) =>
      _send('PATCH', path, body: body);

  Future<PbResponse> delete(String path) => _send('DELETE', path);

  /// Sends [fields] and one file as multipart form data (create or update).
  Future<PbResponse> upload(
    String method,
    String path,
    Map<String, String> fields, {
    required String fileField,
    required String fileName,
    required List<int> bytes,
  }) async {
    final request = http.MultipartRequest(method, Uri.parse('$baseUrl$path'))
      ..fields.addAll(fields)
      ..files.add(
        http.MultipartFile.fromBytes(fileField, bytes, filename: fileName),
      );
    if (token != null) request.headers['Authorization'] = token!;
    final streamed = await request.send();
    final text = await streamed.stream.bytesToString();
    final json = text.isEmpty
        ? <String, Object?>{}
        : jsonDecode(text) as Map<String, Object?>;
    return PbResponse(streamed.statusCode, json);
  }

  /// A GET that returns the status and raw bytes (for file downloads).
  Future<(int, List<int>)> download(
    String path, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final request = http.Request('GET', uri);
    if (token != null) request.headers['Authorization'] = token!;
    final streamed = await request.send();
    return (streamed.statusCode, await streamed.stream.toBytes());
  }

  Future<PbResponse> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final request = http.Request(method, uri);
    if (token != null) request.headers['Authorization'] = token!;
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final streamed = await request.send();
    final text = await streamed.stream.bytesToString();
    final json = text.isEmpty
        ? <String, Object?>{}
        : jsonDecode(text) as Map<String, Object?>;
    return PbResponse(streamed.statusCode, json);
  }
}

/// A throwaway test user created by a superuser.
class TestUser {
  TestUser(this.id, this.email, this.password, this.client);

  final String id;
  final String email;

  /// The password the superuser set (temporary, from the server's view).
  final String password;
  final Pb client;

  static final _random = Random.secure();

  static String newPassword() =>
      List.generate(24, (_) => _random.nextInt(36).toRadixString(36)).join();

  /// Creates a user with a unique email and signs in as them.
  static Future<TestUser> create(Pb superuser, String label) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final email = 'test-$label-$stamp@lifehub.test';
    final password = newPassword();
    final res = await superuser.post('/api/collections/users/records', {
      'email': email,
      'password': password,
      'passwordConfirm': password,
      'name': 'Test $label',
    });
    if (!res.ok) throw StateError('Could not create test user: $res');
    final client = await superuser.anonymous.signInAsUser(email, password);
    return TestUser(res.json['id']! as String, email, password, client);
  }

  /// Deletes the user (their owned records go with them).
  Future<void> delete(Pb superuser) async {
    await superuser.delete('/api/collections/users/records/$id');
  }
}
