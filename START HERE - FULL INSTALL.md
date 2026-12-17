# Ascension v15: the complete app (everything in one place)

This zip holds every file the app needs, not just the changed ones. Use it to rebuild your GitHub repository from scratch.

## Keep the same repository
Delete the files inside your repository if you want a clean start, but **do not delete the repository itself**.
Android uses the build number of the repository to decide if an update is newer. A brand-new repository starts again at 1, and phones that already have Ascension will refuse to install it until they uninstall the old app first (which loses anything not synced).

## Upload
1. Unzip this file on your computer.
2. Open your repository on GitHub and click **Add file > Upload files**.
3. Open the unzipped folder, select **everything inside it** (the `Ascension` folder, the `.sql` files and this note) and drag it all into the GitHub page. Folders keep their structure.
4. Click **Commit changes**.

## Check the hidden files arrived
Some computers hide files and folders whose names start with a dot, and then they are not uploaded. After committing, check that your repository shows:
- a **.github** folder containing **workflows/build.yml**
- **Ascension/.gitignore**

If **.github/workflows/build.yml** is missing:
1. Click **Add file > Create new file**.
2. For the name, type exactly: `.github/workflows/build.yml`
3. Open `build.yml` from this zip (it is in `.github/workflows`) in Notepad, copy everything and paste it in.
4. Click **Commit changes**.

If **Ascension/.gitignore** is missing, create it the same way (name: `Ascension/.gitignore`) with these three lines:
```
node_modules/
dist/
android/
```

## What your repository should look like
```
.github/workflows/build.yml
Ascension/.gitignore
Ascension/capacitor.config.json
Ascension/main.js
Ascension/package.json
Ascension/assets/      (3 icon files)
Ascension/build/       (icon.png)
Ascension/signing/     (debug.keystore)
Ascension/www/         (index.html, config.js, hero.jpg, sw.js, manifest.webmanifest, 3 icons, char folder)
supabase-setup.sql
supabase-v15-titles.sql
make-me-creator.sql
```
There must be only **one** `index.html` in `Ascension/www`, and no extra copies of the app in other folders (for example an `Ascension-v15` folder).

## After the build
1. Open the **Actions** tab and wait for a green tick on the newest run.
2. Download the new installers from **Releases** (the newest version at the top).
3. Open the app. The sidebar on a computer, and **More > Account**, should say **Ascension v15.0.0**. If it shows anything else, you are still running an older install.
4. Android may keep the old icon until you uninstall and reinstall, or restart the phone. Sign in before uninstalling so your progress is synced.

## One time in Supabase
Open your project, go to **SQL Editor**, paste everything from `supabase-v15-titles.sql` and click **Run**. This lets titles appear next to names in Community.
