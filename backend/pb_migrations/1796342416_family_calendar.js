/// <reference path="../pb_data/types.d.ts" />

// Step 2.2: the family calendar and activity schedules.
//
// events gain:
// - event_type: what kind of event it is, for the Family Calendar's type
//   filters (school, practice, game, performance, competition,
//   appointment, trip). Empty means none.
// - linked_type "activity": an event made from an activity season's
//   schedule (linked_id is the activity).
//
// family_members gain:
// - birthday_reminder: minutes before the birthday (counted from 9 AM on
//   the day) to remind; empty means no reminder. Birthdays themselves are
//   worked out from family_members.birthday in the app, never stored as
//   events.
//
// activities (new): one season of an activity for one family member.
// - person_id: the family member; name ("Baseball").
// - season_start, season_end: plain "YYYY-MM-DD" dates.
// - schedule: JSON list of weekly times, each
//   {"id", "kind" (practice, game, performance, competition, other),
//    "days" (["MO", "WE"]), "start_time", "end_time", "location",
//    "event_id"}. Each one is a repeating event the app creates once and
//   keeps in step when the season changes (event_id points at it).
// - location, notes, category (a category id for the events),
//   reminder_minutes (JSON, for the events).
// - coach: JSON {name, role, phone}.
// - packing_list_id: a list (usually a packing list) to take along.

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const ID = "^[a-z0-9]{15}$";

const EVENT_TYPES = [
  "school",
  "practice",
  "game",
  "performance",
  "competition",
  "appointment",
  "trip",
];
const LINKED = ["task", "appointment", "bill", "meal", "workout", "memory"];

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    const events = app.findCollectionByNameOrId("events");
    events.fields.add(
      new SelectField({ name: "event_type", maxSelect: 1, values: EVENT_TYPES }),
    );
    events.fields.getByName("linked_type").values = [...LINKED, "activity"];
    app.save(events);

    const members = app.findCollectionByNameOrId("family_members");
    members.fields.add(
      new NumberField({ name: "birthday_reminder", min: 0, max: 43200, onlyInt: true }),
    );
    app.save(members);

    createOwnedCollection(app, {
      name: "activities",
      fields: [
        new TextField({ name: "person_id", max: 15, pattern: ID }),
        new TextField({ name: "name", required: true, max: 100 }),
        new TextField({ name: "season_start", required: true, max: 10, pattern: DATE }),
        new TextField({ name: "season_end", required: true, max: 10, pattern: DATE }),
        new JSONField({ name: "schedule", maxSize: 20000 }),
        new TextField({ name: "location", max: 500 }),
        new JSONField({ name: "coach", maxSize: 2000 }),
        new TextField({ name: "notes", max: 20000 }),
        new TextField({ name: "category", max: 15, pattern: ID }),
        new JSONField({ name: "reminder_minutes", maxSize: 2000 }),
        new TextField({ name: "packing_list_id", max: 15, pattern: ID }),
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "activities");

    const members = app.findCollectionByNameOrId("family_members");
    members.fields.removeByName("birthday_reminder");
    app.save(members);

    const events = app.findCollectionByNameOrId("events");
    events.fields.removeByName("event_type");
    events.fields.getByName("linked_type").values = LINKED;
    app.save(events);
  },
);
