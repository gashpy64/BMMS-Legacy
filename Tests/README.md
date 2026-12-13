# BMMS tester

The tester runs fixed browser checks against a copy of the site on this laptop and reports
pass or fail with screenshots. It complements the owner's tests; it does not replace them.
It never changes the product, and it never uses BMMS or BMMS_Test.

- Database: `BMMS_Quality` only. The name is fixed in `Tests\_runner\Tester.Common.ps1`.
- Server: the default SQL Server instance of this laptop (., SQL Server 2025 Developer, Mixed Mode). Your own BMMS,
  BMMS_Test and BMMS_New stay on .\SQLEXPRESS; the tester never connects to that instance. BMMS_Quality on . is made
  from a COPY_ONLY backup of BMMS_Test on .\SQLEXPRESS. The two instances' service accounts cannot read each other's
  backup folder, so the backup goes through a folder both can use. On ., bmms_app is a login of its own, linked to its
  user in BMMS_Quality, with a password nobody keeps (the tester never signs in as it).
- Site: a copy of the working tree in `Tests\_site`, on http://localhost:18573
  (your own site stays on port 49573 with BMMS_Test). The folder `BMMS\App_Data` must exist in the working tree
  (empty is enough): a fresh clone lacks it (git keeps no empty folder), and the site sync then refuses the run
  ("Tests\_site is not the same as the working tree ... App_Data"). Create it once with `mkdir BMMS\App_Data`.
- SQL logins: the site copy signs in to SQL Server as `bmms_site`, and the runner restores and
  checks as `bmms_tester`. Neither can open any database but BMMS_Quality; the runner asks the
  server to confirm that before every run. Your application login `bmms_app` is not used.
- Browser: the installed Chrome, driven by scripts (Playwright), without a visible window.
- Mail: BMMS_Quality has the safe default (localhost, port 25). No real mail can be sent.

## How to run

From the repository folder, in PowerShell 7:

```
pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -CheckOnly
pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -Pack selftest
pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -Pack access-matrix
```

- `-CheckOnly` runs no checks. It proves that the site copy is the current working tree, that it
  is on BMMS_Quality, that the baseline is current and the fixture intact.
- `-Pack <name>` runs the self-test and then the pack. Several packs: `-Pack a,b`, in any order: since step SX5
  (owner P1) the runner always runs them in one fixed order (`$QaPackOrder`, Tests\_runner\Tester.Common.ps1):
  access-matrix, page-assets, dashboard, two-approvers, followup, followup-reports, manager-scope, manager-new-item,
  user-master-inactive, sign-in, session-check. The packs that only read come first; dashboard runs before the packs that write the action
  items it reads (followup, followup-reports; two runs in the other order were VOID, steps UI2a and SX3); sign-in and
  session-check, which change fixture users, run last. A pack that is not in the list is refused. A pack that needs
  data only another pack writes would be refused with "Run the <pack> pack first." before anything is restored
  (`$QaPackNeeds`); no pack needs one today, because the baseline is restored at the start of every run. The runner
  proves this guard on a planted need at every run (results.md, "Pack order"). The full run:
  `-Pack access-matrix,page-assets,dashboard,two-approvers,followup,followup-reports,manager-scope,manager-new-item,user-master-inactive,sign-in,session-check`.
