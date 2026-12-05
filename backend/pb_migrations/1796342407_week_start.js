/// <reference path="../pb_data/types.d.ts" />

// Step 1.4: the day the calendar's week starts on, per account.
//
// user_settings.week_start is "sunday", "monday" or "saturday"; empty
// means Sunday (the default), so existing records need no change.

migrate(
  (app) => {
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.add(
      new SelectField({
        name: "week_start",
        maxSelect: 1,
        values: ["sunday", "monday", "saturday"],
      }),
    );
    app.save(settings);
  },
  (app) => {
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.removeByName("week_start");
    app.save(settings);
  },
);
