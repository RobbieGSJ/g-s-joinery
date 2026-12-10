# G&S Joinery Timesheets

The app is hosted free on GitHub Pages, and the hours are stored in a free Supabase database. Staff sign in with one shared staff password and tap their name. The boss signs in with the boss password, and only the boss can approve weeks or manage staff.

You can do the whole setup from an iPhone. It takes about 15 minutes.

---

## 1. Put the app on GitHub (5 min)

1. In github.com, tap **+ → New repository**. Name it `gs-hours` and set it to **Public**. Tap Create.
2. Tap **uploading an existing file** and select every file from this folder **except** `setup.sql` and `README.md`. Those two can go in too, but they don't need to. Commit.
3. Go to **Settings → Pages**. Under *Branch* choose `main`, folder `/ (root)`, and Save.
4. After a minute the app is live at `https://YOUR-USERNAME.github.io/gs-hours/`.

At this point it runs in **demo mode**. An orange bar shows at the top, and the data stays on each phone. The demo passwords are `joiner` for staff and `boss` for the boss.

## 2. Create the database (8 min)

1. Go to **supabase.com** and sign up with GitHub. It's free.
2. Tap **New project**. Name it `gs-hours`, set a database password (save it somewhere, but you won't need it day to day) and choose region **London (eu-west-2)**. Create.
3. Open **SQL Editor → New query**, paste in the whole of `setup.sql` and tap **Run**. You should see "Success".
4. Go to **Authentication → Users → Add user → Create new user** and create two users:
   - Email `staff@gsjoinery.app`, with the **staff password** you want the lads to use. Tick **Auto Confirm User**.
   - Email `boss@gsjoinery.app`, with the **boss password**. Tick **Auto Confirm User**.

   These emails don't need to be real inboxes. They're just the two logins.
5. Go to **Authentication → Sign In / Providers** and turn **off** "Allow new users to sign up". This means nobody else can create a login.
6. Go to **Project Settings → API** (or "Data API" / "API Keys") and copy two things:
   - the **Project URL**, which looks like `https://abcdxyz.supabase.co`
   - the **anon public** key (newer projects call it the **publishable** key)

## 3. Connect the two (2 min)

1. On GitHub, open `config.js` and tap the ✏️ pencil to edit it.
2. Paste the URL and key between the quotes:
   ```js
   SUPABASE_URL: "https://abcdxyz.supabase.co",
   SUPABASE_KEY: "eyJhbGciOi...",
   ```
3. Commit. Within a minute the orange demo bar disappears and the app is live.

The key is safe to put in a public file. It only lets someone *try* to sign in, and the security rules in `setup.sql` block anyone who doesn't have one of the two passwords.

## 4. First use

1. Open the link on the boss's phone, choose **Boss**, enter the boss password, and add each employee in the **Staff** tab, with their holiday allowance. While you're there, check the **Pay rules** (basic week, Saturday and Sunday rates, length of a working day, when the holiday year starts) and set the email address for exports.
2. Send the link and the staff password to the lads. Each of them signs in once, taps his name, and adds the app to his home screen:
   - **iPhone:** open the link in **Safari**, tap Share ⇧, then **Add to Home Screen**.
   - **Android:** open it in Chrome, tap ⋮, then **Add to Home screen**.

## How it works

- Staff log hours by day (job/site, start, finish, break) and tap **Submit week**. Once a week is submitted it's locked for them.
- **Copying:** on an empty week, **Copy last week's hours** copies last week's work and college entries (not holiday or sick days). On an empty day, **↻ Same as Mon** copies the most recent day's work. Check the times afterwards and adjust them.
- **Holiday, sick and college:** when adding a day, choose Work, College, Holiday or Sick at the top. Days that aren't work just need hours, with Full day and Half day buttons. Staff see how many holiday days they have left, and the boss sees it for everyone in the Staff tab.
- **Overtime:** weekday work over the basic week (39 hours to start with) counts as time and a half. Saturday and Sunday work can be normal rate, time and a half or double time. Holiday, college and sick hours are shown separately and don't count towards overtime. Change these rules under Staff → Pay rules.
- **Jobs tab (boss only):** total hours on each job or site for this week, this month, the last 3 months, this year or all time. Tap a job to see who worked on it and when. *Export job report* gives you an Excel file with three sheets: Jobs, By person and Every entry. Jobs typed slightly differently ("14 Hill St" vs "14 hill st") are grouped together, and the job box suggests names already used, which keeps the names consistent.
- The boss sees everyone's totals, opens a week to check or edit it, and taps **Approve**. **Reopen** sends a week back to draft so the employee can make changes.
- **Export** gives you Excel (a Summary sheet with basic, OT ×1.5, OT ×2, college, holiday, sick and total paid hours for each person, plus a Detail sheet), Word .docx (with the logo, summary and detail tables, and signature lines; it opens in Word, Pages or Google Docs) or Email (attaches the Excel file through the phone's share sheet).
- **Removing** an employee hides them from the app, but their past hours are kept.

## Changing things later

- **Change a password:** Supabase → Authentication → Users → the user → ⋯ → change password. Phones already signed in stay signed in. To lock someone out, change the staff password and tell everyone else the new one.
- **Update the app:** upload the new files over the old ones. If a new `setup.sql` comes with them, run it again in the Supabase SQL Editor. It's safe to re-run and keeps all your existing hours. If a phone keeps showing the old version, close the app and open it again.
- **Backups:** Boss → Staff → *Download full backup* saves everything as one file. It's worth doing every month or so.
- **Free tier note:** Supabase pauses free projects after 7 days with **no activity at all**. A timesheet app gets used every week, so this shouldn't happen. If it ever does, log in to supabase.com and press *Restore*. No data is lost.

## Good to know

Every member of staff shares one staff password, so in principle one joiner could enter hours under another's name. The boss approving each week is the check on that. If you ever want each person to have their own password, ask and it can be changed.
