# Deploying The Life Hub

Everything you do by hand to put The Life Hub on your TrueNAS server, behind
Nginx Proxy Manager, and onto your phones. Do the parts in order the first
time; part K covers later updates.

Throughout, replace:

| Placeholder | Example | What it is |
| --- | --- | --- |
| `<domain>` | `example.com` | Your domain. The app lives at `https://lifehub.<domain>` |
| `<nas-ip>` | `192.168.1.20` | Your TrueNAS server's address on the home network |
| `<lan>` | `192.168.1.0/24` | Your home network range (the first three numbers of `<nas-ip>`, then `.0/24`) |
| `<port>` | `8090` | The NAS port for the app (`LIFEHUB_PORT` in `.env`) |

What goes where:

- **TrueNAS** keeps the database at `/mnt/olympus/stacks/lifehub/pb_data`.
- **Dockge** builds and runs the `lifehub` stack from `/mnt/olympus/stacks/lifehub`.
  This assumes Dockge's stacks folder is `/mnt/olympus/stacks`.
- **Nginx Proxy Manager (NPM)** gives `https://lifehub.<domain>` its
  certificate and forwards it to `<nas-ip>:<port>`.
- **PocketBase** (inside the container) serves the web app at `/`, the API at
  `/api/` and its admin screen at `/_/`.

---

## A. Android release signing (once, on your PC)

Android only installs an update if it is signed with the same key as the
installed app. This key is permanent: **if you lose it, phones can't update
The Life Hub; everyone has to uninstall it (losing anything not yet synced)
and install a new copy.**

1. Find `keytool`. It comes with Android Studio's Java:

   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -help
   ```

   If that path doesn't exist, run `flutter doctor -v` and look for "Java
   binary at:". `keytool.exe` is in the same folder.

2. Make a folder for keys **outside the repository**:

   ```powershell
   New-Item -ItemType Directory -Force "$env:USERPROFILE\keys"
   ```

3. Create the upload keystore. It asks for a password (use a long, new one
   and save it in your password manager **now**), then your name and
   organisation (any values are fine; they aren't shown to anyone), then
   `yes`:

   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\keys\lifehub-upload.jks" -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   This creates `lifehub-upload.jks`, a 2048-bit RSA key valid for about 27
   years, named `upload`.

4. Create `android\key.properties` from the example:

   ```powershell
   Copy-Item android\key.properties.example android\key.properties
   notepad android\key.properties
   ```

   Fill it in. Use forward slashes in the path, and put the same password
   on both password lines (PKCS12 keystores use one password):

   ```properties
   storeFile=C:/Users/<you>/keys/lifehub-upload.jks
   storePassword=<the keystore password>
   keyAlias=upload
   keyPassword=<the keystore password>
   ```

   `android/key.properties` and `*.jks` are gitignored. Check with
   `git status`: neither may ever appear there.

5. **Back up now.** In your password manager, make an entry "The Life Hub
   Android upload key" with:
   - the keystore password,
   - the alias `upload`,
   - the `lifehub-upload.jks` file itself as an attachment (or keep it in
     another backup you trust, off this PC).

---

## B. Build a release (on your PC)

1. Raise the version in `pubspec.yaml` for every release you give out
   (`version: 1.0.1+2`; the number after `+` must always go up, or phones
   won't install the update).

2. Build:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\build-release.ps1 -Domain <domain>
   ```

   It builds the web app pointing at `https://lifehub.<domain>`, puts it in
   `build\stack\lifehub` with the server files, and builds the signed APK
   at `build\release\life-hub-<version>.apk` (with its SHA-256 checksum).
   Add `-SkipApk` to build only the server part. `-DockerTest` also
   test-builds the image if Docker Desktop is running.

---

## C. TrueNAS: the stack folder and database folder (once)

1. In TrueNAS, open **System → Shell** (or SSH in as your admin user).

2. Create the folders and give the database folder to the `apps` user
   (568), which the server runs as:

   ```sh
   sudo mkdir -p /mnt/olympus/stacks/lifehub/pb_data
   sudo chown -R 568:568 /mnt/olympus/stacks/lifehub/pb_data
   sudo chmod 750 /mnt/olympus/stacks/lifehub/pb_data
   ```

