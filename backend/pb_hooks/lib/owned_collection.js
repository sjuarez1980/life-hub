/// <reference path="../../pb_data/types.d.ts" />

// The base convention for every user-data collection in The Life Hub.
//
// Every migration that adds a user-data collection must use
// createOwnedCollection() instead of `new Collection(...)`, so the owner
// field and the private-by-default API rules can't be forgotten.
// backend/tests/test/collection_convention_test.dart checks every
// collection on the server against this convention.
//
// This file lives in pb_hooks/lib/ so migrations can load it with
//   require(`${__hooks}/lib/owned_collection.js`)
// PocketBase only runs hook files named *.pb.js, so it is never run as a hook.

/** Only the owner may list, view or delete. */
const OWNER_RULE = "owner = @request.auth.id";

/** Signed-in users may create records only for themselves. */
const CREATE_RULE =
  '@request.auth.id != "" && @request.body.owner = @request.auth.id';

/**
 * Only the owner may update, and may not hand the record to someone else
 * (owner may be left out of the body, but if sent it must stay the same).
 */
const UPDATE_RULE =
  "owner = @request.auth.id && " +
  "(@request.body.owner:isset = false || @request.body.owner = @request.auth.id)";

/** Field names every owned collection has, in this order, before its own. */
const BASE_FIELD_NAMES = ["owner", "deleted", "client_updated"];

/**
 * Creates and saves a user-data collection with the base convention:
 *
 * - owner: relation to users, required, single; the user's records are
 *   removed when the user is deleted.
 * - deleted: bool, for soft deletes that sync to other devices.
 * - client_updated: date (UTC), when the record last changed on a device.
 * - created / updated: server autodates.
 * - API rules from OWNER_RULE, CREATE_RULE and UPDATE_RULE.
 * - An index on (owner, updated) for sync pulls.
 *
 * @param {core.App} app
 * @param {{name: string, fields?: Array<any>, indexes?: string[]}} spec
 *   name: the collection name; fields: the collection's own fields (must
 *   not reuse a base field name); indexes: extra CREATE INDEX statements.
 * @returns {core.Collection} the saved collection
 */
function createOwnedCollection(app, spec) {
  if (!spec || !spec.name) {
    throw new Error("createOwnedCollection: a collection name is required.");
  }
  const own = spec.fields || [];
  const reserved = BASE_FIELD_NAMES.concat(["id", "created", "updated"]);
  for (const field of own) {
    if (reserved.indexOf(field.name) !== -1) {
      throw new Error(
        `createOwnedCollection(${spec.name}): "${field.name}" is a base field; ` +
          "it is added automatically.",
      );
    }
  }

  const users = app.findCollectionByNameOrId("users");
  const collection = new Collection({
    type: "base",
    name: spec.name,
    listRule: OWNER_RULE,
    viewRule: OWNER_RULE,
    createRule: CREATE_RULE,
    updateRule: UPDATE_RULE,
    deleteRule: OWNER_RULE,
    indexes: [
      `CREATE INDEX idx_${spec.name}_owner_updated ON ${spec.name} (owner, updated)`,
    ].concat(spec.indexes || []),
  });

  collection.fields.add(
    new RelationField({
      name: "owner",
      required: true,
      collectionId: users.id,
      maxSelect: 1,
      cascadeDelete: true,
    }),
    new BoolField({ name: "deleted" }),
    new DateField({ name: "client_updated" }),
  );
  for (const field of own) {
    collection.fields.add(field);
  }
  collection.fields.add(
    new AutodateField({ name: "created", onCreate: true, onUpdate: false }),
    new AutodateField({ name: "updated", onCreate: true, onUpdate: true }),
  );

  app.save(collection);
  return collection;
}

/**
 * Deletes a collection by name if it exists (for migration `down` steps).
 *
 * @param {core.App} app
 * @param {string} name
 */
function dropCollection(app, name) {
  let collection;
  try {
    collection = app.findCollectionByNameOrId(name);
  } catch (_) {
    return; // already gone
  }
  app.delete(collection);
}

module.exports = {
  OWNER_RULE,
  CREATE_RULE,
  UPDATE_RULE,
  BASE_FIELD_NAMES,
  createOwnedCollection,
  dropCollection,
};
