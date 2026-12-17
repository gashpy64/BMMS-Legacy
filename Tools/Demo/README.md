# Demo database for the user-manual screenshots (step DEMO1)

The user-manual pictures are taken on a clean demo database, **BMMS_Demo**. It holds the invented
company Sample Industries Ltd., tidy names and plausible board items. Never take them on
BMMS_Quality (the tester's baseline), on BMMS_Test or on the real BMMS. The shot list is
Documents/README.md, "Shot list (all screenshots)".

This is a tool, not an installed step. It has no Fix or Rollback script, and nothing in
BMMS-Check-InstalledSteps.sql refers to it.

Files:

- `BMMS-Demo-Data.sql`: the demo data. It runs only on BMMS_Demo, right after a restore and a
  reset, and it refuses a second run.
- `..\Switch-Db.ps1 -Target Demo`: points the site at BMMS_Demo for the photo session.
  `-Target Local` points it back.

Everything below runs on the Work Laptop, on SQL Server instance `.\SQLEXPRESS`, in PowerShell 7.

## 1. One-time setup: the Demo connection file

1. Copy `BMMS\connectionStrings.Local.config` to `BMMS\connectionStrings.Demo.config`.
2. In the copy, change only `database=BMMS_Test` to `database=BMMS_Demo`. The server, the login
   and the password stay the same.

`Switch-Db.ps1 -Target Demo` refuses a Demo file in any of these cases, also with -Force:

- it names any other database;
- its server is not the server of the Local file;
- it names the database or the server twice under two names (for example `database` and
  `initial catalog`).

The file holds a password, so git must never hold it. The `.gitignore` line that covers it is
line 81, from step HK1:

```
/BMMS/connectionStrings*.config
```

`git check-ignore -v BMMS/connectionStrings.Demo.config` names that line, and `git status` never
lists the file.

## 2. Build (or rebuild) BMMS_Demo

Run the three parts in order. A rebuild is the same three parts: the restore replaces the old
BMMS_Demo, and only BMMS_Demo.

### 2.1 COPY_ONLY backup of BMMS_Test, restored as BMMS_Demo (database `master`)

A COPY_ONLY backup changes nothing in BMMS_Test and does not disturb its backup chain.

```sql
-- in master
SET NOCOUNT ON;
DECLARE @bak NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(400)) + N'\BMMS_Test-for-Demo.bak';
DECLARE @mdf NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(400)) + N'BMMS_Demo.mdf';
DECLARE @ldf NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(400)) + N'BMMS_Demo_log.ldf';
DECLARE @data SYSNAME, @log SYSNAME;
SELECT @data = name FROM BMMS_Test.sys.database_files WHERE type = 0;
SELECT @log = name FROM BMMS_Test.sys.database_files WHERE type = 1;
BACKUP DATABASE BMMS_Test TO DISK = @bak WITH COPY_ONLY, INIT;
IF DB_ID(N'BMMS_Demo') IS NOT NULL
BEGIN
	ALTER DATABASE BMMS_Demo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	RESTORE DATABASE BMMS_Demo FROM DISK = @bak WITH MOVE @data TO @mdf, MOVE @log TO @ldf, REPLACE, RECOVERY;
	ALTER DATABASE BMMS_Demo SET MULTI_USER;
END
ELSE
	RESTORE DATABASE BMMS_Demo FROM DISK = @bak WITH MOVE @data TO @mdf, MOVE @log TO @ldf, RECOVERY;
```

After a successful restore, delete the backup file `BMMS_Test-for-Demo.bak` from the instance's
default backup folder (`SELECT SERVERPROPERTY('InstanceDefaultBackupPath')` names it). It is a
full copy of BMMS_Test, with its real organisation details. The next rebuild writes a new one.

### 2.2 The installed steps (database `BMMS_Demo`)

The data script needs every step up to 74 (step RT1a). The restored copy has the steps of BMMS_Test:
run `Database\BMMS-Check-InstalledSteps.sql` on BMMS_Demo before the reset. If a step is Missing,
install its Fix script on BMMS_Test first (the step's own README section), then make the copy again
(section 2.1).
The data script refuses a database without steps 59, 61 and 74.

Since step 61 (RD1) the reset seeds one login per role, one department and one committee; the
data script renames the five seeded logins into Anita Ramesh, Meena Krishnan, Priya Babu, Rajesh
Kumar and Vikram Kumar (the last two with a new role), adds the departments 2 to 4 and the Audit
Committee itself, and so builds the same demo world, with the same user ids, as before step 61.
Since step 63 no procedure changes a login, so the script sets the five logins itself (direct
change 4 in its header: users 2 to 6 only, while each still has its seeded login, exactly 5 rows).
Since step 72 a department's Display Order is set with Move Up, as on Department Master; the script
does so (Finance, Human Resources, Legal and Secretarial, Operations).

### 2.3 Reset (database `BMMS_Demo`)

```sql
-- in BMMS_Demo
SET NOCOUNT ON;
IF (DB_NAME() <> N'BMMS_Demo') BEGIN RAISERROR('Run this in BMMS_Demo only.', 16, 1); RETURN; END
ALTER USER bmms_app WITH LOGIN = bmms_app;   -- the relink after a restore (step HK1)
DECLARE @admin INT = (SELECT UserId FROM dbo.Users WHERE IsSystem = 1 AND AccountStatus = 1);
EXEC dbo.spr_sys_ResetDatabase @ActingUserId = @admin, @ConfirmDatabaseName = N'BMMS_Demo';
```

The reset must end with Result 1. Then run `Database\BMMS-Check-InstalledSteps.sql` on
BMMS_Demo: it must show every step up to 74 Installed.

### 2.4 The demo data

```powershell
sqlcmd -S .\SQLEXPRESS -E -C -d BMMS_Demo -b -i Tools\Demo\BMMS-Demo-Data.sql
```

Run it from the repository root, with `-b`.

- It ends with a summary that starts with `=== BMMS demo data created in BMMS_Demo on <date> (D) ===`.
- It lists the meetings and agenda items, and ends with `=== Done ===`.
- The lines "Warning: Null value is eliminated ..." come from the procedures and can be ignored.

When it refuses or fails, it says why and keeps nothing.

**Keep the summary.** It prints the real calendar dates of the relative dates this guide uses
(D is the build date):

- D-10: the earlier date of the Governance Matrix shot.
- D-3: the due date of the overdue items.
- D+7: the agenda submission date of Board meeting 00003.
- D+10: the date of Board meeting 00003.
- D-25 and D-120: the history dates.

Below, "the summary" means this output.

**Rule: shoot within 5 days, counted from the date in the PRINT summary.** Otherwise rebuild,
because "overdue", "date passed" and "future" are relative to that date.

What is not real in the demo data:

- **Timestamps of past meetings.** The past meetings were run through the whole workflow on the
  build date and then dated back. Their items, approvals, alerts, minutes, followup confirmations
  and audit rows carry the build date and time. Only the meeting dates and the due dates are the
  planned past dates. Check every report and panel shot for a date that looks wrong. The "Handled
  by", "Confirmed by" and "Reopened by" dates are the build date too.
- **The Governance Matrix.** Its history starts at D-120. The change log records the Reporting
  Person and the department status from 25-Nov-2026, the date the change log was installed on
  BMMS_Test. An earlier date before that shows the notes "not recorded before 25-Nov-2026".
- **No mail is sent.** The script sends none, and the reset sets the mail server to localhost,
  port 25.

## 3. Switch the site to BMMS_Demo

```powershell
pwsh -File Tools\Switch-Db.ps1 -Target Demo
```

```powershell
pwsh -File Tools\Switch-Db.ps1 -Show
```

`-Show` must say `Target: Demo` and `Database: BMMS_Demo`. Then start the site as usual. A
running site restarts by itself after the switch.

Start **smtp4dev** (listening on localhost, port 25) before the photo session. If a page sends a
mail by mistake, it lands there and the page shows no mail error.

**The report logo (since step SX12 every print, PDF and Word output shows it).** The logo is one
file for the site, `BMMS\Files\Branding\report-logo.png`, not a database value: whatever is there
also prints on BMMS_Test. Before the session, set the current file aside:

```powershell
New-Item -ItemType Directory -Force C:\Temp\BMMS-RT1\logo-before
Copy-Item BMMS\Files\Branding\report-logo.png C:\Temp\BMMS-RT1\logo-before\
(Get-Item C:\Temp\BMMS-RT1\logo-before\report-logo.png).Length
Get-FileHash C:\Temp\BMMS-RT1\logo-before\report-logo.png -Algorithm SHA256
```

Write down the size and the hash. If there is no logo file, the copy fails with a red error: note
"none" instead. Then sign in as admin and, on
System Settings, upload `Design\bmms-brand\sample\sample-company-logo.png` (PNG, 600 x 180). Open
one print (Governance Matrix, Print) and check that the header shows the logo. The upload writes one
audit row in BMMS_Demo, by admin.

## 4. Sign in per role

Every login is the first name and the last name with nothing between them (anitaramesh), because
the sign-in box does not take a space, "." or ";" and takes at most 12 characters. Three names are
longer than 12, so their login is the first letter of the first name and the last name: mkrishnan,
draghavan and ksundaram. Every mail address is firstname.lastname@bmms.co.in. The admin is the
seeded admin account.

| Login | Name | Role | Department | Used for |
|---|---|---|---|---|
| admin | admin | Admin | - | Admin shots |
| anitaramesh | Anita Ramesh | Controller | Legal and Secretarial | Controller shots |
| vikramkumar | Vikram Kumar | Controller | Operations | (reopened the followups) |
| rajeshkumar | Rajesh Kumar | Manager | Legal and Secretarial (home), Finance | Manager of two departments |
| mkrishnan | Meena Krishnan | Manager | Finance | handled and New item alerts |
| sureshbabu | Suresh Babu | Manager | Human Resources | - |
| priyababu | Priya Babu | User | Finance | User shots |
| karthikraman | Karthik Raman | User | Human Resources | (Admin: Reporting Person) |
| draghavan | Deepa Raghavan | User | Legal and Secretarial | - |
| arunprakash | Arun Prakash | Management | Operations | Management shots |
| ksundaram | Kavitha Sundaram | Executive | Operations | Executive shots |
| rameshselvam | Ramesh Selvam | User, inactive | Human Resources | (Admin: Reset Password) |

Every demo account starts with the application's default password, and the first sign-in asks
for a new one. Choose **one demo password** for all demo accounts. Keep it in your password
manager. Never write it in any file, note or document. A rebuild brings back the default password,
and the first sign-in asks again.

## 5. Taking the pictures

- **Snip above the page footer.** The footer shows the database name.
- **No test login and no step code** may be visible.
- A window wider than 1240 pixels gives the two-column Dashboard (row 2).

Shoot in this order. The rows are those of the shot list in Documents/README.md. Item numbers
are agenda numbers, for example C01-00003-004 (committee C01, meeting 00003, item 004).

### 5.1 First: every shot that changes nothing

**Admin (admin)**

- 54 Dashboard: no summary cards, "No alerts.", no Action Items card.
- 57 System Settings, the card "Department without an active Manager": the choice "Sent to the
  Controller" is set.
- 59 Governance Matrix from the Admin menu, today. Rows 60 to 62 are the Controller's pictures
  (see 45 to 48).
- 56 User Master, Karthik Raman: Edit. The Reporting Person shows "Meena Krishnan (not allowed
  now)". Press Save and take the refusal message. Nothing is saved.
- 58 Reset Password, Ramesh Selvam (inactive): Reset Password, then take the green message (no
  mail is sent to an inactive user). This changes only Ramesh Selvam's password (back to the
  default) and adds an audit row; no later shot needs either, so it is taken here.