3. Copy the stack from your PC. Either:

   - **SSH** (TrueNAS: System → Services → SSH must be running, and your
     admin user must be allowed to use it). From the repository on your PC:

     ```powershell
     scp -r build\stack\lifehub <admin-user>@<nas-ip>:/mnt/olympus/stacks/
     ```

     This merges `build\stack\lifehub` into
     `/mnt/olympus/stacks/lifehub`. `pb_data` and `.env` on the NAS are left
     alone, because the stack folder doesn't contain them.

   - **or an SMB share** of `/mnt/olympus/stacks`: copy the *contents* of
     `build\stack\lifehub` (including `.dockerignore` and `.env.example`)
     into the share's `lifehub` folder.

---

## D. Dockge: start the server

1. Generate the encryption key on your PC (32 random characters):

   ```powershell
   $b = New-Object byte[] 24; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); [Convert]::ToBase64String($b)
   ```

   Save it in your password manager as "The Life Hub PB_ENCRYPTION_KEY".
   It encrypts the mail password stored in the server's settings. It must
   never change once the server holds data; if it is lost, you only need to
   re-enter the mail settings.

2. Open Dockge. **lifehub** should be in the stack list. If it isn't,
   reload the page.

3. Open it, click **Edit**, and in the **.env** box enter (copying
   `.env.example`):

   ```
   PB_ENCRYPTION_KEY=<the key from step 1>
   LIFEHUB_PORT=8090
   TZ=America/Denver
   PUID=568
   PGID=568
   ```

   If port 8090 is already used on the NAS, pick another free port and use
   it everywhere this guide says `<port>`.

4. Click **Save**, then **Deploy** (or **Start**). The first deploy builds
   the image: it downloads PocketBase from GitHub, checks it against the
   published checksum, and copies in the migrations, hooks and web app.
   That takes a minute or two.

5. Watch the log until it shows `Server started at http://0.0.0.0:8080`.
   On the very first start it also prints a line with
   `/_/#/pbinstall/...`; keep the log open for part F.

6. The container should become **healthy** within about 30 seconds (the
   health check calls `/api/health`). If it keeps restarting, the log
   says why. "permission denied" on `pb_data` means step C2 was skipped.

7. On your PC, check it from the home network:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl http://<nas-ip>:<port>
   ```

---

## E. Nginx Proxy Manager

**DNS first:** `lifehub.<domain>` needs a DNS **A record** pointing at your
home's public IP address, the same as your other NPM hosts. Ports 80 and
443 on your router must already forward to NPM. Let's Encrypt needs port 80
reachable to issue the certificate.

1. In NPM, **Hosts → Proxy Hosts → Add Proxy Host**.

2. **Details** tab:
   - Domain Names: `lifehub.<domain>`
   - Scheme: `http`
   - Forward Hostname / IP: `<nas-ip>`
   - Forward Port: `<port>`
   - Cache Assets: **off**
   - Block Common Exploits: **on**
   - Websockets Support: **on**

   About live updates: PocketBase's realtime uses Server-Sent Events, a
   long-lived HTTP response, not WebSockets. The Websockets switch does no
   harm, but what makes live updates work is turning proxy buffering off
   (step 5).

3. **Custom locations** tab. Block the admin screen and superuser sign-in
   from outside your home network:
   1. **Add location**:
      - Define location: `/_/`
      - Scheme `http`, Forward Hostname / IP `<nas-ip>`, Forward Port `<port>`
      - Click the **gear** icon and enter:

        ```nginx
        allow <lan>;
        deny all;
        ```

   2. **Add location** again, the same way, for
      `/api/collections/_superusers/`, with the same two lines.

   The first rule hides the admin screen. The second stops anyone outside
   your home network from even trying the superuser password. Emailed
   links do **not** use `/_/`: they open the app's own pages
   (`/reset-password/...` and `/confirm-email/...`), so they work from
   anywhere.

4. **SSL** tab:
   - SSL Certificate: **Request a new SSL Certificate** (Let's Encrypt)
   - Force SSL: **on**
   - HTTP/2 Support: **on**
   - HSTS Enabled: **on** (HSTS Subdomains: off)
   - Email for Let's Encrypt: yours; accept the Let's Encrypt terms.

5. **Advanced** tab, Custom Nginx Configuration:

   ```nginx
   # Live updates: PocketBase streams them (Server-Sent Events); don't buffer.
   proxy_buffering off;
   proxy_cache off;
   proxy_read_timeout 360s;
   # Note attachments are up to 20 MB.
   client_max_body_size 25m;
   ```

6. **Save**. NPM requests the certificate. If that fails, check the A record
   and that port 80 reaches NPM.

7. Check from the home network:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl https://lifehub.<domain>
   ```

   Then check from **outside** (e.g. your PC on your phone's hotspot, with
   Wi-Fi off the home network), which also checks that `/_/` is blocked:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl https://lifehub.<domain> -ExpectAdminBlocked
   ```

   **From inside your home network** the `/_/` block depends on the
   address NPM sees. With hairpin NAT it may see your router's public
   address and refuse you too. The admin screen always works directly at
   `http://<nas-ip>:<port>/_/` from home; use that.

