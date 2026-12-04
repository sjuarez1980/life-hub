import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/ids.dart';

void main() {
  test('ids are 15 characters of a-z and 0-9, as PocketBase expects', () {
    for (var i = 0; i < 1000; i++) {
      final id = newLocalId();
      expect(id, matches(RegExp(r'^[a-z0-9]{15}$')));
      expect(isValidId(id), isTrue);
    }
  });

  test('100,000 ids have no repeats', () {
    final ids = {for (var i = 0; i < 100000; i++) newLocalId()};
    expect(ids, hasLength(100000));
  });

  test('every character of the alphabet is used', () {
    final seen = <String>{};
    final random = Random(1);
    for (var i = 0; i < 2000; i++) {
      seen.addAll(newLocalId(random).split(''));
    }
    expect(seen, idAlphabet.split('').toSet());
  });

  test('isValidId rejects other shapes', () {
    for (final id in ['', 'abc', 'ABCDEFGHIJKLMNO', 'abcdefghijklmn_', 'abcdefghijklmnop']) {
      expect(isValidId(id), isFalse, reason: id);
    }
  });
}
