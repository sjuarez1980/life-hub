/// <reference path="../pb_data/types.d.ts" />

// Step 1.1: categories, tags and tasks.
//
// Links between records (a task's category, tags, project and person) are
// plain id fields, not PocketBase relations. The app saves changes offline
// and sends them later in the order the records were first queued, so a
// task can reach the server before a category it was later linked to; a
// relation field would refuse it. Owner rules still keep every record
// private, and the app treats an id it can't find as "none".
//
// Dates without a time (due_date, focus_date, rolled_from_date) are plain
// "YYYY-MM-DD" text; due_time is "HH:MM" local wall-clock time.
// completed_at is a UTC timestamp.

const ID = "^[a-z0-9]{15}$";
const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const TIME = "^([01]\\d|2[0-3]):[0-5]\\d$";
const COLOR = "^[a-z][a-z_]*$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "categories",
      fields: [
        new TextField({ name: "name", required: true, max: 100 }),
        // A category color name from the app's theme, such as "work".
        new TextField({ name: "color", required: true, max: 40, pattern: COLOR }),
        new TextField({ name: "icon", max: 60 }),
        new TextField({ name: "section", max: 40 }),
        new NumberField({ name: "sort", onlyInt: true }),
      ],
    });

    createOwnedCollection(app, {
      name: "tags",
      fields: [
        new TextField({ name: "name", required: true, max: 60 }),
        new TextField({ name: "color", max: 40, pattern: COLOR }),
      ],
    });

    createOwnedCollection(app, {
      name: "tasks",
      fields: [
        new TextField({ name: "title", required: true, max: 500 }),
        new TextField({ name: "notes", max: 20000 }),
        new TextField({ name: "due_date", max: 10, pattern: DATE }),
        new TextField({ name: "due_time", max: 5, pattern: TIME }),
        new SelectField({
          name: "priority",
          required: true,
          maxSelect: 1,
          values: ["none", "low", "medium", "high"],
        }),
        new SelectField({
          name: "status",
          required: true,
          maxSelect: 1,
          values: [
            "not_started",
            "in_progress",
            "completed",
            "postponed",
            "archived",
          ],
        }),
        new TextField({ name: "category", max: 15, pattern: ID }),
        // A JSON array of tag ids.
        new JSONField({ name: "tags", maxSize: 4000 }),
        new TextField({ name: "recurrence", max: 500 }),
        new TextField({ name: "focus_date", max: 10, pattern: DATE }),
        new TextField({ name: "section", max: 40 }),
        new TextField({ name: "project_id", max: 15, pattern: ID }),
        new TextField({ name: "person_id", max: 15, pattern: ID }),
        new NumberField({
          name: "estimated_minutes",
          onlyInt: true,
          min: 0,
          max: 100000,
        }),
        new DateField({ name: "completed_at" }),
        new NumberField({ name: "sort_order" }),
        new TextField({ name: "rolled_from_date", max: 10, pattern: DATE }),
      ],
      indexes: [
        "CREATE INDEX idx_tasks_owner_due ON tasks (owner, due_date)",
        "CREATE INDEX idx_tasks_owner_focus ON tasks (owner, focus_date)",
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "tasks");
    dropCollection(app, "tags");
    dropCollection(app, "categories");
  },
);
