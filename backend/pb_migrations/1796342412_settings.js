/// <reference path="../pb_data/types.d.ts" />

// Step 1.9: Settings.
//
// user_settings (one record per account) gains:
// - display_name, and avatar: an optional profile photo, a protected file
//   (only the owner's own session can download it), up to 5 MB.
// - date_format: "mdy" (Dec 4, 2026), "dmy" (4 Dec 2026) or "ymd"
//   (2026-12-04); empty means mdy.
// - default_calendar_view: "monthly", "weekly" or "daily"; empty means
//   monthly.
// - default_reminder_minutes: the reminders new tasks and events start
//   with, as a JSON array of minutes before (0 = at the time).
// - theme_mode: "system", "light" or "dark"; empty means system.
// - font_size: "small", "normal", "large" or "larger"; empty means normal.
// - weather_city, weather_lat, weather_lon: the city the dashboard shows
//   weather for (found with Open-Meteo geocoding); empty city means none.
// - notifications: which reminders are on, as a JSON object of
//   {"task": true, "event": true, "bill": true, "appointment": true,
//    "habit": true, "daily_planning": false, "weekly_planning": false};
//   a missing key means its default.
// - dashboard_layout: the dashboard's cards (JSON, filled in Step 1.10).
// - privacy_mode: reminders on the lock screen say only "Reminder", not
//   what for.

migrate(
  (app) => {
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.add(new TextField({ name: "display_name", max: 100 }));
    settings.fields.add(
      new FileField({
        name: "avatar",
        maxSelect: 1,
        maxSize: 5 * 1024 * 1024,
        mimeTypes: ["image/jpeg", "image/png", "image/webp", "image/gif"],
        protected: true,
      }),
    );
    settings.fields.add(
      new SelectField({ name: "date_format", maxSelect: 1, values: ["mdy", "dmy", "ymd"] }),
    );
    settings.fields.add(
      new SelectField({
        name: "default_calendar_view",
        maxSelect: 1,
        values: ["monthly", "weekly", "daily"],
      }),
    );
    settings.fields.add(new JSONField({ name: "default_reminder_minutes", maxSize: 2000 }));
    settings.fields.add(
      new SelectField({ name: "theme_mode", maxSelect: 1, values: ["system", "light", "dark"] }),
    );
    settings.fields.add(
      new SelectField({
        name: "font_size",
        maxSelect: 1,
        values: ["small", "normal", "large", "larger"],
      }),
    );
    settings.fields.add(new TextField({ name: "weather_city", max: 200 }));
    settings.fields.add(new NumberField({ name: "weather_lat", min: -90, max: 90 }));
    settings.fields.add(new NumberField({ name: "weather_lon", min: -180, max: 180 }));
    settings.fields.add(new JSONField({ name: "notifications", maxSize: 2000 }));
    settings.fields.add(new JSONField({ name: "dashboard_layout", maxSize: 20000 }));
    settings.fields.add(new BoolField({ name: "privacy_mode" }));
    app.save(settings);
  },
  (app) => {
    const settings = app.findCollectionByNameOrId("user_settings");
    for (const name of [
      "display_name",
      "avatar",
      "date_format",
      "default_calendar_view",
      "default_reminder_minutes",
      "theme_mode",
      "font_size",
      "weather_city",
      "weather_lat",
      "weather_lon",
      "notifications",
      "dashboard_layout",
      "privacy_mode",
    ]) {
      settings.fields.removeByName(name);
    }
    app.save(settings);
  },
);
