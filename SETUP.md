# Cloud sync + Manager Dashboard setup (Supabase)

You do this once. It takes about 15 minutes.

## 1. Create the Supabase project
1. Go to supabase.com and sign up (free plan is fine).
2. Click **New project**. Name it `tavolino-warehouse`, choose a database password (save it somewhere), pick the region closest to you (e.g. Sydney), and create it. Wait a couple of minutes.

## 2. Create the database
1. Make up a long random **device key** (20+ letters and numbers, e.g. `k7Qm2xVb9TrLw4NpZs8Dh3Jc`). Keep it handy.
2. Open the file `supabase.sql` in Notepad. Replace `REPLACE_WITH_YOUR_DEVICE_KEY` with your device key. Copy the whole file.
3. In Supabase, open **SQL Editor**, click **New query**, paste, and click **Run**. It should say "Success".

## 3. Create the manager login for the dashboard
1. In Supabase, go to **Authentication** > **Users** > **Add user** > **Create new user**.
2. Enter the manager's email and a strong password. Tick **Auto Confirm User**. Create it.
3. In **Authentication** > **Sign In / Providers** (or **Providers**), make sure **Email** is on, and turn **off** "Allow new users to sign up" so nobody else can create a login.

## 4. Put the keys in the app
1. In Supabase, go to **Project Settings** > **API** (or **Data API**).
2. Copy the **Project URL** and the **anon public** key (NOT the service_role key; never use that one).
3. Open `config.js` in Notepad and fill in:
   - `url`: the Project URL
   - `anonKey`: the anon public key
   - `deviceKey`: the device key from step 2
4. Save the file.

## 5. Upload to GitHub
Upload **all files** from the zip to your repository (Add file > Upload files > Commit changes), the same as before. That includes `config.js` and `dashboard.html`.

## 6. Use it
- **Phones:** open the app as normal. Records send to the cloud automatically when there is internet (after each task, when the app opens, when the phone reconnects, and every 5 minutes). Staff see "Synced hh:mm" at the bottom of their screen. The manager can also press **Sync to cloud now** under Settings.
- **Manager on a PC:** open `https://YOURUSERNAME.github.io/YOURREPO/dashboard.html`, log in with the email and password from step 3.

## Good to know
- The dashboard shows live "who is doing what", picks completed, average minutes per pick, hours by task, staff performance, and downloads (detailed, summary, picking report).
- Records already on phones (from before cloud sync) are sent the first time a phone syncs.
- The anon key and device key are visible to anyone who can view your GitHub files. The data itself is protected: only a logged-in manager can read it, and phones can only add records. If your repository is public and you are worried, change the device key (re-run step 2 with a new key, update `config.js`, re-upload).
- Staff PINs are not sent to the cloud.
