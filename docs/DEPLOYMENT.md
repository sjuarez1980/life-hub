# Deploying The Life Hub

A step-by-step walkthrough for putting The Life Hub on your TrueNAS server,
behind Nginx Proxy Manager, and onto your phones.

Do the parts **in order** the first time. Every step says **where** you are
(your PC, TrueNAS, Dockge, Nginx Proxy Manager or the PocketBase admin
screen), **what to do**, and **what you should see**. Plan on 1½–2 hours.
For later releases, see [Releasing an update](#releasing-an-update).

| Part | Where | Time |
| --- | --- | --- |
| [0. Get ready](#part-0-get-ready) | — | 10 min |
| [1. Android signing key](#part-1-create-the-android-signing-key-once) | PC | 10 min |
| [2. Build the release](#part-2-build-the-release) | PC | 5–10 min |
| [3. Prepare TrueNAS](#part-3-prepare-truenas) | TrueNAS | 10 min |
| [4. Start the server](#part-4-start-the-server-in-dockge) | Dockge | 10 min |
| [5. Web address and HTTPS](#part-5-the-web-address-and-https) | DNS, NPM | 15 min |
| [6. PocketBase settings](#part-6-pocketbase-settings) | Admin screen | 25 min |
| [7. Create accounts](#part-7-create-accounts-starting-with-your-own) | Admin screen | 5 min each |
| [8. Android phones](#part-8-put-the-app-on-android-phones) | Phones | 5 min each |
| [9. Final check](#part-9-final-check-from-outside-your-home) | PC | 5 min |

---

## Part 0: Get ready

### 0.1 What you need

- Your Windows PC with this project at `C:\dev\projects\life-hub` and
  Flutter working.
- Your password manager open. You'll save **five** things in it along the way.
- The TrueNAS web interface, and an admin user that is allowed to use SSH.
- Dockge and Nginx Proxy Manager (NPM), already running.
- Access to your domain's DNS settings (for example Cloudflare or your
  registrar).
- An email account to send mail from. A Gmail account with 2-Step
  Verification is the simplest.

### 0.2 Write down your values

Wherever this guide shows a word in angle brackets, use your value.

| Name | Example | How to find it |
| --- | --- | --- |
| `<domain>` | `juarezcloud.com` | The domain your other NPM sites use. The app will live at `https://lifehub.<domain>` |
| `<nas-ip>` | `192.168.1.133` | TrueNAS → Network, or the address you type to open TrueNAS |
| `<lan>` | `192.168.1.0/24` | The first three numbers of `<nas-ip>`, then `.0/24` |
| `<admin-user>` | `truenas_admin` | The name you sign in to TrueNAS with |
| `<port>` | `8090` | Keep 8090 unless another app on the NAS already uses it |

### 0.3 Check where Dockge keeps its stacks

Dockge only sees stacks inside its own stacks folder. This guide assumes it
is `/mnt/olympus/stacks`.

1. In TrueNAS: **Apps → Dockge → Edit**.
2. Find the storage setting for **Stacks**. Its host path should be
   `/mnt/olympus/stacks`.
3. If it is a different path, use that path instead wherever this guide says
   `/mnt/olympus/stacks`. **Exception:** the database path
   `/mnt/olympus/stacks/lifehub/pb_data` stays exactly as written; it is set
   in the stack's `compose.yaml`.

---

## Part 1: Create the Android signing key (once)

**Where: your PC.**

Every version of the Android app must be signed with the **same key**. If
you lose it, phones can't install updates: everyone has to uninstall the
app (losing anything not yet synced) and install a fresh copy. The backup in
step 1.6 matters.

**1.1** Open **PowerShell** and go to the project:

```powershell
cd C:\dev\projects\life-hub
```

**1.2** Check that `keytool` is there (it comes with Android Studio):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -help
```

- **You should see** a list of commands.
- If you get "not recognized" or "cannot find the path", run
  `flutter doctor -v` and look for the line **Java binary at:**.
  `keytool.exe` is in that same folder; use that path in step 1.5.

**1.3** Make a folder for keys **outside** the project:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\keys"
```

**1.4** In your password manager, create an entry **"The Life Hub – Android
upload key"** and have it **generate a long password**. Copy it.

**1.5** Create the key:

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\keys\lifehub-upload.jks" -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

It asks, one at a time:

- **Enter keystore password:** paste the password. Nothing shows while you
  type; that's normal. Press Enter.
- **Re-enter new password:** paste it again.
- **First and last name, organizational unit, organization, city, state,
  country code:** anything is fine (for example your name and `US`). Nobody
  sees these.
- **Is CN=... correct?** type `yes`.
- **You should see** a line ending in `[Storing ...lifehub-upload.jks]`.

This makes a 2048-bit RSA key named `upload`, valid for about 27 years.

**1.6** **Back it up now**, in the same password manager entry:

- the password (already there),
- a note: `alias = upload`,
- the file `lifehub-upload.jks` as an **attachment**. Open its folder with
  `explorer "$env:USERPROFILE\keys"`.

**1.7** Tell the build where the key is. Create the settings file from the
example and open it:

```powershell
Copy-Item android\key.properties.example android\key.properties
```

```powershell
notepad android\key.properties
```

This prints the exact `storeFile` line for your PC:

```powershell
"storeFile=$($env:USERPROFILE -replace '\\','/')/keys/lifehub-upload.jks"
```

Make the file contain exactly these four lines. Use the printed `storeFile`
line, and the **same** password on both password lines:

```properties
storeFile=C:/Users/<you>/keys/lifehub-upload.jks
storePassword=<your key password>
keyAlias=upload
keyPassword=<your key password>
```

Save and close Notepad.

**1.8** Make sure git will never pick it up:

```powershell
git status --short
```

- **You should see** nothing about `key.properties` or `.jks`. Both are
  gitignored. If either shows up, stop and fix that before going on.

---

## Part 2: Build the release

**Where: your PC.**

**2.1** In PowerShell, in `C:\dev\projects\life-hub`, run (your real
domain, **without** `https://` and **without** `lifehub.`):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-release.ps1 -Domain example.com
```

It builds the web app pointed at `https://lifehub.<domain>`, assembles the
server folder `build\stack\lifehub`, and builds the signed Android app.
Nothing is uploaded anywhere.

Options: `-SkipApk` builds only the server part. `-DockerTest` also
test-builds the server image, if Docker Desktop is running.

**2.2** It takes several minutes. At the end, **you should see**:

```
==> Done
Stack:  C:\dev\projects\life-hub\build\stack\lifehub
APK:    C:\dev\projects\life-hub\build\release\life-hub-1.0.0+1.apk
SHA256: ...
```

If it stops with a red error, the message says what's wrong (for example
"key.properties is missing" or "The keystore ... was not found"). Fix it and
run step 2.1 again.

---

## Part 3: Prepare TrueNAS

**Where: the TrueNAS web interface, then your PC.**

**3.1** In TrueNAS, open **System → Shell**. A terminal opens in the browser.

**3.2** Create the stack folder and the database folder (type your TrueNAS
password if asked):

```sh
sudo mkdir -p /mnt/olympus/stacks/lifehub/pb_data
```

**3.3** Give the database folder to the **apps** user (568), which the
server runs as:

```sh
sudo chown -R 568:568 /mnt/olympus/stacks/lifehub/pb_data
sudo chmod 750 /mnt/olympus/stacks/lifehub/pb_data
```

**3.4** Make **your** admin user the owner of the stack folder itself, so
you can copy files into it. **No `-R`**: `pb_data` must stay owned by 568.

```sh
sudo chown <admin-user>:<admin-user> /mnt/olympus/stacks/lifehub
```

**3.5** Check:

```sh
ls -ln /mnt/olympus/stacks/lifehub
```

- **You should see** a line for `pb_data` showing `568 568`.

**3.6** Turn on SSH if it's off: **System → Services → SSH** running and
set to start automatically. Your admin user must be allowed to use it:
**Credentials → Users →** your user **→ Edit →** allow SSH password login
(or add an SSH key).

**3.7** Back on your **PC**, in PowerShell in `C:\dev\projects\life-hub`,
copy the stack:

```powershell
scp -r build\stack\lifehub <admin-user>@<nas-ip>:/mnt/olympus/stacks/
```

This copies the server files into `/mnt/olympus/stacks/lifehub`. It never
touches `pb_data` or `.env` there, because the build folder has neither.
If it asks "Are you sure you want to continue connecting?", type `yes`, then
your TrueNAS password.

*No SSH?* If you have an SMB share of `/mnt/olympus/stacks`, copy the
**contents** of `build\stack\lifehub` (including the hidden-looking
`.dockerignore` and `.env.example`) into the share's `lifehub` folder
instead.

**3.8** In the TrueNAS Shell, check:

```sh
ls -la /mnt/olympus/stacks/lifehub
```

- **You should see** `compose.yaml`, `Dockerfile`, `.env.example`,
  `.dockerignore`, `VERSION`, `pb_data`, `pb_hooks`, `pb_migrations` and
  `pb_public`.

---

## Part 4: Start the server in Dockge

**Where: your PC, then Dockge.**

**4.1** Make the encryption key. On your **PC**:

```powershell
$b = New-Object byte[] 24; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); [Convert]::ToBase64String($b)
```

It prints 32 random characters. Save them in your password manager as
**"The Life Hub – PB_ENCRYPTION_KEY"**. The server encrypts the mail
password in its settings with it. Never change it once the server is in
use; if it is ever lost, you only need to type the mail settings in again.

**4.2** Open Dockge. **lifehub** should be in the list on the left. If it
isn't: click your profile icon (top right) → **Scan Stacks Folder**, then
reload the page.

**4.3** Click **lifehub** → **Edit**. Under the `compose.yaml` editor there
is a **.env** box. Paste, with your key from 4.1:

```
PB_ENCRYPTION_KEY=<your 32 characters>
LIFEHUB_PORT=8090
TZ=America/Denver
PUID=568
PGID=568
```

Don't change the `compose.yaml` box. Change `TZ` if you live in another
time zone.

**4.4** Click **Save**, then **Deploy**. The first time, it builds the
server: it downloads PocketBase from GitHub, checks it against the published
checksum, and copies in the app's files. That takes 1–3 minutes.

**4.5** Watch the log. **You should see**:

- `Server started at http://0.0.0.0:8080`, and
- a line with a long link containing **`/_/#/pbinstall/`**. **Copy the
  whole link** into Notepad; you need it in Part 6.

**4.6** Within about 30 seconds the stack shows **healthy** (green). The
health check calls `/api/health`. If it keeps restarting and the log says
**permission denied** for `pb_data`, redo steps 3.3 and 3.4, then click
**Restart**.

**4.7** From your **PC**, test it over the home network. This only reads;
it changes nothing:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl http://<nas-ip>:8090
```

- **You should see** `PASS` lines and no `FAIL`. The HTTPS checks are
  skipped for now; they come in Part 5.

---

## Part 5: The web address and HTTPS

**Where: your DNS provider, then Nginx Proxy Manager.**

**5.1 DNS.** Add a record **the same way as your other NPM sites**: type
**A**, name `lifehub`, value your home's public IP address (or a **CNAME**
`lifehub` to the same name the others use). Ports 80 and 443 on your router
must already forward to NPM, as they do for your other sites.

**5.2** In NPM: **Hosts → Proxy Hosts → Add Proxy Host**.

**5.3 Details tab:**

| Field | Value |
| --- | --- |
| Domain Names | `lifehub.<domain>` (press Enter so it becomes a tag) |
| Scheme | `http` |
| Forward Hostname / IP | `<nas-ip>` |
| Forward Port | `8090` |
| Cache Assets | **off** |
| Block Common Exploits | **on** |
| Websockets Support | **on** |

**5.4 Custom locations tab.** These block the admin screen from outside your
home. Add two:

1. **Add location**
   - Define location: `/_/`
   - Scheme `http`, Forward Hostname / IP `<nas-ip>`, Forward Port `8090`
   - Click the **gear icon** next to it and type (your `<lan>`):

     ```nginx
     allow 192.168.1.0/24;
     deny all;
     ```

2. **Add location** again, exactly the same, but Define location
   `/api/collections/_superusers/`, with the same two lines under its gear.

The first hides the admin screen; the second stops anyone outside your home
from even trying the admin password. Emailed links don't use `/_/`: they
open the app's own pages (`/reset-password/...`, `/confirm-email/...`), so
they work from anywhere.

**5.5 SSL tab:**

| Field | Value |
| --- | --- |
| SSL Certificate | **Request a new SSL Certificate** |
| Force SSL | **on** |
| HTTP/2 Support | **on** |
| HSTS Enabled | **on** |
| HSTS Subdomains | off |
| Email | yours; tick **I Agree** to the Let's Encrypt terms |

**5.6 Advanced tab.** Paste:

```nginx
proxy_buffering off;
proxy_cache off;
proxy_read_timeout 360s;
client_max_body_size 25m;
```

Why: live updates between devices are streamed by PocketBase as
Server-Sent Events (a long-lived HTTP response, not WebSockets), so NPM must
not buffer them. The Websockets switch does no harm, but these lines are
what make live updates work. The last line allows note attachments up to
20 MB.

**5.7** Click **Save**. NPM gets the certificate (about 30 seconds). If it
fails: the DNS record isn't active yet (wait 5–10 minutes and try again), or
port 80 doesn't reach NPM.

**5.8** In a browser, open `https://lifehub.<domain>`. **You should see** The
Life Hub's welcome screen with a padlock.

If it doesn't load **from home** but works on your phone's mobile data,
your router lacks hairpin NAT. That's your home network, not the app: at
home, use `http://<nas-ip>:8090`, or add a local DNS entry for
`lifehub.<domain>` pointing at NPM.

---

## Part 6: PocketBase settings

**Where: the PocketBase admin screen.** Always open it **from home**,
directly on the NAS: `http://<nas-ip>:8090/_/`. Through the domain it is
blocked on purpose (Part 5.4).

### 6.1 Create your admin account (the superuser)

1. Take the `pbinstall` link from step 4.5. Replace its start,
   `http://0.0.0.0:8080`, with `http://<nas-ip>:8090`, and open it.
2. Enter **your email** and a **new long password** from your password
   manager. Save it as **"The Life Hub – superuser"**.
3. You are now in the PocketBase Dashboard.

If the link says it has expired, create the account from the TrueNAS Shell
instead (this runs PocketBase's own command inside the container):

```sh
sudo docker exec -it lifehub /pb/pocketbase superuser upsert <your-email> '<your-password>' --dir /pb/pb_data
```

Then sign in at `http://<nas-ip>:8090/_/`.

### 6.2 Application settings

**Settings** (in the bar at the top) → **Application**:

1. **Application name:** `The Life Hub`
2. **Application URL:** `https://lifehub.<domain>`, with no `/` at the end.
   Emailed links are built from this, so it must be exact.
3. **User IP proxy headers:** add `X-Real-IP`. NPM sends it, so rate limits
   and logs see each visitor's real address instead of NPM's.
4. **Rate limiting:** **on**, keep the default rules. They slow down password
   guessing and floods.
5. Leave **Hide/Lock collection and record controls** **off** for now. It
   hides the collection settings you need in 6.4 and 6.5; you turn it on
   in 6.7.
6. **Save changes**.

### 6.3 Outgoing email

Needed for "choose your password" emails, **Forgot password?**, and your
admin sign-in codes (6.4). **Option A (Gmail) is the simplest.**

**Option A: Gmail with an app password**

1. Go to **myaccount.google.com → Security**. **2-Step Verification** must
   be on.
2. Go to **myaccount.google.com/apppasswords**, type the name `Life Hub`,
   click **Create**.
3. Copy the 16-letter password it shows. Save it as **"The Life Hub – Gmail
   app password"**.
4. In PocketBase: **Settings → Mail settings**:

   | Field | Value |
   | --- | --- |
   | Sender name | `The Life Hub` |
   | Sender address | your Gmail address (Gmail only sends as you) |
   | Use SMTP mail server | **on** |
   | SMTP server host | `smtp.gmail.com` |
   | Port | `587` |
   | TLS encryption | **Auto (StartTLS)** |
   | AUTH method | `PLAIN` |
   | Username | your Gmail address |
   | Password | the 16-letter app password |

5. **Save changes**, then **Send test email** to yourself.
6. Check your inbox **and spam**. Don't go on until it arrives.

**Option B: Resend, Brevo or a similar service** (mail comes from your own
domain; check their current free limits)

1. Sign up and add your domain (or a subdomain such as
   `lifehub.<domain>`). The service shows a few DNS records (SPF/DKIM,
   sometimes DMARC); add them at your DNS provider and wait until the
   service says the domain is verified.
2. Create an SMTP key in the service. **Resend:** **API Keys → Create API
   Key**, permission **Sending access**, domain = the one you verified. The
   key starts with `re_` and is shown only once; save it as **"The Life Hub
   – SMTP key"**.
3. Fill in PocketBase's Mail settings like Option A, but:
   - **Sender address** must end in **exactly** the domain you verified. If
     you verified `lifehub.<domain>`, use `noreply@lifehub.<domain>`.
   - **Resend:** host `smtp.resend.com`, port `587`, TLS **Auto
     (StartTLS)**, username `resend` (that word), password the `re_...` key.
   - **Other services:** the host, port (587 with StartTLS, or 465 with TLS
     **Always**), username and key they give you.
4. Send a test email as in Option A. If it times out, try port `465` with
   TLS **Always**.

### 6.4 Two-step sign-in for your admin account

Only once the test email arrives. The second step is a code emailed to you.

1. **Collections** (top bar) → **_superusers** (in the **System** group at
   the bottom of the left list).
2. Click the small round **gear** right next to the title **Collections /
   _superusers** (beside the refresh icon; its tooltip is "Collection
   settings"). No gear? **Hide/Lock collection and record controls** is on:
   turn it off in **Settings → Application** and come back.
3. In the panel, open the options tab and its **Auth methods** section.
4. Click **One-time password (OTP)** and tick **Enable** (keep the default
   length and duration).
5. Click **Multi-factor authentication (MFA)** and tick **Enable**.
6. **Save changes**.
7. Test: sign out and sign back in. After your password it asks for a code
   from your email.

If email ever breaks and you're locked out, reset your admin password from
the TrueNAS Shell, then fix the mail settings:

```sh
sudo docker exec -it lifehub /pb/pocketbase superuser upsert <your-email> '<new-password>' --dir /pb/pb_data
```

### 6.5 Check that strangers can't sign up

**Collections → users → gear → API Rules.** **Create rule** and **Delete
rule** must both show a **lock** ("Only superusers can perform this
action"). The app's migrations set this; you're only checking. Close without
changing anything. (The smoke test checks it too.)

### 6.6 Daily backups

1. **Settings → Backups** → **gear** next to "Backup options".
2. **Enable auto backups:** on.
   - Cron expression: `0 3 * * *` (every day at 3 a.m.)
   - Max auto backups to keep: `7`
3. **Save**.
4. Click **Initialize new backup**. One appears in the list within seconds.
5. These backups live in `pb_data/backups` on the same NAS, so protect them
   there too. In TrueNAS: **Data Protection → Periodic Snapshot Tasks → Add**,
   pick the dataset holding `/mnt/olympus/stacks`, run **daily**, keep **2
   weeks**.
6. Now and then, download a backup from this screen to your PC or cloud
   storage (or set up a TrueNAS Cloud Sync task).

**To restore a backup:** Settings → Backups → the backup's **Restore**
button (the server restarts with that data). Or: stop the stack in Dockge,
replace the contents of `pb_data` with an unzipped backup, and start it.

### 6.7 Lock the controls

Last, so nobody changes the database layout by accident (it comes only from
the app's migrations):

1. **Settings → Application**.
2. **Hide/Lock collection and record controls:** **on**.
3. **Save changes**.

This hides the collection gear. Turn it off again whenever a step needs it.

---

## Part 7: Create accounts, starting with your own

**Where: the PocketBase admin screen (from home).**

You never learn anyone's password, not even your own account's.

1. **Collections → users → + New record**.
2. **email:** the person's email. **name:** their name. Turn **Verified**
   on.
3. **Password / Password confirm:** have your password manager generate a
   random password, paste it into both, then **throw it away**. Nobody uses
   it (the server also marks it temporary).
4. **Create**.
5. Click the new record to open it → **⋯** menu (top right) → **Send
   password reset email**. (With the controls locked (6.7), an existing
   record opens locked; click **Unlock** at the bottom first if the menu
   isn't available.)
6. The person gets **"Choose your password for The Life Hub"**. They tap the
   button, choose their own password on the page that opens
   (`https://lifehub.<domain>/reset-password/...`), then sign in.
7. The link works for **30 minutes**. If it runs out, they tap **Forgot
   password?** on the sign-in screen for a fresh one.

Do this for **yourself first**: it proves the whole email flow works.

---

## Part 8: Put the app on Android phones

**Where: each phone.**

1. Copy `build\release\life-hub-<version>.apk` to the phone (USB cable, or a
   private Google Drive / OneDrive link).
2. Optional: check it's the file you built. Its SHA-256 is in
   `life-hub-<version>.apk.sha256`.
3. On the phone, tap the file. Android asks to allow installs from that app
   (Files, Drive...): **Allow from this source**, go back, tap **Install**.
4. Open **The Life Hub** → **Sign in to my server**. The server address is
   already filled in; enter your email and the password you chose in Part 7.
5. When asked, **allow notifications** and **alarms & reminders**, so
   reminders work.

On the web, go to `https://lifehub.<domain>` and sign in the same way.

---

## Part 9: Final check from outside your home

**Where: your PC, on your phone's hotspot (home Wi-Fi off).**

```powershell
powershell -ExecutionPolicy Bypass -File scripts\smoke-test.ps1 -BaseUrl https://lifehub.<domain> -ExpectAdminBlocked
```

It checks that:

- the web app loads, including typed addresses like `/weekly`, and its
  database files;
- `/api/health` answers;
- strangers see no tasks, notes, events, settings or users, and can't sign
  up;
- live updates stream through NPM;
- http redirects to https, and HSTS is on;
- the admin screen and admin sign-in are **blocked** from outside.

It changes nothing on the server. **You should see** all `PASS`. You can run
it again any time; leave out `-ExpectAdminBlocked` when running it from home.

You're live.

---

## Releasing an update

1. **Back up first:** admin screen → **Settings → Backups → Initialize new
   backup**.
2. Raise the version in `pubspec.yaml`, e.g. `version: 1.0.0+1` →
   `1.0.1+2`. The number after `+` must **always go up**, or phones refuse
   the update.
3. On your PC, repeat **Part 2** (build).
4. Repeat **step 3.7** (copy). Your `.env` and data on the NAS aren't
   touched.
5. In Dockge: **lifehub → Deploy**. Each version has its own image tag
   (`lifehub-server:<version>`), so Dockge builds the new one, and the server
   applies any database changes by itself on start. If Dockge keeps the old
   image, run in the TrueNAS Shell:
   `cd /mnt/olympus/stacks/lifehub && sudo docker compose up -d --build`.
6. Run the smoke test (**Part 9**).
7. Install the new APK on each phone (**Part 8**). It installs over the old
   one and keeps everything, because it is signed with the same key.

---

## Your password manager should now hold

| Secret | Where else it lives | Never in |
| --- | --- | --- |
| Android upload key: password, alias `upload`, `.jks` file attached | `%USERPROFILE%\keys\` and `android/key.properties` on your PC (gitignored) | git |
| PB_ENCRYPTION_KEY | the `.env` box in Dockge | git |
| Superuser email and password | nowhere else | anywhere else |
| Gmail app password or SMTP key | PocketBase mail settings (encrypted) | git |
| A note: `<nas-ip>`, port 8090, `/mnt/olympus/stacks/lifehub` | — | — |

All planner data (`pb_data`) lives only on the NAS and in its backups, never
in git or the image.

---

## If something goes wrong

| What you see | What it means | What to do |
| --- | --- | --- |
| `scp` says **Permission denied** | Step 3.4 was skipped | Run step 3.4, copy again |
| Dockge doesn't list **lifehub** | Its stacks folder is elsewhere | Check step 0.3; use **Scan Stacks Folder** |
| Container keeps restarting, "permission denied" in the log | `pb_data` isn't owned by 568 | Redo step 3.3, then Restart |
| Log says `PB_ENCRYPTION_KEY` is missing | The `.env` box is empty | Redo step 4.3 and Deploy |
| NPM certificate fails | DNS not active yet, or port 80 doesn't reach NPM | Wait 5–10 minutes and retry; check router port forwarding |
| Site works on mobile data but not at home | Router lacks hairpin NAT | Use `http://<nas-ip>:8090` at home, or add a local DNS entry |
| Test email never arrives | Wrong mail settings | Check spam; recheck 6.3; for Gmail make a new app password |
| Live updates don't appear on other devices | NPM is buffering | Check the Advanced tab lines in step 5.6 |
| Phone says "App not installed" on update | Version number didn't go up, or a different key | Raise the `+` number and rebuild on the PC that has your key |
