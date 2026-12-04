/// <reference path="../pb_data/types.d.ts" />

// Each person owns their password; the server admin never needs to know it.
//
// Whenever a superuser sets a user's password (new account or reset in the
// Dashboard), that password is treated as temporary: the user must choose a
// new one at their next sign-in. A password the user sets themselves, or
// through the "forgot password" email, clears the flag.

onRecordCreateRequest((e) => {
  if (e.hasSuperuserAuth()) {
    e.record.set("password_change_required", true);
  }
  e.next();
}, "users");

onRecordUpdateRequest((e) => {
  const body = e.requestInfo().body;
  if (body.password !== undefined && body.password !== null && body.password !== "") {
    e.record.set("password_change_required", e.hasSuperuserAuth());
  }
  e.next();
}, "users");

onRecordConfirmPasswordResetRequest((e) => {
  e.record.set("password_change_required", false);
  e.next();
}, "users");
