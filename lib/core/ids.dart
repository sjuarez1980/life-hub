import 'dart:convert';
import 'dart:math';

/// The characters PocketBase uses in record ids.
const idAlphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';

/// The length of a PocketBase record id.
const idLength = 15;

final _idPattern = RegExp('^[a-z0-9]{$idLength}\$');

/// A new record id in PocketBase's format (15 characters, a–z and 0–9),
/// made on the device. PocketBase accepts it as the id on create, so a
/// record keeps the same id everywhere, and records made in device-only
/// mode can move to a server unchanged.
///
/// 36^15 (about 2^77) possible ids: collisions are not a practical concern.
String newLocalId([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(idLength, (_) => idAlphabet[r.nextInt(idAlphabet.length)]).join();
}

/// A record id worked out from [seed]: every device gets the same id for
/// the same seed. Used for records the app makes by rule (default
/// categories, the next repeat of a task), so if two devices make one
/// while offline they make the same record, and syncing merges them
/// instead of creating a duplicate.
///
/// Seeds must include something unique to the account or record (for
/// example the owner id), because ids are unique across the whole server.
/// Two 64-bit FNV-1a hashes in BigInt, so the result is the same on the
/// web (where plain ints are 53-bit) and on Android.
String derivedId(String seed) {
  final mask = (BigInt.one << 64) - BigInt.one;
  final prime = BigInt.parse('100000001b3', radix: 16);
  BigInt fnv(BigInt offset, List<int> bytes) {
    var hash = offset;
    for (final byte in bytes) {
      hash = ((hash ^ BigInt.from(byte)) * prime) & mask;
    }
    return hash;
  }

  final bytes = utf8.encode(seed);
  final high = fnv(BigInt.parse('cbf29ce484222325', radix: 16), bytes);
  final low = fnv(BigInt.parse('84222325cbf29ce4', radix: 16), bytes.reversed.toList());
  var value = (high << 64) | low;
  final base = BigInt.from(idAlphabet.length);
  final out = StringBuffer();
  for (var i = 0; i < idLength; i++) {
    out.write(idAlphabet[(value % base).toInt()]);
    value = value ~/ base;
  }
  return out.toString();
}

/// Whether [id] is in PocketBase's record id format.
bool isValidId(String id) => _idPattern.hasMatch(id);