---

## F. PocketBase production checklist

Open the admin screen **from home** at `http://<nas-ip>:<port>/_/`.

### F1. Create your superuser
1. Copy the `/_/#/pbinstall/...` link from the first-start log (part D5),
   change its start to `http://<nas-ip>:<port>`, and open it. If the link
   has expired, restart the stack and a fresh one is printed.
2. Use an email address you read and a long, unique password from your
   password manager. Save it there as "The Life Hub superuser".
3. You are signed in to the Dashboard.

### F2. Application settings (Settings → Application)
1. **Application name:** `The Life Hub`
2. **Application URL:** `https://lifehub.<domain>` (no trailing slash).
   Emailed links are built from this.
3. **User IP proxy headers:** add `X-Real-IP`. NPM sends it, so rate limits
   and logs see each visitor's real address instead of NPM's.
4. **Rate limiting:** turn it **on** and keep the default rules. They slow
   down password guessing and floods.
5. **Hide collection create and edit controls:** on, so the schema isn't
   edited by accident. It comes only from migrations.
6. Save.

### F3. Outgoing email (Settings → Mail settings)
Needed for "choose your password" emails, "Forgot password?" and the
superuser sign-in codes in F4. Pick one:

**Option 1: Gmail with an app password** (simplest; good for a household)
1. Your Google account needs **2-Step Verification** on
   (myaccount.google.com → Security).
2. Go to myaccount.google.com/apppasswords, create one named
   `Life Hub`, and copy the 16-character password. Save it in your
   password manager.
3. In PocketBase Mail settings:
   - Sender name: `The Life Hub`
   - Sender address: your Gmail address. Gmail only sends as you.
   - **Use SMTP mail server:** on
   - SMTP server host: `smtp.gmail.com`, Port: `587`
   - TLS encryption: **Auto (StartTLS)**
   - AUTH method: `PLAIN`
   - Username: your Gmail address. Password: the app password.
4. Save, then **Send test email** to yourself.

**Option 2: a transactional email service** (sends from
`lifehub@<domain>`; better delivery). Brevo, Resend and similar services
have free plans (check their current limits):
1. Sign up and add your domain. The service shows DNS records (SPF/DKIM,
   sometimes DMARC); add them at your DNS provider and wait until the
   service says the domain is verified.
2. Create an SMTP key or password in the service.
3. In PocketBase Mail settings: sender `The Life Hub` <`lifehub@<domain>`>,
   SMTP on, and the host, port (587 with StartTLS, or 465 with TLS),
   username and password the service gives you.
4. Save, then **Send test email**.

Check the test email arrives and isn't in spam before going on.

### F4. Two-factor sign-in for the superuser
PocketBase's two-factor sign-in (MFA) is the password plus a one-time code
emailed to you, so F3 must work first.
1. Go to **Collections → _superusers** → the **gear** (collection settings)
   → **Options**.
2. Turn **One-time password (OTP)** on (keep the default code length and
   duration).
3. Turn **Multi-factor authentication (MFA)** on.
4. Save. Sign out and sign in again: after the password it should ask for
   the code sent to your email.

If mail ever breaks and you can't get codes, sign in to TrueNAS, open the
container's console in Dockge (or `sudo docker exec -it lifehub sh`), and
run `/pb/pocketbase superuser upsert <email> <new-password> --dir /pb/pb_data`.
Then fix the mail settings.

### F5. Confirm sign-up is off
1. **Collections → users → gear → API Rules.** **Create rule** must show the
   lock: "Only superusers can perform this action". The migrations set
   this, and the smoke test checks it from outside.
