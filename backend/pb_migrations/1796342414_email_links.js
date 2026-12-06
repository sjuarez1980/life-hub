/// <reference path="../pb_data/types.d.ts" />

// Step 1.11: emailed links open the web app, not the admin screen.
//
// PocketBase's default "reset password" and "confirm email change" emails
// link to the admin screen (/_/#/auth/...), which Nginx Proxy Manager blocks
// from outside the home network. These templates link to the web app's own
// pages instead (lib/features/auth/email_link_screens.dart):
//   {APP_URL}/reset-password/{TOKEN}  - choose a password (new account or
//                                       forgotten password)
//   {APP_URL}/confirm-email/{TOKEN}   - confirm a new email address
// {APP_URL} is Settings > Application > Application URL.

const resetBody = `<p>Hello,</p>
<p>Use the button below to choose your password for {APP_NAME}. Only you will know it; the server admin never sees it.</p>
<p>
  <a class="btn" href="{APP_URL}/reset-password/{TOKEN}" target="_blank" rel="noopener">Choose my password</a>
</p>
<p>The link works for 30 minutes. If it has expired, use "Forgot password?" on the sign-in screen to get a new one.</p>
<p>If you didn't expect this email, you can ignore it; nothing changes.</p>
<p>{APP_NAME}</p>`;

const emailBody = `<p>Hello,</p>
<p>Use the button below to confirm your new email address for {APP_NAME}. You will be asked for your password.</p>
<p>
  <a class="btn" href="{APP_URL}/confirm-email/{TOKEN}" target="_blank" rel="noopener">Confirm my new email</a>
</p>
<p>If you didn't ask to change your email, you can ignore this email; nothing changes.</p>
<p>{APP_NAME}</p>`;

migrate(
  (app) => {
    const users = app.findCollectionByNameOrId("users");
    users.resetPasswordTemplate.subject = "Choose your password for {APP_NAME}";
    users.resetPasswordTemplate.body = resetBody;
    users.confirmEmailChangeTemplate.subject = "Confirm your new email for {APP_NAME}";
    users.confirmEmailChangeTemplate.body = emailBody;
    app.save(users);
  },
  (app) => {
    // Back to links into the admin screen, PocketBase's default.
    const users = app.findCollectionByNameOrId("users");
    users.resetPasswordTemplate.subject = "Reset your {APP_NAME} password";
    users.resetPasswordTemplate.body = resetBody
      .replace("{APP_URL}/reset-password/{TOKEN}", "{APP_URL}/_/#/auth/confirm-password-reset/{TOKEN}");
    users.confirmEmailChangeTemplate.subject = "Confirm your {APP_NAME} new email address";
    users.confirmEmailChangeTemplate.body = emailBody
      .replace("{APP_URL}/confirm-email/{TOKEN}", "{APP_URL}/_/#/auth/confirm-email-change/{TOKEN}");
    app.save(users);
  },
);