**Controller (anitaramesh)**

- 35 Dashboard, all committees.
- 1 and 36 the three summary cards (Board of Directors has meetings 00001, 00002 and 00003).
- 2 Meetings card and Alerts card.
- 3 and 37 My approvals with the Waiting for me column: C01-00003-002, C01-00003-004,
  C02-00003-002, C02-00003-003 (two committees).
- 4 Action Items card: C01-00002-001 "Capital expenditure plan for the new warehouse", red
  Overdue (due D-3).
- 5 C01-00002-002 "Renewal of the insurance cover for plant and machinery": Overdue and Reopened.
- 6 open C01-00002-002: the grey "Reopened by Vikram Kumar (vikramkumar)" line under the action
  text.
- 15 open C01-00002-001 "Capital expenditure plan for the new warehouse": Submit and Cancel,
  then **Cancel** (the shot list, controller-dashboard-action-item-submit.png).
- 38 Agenda Alert panel from the alert of C02-00002-002 "Status of the pending legal cases"
  (Audit Committee meeting 00002, date passed, D-2): no Approve or Reject, the date message.
- 39 Followup: the box "Find followups" (Board of Directors).
- 40 Followup, Board of Directors meeting 00002, View: Pending rows C01-00002-001 and
  C01-00002-002 (reopened), the confirmed row C01-00002-003 with "Confirmed by" and Reopen,
  Submit.
