# Ascension v15 update

## 1. Upload the app files
1. Open your repository on GitHub, then the **Ascension** folder.
2. **Add file > Upload files**: drag in `package.json` from this zip's **Ascension** folder. Commit.
3. Open **Ascension/www**, **Add file > Upload files**, drag in `index.html`. Commit.

If you have not uploaded v14.1 yet (new icon and the fixed workflow), also upload the icon files and replace the workflow as below:
- **Ascension/assets/**: `icon-only.png`, `icon-foreground.png`, `icon-background.png` (delete any other icon files there, such as `logo.png`)
- **Ascension/build/**: `icon.png`
- **Ascension/www/**: `icon-192.png`, `icon-512.png`, `apple-touch-icon.png`
- Workflow: open your workflow file in **.github/workflows**, click the pencil, replace everything with the contents of **.github/workflows/build.yml** from this zip. Do not upload it as a second file.

## 2. Turn on titles in Community (one time)
1. Open your Supabase project, then **SQL Editor**.
2. Paste everything from `supabase-v15-titles.sql` and click **Run**.

Until you do this, achievements and titles still work in the app; titles just do not appear next to names in Community.

## What is new
### Achievements and titles (Progress > Awards)
- 35 achievements in Bronze, Silver, Gold and Mythic: streaks, tasks, perfect days, levels, balance across life areas, workouts, check-ins, people, money, goals and trackers.
- They are worked out from what you actually did, so they cannot be faked. Once earned, they stay earned.
- 20 of them unlock a title. Pick one to wear; it shows on Today, in the sidebar and next to your name in Community.
- "Show my title next to my name in Community" lets each person show or hide theirs. It is on by default.
- Unlocking one plays a short celebration. Today shows the achievement you are closest to.
- Achievements you already earned before this update are recorded quietly the first time you open v15.

### New look
- Today has a new status window: big level, rank, title, XP to the next level, a live "day resets in" countdown, and tiles for today's XP against your daily limit, streak (with your best), daily minimum and the last 7 days.
- On wide screens Today uses two columns: your tasks on the left, daily minimum, alerts, next achievement and mood on the right. On phones the most important parts come first.
- Each task shows the XP it is worth (green once earned), a colour stripe for its life area, and a quieter "if missed" label. The delete button only appears when you hover on a computer.
- The add-task form is shorter; the XP rules and level limits fold away under "How task XP works".
- Phone header is one compact line with a sync status dot and an Appearance button.
- The sidebar shows your level, rank, title and XP bar.
- Messages appear in the bottom-right corner on computers, above the tab bar on phones.
- Banner titles stay readable over any picture.

### Appearance
- New **Style** options that work with every theme: text size (Small, Normal, Large), corners (Sharp or Rounded), background pattern (On or Off) and spacing (Roomy or Compact).
- Theme cards now show a small preview of the app in that theme.
