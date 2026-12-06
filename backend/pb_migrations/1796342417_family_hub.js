/// <reference path="../pb_data/types.d.ts" />

// Step 2.3: the Family Hub's tools.
//
// lists gain list_type "outing_ideas": the family's list of outing ideas.
//
// family_members gain:
// - school_info: JSON {"teacher", "room", "phone", "hours", "notes"}, all
//   optional text. Never shown on the Dashboard.

const LIST_TYPES = [
  "grocery",
  "todo",
  "packing",
  "shopping",
  "gift_ideas",
  "school_supplies",
  "home_projects",
  "travel",
  "errands",
  "custom",
];

migrate(
  (app) => {
    const lists = app.findCollectionByNameOrId("lists");
    lists.fields.getByName("list_type").values = [...LIST_TYPES, "outing_ideas"];
    app.save(lists);

    const members = app.findCollectionByNameOrId("family_members");
    members.fields.add(new JSONField({ name: "school_info", maxSize: 5000 }));
    app.save(members);
  },
  (app) => {
    const members = app.findCollectionByNameOrId("family_members");
    members.fields.removeByName("school_info");
    app.save(members);

    const lists = app.findCollectionByNameOrId("lists");
    lists.fields.getByName("list_type").values = LIST_TYPES;
    app.save(lists);
  },
);