- 41 Edit on C01-00002-001: the panel ":: Edit Action Text", then **Cancel**.
- 42 View on C01-00002-003: the panel ":: View Action Text" of a confirmed followup, then Close.
- 43 Reopen on C01-00002-003: the panel ":: Reopen Followup", then **Cancel** (do not save).
- 44 the row C01-00002-002 with "Reopened by Vikram Kumar (vikramkumar) on ...: The renewal
  covers the plant only; ...".
- 30 Reports, Followup (View): Board of Directors, meetings 00001 to 00002, Confirmed Status
  Both. Pending, Confirmed and Reopened rows.
- 10 and 31 Followup Summary: Board of Directors, meetings 00001 and 00002.
- 11 and 32 Followup report, Generate: Board of Directors meeting 00001. C01-00001-002 is
  confirmed; C01-00001-003 "Revision of the leave policy for staff" is reopened.
- 33 Followup by Department: Board of Directors, all departments, Meeting No between 00001 and
  00002 (View Format View).
- 34 Followup by Department, Print and Generate Report: Board of Directors meeting 00001.
- 45 Governance Matrix (Reports menu), today. 46 the same for the date D-10 from the summary,
  with its notes: Meena Krishnan is still a Manager of Human Resources, Ramesh Selvam is still
  active, and the department rule of that day is still "refuse" (it became "Sent to the
  Controller" on the build date). 47 the Change log, the default last 30 days (5
  changes). 48 Print: the browser's print preview.
