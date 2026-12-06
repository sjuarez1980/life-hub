/// <reference path="../pb_data/types.d.ts" />

// A deleted project photo keeps its record (deletes are soft, so other
// devices hear about them) but not its file: when `deleted` is set, the
// stored file is removed, so a deleted photo doesn't stay on the server.

onRecordUpdate((e) => {
  if (e.record.getBool("deleted") && e.record.getString("file") !== "") {
    e.record.set("file", null);
  }
  e.next();
}, "project_photos");
