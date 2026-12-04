import 'dart:io';

import 'package:test/test.dart';

/// Local development and the Docker image must run the same PocketBase.
void main() {
  test('get-pocketbase.ps1 and the Dockerfile pin the same version', () {
    final script = File('../scripts/get-pocketbase.ps1').readAsStringSync();
    final dockerfile = File('../docker/Dockerfile').readAsStringSync();

    final local = RegExp(r"\$Version = '([\d.]+)'").firstMatch(script)?[1];
    final docker = RegExp(r'ARG PB_VERSION=([\d.]+)').firstMatch(dockerfile)?[1];

    expect(local, isNotNull, reason: 'version not found in the script');
    expect(docker, isNotNull, reason: 'version not found in the Dockerfile');
    expect(docker, local);
  });
}