- 49 Agenda Finalize: Board of Directors meeting 00003. The Pending Agenda Details list shows
  C01-00003-001, -003 and -006 at the Manager step, and C01-00003-002 and -004 at the
  Controller step. Press Finalize and **press Cancel at the
  Finalize question.** OK would finalize the meeting and reject its items. If it is pressed,
  rebuild. Keep smtp4dev running in case.
- 50 Update Minutes: Risk Management Committee meeting 00001. The row C05-00001-001 "Review of
  the foreign exchange exposure" has the Decision greyed and "Followup confirmed" under it.
  Include the column headings of the list. **Do not press Submit.**
- 51 Finalize Minutes: Risk Management Committee meeting 00001 (minutes in draft), the Minutes
  Items list. **Do not press Finalize.**
- 52 Finalize Minutes: CSR Committee. Meeting No shows only "- Select -" and the message
  "This committee has no meeting with minutes still to finalize."
- 53 Minutes Confirmation: Nomination and Remuneration Committee meeting 00001 (minutes
  finalised), the Minutes Items list. **Do not press Confirm.**

**Management (arunprakash)**

- 9 Reports, Followup (View): Board of Directors, meetings 00001 to 00002, Confirmed Status
  Both. The columns Followup status and Minutes status, with confirmed and reopened rows.
- 14 Dashboard, open C01-00002-001: "You can read this action item. Your role cannot change it."
  and Close.

**Executive (ksundaram)**

- 12 Followup, Board of Directors meeting 00001: the read-only line, View buttons, the Status
  column.
- 13 View on C01-00001-002 "Review of the working capital limits with the bank": the panel
  ":: View Action Text" and Close.

**User (priyababu)**

- 17 Dashboard: three cards, "Department: Finance", Alerts card, Action Items card.
- 18 Alerts card, first page: the three newest alerts are read (C02-00003-003, C01-00003-004 and
  C01-00003-002, "Manager Approved"), the rows under them unread. Action Items card:
  C01-00002-001 and C01-00002-002 with the red Overdue label. Do not open an alert before this
  shot.

**Manager of two departments (rajeshkumar)**

