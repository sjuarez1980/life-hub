import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/server_address.dart';

void main() {
  const androidDebug = AppEnvironment(isWeb: false, isDebug: true);
  const webDebug = AppEnvironment(isWeb: true, isDebug: true);
  const releaseWithServer = AppEnvironment(
    isWeb: false,
    isDebug: false,
    releaseServerUrl: 'https://planner.example.com/',
  );
  const releaseWithoutServer = AppEnvironment(isWeb: false, isDebug: false);

  group('defaultUrl', () {
    test('debug Android: the emulator, or the PC on Wi-Fi', () {
      expect(ServerAddress.defaultUrl(androidDebug), 'http://10.0.2.2:8090');
      expect(
        ServerAddress.defaultUrl(
          androidDebug,
          target: DebugTarget.lan,
          lanHost: '192.168.1.20',
        ),
        'http://192.168.1.20:8090',
      );
      expect(
        ServerAddress.defaultUrl(androidDebug, target: DebugTarget.lan),
        isNull,
      );
    });

    test('debug web: this computer', () {
      expect(ServerAddress.defaultUrl(webDebug), 'http://127.0.0.1:8090');
    });

    test('release: SERVER_URL, or nothing until one is typed', () {
      expect(
        ServerAddress.defaultUrl(releaseWithServer),
        'https://planner.example.com',
      );
      expect(ServerAddress.defaultUrl(releaseWithoutServer), isNull);
    });
  });

  group('normalize', () {
    test('adds https and drops trailing slashes', () {
      expect(
        ServerAddress.normalize(' planner.example.com/ ', requireHttps: true),
        'https://planner.example.com',
      );
      expect(
        ServerAddress.normalize('https://x.example.com/pb/', requireHttps: true),
        'https://x.example.com/pb',
      );
    });

    test('release builds refuse plain http', () {
      expect(
        ServerAddress.normalize('http://planner.example.com', requireHttps: true),
        isNull,
      );
      expect(
        ServerAddress.normalize('http://192.168.1.20:8090', requireHttps: false),
        'http://192.168.1.20:8090',
      );
    });

    test('rejects things that are not server addresses', () {
      for (final bad in ['', '   ', 'ftp://x.com', 'https://', 'x.com?a=1', 'x.com#y']) {
        expect(ServerAddress.normalize(bad, requireHttps: false), isNull, reason: bad);
      }
    });
  });

  test('lanUrl adds the port unless given', () {
    expect(ServerAddress.lanUrl('192.168.1.5'), 'http://192.168.1.5:8090');
    expect(ServerAddress.lanUrl('192.168.1.5:9000'), 'http://192.168.1.5:9000');
    expect(ServerAddress.lanUrl('  '), isNull);
  });

  test('display shows the host, and the port only when unusual', () {
    expect(ServerAddress.display('https://planner.example.com'), 'planner.example.com');
    expect(ServerAddress.display('http://10.0.2.2:8090'), '10.0.2.2:8090');
  });

  test('device-only mode is offered everywhere but the web', () {
    expect(androidDebug.allowsDeviceOnly, isTrue);
    expect(releaseWithoutServer.allowsDeviceOnly, isTrue);
    expect(webDebug.allowsDeviceOnly, isFalse);
  });

  test('emailed link pages talk to the server that served them', () {
    final page = Uri.parse('https://lifehub.example.com/reset-password/abc');
    const releaseWeb = AppEnvironment(
      isWeb: true,
      isDebug: false,
      releaseServerUrl: 'https://other.example.com',
    );
    expect(ServerAddress.linkServerUrl(releaseWeb, page), 'https://lifehub.example.com');
    expect(ServerAddress.linkServerUrl(webDebug, page), ServerAddress.browserUrl);
    expect(ServerAddress.linkServerUrl(androidDebug, page), ServerAddress.emulatorUrl);
    expect(ServerAddress.linkServerUrl(releaseWithoutServer, page), 'https://lifehub.example.com');
  });
}
