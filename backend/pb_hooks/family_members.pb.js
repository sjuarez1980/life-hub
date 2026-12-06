/// <reference path="../pb_data/types.d.ts" />

// A deleted family member keeps their record (deletes are soft, so other
// devices hear about them) but not their photo: when `deleted` is set, the
// stored photo is removed, so it doesn't stay on the server.

onRecordUpdate((e) => {
  if (e.record.getBool("deleted") && e.record.getString("photo") !== "") {
    e.record.set("photo", null);
  }
  e.next();
}, "family_members");
