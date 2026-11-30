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

### 2.2 Reset (database `BMMS_Demo`)

```sql
-- in BMMS_Demo
SET NOCOUNT ON;
IF (DB_NAME() <> N'BMMS_Demo') BEGIN RAISERROR('Run this in BMMS_Demo only.', 16, 1); RETURN; END
ALTER USER bmms_app WITH LOGIN = bmms_app;   -- the relink after a restore (step HK1)
DECLARE @admin INT = (SELECT UserId FROM dbo.Users WHERE IsSystem = 1 AND AccountStatus = 1);
EXEC dbo.spr_sys_ResetDatabase @ActingUserId = @admin, @ConfirmDatabaseName = N'BMMS_Demo';
```

The reset must end with Result 1. Then run `Database\BMMS-Check-InstalledSteps.sql` on
BMMS_Demo: it must show step 59 Installed.

### 2.3 The demo data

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
| ksundaram | Kavitha Sundaram | MD Secretariat | Operations | MD Secretariat shots |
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
- 15 open C02-00001-003 "Review of the vigil mechanism complaints": Submit and Cancel, then
  **Cancel**.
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

**MD Secretariat (ksundaram)**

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
- **55** (admin) User Master, Rajesh Kumar: Edit, untick Finance, Save. Take the message "Saved. 3
  waiting approval alert(s) of Finance were closed; ..." (C01-00003-001, C02-00002-001 and
  C02-00003-001). This removes Finance from Rajesh Kumar.

After row 55, **any retake needs a rebuild** (section 2).

## 6. Switch back

```powershell
pwsh -File Tools\Switch-Db.ps1 -Target Local
```

```powershell
pwsh -File Tools\Switch-Db.ps1 -Show
```

`-Show` must say `Target: Local` and `Database: BMMS_Test`. The Local file is never changed by the
switch. The site then works on BMMS_Test as before.

## 7. Rebuild

Run section 2 again: backup and restore, reset, the demo data. Running the demo data on a
BMMS_Demo that already has it is refused ("demo data is already present"), and nothing is changed.