- `-Pack access-matrix` (step WF3a2): what each role can open, against your rules. Its rules,
  files and cells: `Tests\packs\access-matrix\README.md`. It starts with its standing proof and, since step SP3a, its broken-policy proof (PageAccess.xml of the site copy made unreadable: the site must fail closed; see the pack README) (below)
  and takes about three minutes in all (measured on this laptop: 2 min 40 s to 3 min 40 s; most of
  it is the site's first requests, which compile the pages).
- `-Pack dashboard` (steps UN6b, UN6c1, UN6c2a and UN6c2b): the Dashboard's Meetings card per role (meetings, colours,
  statistics, filters, titles), the Alert and Action Item lists, the page width at 1366, 1241, 1240, 1024 and 800 px, and
  (UN6c1) the Alerts card rules: the header count, Recent / Unread / All, the person named, "Overdue", opening and
  removing an alert, another user's row id refused, the link chosen kept on both cards, the items of the Action Items card per account and role, the read state per person, a Submit for another department's item refused; (UN6c2a) the My approvals panel per account and with the filters, opening a row, the Approve and Reject buttons, the Waiting for me column, the Scheduled list fitting its card beside Alerts at 1366 and 1600 px, the meeting-date message inside the Agenda Alert panel; (UN6c2b) the summary cards per account, the Committee and Department filters on every card, the My approvals heading keeping its count, the inactive committee offered to nobody, the cards at 1366, 1280, 1097, 960 and 640 px. It does not drive Approve or Reject (they send mail). Its
  rules, files and rows: `Tests\packs\dashboard\README.md`. About two and a half minutes. Step UN6d: the Action Item
  Details panel by role (Submit and Cancel for the Controller, the Manager and the User; Close and the read-only line
  for Management) and the "saved" message with the list read again.
- `-Pack followup` (step UN6d): the Followup page by role: the Executive reads only (no Save, no Submit, the ticks
  disabled, the read-only line), the Controller's Save and Submit with their success messages. Its rules, files and
  checks: `Tests\packs\followup\README.md`.
- `-Pack page-assets` (step UN6e): on ten pages (the sign-in page, the Dashboard of the Controller, a Manager and a
  User, and Followup, Agenda, Update Minutes, Committee, Meeting and the first-sign-in password page of the Controller)
  every local stylesheet link ends with `?v=` and the first 8 hex characters of the SHA-256 of its file in
  `Tests\_site`; the ViewState of the Controller's Dashboard is not over its limit. About half a minute. Its rules,
  files and checks: `Tests\packs\page-assets\README.md`.
- `-Pack two-approvers` (step UD1b, database step 53): the two Managers of Credit (qa_manager and qa_manager3) both see
  the waiting Credit items in My approvals, Waiting for me and their Unread alerts; qa_manager3's rows that qa_manager
  handled, and his row of the HRD item closed when HRD was taken from him, are listed under All only, greyed, with
  "Handled by QA Manager (qa_manager) on ..." and "No longer Manager of the department (...)", not counted in the
  header; opening that row shows the same line, and Remove from my list takes it off. Approve and Reject are not
  driven (they send mail). About a minute. Its rules, files and checks: `Tests\packs\two-approvers\README.md`.
- `-Pack manager-scope` (step UD1c, database step 54): qa_manager4, a Manager of Credit (home) and HRD: the Department filter of
  Agenda Entry and its lists (All, HRD, Credit), Edit of a colleague's HRD item, the Department choice of a new item, the
  Department drop-down of the four Manager reports with Agenda Summary and Minutes viewed for All and for HRD, and as
  qa_admin the Reporting Person list of User Master for HRD and for Credit. It saves nothing and posts no department that
  is not offered (the database's refusals are in the step 54 Test script). About a minute. Its rules, files and checks:
  `Tests\packs\manager-scope\README.md`.
- `-Pack session-check` (step RA1d): while qa_executive, qa_manager2 and qa_user2 are signed in, qa_admin changes a
  role, adds a department and deactivates a user in User Master; each one's next click (for qa_manager2 a
  Dashboard filter, an UpdatePanel postback) lands on the sign-in page with its fixed message and a new
  ASP.NET_SessionId cookie, and the page access log has one SESSION-ENDED line each; qa_ctrl, unchanged, is never
  interrupted. Step MR1: qa_admin's change of qa_manager to User is refused with the lines of the open and the past
  items, and nothing changes. The users are put back at the end, also after a failure, and a user left changed
  fails a check. Run it as the last pack of a run. Since step SX5 (owner G2) it reads the departments of User Master
  one per line (step SX1 shows them so) and counts them by line breaks as well as commas. Its rules and checks:
  `Tests\packs\session-check\README.md`.
