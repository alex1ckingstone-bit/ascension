# Ascension: make your Windows Setup and Android app

This folder holds everything needed to produce two files:

- **Ascension-Setup-1.0.0.exe** for your laptop (Windows). It installs Ascension, adds a Start menu entry and a desktop icon.
- **app-debug.apk** for your phone (Android). It installs Ascension as a normal app with its own icon.

You do not install any programmer tools. GitHub (free) builds both files for you on its own computers.

## Step 1: Make a free GitHub account

1. Go to github.com and choose **Sign up**.
2. Use your email, pick a password and a username, and confirm your email.

## Step 2: Create a place for the project

1. Sign in, click the **+** at the top right, then **New repository**.
2. Name it `ascension`. Choose **Private** so only you can see it.
3. Click **Create repository**.

## Step 3: Upload this folder

1. Unzip `ascension-installer.zip` on your laptop.
2. On the new repository page, click **uploading an existing file**.
3. Open the unzipped folder, select **everything inside it**, and drag it onto the GitHub page. This includes the folders `www`, `build`, `assets` and `.github`.
4. Wait for the upload to finish, then click **Commit changes**.

If the `.github` folder did not upload (it can be hidden on some computers):

1. In your repository click **Add file**, then **Create new file**.
2. In the name box type exactly `.github/workflows/build.yml` (typing the slashes makes the folders).
3. Open `build-workflow.yml` from this folder in Notepad, copy everything, and paste it into the big box.
4. Click **Commit changes**.

## Step 4: Let GitHub build the files

1. Click the **Actions** tab at the top of your repository. If GitHub asks, click **I understand my workflows, go ahead and enable them**.
2. Click **Build Ascension installers** on the left, then **Run workflow**, then the green **Run workflow** button. (It may also start by itself after the upload.)
3. Wait about 10 minutes. Two jobs run: **Windows Setup.exe** and **Android APK**. A green tick means success.

## Step 5: Download your installers

1. Click the finished run (the top entry in the list).
2. Scroll to **Artifacts** at the bottom of the page.
3. Download **Ascension-Windows-Setup** and **Ascension-Android-APK**. Each downloads as a zip. Unzip them to get the `.exe` and the `.apk`.

## Install on your laptop (Windows)

1. Double-click `Ascension-Setup-1.0.0.exe`.
2. Windows may show a blue "Windows protected your PC" box because the app is not signed by a company. Click **More info**, then **Run anyway**.
3. Follow the installer. Open Ascension from the desktop icon or Start menu.

## Install on your phone (Android)

1. Copy `app-debug.apk` to your phone (email it to yourself, use Google Drive, or a USB cable).
2. Tap the file. If Android says it cannot install from this source, tap **Settings** and allow installs from that app (Files, Chrome or Drive), then go back.
3. If Play Protect warns you, choose **Install anyway**. The app is yours and is not on the Play Store.
4. Open Ascension. When it asks to send notifications, tap **Allow**. This lets reminders ring even when the app is closed.

## Part 2: Turn on sync between your laptop and phone (free)

Ascension can keep your laptop and phone in step through a free online database from Supabase. Only you can read your data, because it is locked to your login. Do this once.

1. **Make a Supabase account.** Go to supabase.com, choose **Start your project**, and sign up.
2. **Create a project.** Click **New project**. Name it `ascension`. Make up a database password and save it somewhere (you will not need it day to day). Pick the **Free** plan and the region closest to you, then click **Create new project**. Wait about two minutes.
3. **Create the table.** In the left menu click **SQL Editor**, then **New query**. Open `supabase-setup.sql` from this folder in Notepad, copy everything, paste it into the box and click **Run**. You should see "Success".
4. **Make sign-up simple.** In the left menu go to **Authentication**, then **Sign In / Providers** (or **Providers**), open **Email**, and turn **Confirm email** off, then **Save**. If you cannot find it, skip this: Ascension will tell you to confirm by email instead.
5. **Copy two values.** Go to **Project Settings**, then **API** (or **API Keys**). Copy the **Project URL** (starts with `https://`) and the **anon** or **publishable** key.
   - Use only the anon or publishable key. Never use the `service_role` or secret key.
6. **Connect the laptop.** Open Ascension, go to **Insights**, find **Sync between your devices**, paste the URL and key, and tap **Save connection**. Enter your email and a password, then tap **Create account**. The label at the top changes to **Synced**.
7. **Connect the phone.** Open Ascension, go to **Insights**, paste the same URL and key, then enter the same email and password and tap **Sign in**. Your data appears.

Good to know:

- Set up the second device while it is still empty. If both devices already have separate data when you sign in, the most recently edited copy replaces the other.
- Changes reach the other device within about 20 seconds, or straight away when you open the app. You can also tap **Sync now**.
- It works with no internet. Changes send when you are back online.
- Supabase pauses free projects that have had no activity for about a week. If sync stops, open your Supabase dashboard and click **Restore project**. Your data is kept.
- Optional: to skip pasting the URL and key on each device, put them in `www/config.js` before you build.

## How your data works

- Without sync, each device keeps its own data.
- With sync, your data is stored in your own Supabase project and every signed-in device stays in step.
- Backup still works either way. Open **Insights**, tap **Create backup text**, copy it, and on another device paste it into the box and tap **Restore from text below**.
- If you uninstall the app, its local copy goes with it. With sync on, signing in again brings it back.
- To bring over what you already entered in the Claude page, use the same Backup steps there.

## Updating later

If you change anything, upload the changed files to the same repository and run the build again.

## If the build fails

A red cross in the Actions tab means a step failed. Click it, copy the red error text, and send it to me. I will fix it.
