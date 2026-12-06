/// <reference path="../pb_data/types.d.ts" />

// A deleted inventory item keeps its record (deletes are soft, so other
// devices hear about them) but not its receipt: when `deleted` is set, the
// stored file is removed, so a deleted item's receipt doesn't stay on the
// server.

onRecordUpdate((e) => {
  if (e.record.getBool("deleted") && e.record.getString("receipt") !== "") {
    e.record.set("receipt", null);
  }
  e.next();
}, "inventory_items");
