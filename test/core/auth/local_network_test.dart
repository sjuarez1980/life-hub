import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:life_hub/core/auth/local_network.dart';

import '../../helpers/fake_pocketbase.dart';

class _Refusing implements LocalNetworkPermission {
  final asked = <String>[];

  @override
  Future<bool> ensureAllowedFor(String serverUrl) async {
    asked.add(serverUrl);
    return false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('local network addresses are recognised', () {
    for (final url in [
      'http://10.0.2.2:8090',
      'http://192.168.1.20:8090',
      'http://172.16.0.5',
      'http://172.31.255.1',
      'http://169.254.10.10',
      'https://nas.local',
      'https://planner.home.arpa',
      'http://[fd12:3456::1]:8090',
      'http://[fe80::1]',
    ]) {
      expect(isLocalNetworkAddress(url), isTrue, reason: url);
    }
    for (final url in [
      'http://127.0.0.1:8090',
      'https://planner.example.com',
      'http://172.32.0.1',
      'http://8.8.8.8',
      'http://[2001:db8::1]',
      'not a url',
    ]) {
      expect(isLocalNetworkAddress(url), isFalse, reason: url);
    }
  });

  group('Android bridge', () {
    const channel = MethodChannel(AndroidLocalNetworkPermission.channelName);
    late List<String> calls;

    void answer(Map<String, String> replies) {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return replies[call.method];
          });
    }

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    test('public servers never ask', () async {
      answer({'status': 'denied'});
      final ok = await AndroidLocalNetworkPermission().ensureAllowedFor(
        'https://planner.example.com',
      );
      expect(ok, isTrue);
      expect(calls, isEmpty);
    });

    test('already allowed: no prompt', () async {
      answer({'status': 'granted'});
      expect(
        await AndroidLocalNetworkPermission().ensureAllowedFor(testServer),
        isTrue,
      );
      expect(calls, ['status']);
    });

    test('asks once, and reports the answer', () async {
      answer({'status': 'denied', 'request': 'granted'});
      expect(
        await AndroidLocalNetworkPermission().ensureAllowedFor(testServer),
        isTrue,
      );
      expect(calls, ['status', 'request']);

      answer({'status': 'denied', 'request': 'denied'});
      expect(
        await AndroidLocalNetworkPermission().ensureAllowedFor(testServer),
        isFalse,
      );
    });
  });

  test('sign-in stops with a clear message when permission is refused', () async {
    final server = FakeServer();
    final refusing = _Refusing();
    final auth = fakeAuth(server: server, localNetwork: refusing);
    addTearDown(auth.dispose);
    await auth.init();

    await expectLater(
      auth.signIn(serverUrl: testServer, email: 'a@b.co', password: 'x'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          AuthFailure.localNetworkDenied,
        ),
      ),
    );
    expect(refusing.asked, [testServer]);
    expect(server.clients, isEmpty, reason: 'nothing was sent');
  });
}
