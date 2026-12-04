/// <reference path="../pb_data/types.d.ts" />

// Step 1.2: calendar events and per-account settings.
//
// As in 1796342404_tasks.js: links are plain ids (category, person_id,
// linked_id, series_id), dates without a time are "YYYY-MM-DD" text and
// times are "HH:MM" wall-clock time in the event's time_zone (an IANA
// name such as "America/Denver").
//
// A repeating event is one record with an RRULE. Changing one occurrence
// adds its date to exception_dates and saves the changed copy as its own
// event with series_id (the repeating event) and original_date (the
// occurrence it replaces).

const ID = "^[a-z0-9]{15}$";
const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const TIME = "^([01]\\d|2[0-3]):[0-5]\\d$";
const ZONE = "^[A-Za-z_]+(/[A-Za-z0-9_+\\-]+)*$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "events",
      fields: [
        new TextField({ name: "title", required: true, max: 500 }),
        new TextField({ name: "start_date", required: true, max: 10, pattern: DATE }),
        // The last day (inclusive) of an event that spans days.
        new TextField({ name: "end_date", max: 10, pattern: DATE }),
        new TextField({ name: "start_time", max: 5, pattern: TIME }),
        new TextField({ name: "end_time", max: 5, pattern: TIME }),
        new BoolField({ name: "all_day" }),
        new TextField({ name: "category", max: 15, pattern: ID }),
        new TextField({ name: "person_id", max: 15, pattern: ID }),
        new TextField({ name: "location", max: 500 }),
        new TextField({ name: "notes", max: 20000 }),
        // Minutes before the start, as a JSON array such as [10, 60].
        new JSONField({ name: "reminder_minutes", maxSize: 2000 }),
        new TextField({ name: "recurrence", max: 500 }),
        // Occurrence dates left out of the repeat, as a JSON array.
        new JSONField({ name: "exception_dates", maxSize: 20000 }),
        new SelectField({
          name: "linked_type",
          maxSelect: 1,
          values: ["task", "appointment", "bill", "meal", "workout", "memory"],
        }),
        new TextField({ name: "linked_id", max: 15, pattern: ID }),
        new TextField({ name: "time_zone", max: 64, pattern: ZONE }),
        new TextField({ name: "series_id", max: 15, pattern: ID }),
        new TextField({ name: "original_date", max: 10, pattern: DATE }),
      ],
      indexes: [
        "CREATE INDEX idx_events_owner_start ON events (owner, start_date)",
        "CREATE INDEX idx_events_owner_series ON events (owner, series_id)",
      ],
    });

    // One record per account (the app gives it an id worked out from the
    // owner, so devices never make two).
    createOwnedCollection(app, {
      name: "user_settings",
      fields: [
        new TextField({ name: "time_zone", max: 64, pattern: ZONE }),
        new BoolField({ name: "show_us_holidays" }),
      ],
      indexes: [
        "CREATE UNIQUE INDEX idx_user_settings_owner ON user_settings (owner)",
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "user_settings");
    dropCollection(app, "events");
  },
);
