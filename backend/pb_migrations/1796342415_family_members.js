/// <reference path="../pb_data/types.d.ts" />

// Step 2.1: family member profiles.
//
// family_members: one record per person in the account's family (the
// account's own private planner; nobody else can see them).
// - name (required) and nickname ("Boob", "Aves").
// - photo: a protected image (only the owner's own session can download
//   it), up to 5 MB. A deleted member's photo is removed
//   (pb_hooks/family_members.pb.js).
// - birthday: a plain "YYYY-MM-DD" date. Age is worked out from it in the
//   app and never stored. show_age: whether the age is shown at all.
// - grade, school, interests, notes: free text.
// - color: a theme color name (PlannerCategory.name in the app, such as
//   "sports"), never a color value.
// - activities: JSON list of text ("Soccer", "Piano").
// - contacts: JSON list of {name, role, phone} ("Coach Lee", "Soccer
//   coach", "555-0100").
// - sort_order: the order on the Family page.
// - dashboard_fields: JSON list of the details shown on the Dashboard's
//   Family card besides the name (photo, nickname, age, grade, school,
//   activities, interests). Missing means the default: photo and
//   activities. Contacts and notes are never offered there.
//
// Tasks and events link to a member with their existing person_id field.

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const COLOR = "^[a-z][a-z_]*$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    createOwnedCollection(app, {
      name: "family_members",
      fields: [
        new TextField({ name: "name", required: true, max: 100 }),
        new TextField({ name: "nickname", max: 100 }),
        new FileField({
          name: "photo",
          maxSelect: 1,
          maxSize: 5 * 1024 * 1024,
          mimeTypes: ["image/jpeg", "image/png", "image/webp", "image/gif"],
          protected: true,
        }),
        new TextField({ name: "birthday", max: 10, pattern: DATE }),
        new BoolField({ name: "show_age" }),
        new TextField({ name: "grade", max: 50 }),
        new TextField({ name: "school", max: 200 }),
        new TextField({ name: "color", max: 40, pattern: COLOR }),
        new JSONField({ name: "activities", maxSize: 10000 }),
        new TextField({ name: "interests", max: 2000 }),
        new JSONField({ name: "contacts", maxSize: 20000 }),
        new TextField({ name: "notes", max: 20000 }),
        new NumberField({ name: "sort_order" }),
        new JSONField({ name: "dashboard_fields", maxSize: 1000 }),
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "family_members");
  },
);
