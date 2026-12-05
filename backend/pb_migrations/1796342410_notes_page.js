/// <reference path="../pb_data/types.d.ts" />

// Step 1.7: the Notes page.
//
// - notes.links: what a note is linked to, as a JSON array of
//   {"type": "task" | "event" | "project" | "recipe", "id": "<record id>"}.
//   The linked record is stored once, in its own collection; the note only
//   holds its id.
// - note_attachments: one record per photo or file attached to a note.
//   note_id is the note's id (a plain id, as everywhere: the outbox may
//   send an attachment before its note). file is a protected file: it can
//   only be downloaded with a file token from the owner's own session, so
//   another account can't fetch it even with the file's URL. name,
//   mime_type and size describe the file for the list. A deleted
//   attachment's file is removed (pb_hooks/note_attachments.pb.js).

const ID = "^[a-z0-9]{15}$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    const notes = app.findCollectionByNameOrId("notes");
    notes.fields.add(new JSONField({ name: "links", maxSize: 20000 }));
    app.save(notes);

    createOwnedCollection(app, {
      name: "note_attachments",
      fields: [
        new TextField({ name: "note_id", required: true, max: 15, pattern: ID }),
        new TextField({ name: "name", required: true, max: 255 }),
        new TextField({ name: "mime_type", max: 255 }),
        new NumberField({ name: "size", onlyInt: true, min: 0 }),
        new FileField({
          name: "file",
          maxSelect: 1,
          maxSize: 20 * 1024 * 1024,
          protected: true,
        }),
      ],
      indexes: [
        "CREATE INDEX idx_note_attachments_owner_note ON note_attachments (owner, note_id)",
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "note_attachments");
    const notes = app.findCollectionByNameOrId("notes");
    notes.fields.removeByName("links");
    app.save(notes);
  },
);
