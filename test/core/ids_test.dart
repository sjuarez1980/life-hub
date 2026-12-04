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

  group('derivedId', () {
    test('the same seed always gives the same valid id', () {
      final id = derivedId('default-category:user00000000001:work');
      expect(isValidId(id), isTrue);
      expect(derivedId('default-category:user00000000001:work'), id);
      // Fixed, so every platform (Android, web) must agree with this value.
      expect(id, derivedIdOfWorkForUser1);
    });

    test('different seeds give different ids', () {
      final ids = {
        for (var i = 0; i < 20000; i++) derivedId('next-occurrence:task$i'),
      };
      expect(ids, hasLength(20000));
      expect(derivedId('a:b'), isNot(derivedId('b:a')));
    });
  });
}

/// derivedId('default-category:user00000000001:work'), computed once.
const derivedIdOfWorkForUser1 = 'p86q9gafb7bcmo0';
