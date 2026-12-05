/// <reference path="../pb_data/types.d.ts" />

// Step 1.5: the Weekly page's own record.
//
// - weekly_plans: one per week. week_start is the plain date of the week's
//   first day (from the week-start setting when the plan was made). The
//   app works the record's id out from the owner and week_start, so two
//   devices planning the same week write one record.
// - top_priorities: up to three {"title": "...", "done": false} entries, as
//   a JSON array.
// - focus: the week's focus statement; notes and reflection: free text.

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "weekly_plans",
      fields: [
        new TextField({ name: "week_start", required: true, max: 10, pattern: DATE }),
        new JSONField({ name: "top_priorities", maxSize: 5000 }),
        new TextField({ name: "focus", max: 1000 }),
        new TextField({ name: "notes", max: 20000 }),
        new TextField({ name: "reflection", max: 20000 }),
      ],
      indexes: [
        "CREATE INDEX idx_weekly_plans_owner_week ON weekly_plans (owner, week_start)",
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "weekly_plans");
  },
);
