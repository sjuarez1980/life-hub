/// <reference path="../pb_data/types.d.ts" />

// sync_probe: a tiny owned collection used to test sync end to end (Step 0.6).

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );
    createOwnedCollection(app, {
      name: "sync_probe",
      fields: [new TextField({ name: "title", required: true, max: 200 })],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "sync_probe");
  },
);
