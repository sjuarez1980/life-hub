import 'dart:io';

import 'package:test/test.dart';

/// Step 1.11: the deployment files keep the promises docs/DEPLOYMENT.md and
/// scripts/build-release.ps1 rely on.
void main() {
  final compose = File('../docker/compose.yaml').readAsStringSync();
  final dockerfile = File('../docker/Dockerfile').readAsStringSync();
  final ignore = File('../docker/.dockerignore').readAsStringSync();
  final buildScript = File('../../scripts/build-release.ps1').readAsStringSync();

  test('the database lives on the TrueNAS bind mount', () {
    expect(compose, contains('- /mnt/olympus/stacks/lifehub/pb_data:/pb/pb_data'));
  });

  test('restart policy and health check', () {
    expect(compose, contains('restart: unless-stopped'));
    expect(compose, contains('healthcheck:'));
    expect(compose, contains('http://127.0.0.1:8080/api/health'));
  });

  test('the encryption key is required, never written in the file', () {
    expect(compose, contains(r'${PB_ENCRYPTION_KEY:?'));
  });

  test('the build script can tag the image with the version', () {
    expect(compose, contains('image: lifehub-server:local'));
    expect(buildScript, contains("'image: lifehub-server:local'"));
  });

  test('the image holds migrations, hooks and the web app, never the data', () {
    for (final line in [
      'COPY pb_migrations /pb/pb_migrations',
      'COPY pb_hooks /pb/pb_hooks',
      'COPY pb_public /pb/pb_public',
      '--automigrate=false',
      '--encryptionEnv=PB_ENCRYPTION_KEY',
    ]) {
      expect(dockerfile, contains(line));
    }
    expect(dockerfile, isNot(contains('COPY pb_data')));
    // The stack folder on the NAS holds the live database and .env.
    expect(ignore, contains('pb_data/'));
    expect(ignore, contains('.env'));
  });

  test('the server runs as TrueNAS apps (568), not root', () {
    expect(dockerfile, contains('ARG PUID=568'));
    expect(dockerfile, contains(r'USER ${PUID}:${PGID}'));
  });
}
