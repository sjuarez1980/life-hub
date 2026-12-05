/// <reference path="../pb_data/types.d.ts" />

// Step 1.8: the Lists page.
//
// lists:
// - is_template: a template is a list kept to start new lists from; it
//   isn't shown with the everyday lists.
// - is_active_grocery: the one grocery list the dashboard and Recipes add
//   to. The app makes it the first time it is needed, with an id worked
//   out from the owner, so two devices make the same record. The unique
//   index below keeps it to one per account even if something else tries.
//
// list_items:
// - unit ("lb", "cans"), category (a grocery aisle such as "Produce", or
//   any group name), priority (blank = none), due_date (a plain date),
//   assigned_person_id (a person's id, for when People exist).
// - source_type / source_id: where an item came from, when a recipe or a
//   project added it. The recipe or project is stored once, in its own
//   collection; the item only holds its id.

const ID = "^[a-z0-9]{15}$";
const DATE = "^\\d{4}-\\d{2}-\\d{2}$";

migrate(
  (app) => {
    const lists = app.findCollectionByNameOrId("lists");
    lists.fields.add(new BoolField({ name: "is_template" }));
    lists.fields.add(new BoolField({ name: "is_active_grocery" }));
    lists.indexes.push(
      "CREATE UNIQUE INDEX idx_lists_one_active_grocery ON lists (owner) " +
        "WHERE is_active_grocery = TRUE AND deleted = FALSE",
    );
    app.save(lists);

    const items = app.findCollectionByNameOrId("list_items");
    items.fields.add(new TextField({ name: "unit", max: 50 }));
    items.fields.add(new TextField({ name: "category", max: 100 }));
    items.fields.add(
      new SelectField({
        name: "priority",
        maxSelect: 1,
        values: ["none", "low", "medium", "high"],
      }),
    );
    items.fields.add(new TextField({ name: "due_date", max: 10, pattern: DATE }));
    items.fields.add(
      new TextField({ name: "assigned_person_id", max: 15, pattern: ID }),
    );
    items.fields.add(
      new SelectField({
        name: "source_type",
        maxSelect: 1,
        values: ["recipe", "project"],
      }),
    );
    items.fields.add(new TextField({ name: "source_id", max: 15, pattern: ID }));
    app.save(items);
  },
  (app) => {
    const items = app.findCollectionByNameOrId("list_items");
    for (const name of [
      "unit",
      "category",
      "priority",
      "due_date",
      "assigned_person_id",
      "source_type",
      "source_id",
    ]) {
      items.fields.removeByName(name);
    }
    app.save(items);

    const lists = app.findCollectionByNameOrId("lists");
    lists.indexes = lists.indexes.filter(
      (i) => i.indexOf("idx_lists_one_active_grocery") === -1,
    );
    lists.fields.removeByName("is_template");
    lists.fields.removeByName("is_active_grocery");
    app.save(lists);
  },
);
