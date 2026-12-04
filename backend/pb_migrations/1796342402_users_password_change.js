/// <reference path="../pb_data/types.d.ts" />

// Temporary passwords: users.password_change_required.
// Set by the server whenever a superuser sets a password (pb_hooks/
// password_change.pb.js); cleared when the user picks their own. The app
// makes the user choose a new password before going any further.
// Users can't change the flag themselves.

migrate(
  (app) => {
    const users = app.findCollectionByNameOrId("users");
    users.fields.add(new BoolField({ name: "password_change_required" }));
    users.updateRule =
      "id = @request.auth.id && " +
      "@request.body.password_change_required:isset = false";
    app.save(users);
  },
  (app) => {
    const users = app.findCollectionByNameOrId("users");
    users.fields.removeByName("password_change_required");
    users.updateRule = "id = @request.auth.id";
    app.save(users);
  },
);
