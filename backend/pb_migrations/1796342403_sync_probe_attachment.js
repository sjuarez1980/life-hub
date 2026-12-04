/// <reference path="../pb_data/types.d.ts" />

// sync_probe gets an optional file, to prove file upload and download in
// the sync engine (Step 0.6).

migrate(
  (app) => {
    const collection = app.findCollectionByNameOrId("sync_probe");
    collection.fields.add(
      new FileField({
        name: "attachment",
        maxSelect: 1,
        maxSize: 5 * 1024 * 1024,
      }),
    );
    app.save(collection);
  },
  (app) => {
    const collection = app.findCollectionByNameOrId("sync_probe");
    collection.fields.removeByName("attachment");
    app.save(collection);
  },
);
