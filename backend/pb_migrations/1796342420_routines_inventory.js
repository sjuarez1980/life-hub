/// <reference path="../pb_data/types.d.ts" />

// Step 2.6: household routines and the optional home inventory.
//
// routines (new): a household chore on a schedule ("Take out trash").
// - name (required), area (room or area), notes, sort_order.
// - frequency: daily, weekly, monthly or seasonal.
// - days: weekly routines' days, a JSON list of 1 (Monday) to 7 (Sunday).
// - day_of_month: monthly routines' day, 1 to 31 (the month's last day
//   when it is shorter); 0 or empty means not set (the 1st).
// - seasons: seasonal routines' seasons, a JSON list of spring, summer,
//   fall, winter (spring is March to May, and so on).
// - person_id: the family member it is assigned to, if any.
//
// routine_completions (new): one record each day a routine is done.
// - routine_id (required), date (required, plain "YYYY-MM-DD").
//
// inventory_items (new): the optional home inventory.
// - name (required), location, quantity (0 or more), notes.
// - purchase_date, warranty_end: plain dates.
// - price_cents: whole cents.
// - receipt: a protected file up to 20 MB, with receipt_name and
//   receipt_type; removed when the item is deleted
//   (pb_hooks/inventory_items.pb.js).
//
// user_settings gains show_inventory: the inventory is hidden until it is
// turned on in Settings.

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const ID = "^[a-z0-9]{15}$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "routines",
      fields: [
        new TextField({ name: "name", required: true, max: 200 }),
        new TextField({ name: "area", max: 100 }),
        new SelectField({
          name: "frequency",
          required: true,
          maxSelect: 1,
          values: ["daily", "weekly", "monthly", "seasonal"],
        }),
        new JSONField({ name: "days", maxSize: 200 }),
        new NumberField({ name: "day_of_month", min: 1, max: 31, onlyInt: true }),
        new JSONField({ name: "seasons", maxSize: 200 }),
        new TextField({ name: "person_id", max: 15, pattern: ID }),
        new TextField({ name: "notes", max: 5000 }),
        new NumberField({ name: "sort_order" }),
      ],
    });

    createOwnedCollection(app, {
      name: "routine_completions",
      fields: [
        new TextField({ name: "routine_id", required: true, max: 15, pattern: ID }),
        new TextField({ name: "date", required: true, max: 10, pattern: DATE }),
      ],
      indexes: [
        "CREATE INDEX idx_routine_completions_owner_routine ON routine_completions (owner, routine_id, date)",
      ],
    });

    createOwnedCollection(app, {
      name: "inventory_items",
      fields: [
        new TextField({ name: "name", required: true, max: 200 }),
        new TextField({ name: "location", max: 100 }),
        new NumberField({ name: "quantity", min: 0, onlyInt: true }),
        new TextField({ name: "purchase_date", max: 10, pattern: DATE }),
        new NumberField({ name: "price_cents", min: 0, onlyInt: true }),
        new TextField({ name: "warranty_end", max: 10, pattern: DATE }),
        new TextField({ name: "receipt_name", max: 255 }),
        new TextField({ name: "receipt_type", max: 255 }),
        new FileField({
          name: "receipt",
          maxSelect: 1,
          maxSize: 20 * 1024 * 1024,
          protected: true,
        }),
        new TextField({ name: "notes", max: 20000 }),
      ],
    });

    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.add(new BoolField({ name: "show_inventory" }));
    app.save(settings);
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.removeByName("show_inventory");
    app.save(settings);
    dropCollection(app, "inventory_items");
    dropCollection(app, "routine_completions");
    dropCollection(app, "routines");
  },
);
