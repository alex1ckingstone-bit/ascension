# Update to version 12: the Arena (battles) and gear on your avatar

You must do TWO things this time: one in Supabase, one on GitHub.

**Step 1: Supabase (about 2 minutes)**
1. Open your Supabase project, click **SQL Editor** on the left, then **New query**.
2. Open the file `supabase-setup.sql` from this zip with Notepad. Press Ctrl+A, then Ctrl+C.
3. Paste it into the Supabase query box (Ctrl+V) and click **Run**. It is safe to run again: it only adds the new Arena tables.
4. You should see "Success". If you see an error, send me a screenshot.

**Step 2: GitHub (3 small files)**
1. Open `Ascension` > `www` on GitHub. Upload `index.html`. Commit changes.
2. Open `Ascension` > `www` > `char`. Upload `char3d.js`. Commit changes.
3. Open `Ascension`. Upload `package.json`. Commit changes.
4. Actions tab: wait for the green tick (about 10 minutes). Install the new APK / Setup.exe, or reopen your link.

**New**
- **Community > Arena:** pick a member and challenge them. Your stats and gear fight theirs. The fight is replayed with both 3D avatars, an HP bar for each, and a blow-by-blow log. Winner earns coins (10, or more for beating a stronger player, up to 40). The loser still gets 2.
- **Limits (set by the server):** 5 challenges a day, and the same two people can fight once an hour. Results cannot be edited.
- **Ranks:** a sword button next to each member jumps straight to challenging them.
- **Coins from battles** are added to your wallet and can be spent in Progress > Hero > Shop.
- **Gear on your avatar:** helmet, shoulder armour and neck guard, and boots now appear on the 3D character, and follow its poses. A worn power still sets your aura.
- **Fixed:** the "You dropped to level N" pop-up no longer appears every time the app refreshes.
- Members only show up in the Arena after they have opened the Arena once (this publishes their fighter card).