- 19 Dashboard with the Department drop-down and "Departments: ...".
- 20 the three summary cards and both drop-downs (All committees, All my departments).
- 21 My approvals: C01-00003-001, C01-00003-006 and C02-00003-001 (two meetings).
- 27 Agenda Entry, Board of Directors meeting 00003: the Department drop-down open ("All my
  departments", then the departments with "(home)").
- 28 Add: the form with the Department drop-down, then **Cancel** (do not save).
- 29 Reports, Agenda Summary: Board of Directors, the Filter box and the Department drop-down
  open.

**Manager (mkrishnan)**: take 25 before opening any alert.

- 25 Alerts card: the unread "New item by another Manager" alert of C01-00003-004 "Borrowing
  limits under the term loan" (entered by Rajesh Kumar). Take this first.
- 26 open that alert: read-only, Close and "Remove from my list", no Approve or Reject. Include
  the panel top (title and agenda number).
- 23 Alerts card under All:
  - grey rows "Handled by Rajesh Kumar (rajeshkumar) on ..." on C01-00003-002 and C02-00003-003;
  - "Handled by Suresh Babu (sureshbabu)" on C02-00003-002;
  - "No longer Manager of the department (...)" on C01-00003-003 and C03-00002-001 (Human
    Resources).
- 24 open the handled alert of C01-00003-002: the "Handled by" line, Close and "Remove from my
  list" only.
- 22 open the alert of C02-00002-001 "Limited review of the quarterly results" (Audit Committee
  meeting 00002, date passed): no Approve or Reject, the message "The meeting date has passed, ..."
  above the buttons.

### 5.2 Last: the four shots that change the data, in this order

- **16** (anitaramesh) Dashboard, open C02-00001-003 "Review of the vigil mechanism complaints".
  Change its action text, press Submit, and take "The action text was saved." No mail is sent.
- **7** (anitaramesh) Read the Action Items card. In a second window, on the Followup page (Audit
  Committee meeting 00001), set C02-00001-003 to Confirmed and Submit. Back in the first window,
  open C02-00001-003: "This followup is confirmed and can no longer be changed." and Close.
- **8** (anitaramesh) Open C03-00001-002 "Succession plan for key positions" on the Dashboard. In
  a second window, on the Followup page (Nomination and Remuneration Committee meeting 00001), set
  it to Confirmed and Submit. Back in the first window press Submit: "This followup is confirmed
  and can no longer be changed. Nothing was saved." If the confirm on the Followup page is
  refused, rebuild and report it.
- **55** (admin) User Master, Rajesh Kumar: Edit, untick Finance, Save. Take the message "User Rajesh
  Kumar was updated. 3 waiting approval alerts of Finance were closed; the other Managers of the
  department still have them." (C01-00003-001, C02-00002-001 and C02-00003-001). This removes
  Finance from Rajesh Kumar.

After row 55, **any retake needs a rebuild** (section 2).

### 5.3 The shots added for the user-manual screens (photo session of 01-Dec-2026)

These 26 pictures were taken in one session on the BMMS_Demo built on 30-Nov-2026. The file names are those of the
shot list. They change nothing, except the last two, which are taken last. Snip below the header bar where the shot
list says so (the pictures shared by 03-Controller and 04-Admin, and the Controller's own screens).

**Signed out**

- user-sign-in-page.png: the empty "Log in" card.

**Admin (admin)**

- admin-department-master-list.png, admin-designation-master-list.png, admin-member-type-list.png,
  admin-subject-type-list.png, admin-decision-type-list.png: Master menu, each list as it opens. Do not press Add, Edit
  or Delete.
- admin-smtp-configuration.png: Admin menu, SMTP Configuration, the reset's safe default (localhost, port 25, From
  noreply@example.invalid, no login). Do not press Edit.
- admin-audit-trail.png: Admin menu, Audit Trail, From D-1, To D, User Anita Ramesh, Submit. Snip above the last row
  that is cut by the window.
- admin-governance-matrix-earlier-date.png and admin-governance-matrix-change-log.png: Admin menu, Governance Matrix,
  the date D-10 and the Change log (the default last 30 days).

**Controller (anitaramesh)**

- controller-member-master-form.png: Member Master, Edit on Venkatesh Mohan, then Cancel.
- controller-committee-master-list.png: Committee Master.
- controller-committee-member-tag-list.png: Committee Member Tag / UnTag, Board of Directors.
- controller-meeting-master-form.png: Meeting Master, Board of Directors, Edit on 00003, then Cancel.
- controller-meeting-member-tag-list.png: Meeting - Member Tag / UnTag, Board of Directors, 00003. The demo data tags
  no meeting member and Add offers nobody (every demo member is a Chairman, Director or Managing Director), so the
  session first added a member by hand: Member Master, Add, Ravi Shankar, General Manager (with a Date of Birth and a
  Date of Join), Save; then on this page Add, Ravi Shankar, Member Type Invitee, Save. The picture is the list with
  that one row.
- controller-attendance-meeting.png: Attendance, Risk Management Committee, 00001. Do not press Update.
- controller-agenda-entry-edit.png: Agenda Entry, Board of Directors, 00003, Edit on C01-00003-002, then Cancel.
- controller-send-mail-form.png: Reports, Send Mail, opened from the menu, Committee "- Select -" (choose it again if
  the browser kept a committee). Choose no meeting: a meeting fills To with mail addresses. Do not press Send Mail.
- controller-report-agenda-approval.png: Reports, Agenda Approval, Board of Directors, 00003, View.
- controller-report-sitting-fees.png: Reports, Sitting Fees, the dates as the page opens them (the financial year),
  Individual, Venkatesh Mohan, a demo signatory, Generate Report; the certificate.

**Manager of two departments (rajeshkumar)**

- manager-agenda-entry-list.png: Agenda Entry, Board of Directors, 00003, All my departments (-001, -002, -004, -005,
  -006). Check first that Rajesh Kumar still has Finance: if row 55 was taken on this build, the Finance items are
  missing (in the session the Admin gave Finance back to him on User Master before this shot).
- manager-report-minutes-extract-filter.png: Reports, Minutes Extract, Board of Directors, All my departments. Do not
  press View or Generate.

**User (priyababu)**

- user-agenda-entry-list.png: Agenda Entry, Board of Directors, 00003. Do not open an alert first.
- user-agenda-entry-new-item.png: the same screen, Add, then Cancel.

**Last: the two shots that change the data (draghavan), in this order**

- user-change-password-first.png: sign in as draghavan with the default password; ":: Change Password" opens. Type a
  few characters in New Password and take the picture while the cursor is still in the box (the "Strength:" line
  shows only then: use PrtScn, or the Snipping Tool delay). Then set the demo password and Submit. If draghavan has
  signed in before, the Admin first uses Reset Password on Deepa Raghavan (a mail is sent: keep smtp4dev running).
- user-sign-in-access-changed.png: window 1, draghavan on the Dashboard; window 2, an InPrivate window or another
  browser (a normal second window shares the session), admin, User Master, Deepa Raghavan, Edit, Department Human
  Resources, Reporting Person Suresh Babu, Save; back in window 1 click Home.

After this session BMMS_Demo is not as the data script left it: Ravi Shankar is an Invitee of Board of Directors
00003, Rajesh Kumar's Finance was removed and given back, and Deepa Raghavan has the demo password and the department
Human Resources. **Rebuild BMMS_Demo (section 2) before any retake.**

## 6. Switch back

First put the logo back: copy `C:\Temp\BMMS-RT1\logo-before\report-logo.png` over
`BMMS\Files\Branding\report-logo.png` (or delete the file if there was none) and check it:

```powershell
Get-FileHash BMMS\Files\Branding\report-logo.png -Algorithm SHA256
```

The hash must be the one noted before the session. If there was none, check instead that
`Test-Path BMMS\Files\Branding\report-logo.png` gives False. Do not use Remove Logo on BMMS_Test.

```powershell
pwsh -File Tools\Switch-Db.ps1 -Target Local
```

```powershell
pwsh -File Tools\Switch-Db.ps1 -Show
```

`-Show` must say `Target: Local` and `Database: BMMS_Test`. The Local file is never changed by the
switch. The site then works on BMMS_Test as before.

## 7. Rebuild

Run section 2 again: backup and restore, the installed steps, reset, the demo data. Running the demo data on a
BMMS_Demo that already has it is refused ("demo data is already present"), and nothing is changed.