2. Check the **Delete rule** is locked too.

### F6. Daily backups (Settings → Backups)
1. Turn **Auto backups** on with cron `0 3 * * *` (3:00 every day) and
   **Max auto backups** `7`.
2. **Initialize a backup now** and check it appears in the list.
3. These backups are stored in `pb_data/backups` on the NAS, so they don't
   survive a lost disk pool on their own. Also:
   - In TrueNAS, add a **Periodic Snapshot Task** for the dataset holding
     `/mnt/olympus/stacks` (daily, keep 2 weeks).
   - Copy backups off the NAS: a TrueNAS Cloud Sync or Replication task, or
     download one from this screen now and then.
4. To restore: Settings → Backups → the backup's **Restore** button (the
   server restarts with that data). Or stop the stack, replace `pb_data`
   with an unzipped backup, and start it again.

---

## G. Create an account and send a "choose your password" email

You never know anyone's password. Not even your own account's: create
yours the same way.

1. Dashboard (from home) → **Collections → users → + New record**.
2. Fill in **email** and **name**. Turn **Verified** on.
3. **Password / Password confirm:** generate a long random password, paste
   it into both, and don't keep it. Nobody will use it. The server also
   marks it temporary, so it could never stay anyway.
4. **Create**.
5. Open the new record, click the **⋯** menu at the top right → **Send
   password reset email**.
6. The person gets "Choose your password for The Life Hub" with a button to
   `https://lifehub.<domain>/reset-password/...`. They pick a password on
   that page (only they know it), then sign in on the web or in the
   Android app with their email and that password.
7. The link works for 30 minutes. If it expires, they tap **Forgot
   password?** on the sign-in screen and enter their email, which sends the
   same kind of link.

---

## H. Install the app on Android phones

1. Copy `build\release\life-hub-<version>.apk` to the phone (USB, or a
   private Google Drive / OneDrive link).
2. Optional: check it is the file you built. Its SHA-256 is in
   `life-hub-<version>.apk.sha256`.
3. On the phone, open the APK. Android asks to allow installs from that app
   (Files, Drive...): allow it for that app only, then **Install**.
4. Open The Life Hub → **Sign in to my server**. The server address is
   already filled in; enter the email and the password chosen in part G.
5. When it asks, allow notifications (and exact alarms) for reminders.

---

## I. Smoke test any time

```powershell
powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl https://lifehub.<domain>
```

It checks:
- the web app loads, including typed addresses like `/weekly`, and its database files;
- `/api/health` answers;
- anonymous visitors see no tasks, notes, events, settings or users, and can't sign up;
- live updates stream through NPM;
- http redirects to https, and HSTS is on.

With `-ExpectAdminBlocked` it also checks that `/_/` and superuser sign-in
are refused; run that from outside your home network. It changes nothing on
the server.

---

## J. Secrets: where each one lives

| Secret | Where it lives | Never in |
| --- | --- | --- |
| Upload keystore + password | `%USERPROFILE%\keys\`, password manager | the repository |
| `android/key.properties` | your PC only (gitignored) | git |
| `PB_ENCRYPTION_KEY` | Dockge `.env` on the NAS, password manager | git |
| Superuser password | password manager | anywhere else |
| Gmail app password / SMTP key | PocketBase mail settings (encrypted), password manager | git |
| `pb_data` (all planner data) | the NAS, backups | git, the image |

---

## K. Updating later

1. Raise `version:` in `pubspec.yaml` (part B1).
2. Run `scripts\build-release.ps1 -Domain <domain>` (part B2).
3. Copy the stack to the NAS again (part C3). Your `.env` and `pb_data`
   stay as they are.
4. In Dockge, open **lifehub** → **Deploy**. Each version has its own image
   tag (`lifehub-server:<version>`), so Dockge builds the new image. On
   start, the server applies any new migrations by itself. If Dockge keeps
   the old image, run this in the TrueNAS shell:
   `cd /mnt/olympus/stacks/lifehub && sudo docker compose up -d --build`.
5. Run the smoke test (part I).
6. Give out the new APK (part H). It installs over the old one, keeping
   the planner, because it is signed with the same key.

Make a backup first (Settings → Backups → Initialize) before any update
that includes new migrations.