- `-Pack manager-new-item` (step SX5, database step 59): a Manager's new item in a department with two active
  Managers: qa_manager2 adds an HRD item on QA1 00001; qa_manager4 (the other HRD Manager) gets the unread "New item
  by another Manager" alert and opens the item read-only (no Approve, no Reject); qa_manager2, the creator, gets none.
  In a finally block qa_ctrl deletes the item (its alert rows go with it), so later packs and runs see the fixture
  unchanged. One declared error-log entry (the item's mail). Its rules and checks: `Tests\packs\manager-new-item\README.md`.
- `-Pack user-master-inactive` (step SX11, database step 74): as qa_admin, User Master's Edit of a user whose
  department or designation is inactive (qa_closed1 to qa_closed4 of the fixture): the entry shown "(inactive)" and
  chosen, Update refused in red for an active user and saved for an inactive one, no inactive entry on Add, Activate
  refused in red while the designation or home department is inactive; Department Master and Designation Master
  refuse in red to make Credit or Manager inactive while users have them (the number, five names, "and N more"). One
  save (an inactive user, nothing changed); no mail. About a minute. Its rules and checks:
  `Tests\packs\user-master-inactive\README.md`.
- `-Pack sign-in` (step SP1, database step 63): one text for every failed sign-in (a login that is no user, a wrong
  password, a paused account); qa_lock paused after 5 wrong passwords in a row, the pause shown and ended by qa_admin's
  Reset Password, then the forced change of the default password (no other page opens) and a sign-in with the chosen
  password; qa_mustchg (marked by the fixture) reaches only the change-password page; a made-up ASP.NET_SessionId
  expired at sign-in and a new one given, and HttpOnly cookies; 5 wrong old passwords on Change Password count toward
  the pause and the right one is then refused with the same text. Its one Reset Password mail is a declared
  error-log entry (Limits). qa_lock is put back at the end, also after a failure, and an account left changed fails a check.
  Run it last, or before session-check. Its rules and checks: `Tests\packs\sign-in\README.md`.
- `-Pack access-matrix -ProofFullMatrix` (you only; the tester agent cannot use it): the standing
  proof over every row instead of two. Exactly one cell must change. Use it when the pack itself
  changes.
- A run restores BMMS_Quality first. **Open windows on BMMS_Quality in SQL Server Management
  Studio are disconnected at the start of every run.** Windows on BMMS_Test are not affected.
- A run of the self-test alone takes about 20 seconds.

To look at the test data by hand:

```
pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -Pack selftest -LeaveSiteRunning
pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -StopSite
```

- `-LeaveSiteRunning` does not stop the site copy at the end of the run. Open
  http://localhost:18573 and sign in with a `qa_` account; the passwords are in
  `Tests\local\credentials.json`. You see BMMS_Quality as restored for that run. Whatever you
  change there is gone at the next run.
- `-StopSite` stops it and does nothing else. The next tester run stops it too. If you forget,
  the site copy keeps running on port 18573 until then; it does no harm, and its data is
  replaced at the next run.
- The tester agent can use neither switch.

In the development workflow the `tester` agent runs the same command and returns a record.

## How to read the results

Each run writes a folder `Tests\_results\<date_time>\`. Open `results.md`.

The runner prints the folder at its start and at its end ("Results folder: Tests\_results\<date_time>") and writes
its name, alone, to `Tests\_results\latest.txt` at the start (step WF3a3). `results.md` is written when the run ends.
A long run of the tester agent can move to the background after about three minutes even with its 600 s timeout; its
last lines then go to a file outside `Tests\_results` that the agent may not read, so the agent takes the folder from
the first lines or from `latest.txt` and reads `results.md` there when the run has ended.

| Result | Meaning | What to do |
|---|---|---|
| PASSED | Every check gave what was expected; the self-test caught its planted failures; no new line in the error log. | Go on to your own tests. |
| FAILED | At least one check did not give what was expected, or the error log has new lines, or a request to another host was stopped. | Read "Failed checks": expected, seen, screenshot. Decide whether the product or the expected result is wrong. |
| REFUSED | The tester would not start. Nothing was tested. | The first line says why (see "Refusals"). |
| VOID | The self-test did not catch its planted failures, the access matrix's standing proof failed or its broken-policy proof did not complete (or the site copy's PageAccess.xml was not put back), a pack broke off, or the browser part stopped (the first line says which). | No result of that run counts. The tester itself needs attention: tell Claude. |
| RUNNER FAILED | The tester itself broke. | Nothing can be said about the site; the run does not count. Copy the first line to Claude. |
| READY | Check only; no pack was run. | Nothing. |

Other files in the folder: `results.json` (the same, for programs), `screenshots\` (every failed
check and the planted ones), `page-access-log-new.txt` and `error-log-new.txt` (the lines the
run added to the logs of the site copy), `installed-steps.txt` and `fixture-check.txt`
(what the two database checks found).

The words in the Expected and Seen columns: "opens" (the page asked for came back),
"Access denied", "Page not found", "sent to the sign-in page", "the error page", "no answer"
(the site did not reply) and "HTTP 500 (not expected)" (any other status code, with its
number). A log check reads, for example, "1 DENIED line".

The self-test: in every run the tester is given three deliberately wrong expectations. Each
must come out as a failure. That shows the tester can tell a failure from a pass. The three
rows marked "caught (planted)" in the results are therefore not failures; do not count them.

A refusal writes a DENIED line to the page access log, so new DENIED lines are normal for
checks that expect "Access denied". A new line in the error log always counts as a failure.

The access matrix adds these sections to `results.md`:

- **Access matrix**: one line per address, one column per role (the column names are explained
  under the heading). "ok" means the page gave what the cell says and the page access log agrees
  (one DENIED line for that user and page for a refusal, none otherwise). A failing cell reads,
  for example, "**FAIL** opens / seen HTTP 500 (not expected) (439)": what was expected, what was
  seen, and its number in "Failed checks". "note RA1c1" and "note RA1c2: ..." mark the cells of
  the next section.
- **Notes: cells that are not judged yet**: your decisions of 2026-11-11. "to be removed (RA1c1)"
  (Event Calendar, Report Print: the run does not open them) and "to be decided (RA1c2)"
  (Followup Action Taken for the Controller and the Manager: opened, what it shows is given).
  Never failures.
- **Cells for the owner to decide**: cells no written rule decides yet, with what the site does
  today; each counts as failed until you write the cell into `expected.csv`. Empty since your
  decisions of 2026-11-11, so the section is not shown.
- **Other notes for the owner**: facts the pack reports without failing, for example the page on
  disk that PageAccess.xml does not list, and menu links no menu bar item opens.
- **Standing proof of the access matrix**: before the matrix, the runner adds `user` to the entry
  of Report/MeetingCalendar.aspx in `Tests\_site\XML\PageAccess.xml` only (never in your working
  tree), runs two rows for every role, and puts your file back in a finally block. Exactly the one
  planted cell must come out different from the real matrix run; at the end the site copy's
  PageAccess.xml must have the same SHA-256 as yours. Otherwise the run is VOID.

What the tester cannot judge: looks (alignment, borders, spacing, the printed page, a document
opened in Word). Those stay with you; the screenshots and exports are there for that.

## Refusals

| The runner says | Cause | Remedy |
|---|---|---|
| "... is out of date: step N ...: Missing" | A database step was added after the baseline was taken. | `Update-Baseline.ps1` (below). |
| "BMMS-Quality-Fixture.sql has changed since the baseline was taken" | The fixture was edited. | `Setup-Quality.ps1` again (below). |
| "Tests\local\credentials.json is missing" | No setup on this machine yet. | `Setup-Quality.ps1`. |
| "Tests\local can be read by an account other than yours" | The folder's permissions were widened. | See "Credentials". |
| "The build of the working tree failed" | The code does not compile. | Fix the code; nothing was tested. |
| "does not name BMMS_Quality" / "does not show Database: BMMS_Quality" | The site copy is not on the tester's database. | Do not go on. Tell Claude; nothing was tested. |
| "Port 18573 is already in use" | Another program listens on the tester's port. | Close it, run again. |
| "... can open another database" / "... can open BMMS or BMMS_Test" / "... is a member of a server role" / "... holds CONTROL SERVER or an IMPERSONATE right" / "... holds the server permission(s) ... besides CONNECT SQL and VIEW ANY DATABASE" / "... was given ... on the server besides CONNECT SQL" | One of the tester's two SQL logins was given more than it should have (asked before every run and again after the restore). | Do not go on. Tell Claude; nothing was tested. |
| "Tests\_site\connectionStrings.config can still be read by an account other than yours" | Another account has its own entry on that file. The password was not written. | Tell Claude; nothing was tested. |
| "-LeaveSiteRunning is refused: the ... profile lets inbound traffic in by default" | A Windows Firewall profile is set to let inbound traffic in without a rule. | Run without `-LeaveSiteRunning`, or set that profile to block inbound traffic by default first. |
| "WARNING (firewall): rule ... lets inbound traffic in" (console) / "Firewall: **warning**" (results.md) | Not a refusal. An enabled inbound rule for IIS Express, System or any program covers port 18573, or a profile is off. On this laptop (2026-11-11): the Windows rule "WFD Driver-only (TCP-In)" (System, every port). The run goes on: the site copy serves only callers on this laptop, checked through every address at every start. | Nothing to do for the run. The tester changes no Windows rule. |
| "WARNING (memory): ... MB available" (console) / "Memory at the start: ... (**warning**: below 1500 MB)" (results.md) | Not a refusal (step UN6b). Less than 1500 MB of memory is available (Task Manager, Performance, Memory, "Available"). With too little memory the browser can be stopped or SQL Server can make queries wait, and the run can end VOID or with pages that "could not be loaded". A VOID or RUNNER FAILED run reads the memory again and says in its summary when it was low. | Close other programs (browsers, Visual Studio, SSMS windows not needed) and run again. |
| "The site copy answers on a network address of this machine" | The site copy answered through a network address of this laptop (it must refuse: HTTP 400 for that address as host name, HTTP 403 for "Host: localhost"). | Do not go on. Tell Claude; nothing was tested. |
| "... could not sign in to BMMS_Quality" | A tester login was dropped, re-created or its password changed outside setup. | `Setup-Quality.ps1` again. |
| "The Node packages are missing" | `Tests\node_modules` is not there. | `npm ci` in the `Tests` folder. |
| Anything else | | Copy the first line to Claude. Nothing was tested. |

## The test data (fixture)

BMMS_Quality holds only the seed rows of Reset Database and the fixture
(`Tests\fixture\BMMS-Quality-Fixture.sql`):

| Account | Role | Department |
|---|---|---|
| qa_admin | Admin | Admin |
| qa_ctrl | Controller | Secretarial |
| qa_manager | Manager | Credit |
| qa_manager2 | Manager | HRD (home) and Secretarial |
| qa_manager3 | Manager | Credit (step UD1b; HRD until the HRD item was saved) |
| qa_manager4 | Manager | Credit (home) and HRD (step UD1c; saved after every item) |
| qa_user | User | Credit, manager qa_manager |
| qa_user2 | User | HRD, manager qa_manager2 |
| qa_mgmt | Management | Secretarial |
| qa_executive | Executive | Secretarial |
| qa_inactive | User, inactive | Credit |
| qa_mustchg | Executive, must change its password at the next sign-in (step SP1) | Admin |
| qa_lock | Executive (step SP1; the sign-in pack pauses it and puts it back) | Admin |
| qa_closed1 | User (step SX11; never signs in) | QA Closed Dept (D005, inactive) |
| qa_closed2 | User, inactive (step SX11; never signs in) | QA Closed Dept (D005, inactive) |
| qa_closed3 | User (step SX11; never signs in), designation QA Closed Designation (DESIGN013, inactive) | Credit |
| qa_closed4 | User, inactive (step SX11; never signs in), designation QA Closed Designation (DESIGN013, inactive) | Credit |

The six seeded users of Reset Database (step 61: one per role, all of department Admin, D001) are
there too, with the default password and marked to change it at the next sign-in (step SP1); the tester never signs
in as them. Step SP1: every new account is marked so; the fixture clears the mark for every qa_ account but
qa_mustchg. The fixture adds the
departments Secretarial, HRD and Credit itself (D002 to D004, in that order). Login names have at most 12
characters, because the sign-in page takes no more (the product's limit, recorded in "Known items for later steps" in
`Database\README.md`); the generated passwords have 12 too (the page takes up to 64 since step SP1).

Committee QA1 "QA Test Committee" with a Chairman and a Member, and six meetings:

| Meeting | State | Items |
|---|---|---|
| 00001 | Agenda open; meeting 30 days ahead | At AC (2, one of HRD), AMA, ACA, AMR, ACR |
| 00002 | Submission date passed two days ago; meeting 10 days ahead | One at AC |
| 00003 | Agenda finalised; meeting 5 days ahead | One approved |
| 00004 | Meeting day passed; attendance entered; minutes in Draft | Two approved |
| 00005 | Minutes Finalised | Two approved, both Followups with an action item each (due three days ago; due in five days) |
| 00006 | Minutes Confirmed | One approved, a Followup with its action item (no due date; mapped to qa_user only) |

Step UN6c1: qa_user has read three alerts (two of them older than seven days once the dates are set), and
item QA1-00005-001 has no recorded approver.

Step UN6c2a: committee QA2 also has meeting 00013, 40 days back with its agenda still open, and its item
QA2-00013-1 at AC (Credit, saved by qa_user, so routed to qa_manager), with an alert read by qa_manager only:
the item of a passed meeting that its Manager could have decided (the meeting-date message).

Step UN6c2b: committee QA9 "QA Inactive Committee", inactive (a direct row: no members, meetings or alert, so no
account gets a Committee alert from it); the Dashboard must not offer it (fixture check 39).

The dates are set again at the start of every run, relative to that day
(`BMMS-Quality-Fixture-Dates.sql`): the meeting dates, and since step UN6c1 every alert date and the three
due dates. `BMMS-Quality-Fixture-Check.sql` (read only) verifies all of
this after every restore.

## One-time setup and upkeep (owner, or Claude's main session on your approval)

These two scripts use your Windows login (sysadmin on the local SQL Server), work on
BMMS_Quality only, and end with a list of what they changed on the server. The tester agent
cannot run them.

**Setup** - when BMMS_Quality was copied afresh from BMMS_Test, or the fixture changed:

```
pwsh -NoProfile -File Tests\_runner\Setup-Quality.ps1 -ConfirmDatabase BMMS_Quality
```

It clears BMMS_Quality with the application's own Reset Database procedure, creates the SQL
logins `bmms_tester` (owner of BMMS_Quality) and `bmms_site` (a user in BMMS_Quality with what
`bmms_app` has there), neither with a server role or access to any other database, builds the
fixture, writes `Tests\local\credentials.json` and takes the baseline backup
`BMMS_Quality_baseline.bak` in the SQL Server backup folder. BMMS_Quality must first have every
step installed (a restore of BMMS_Test gives that), and `bmms_app` must be linked. Step 70 (step
AR1, the rights of `bmms_app`) may also be Missing as a whole; the rights follow its marker:

- step 70 not installed: db_datareader, db_datawriter and db_backupoperator, EXECUTE on the dbo
  schema;
- step 70 installed: db_backupoperator, EXECUTE on the dbo schema and DENY EXECUTE on the 26
  procedures no page calls.

Anything wider on `bmms_site` (another role, another grant, a missing DENY) refuses the setup
and every run, by the check before each run.

**After a new database step** (step 42 and on):

```
pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase BMMS_Quality -FixScript BMMS-Fix-Name-Step42.sql
```

It restores the baseline, runs the Fix script, checks the fixture and the steps, and takes the
baseline again. If anything fails, the old baseline stays.

**A copy of BMMS_Quality** (for example for manual tests) carries the login `bmms_tester`
inside it: as the database user `bmms_tester`, and also as the copy's `dbo`, because
`bmms_tester` owns BMMS_Quality and a restore keeps the owner's SID on `dbo` even when
sys.databases shows another owner. The login can then open the copy, and Update-Baseline.ps1
refuses with "bmms_tester can open another database (...)". In the copy: drop the user
`bmms_tester`, give the copy a new owner so `dbo` follows it (`ALTER AUTHORIZATION ON
DATABASE::<copy> TO [<your Windows login>];`), and revoke CONNECT from guest. The copy also
holds the user `bmms_site`; drop it too if the copy is not for the tester's site. Seen on
2026-11-16 (step FU1).

**Node packages** - once per machine, and after `Tests\package.json` changes: `npm ci` in the
`Tests` folder (needs the internet; nothing else in the tester does). No browser is downloaded:
the installed Chrome is used.

## Credentials

`Tests\local\credentials.json` holds the generated passwords of the thirteen test accounts that sign in (the four qa_closed accounts of step SX11 never sign in and share the hash of qa_inactive) (each with one sign of the password
rule since step SP1) and of
the two SQL logins `bmms_tester` and `bmms_site`. They are valid for BMMS_Quality only. Nothing in it is committed:
`Tests/local/` is in `.gitignore`. `Tests\credentials.json.example` shows the form only.

The folder `Tests\local` is readable by your Windows account only. The setup does this:

```
icacls Tests\local /inheritance:r /grant:r "<your account>:(OI)(CI)F"
```

To see the permissions: `icacls Tests\local`. One line, your account with `(F)`, is right. If
another account is listed, the runner refuses; run the command above again (your account name:
`whoami`), then `icacls Tests\local\* /reset /T`.

`Tests\_site\connectionStrings.config` (the site copy's connection string, with the
`bmms_site` password) is written by the runner at every run and is readable by your account
only as well. Your own `BMMS\connectionStrings.config` is not read by the tester.

How the database user stays linked to its login: the baseline backup holds the user `bmms_site`
with the identity (SID) of the server login `bmms_site`. A restore brings the same user back,
and it matches the login as long as the login is not dropped. Setup never drops a login; when
it runs again it only changes the password, which keeps the identity. If someone drops and
re-creates the login by hand, the next run refuses ("could not sign in to BMMS_Quality");
running `Setup-Quality.ps1` again links it.

The test account passwords are made by the application's own hash function
(`Common.HashPassword` in the built `BMMSBAL.dll`); the fixture script receives only the hashes.

## What is where

| Path | What | In git |
|---|---|---|
| `Tests\_runner\` | `Run-Tests.ps1`, `Setup-Quality.ps1`, `Update-Baseline.ps1`, `Tester.Common.ps1` | yes |
| `Tests\fixture\` | The fixture, its check and its dates script | yes |
| `Tests\lib\run.js` | The browser side | yes |
| `Tests\packs\<name>\` | One folder per pack (`pack.js`, and data files) | yes |
| `Tests\package.json`, `package-lock.json` | The one Node package (playwright-core) | yes |
| `Tests\_results\` | Results of every run | no |
| `Tests\_site\`, `Tests\_build\` | The site copy and its build | no |
| `Tests\local\` | Credentials and the baseline record | no |
| `.claude\agents\tester.md`, `.claude\hooks\tester-guard.ps1` | The agent and its guard | yes |

The site copy is rebuilt and re-synced from the working tree at the start of every run, so a
change made inside `Tests\_site` does not survive. The projects' own `bin` and `obj` folders are
not written by the tester.

## Found about the product while building the tester

Recorded in `Database\README.md` (section "Step WF3a1" and "Known items for later steps"):
the sign-in page takes at most 12 characters for the User ID and (until step SP1, now 64) for the password; and
`Error\TestPage.aspx`, a leftover page that is not listed in `PageAccess.xml`, so every role gets
"Access denied" for it (to be removed with the unused pages).

Found by the access matrix (step WF3a2, recorded in the WF3a2 section of `Database\README.md`):
`Report\EventCalendar.aspx` runs out of memory on every opening (an endless loop) and every
signed-in role could open it, and ViewReport.aspx opened directly gave the Controller and the
Manager an error. Step RA1c1 removed Event Calendar and Report Print and made ViewReport.aspx show
"The report is no longer available" when it has no report.

## Limits

- Never BMMS, never BMMS_Test.
- No real mail. Nothing listens on port 25 unless smtp4dev is set to it; a pack that sends mail
  must say which of the two it expects.
- One declared error-log entry (step SP1, owner 2026-12-08): the sign-in pack's Reset Password sends a mail the
  site copy cannot deliver. Around that one step the pack calls t.expectMailRefusedEntry(); Run-Tests.ps1 then
  accepts exactly one entry of Class Mail_Mgr, Method SendWebEmail with the refused connection to 127.0.0.1:25,
  written during the step (kept in error-log-accepted.txt, named in results.md). Only the sign-in pack may
  declare, once per run; every other new error-log line still counts as a failure. Step SX5 (T8): the
  manager-new-item pack may also declare one, around the Save of its Manager's new item (the "has been Created"
  mail); at most one declaration per pack, each accepting one matching entry in its own window. Nothing may listen
  on port 25 of this machine during a run (smtp4dev off), or these two packs' mail is sent and their checks differ.
- The site copy and other machines: while the site copy runs, port 18573 listens on this laptop
  (seen on 2026-11-11: on ::1 and on ::). Two guards since step WF3a2.

  The IP restriction. The site copy runs from the runner's own IIS Express configuration
  (`Tests\_build\iisexpress\applicationhost.config`), which lets in only callers on this laptop
  (127.0.0.1 and ::1). IIS Express listens through Windows (http.sys) on every address of the
  laptop and, without that restriction, answered a caller that sends "Host: localhost" through
  any of them (seen on 2026-11-11). Every run asks the site copy through each network address,
  with that address and with "Host: localhost" as host name, and stops unless both are refused
  (seen on 2026-11-11 for all five addresses: HTTP 400 and HTTP 403; localhost got the sign-in
  page).

  The firewall reading. Every run reads the Windows Firewall. An enabled inbound rule for IIS
  Express, System or any program that covers port 18573, or a profile that is off, is a warning in
  the console and in results.md ("Firewall"), not a refusal (your decision of 2026-11-11), because
  the IP restriction above is checked on every run. `-LeaveSiteRunning` is refused only when a
  profile lets inbound traffic in by default. Seen on 2026-11-11: all three profiles on and
  blocking by default; one warning, the Windows rule "WFD Driver-only (TCP-In)" (System, every
  port). The runner changes no Windows rule. A profile that is off filters nothing, as one that
  lets inbound traffic in by default: then the IP restriction is the only barrier. It is still only
  a warning (your decision), so read the "Firewall" line of results.md.

  Neither guard is a test from another machine. Do that once from another device (a phone on the
  same Wi-Fi, or the other laptop): with the site copy running, its address and port 18573 must
  give an error page, never the sign-in page (your test steps of WF3a2). Even so, do not leave the
  site running on a network you do not trust, and stop it with `-StopSite` when you have finished
  looking.
- Not a security audit.
- No judgement of looks.
- Packs are written in a step's build and reviewed; the tester agent runs them and cannot change
  them. A failed check goes to the owner as it is.
