# Ascension v2: accounts, creator tools, lessons and community

You already have the GitHub repository working. This upgrade replaces a few files, runs one block of text in Supabase, and rebuilds. About 20 minutes. Do the parts in order.

## What is new
- **Accounts.** Everyone signs up with their own email, password and a name (like "Russell"). Each person's data is saved separately under their own account and syncs to their phone and laptop.
- **XP can be lost.** Each day you must finish **3 actions**. Missing a task costs half its XP. Falling short of 3 actions costs 3 XP for each one missing. Empty days in a row cost more each day. The most you can lose in a day is 60. Your first 2 days are free, and you get 1 rest day a week.
- **Trackers.** Log lifts (400 lb, 405, 410), pages read, clients landed, interviews, copy score, coding minutes and more. Ascension shows the growth since your first entry, flags new records, and tells you what to aim for next.
- **Goals that measure themselves.** Link a goal to a tracker and it fills in as you log. It tells you if you are ahead, on track or behind, and how much per day you need.
- **Community.** Lessons (you publish, members can suggest, you approve), a feed for tips, questions, philosophy debates and wins, and weekly Ranks.
- **Creator tab (only you).** Who is online right now, each person's level, streak, weekly progress, trackers and goals, and who needs a nudge.

---

## Part 1: Supabase (about 5 minutes)

1. Open your Supabase project, then **SQL Editor** in the left menu, then **New query**.
2. Open the file `supabase-setup.sql` from this folder, copy everything, paste it into Supabase, and press **Run**. You should see "Success". It is safe to run again.
3. In the left menu click **Authentication**, then **Sign In / Providers** (it may say **Providers**), open **Email**, and switch **Confirm email** **OFF**. Press **Save**. (If you leave it on, new members must click a link in an email before they can sign in, and Supabase's free email limit is only a few per hour.)

## Part 2: Put the new files on GitHub (about 10 minutes)

Your repository has a folder called **Ascension**. Everything below goes inside it, unless it says otherwise.

1. Open your repository on github.com, then the **Ascension** folder, then the **www** folder.
2. Click **index.html**, then the pencil icon (Edit), select all the text and delete it. Open the new `Ascension/www/index.html` from this download in Notepad, select all, copy, paste it into GitHub, then press **Commit changes** (green button), then **Commit changes** again.
3. Still in the **www** folder, open **config.js**, click the pencil, and replace the empty quotes with your two values from Supabase (Project Settings, then API Keys / Data API):
   ```
   window.ASCENSION_SUPABASE = { url: 'https://YOUR-PROJECT.supabase.co', anonKey: 'YOUR-ANON-OR-PUBLISHABLE-KEY' };
   ```
   Use the **anon / publishable** key. **Never** the secret or service_role key. Commit. Now nobody who installs the app has to paste anything.
4. Go back up to the **Ascension** folder. Click **Add file, then Upload files**. Drag in these from the download's `Ascension` folder: `package.json`, `main.js` and the whole **signing** folder. Commit. (The signing folder lets your phone update the app without uninstalling next time.)
5. Go to the repository's top level, open **.github**, then **workflows**, then **build.yml**. Click the pencil, delete everything, paste the contents of `build-workflow.yml` from this download, and Commit.
6. Click the **Actions** tab. A new run starts by itself (yellow dot). Wait until it has a green tick (about 6 to 10 minutes). If nothing starts, click **Build Ascension installers**, then **Run workflow**.
7. Click the finished run. At the bottom, under **Artifacts**, download **Ascension-Windows-Setup** and **Ascension-Android-APK**. Each downloads as a zip; unzip it.

## Part 3: Install (about 3 minutes)

- **Laptop:** run the new `Ascension-Setup-2.0.0.exe`. It installs over the old one.
- **Phone:** this one time, **uninstall the old Ascension first** (long-press the icon, Uninstall). The new one is signed differently. Then install the new APK. From now on, new versions install over the top and keep your data. If your phone blocks the install, allow "Install unknown apps" for your browser or Files app when it asks.

## Part 4: Make yourself the creator (2 minutes)

1. Open Ascension on the laptop. Choose **Create an account**, enter your email, a password and your name (for example **Russell**). If you used Ascension before and signed in with an email, use **Sign in** with that same email and you will be asked for a name. Your earlier data moves into your account.
2. In Supabase open **SQL Editor, New query**, paste the contents of `make-me-creator.sql`, replace `PUT-YOUR-EMAIL-HERE` with the email you just used (keep the quote marks), and press **Run**. The result table should show your email.
3. Close and reopen Ascension. A **Creator** tab appears. Do the same on your phone by signing in with the same email.

## Part 5: Invite people

Send them the Setup.exe or the APK. They tap **Create an account**, choose a name, and start from zero. Their data is private to them. You will see them in **Creator, then Members** with a green dot when they are online.

- **Lessons:** Community, then Learn, then **Write a lesson**. Yours publish immediately. Members use **Share what you know**; those land in **Creator, then Lessons** for you to approve.
- **Announcements:** Community, then Feed, then choose **Announcement** (only you see that option).

---

## Good to know (honest limits)
- **What you can see about members:** level, streak, weekly XP, tracker progress (as numbers and percent) and goal progress. You can not see their journal notes, their money amounts or their private data. Members are told this when they sign up. Financial tracker values are hidden from you too; you only see the percent change.
- **Levels are worked out on each person's device** and shared when they are online. A technical person could fake theirs. For a friends-and-community group this is fine; it is not a competition-grade scoreboard.
- **"Online"** means the app reported in during the last 3 minutes, so a member must have the app open and a connection.
- **Forgot password:** there is no email reset yet. In Supabase, **Authentication, then Users**, open the person and choose **Send password recovery** or delete the user so they can sign up again.
- **Erase all data** on one device wipes it on every device of that account, and the 2-day warm-up starts again.
- **Free Supabase plan:** fine for a community of a few hundred. The project pauses after a week of no use; open it in Supabase and click Restore.
- **Keep the GitHub repository private.** The signing key in it is only for updating the app, but private is safer.
