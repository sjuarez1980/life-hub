/// <reference path="../pb_data/types.d.ts" />

// Step 1.3: storage for quick capture.
//
// - notes: free-form notes (the Notes page comes later).
// - lists and list_items: checklists; an item points at its list by id
//   (a plain id, as everywhere: the outbox may send an item first).
// - tasks.reminder_minutes: a reminder is a task with minutes before its
//   due time (0 = at the time), as a JSON array like events have.

const ID = "^[a-z0-9]{15}$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "notes",
      fields: [
        new TextField({ name: "title", required: true, max: 500 }),
        new TextField({ name: "content", max: 100000 }),
        new TextField({ name: "category", max: 15, pattern: ID }),
        // Tag ids, as a JSON array.
        new JSONField({ name: "tags", maxSize: 2000 }),
        new BoolField({ name: "pinned" }),
        new BoolField({ name: "archived" }),
      ],
      indexes: ["CREATE INDEX idx_notes_owner_pinned ON notes (owner, pinned)"],
    });

    createOwnedCollection(app, {
      name: "lists",
      fields: [
        new TextField({ name: "name", required: true, max: 200 }),
        new SelectField({
          name: "list_type",
          required: true,
          maxSelect: 1,
          values: [
            "grocery",
            "todo",
            "packing",
            "shopping",
            "gift_ideas",
            "school_supplies",
            "home_projects",
            "travel",
            "errands",
            "custom",
          ],
        }),
        new BoolField({ name: "archived" }),
        new NumberField({ name: "sort_order" }),
      ],
    });

    createOwnedCollection(app, {
      name: "list_items",
      fields: [
        new TextField({ name: "list_id", required: true, max: 15, pattern: ID }),
        new TextField({ name: "name", required: true, max: 500 }),
        new TextField({ name: "quantity", max: 100 }),
        new BoolField({ name: "checked" }),
        new TextField({ name: "notes", max: 5000 }),
        new NumberField({ name: "sort_order" }),
      ],
      indexes: [
        "CREATE INDEX idx_list_items_owner_list ON list_items (owner, list_id)",
      ],
    });

    const tasks = app.findCollectionByNameOrId("tasks");
    tasks.fields.add(new JSONField({ name: "reminder_minutes", maxSize: 2000 }));
    app.save(tasks);
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    const tasks = app.findCollectionByNameOrId("tasks");
    tasks.fields.removeByName("reminder_minutes");
    app.save(tasks);
    dropCollection(app, "list_items");
    dropCollection(app, "lists");
    dropCollection(app, "notes");
  },
);
