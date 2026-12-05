/// <reference path="../pb_data/types.d.ts" />

// Step 1.6: the Daily page.
//
// - daily_notes: one per day. date is the plain date; the app works the
//   record's id out from the owner and the date, so two devices writing
//   the same day make one record. intention is the day's focus line,
//   notes free text, and tomorrow_reminders a JSON array of short texts
//   written today for tomorrow (tomorrow's page reads them from here; they
//   are never copied).
// - user_settings.day_start and day_end: the hours the Daily schedule
//   shows, as "HH:00" ("24:00" is midnight at the end of the day). Empty
//   means 06:00 to 22:00.

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const HOUR = "^([01]\\d|2[0-4]):00$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "daily_notes",
      fields: [
        new TextField({ name: "date", required: true, max: 10, pattern: DATE }),
        new TextField({ name: "intention", max: 1000 }),
        new TextField({ name: "notes", max: 20000 }),
        new JSONField({ name: "tomorrow_reminders", maxSize: 10000 }),
      ],
      indexes: [
        "CREATE INDEX idx_daily_notes_owner_date ON daily_notes (owner, date)",
      ],
    });

    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.add(new TextField({ name: "day_start", max: 5, pattern: HOUR }));
    settings.fields.add(new TextField({ name: "day_end", max: 5, pattern: HOUR }));
    app.save(settings);
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.removeByName("day_start");
    settings.fields.removeByName("day_end");
    app.save(settings);
    dropCollection(app, "daily_notes");
  },
);
