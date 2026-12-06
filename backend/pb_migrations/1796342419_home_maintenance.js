/// <reference path="../pb_data/types.d.ts" />

// Step 2.5: home maintenance.
//
// maintenance_items (new): one recurring home job ("Furnace filter").
// - name (required), notes.
// - interval_count (1 or more) and interval_unit (days, weeks, months,
//   years): how often it is done.
// - last_completed: the latest day it was done; next_due: worked out by
//   the app from last_completed and the interval (or the first due day
//   chosen for something never done yet). Plain "YYYY-MM-DD" dates.
// - provider_name, provider_phone: who does the work.
// - starter_key: which starter checklist entry it came from, if any.
//
// maintenance_logs (new): its history, one record each time it is done.
// - item_id (required), date (required), cost_cents (whole cents), notes.
//
// maintenance_receipts (new): receipts, each a protected file up to
// 20 MB, for an item (item_id) and, when it came with a log entry, that
// entry (log_id). A deleted receipt's file is removed
// (pb_hooks/maintenance_receipts.pb.js).

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const ID = "^[a-z0-9]{15}$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "maintenance_items",
      fields: [
        new TextField({ name: "name", required: true, max: 200 }),
        new NumberField({
          name: "interval_count",
          required: true,
          min: 1,
          max: 1000,
          onlyInt: true,
        }),
        new SelectField({
          name: "interval_unit",
          required: true,
          maxSelect: 1,
          values: ["days", "weeks", "months", "years"],
        }),
        new TextField({ name: "last_completed", max: 10, pattern: DATE }),
        new TextField({ name: "next_due", max: 10, pattern: DATE }),
        new TextField({ name: "provider_name", max: 200 }),
        new TextField({ name: "provider_phone", max: 50 }),
        new TextField({ name: "notes", max: 20000 }),
        new TextField({ name: "starter_key", max: 50 }),
      ],
    });

    createOwnedCollection(app, {
      name: "maintenance_logs",
      fields: [
        new TextField({ name: "item_id", required: true, max: 15, pattern: ID }),
        new TextField({ name: "date", required: true, max: 10, pattern: DATE }),
        new NumberField({ name: "cost_cents", min: 0, onlyInt: true }),
        new TextField({ name: "notes", max: 5000 }),
      ],
      indexes: [
        "CREATE INDEX idx_maintenance_logs_owner_item ON maintenance_logs (owner, item_id)",
      ],
    });

    createOwnedCollection(app, {
      name: "maintenance_receipts",
      fields: [
        new TextField({ name: "item_id", required: true, max: 15, pattern: ID }),
        new TextField({ name: "log_id", max: 15, pattern: ID }),
        new TextField({ name: "name", required: true, max: 255 }),
        new TextField({ name: "mime_type", max: 255 }),
        new NumberField({ name: "size", onlyInt: true, min: 0 }),
        new FileField({
          name: "file",
          maxSelect: 1,
          maxSize: 20 * 1024 * 1024,
          protected: true,
        }),
      ],
      indexes: [
        "CREATE INDEX idx_maintenance_receipts_owner_item ON maintenance_receipts (owner, item_id)",
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "maintenance_receipts");
    dropCollection(app, "maintenance_logs");
    dropCollection(app, "maintenance_items");
  },
);
