/// <reference path="../pb_data/types.d.ts" />

// Sync conflict rule: the newer edit wins.
//
// Every owned collection has `client_updated`, the time the change was made
// on a device. If a device sends an update whose change is older than what
// the server already has (another device edited the same record later),
// the update is refused with 409 Conflict. The device then keeps the
// server's copy. Checking here, rather than only on the device, keeps the
// rule right even when two devices send at the same moment.
//
// An equal time is accepted: it is the same change being sent again (for
// example after a dropped connection).

onRecordUpdateRequest((e) => {
  const collection = e.record.collection();
  const owned =
    collection.fields.getByName("owner") &&
    collection.fields.getByName("deleted") &&
    collection.fields.getByName("client_updated");
  if (owned && !e.hasSuperuserAuth()) {
    const incoming = e.record.getDateTime("client_updated");
    const stored = e.record.original().getDateTime("client_updated");
    if (
      !incoming.isZero() &&
      !stored.isZero() &&
      incoming.time().unixMilli() < stored.time().unixMilli()
    ) {
      throw new ApiError(
        409,
        "A newer change to this record is already on the server.",
        { client_updated: stored.string() },
      );
    }
  }
  e.next();
});
