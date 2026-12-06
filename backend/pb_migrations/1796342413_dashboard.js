/// <reference path="../pb_data/types.d.ts" />

// Step 1.10: the Dashboard.
//
// user_settings (one record per account) gains:
// - dashboard_quote: the line shown at the foot of the Dashboard; empty
//   means the default "Plan it. Do it. Love this life."
//
// The cards' order, which cards are hidden and the Quick Links live in
// dashboard_layout (added in Step 1.9) as JSON:
//   {"cards": [{"id": "calendar", "visible": true}, ...],
//    "quick_links": [{"id": "...", "label": "Budget", "icon": "money",
//                     "target": "/finances"}, ...]}

migrate(
  (app) => {
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.add(new TextField({ name: "dashboard_quote", max: 300 }));
    app.save(settings);
  },
  (app) => {
    const settings = app.findCollectionByNameOrId("user_settings");
    settings.fields.removeByName("dashboard_quote");
    app.save(settings);
  },
);
