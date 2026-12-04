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

/// Whether [id] is in PocketBase's record id format.
bool isValidId(String id) => _idPattern.hasMatch(id);
