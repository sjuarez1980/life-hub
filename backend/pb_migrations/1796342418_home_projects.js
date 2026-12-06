/// <reference path="../pb_data/types.d.ts" />

// Step 2.4: home projects.
//
// tasks gain parent_task_id: the task a subtask belongs to (a plain id).
// A project's tasks are ordinary tasks with project_id and section "home".
//
// home_projects (new): one home project.
// - name (required), area ("Kitchen"), description, notes.
// - priority: none/low/medium/high, as on tasks.
// - budget_cents: the budget estimate in whole cents; empty for none.
// - start_date, target_date: plain "YYYY-MM-DD" dates.
// - status: idea, planned, in_progress, on_hold, done.
// - materials_list_id: a list in Lists (type home_projects).
// - sort_order: order within its board column.
//
// project_photos (new): one photo of a project.
// - project_id (required), label (before, after, other), caption.
// - name, mime_type, size describe the file; file is protected, so only
//   the owner's session can download it. A deleted photo's file is
//   removed (pb_hooks/project_photos.pb.js).

const DATE = "^\\d{4}-\\d{2}-\\d{2}$";
const ID = "^[a-z0-9]{15}$";

migrate(
  (app) => {
    const { createOwnedCollection } = require(
      `${__hooks}/lib/owned_collection.js`,
    );

    const tasks = app.findCollectionByNameOrId("tasks");
    tasks.fields.add(new TextField({ name: "parent_task_id", max: 15, pattern: ID }));
    app.save(tasks);

    createOwnedCollection(app, {
      name: "home_projects",
      fields: [
        new TextField({ name: "name", required: true, max: 200 }),
        new TextField({ name: "area", max: 100 }),
        new TextField({ name: "description", max: 20000 }),
        new SelectField({
          name: "priority",
          required: true,
          maxSelect: 1,
          values: ["none", "low", "medium", "high"],
        }),
        new NumberField({ name: "budget_cents", min: 0, onlyInt: true }),
        new TextField({ name: "start_date", max: 10, pattern: DATE }),
        new TextField({ name: "target_date", max: 10, pattern: DATE }),
        new SelectField({
          name: "status",
          required: true,
          maxSelect: 1,
          values: ["idea", "planned", "in_progress", "on_hold", "done"],
        }),
        new TextField({ name: "notes", max: 20000 }),
        new TextField({ name: "materials_list_id", max: 15, pattern: ID }),
        new NumberField({ name: "sort_order" }),
      ],
    });

    createOwnedCollection(app, {
      name: "project_photos",
      fields: [
        new TextField({ name: "project_id", required: true, max: 15, pattern: ID }),
        new SelectField({
          name: "label",
          required: true,
          maxSelect: 1,
          values: ["before", "after", "other"],
        }),
        new TextField({ name: "caption", max: 500 }),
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
        "CREATE INDEX idx_project_photos_owner_project ON project_photos (owner, project_id)",
      ],
    });
  },
  (app) => {
    const { dropCollection } = require(`${__hooks}/lib/owned_collection.js`);
    dropCollection(app, "project_photos");
    dropCollection(app, "home_projects");
    const tasks = app.findCollectionByNameOrId("tasks");
    tasks.fields.removeByName("parent_task_id");
    app.save(tasks);
  },
);
