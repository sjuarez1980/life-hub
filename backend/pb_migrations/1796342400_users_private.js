/// <reference path="../pb_data/types.d.ts" />

// Users: no public sign-up, and each user can see and change only themselves.
// Accounts are created by a superuser (Dashboard or `superuser`-run tools).

migrate(
  (app) => {
    const users = app.findCollectionByNameOrId("users");

    users.listRule = "id = @request.auth.id";
    users.viewRule = "id = @request.auth.id";
    users.createRule = null; // superusers only: public sign-up is off
    users.updateRule = "id = @request.auth.id";
    users.deleteRule = null; // superusers only

    if (!users.fields.getByName("name")) {
      users.fields.add(new TextField({ name: "name", max: 255 }));
    }
    if (!users.fields.getByName("avatar")) {
      users.fields.add(
        new FileField({
          name: "avatar",
          maxSelect: 1,
          maxSize: 5 * 1024 * 1024,
          mimeTypes: ["image/jpeg", "image/png", "image/webp", "image/gif"],
          thumbs: ["100x100"],
        }),
      );
    }

    app.save(users);
  },
  (app) => {
    // Back to PocketBase's defaults.
    const users = app.findCollectionByNameOrId("users");
    users.createRule = "";
    users.deleteRule = "id = @request.auth.id";
    app.save(users);
  },
);
