# Operations and Support

- Title: Operations and Support
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX8 (database step 72 and code: the new section "The backup folder" (System Settings, BMMS-Set-BackupFolder.sql in SQLCMD Mode with its :setvar line, SQL Server 2017 or later for Check folder); the Backup Database page reads the setting first; the turned-off notes; one support case); SX6 (documents only: "Support contact" written (support@bmms.co.in); "Backups outside BMMS and restore": the Files folder sentence and the Rollback range 33 to 70); SX5 (code only: the backup folder paragraph (full path outside the site, the two notes, the start-up line); one troubleshooting row for the turned-off Backup; the TLS 1.2 sentence of the mail troubleshooting row); SX2 (code only: the Backup Database steps (one backup at a time, the prefix SqlBackup-), the failure texts, the not-recorded case corrected, the timeout note; the Member upload row of Common support cases); AR1 (database step 70: Common support cases (the Reset Database row); "Backups outside BMMS and restore" (relink and the Check script after a restore); "Reset Database" (owner decision D2); "First install" (the rights of the application's database user)); SP3b1 (Logs: the DENIED-FILE line, its reasons and the 260-character cut of a logged path; Daily operation: the page access log row; Common support cases: the two rows for "Please sign in again to open this file." (a user's session; every user, the Web.config lines missing)); SP3a (Logs: the action words of the page access log (WOULD-DENY gone, POLICY-NOT-LOADED and the DENIED reason "policy not loaded" when PageAccess.xml cannot be read); Daily operation: the POLICY-NOT-LOADED row; Common support cases: the row for "Access denied" on every page); SP2 (Backup and restore: the backup in the SQL Server backup folder or BackupFolder, the new note, the Azure note, the failure text, the test of the failure message; Daily operation: the backup and disk rows); SP1 (First install: the forced change of the default passwords, the sign-in pause, unlock by Reset Password or spr_sys_UnlockUser, the protected admin kept paused; Reset Database: the other sessions end); UI3b (Backup and restore: the Backup Database page and "When the backup fails" rewritten for the on-page messages; the Backup Database row of Common support cases); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); RD1 (Reset Database: the new part "First install", the page text on the default users, the To confirm point on the first install closed); LR1 (Daily operation: the log clean-up and the regular checks; Backup and restore: "Backups outside BMMS and restore" with the regular backups; Logs: the monthly page access log, "Retention" rewritten; the two To confirm points on backups and retention closed); SY1 (the chapter written: Daily operation, Backup and restore, Logs, Common support cases, Reset Database, Support contact); the rest user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX8, based on 304cf8b (one section, two paragraphs, one table row); SX6, based on 25bfb66 (one section, one bullet, two phrases); SX5, based on 6d3f579 (one paragraph, one new table row, one table cell); SX2, based on 06dc583 (the parts named under Applies to); AR1, based on 4cad2bd (the parts named under Applies to); SP3b1, based on 9c05a7a (the parts named under Applies to); SP3a, based on 7a0999a (the parts named under Applies to); SP2, based on a18336e (the parts named under Applies to); SP1, based on 86bdaf8 (Reset Database, one bullet; First install, item 3 and the part "The sign-in pause"); UI3b, based on f8c38e5 (the parts named under Applies to); RN1, based on 59d93af (the role name and code); RD1, based on 4b97448 (the parts named under Applies to); LR1, based on 32a068b (the parts named under Applies to); SY1, based on cc84676 (the whole chapter); WF2a, based on 021e946 (the skeleton)
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX8: the step's diff (git diff of 304cf8b against the working tree: BMMS/Master/BackupDatabase.aspx.cs, BMMS/Master/SystemSettings.aspx.cs, BMMS/Global.asax.cs, BMMSBAL/Sql_Backup_Mgr.cs), Database/BMMS-Set-BackupFolder.sql (header and messages), Database/BMMS-Fix-MasterOrder-Step72.sql (spr_SetBackupFolder, spr_GetBackupFolderSeen), Database/README.md section Step SX8 (the owner's test D); for SX6: the owner's SX6 decisions (2026-12-12: the support address, the Files folder sentence), the upload paths in BMMS/Master/Agenda.aspx.cs, Member.aspx.cs and BMMSBAL/OrganisationDetails.cs, the file list of Database/ (38 Rollback scripts, steps 33 to 70); for SX5: git diff against 6d3f579 of BMMS/Master/BackupDatabase.aspx.cs, BMMSBAL/Sql_Backup_Mgr.cs and BMMS/Global.asax.cs; the owner's tests of 2026-12-12 (the note, the greyed button, the start-up line); for SX2: git diff against 06dc583 of BMMS/Master/BackupDatabase.aspx(.cs) and BMMS/Master/Member.aspx.cs; BMMSBAL/Sql_Backup_Mgr.cs (read); Database/README.md (Known items of step SX2); for AR1: Database/BMMS-Fix-AppRights-Step70.sql and BMMS-Test-ResetAsApp-Step70.sql (headers), Database/README.md (section Step AR1, Known items: Step AR1 D2 and GM1a gate B) and the owner's tests of 2026-12-11 on BMMS_Test; for SP3a: git diff against 7a0999a of BMMS/PageAccessModule.cs (the Log calls of the fail-closed branches, GetPolicy, PolicyNotLoadedReason), the SP3a build report (proofs 3 and A2) and the tester run Tests/_results/2026-12-09_172852 as given; for SP2: git diff against a18336e of BMMS/Master/BackupDatabase.aspx.cs, BMMSBAL/Sql_Backup_Mgr.cs and BMMS/Web.config; Database/README.md (section Step SP2, proofs P3 and P4);
  for SP1: Database/BMMS-Fix-SignIn-Step63.sql (headers of spr_RecordSignInFailure, spr_sys_UnlockUser, spr_ResetPasswordByUserId, spr_sys_ResetDatabase), BMMS/Default.aspx.cs, BMMS/PageAccessModule.cs, Database/README.md (section Step SP1, addition E and its Known item); for UI3b: git diff of BMMS/Master/BackupDatabase.aspx and .aspx.cs (f8c38e5 against the working tree), Database/README.md section Step UI3b, the forced-failure proof on BMMS_Quality and the owner's forced-failure test on BMMS_Test (2026-12-04: one "BackupDatabase" entry with error 3201, no new row); for RD1: Database/BMMS-Fix-DefaultLogins-Step61.sql (header: the rules and the seed), BMMS/Master/ResetDatabase.aspx (the card "What a reset does"), Database/README.md (section Step RD1 and Known items: the reset as bmms_app, the default passwords), the owner's approval of the first-install text (2026-12-03) and the owner's addition on the members (2026-12-04), the owner's tests of 2026-12-04 on a throw-away copy; for LR1: BMMSBAL/LogRetention.cs (Load, Set, AfterErrorLogLine, AfterPageAccessLogLine, PageAccessLogFileName, Clean), BMMSBAL/Utilities.cs (WriteErrorLog), BMMS/PageAccessModule.cs (Log), BMMS/Global.asax.cs (Application_Start), BMMS/Master/SystemSettings.aspx and .aspx.cs (the card "Log files"), Database/BMMS-Fix-LogRetention-Step60.sql, the owner decisions of the LR1 plan approval (2026-12-03: one setting for both logs, the value 90 when the row is missing or not valid, no deletion until a successful read, the old PageAccessLog.txt left in place and removed by hand, the pause until the next site start or settings save; the client's Admin owns the regular backups, daily at a fixed time) and the owner's tests of 2026-12-03 on BMMS_Test (the dummy files deleted and kept, the database made unreadable); for SY1: BMMS/Global.asax.cs (Application_Start, Application_Error, WriteSafeAnswer), BMMS/Master/BackupDatabase.aspx and BackupDatabase.aspx.cs, BMMSBAL/Sql_Backup_Mgr.cs, BMMSBAL/Utilities.cs (LogUnhandledError, DescribeForLog, WriteErrorLog), BMMS/PageAccessModule.cs (Log, LogUser, Clean and the six action words), BMMS/Master/ResetDatabase.aspx.cs (Page_Init, Page_Load, btnResetDatabase_Click), BMMSBAL/Mail_Mgr.cs (AddMailAddresses: the skipped-address entry), BMMS/Report/SendMail.aspx.cs (the Temp clean-up), BMMS/Web.config (hiddenSegments), a search of the .cs, .sql and .ps1 files for a timer or a scheduled job (none in the application); Database/README.md (section "Step 29: Reset Database made safe" and the Known items of steps WF2g, AZ1, GM1a gate B and UN6c1); the "Common problems" tables of User-Manuals/01-User.md, 02-Manager.md, 03-Controller.md and 04-Admin.md; System-Manual 02, 03, 04, 05, 07 and 08 (the sections this chapter points to); the owner's answer in the SY1 plan approval (2026-12-03: the pointer to 03 for a restore on a new server)
- To confirm: nothing open

This chapter is for the person who installs and supports BMMS at a client. It says what runs, where
to look when something goes wrong, and what to do. Where another chapter already holds the details,
this chapter points to it instead of copying it.

## Daily operation

BMMS has no scheduled work of its own. The application code has no timer and no SQL Server Agent job;
`Application_Start` in BMMS/Global.asax.cs only reads the log retention setting (see "Logs").
Everything happens when a user acts or when a log line is written:

- Alerts and alert mails are written and sent when an item is saved, approved, rejected or finalised
  (07-Mail, "When mail is sent").
- Send Mail removes files older than 24 hours from `Files\Temp` when someone uses Send Mail
  (03-Deployment-and-Installation, "Folders the application writes to").
- The session check runs on every signed-in request (08-Security, "Page access").
- The old log files are deleted once a day for each log, after the first line written to that log
  that day (see "Logs", "Retention").

Regular checks for the support person:

| Check | Where | What to look for |
|---|---|---|
| The error log of the day | `<site>\Log\yyyy_MM_dd_ErrorLog.txt` | Any entry: each one is an error a user met (see "Logs") |
| The page access log | `<site>\App_Data\PageAccessLog-yyyy-MM.txt` (the file of the month) | DENIED and DENIED-PAGE lines (a user tried a page of another role), DENIED-FILE lines (a file under Files asked for without a valid sign-in; many "not signed in" lines from one time may be someone trying addresses), SESSION-CHECK-ERROR lines (the database could not be read during the session check), POLICY-NOT-LOADED lines (PageAccess.xml could not be read: every page but the sign-in page shows "Access denied" until it is put right; see "Common support cases") |
| A recent backup | Backup Database page, or the SQL Server backup folder | The date of the last backup (see "Backup and restore") |
| Installed steps | `Database/BMMS-Check-InstalledSteps.sql` on BMMS (it only reads) | Every step Installed (03-Deployment-and-Installation, "Checking installed steps") |
| Disk space | The disk of the site folder, and the backup folder of the SQL Server machine | The log files are deleted after the retention period (see "Logs"); the backups are not (since step SP2 they are in the SQL Server backup folder; backups of before SP2 stay in `Files\SqlBackup` until they are moved) |

## Backup and restore

### The Backup Database page

Backup Database is on the Admin menu and only an Admin can open it or press its button (the page
checks the role on load and again on the click). What the button does:

1. The browser asks "Do you want to back up the database now? This can take a few minutes."; after OK
   the button is greyed and reads "Backing up...".
2. Since step SX2 one backup runs at a time: while another backup runs the press is refused ("A backup is
   already running. ..."), and a press from a page shown before a later backup is refused ("A backup was
   made after this page was opened (the file [name]). ..."). A refused press writes no file and no row.
   The lock is held in the memory of the web application: it does not cover a web farm or web garden, nor
   a backup still running while the application pool recycles.
3. The page builds the file name `SqlBackup-yyyy-MM-dd-HH-mm-ss.bak` (since step SX2; before it the prefix
   was `SqlBakup-`, and older files and rows keep that name). It checks again that the database can be
   backed up from here (below).
4. BMMSBAL/Sql_Backup_Mgr.cs runs
   `BACKUP DATABASE [<current database>] TO DISK = <path> WITH INIT, CHECKSUM, NAME = N'BMMS Archive'`
   on the application's own connection, with a timeout of 600 seconds. Since step SP2 the path is the
   file name alone, so SQL Server writes it to its default backup folder, or, when a backup folder is
   set, that folder and the file name. Since step SX8 the folder is read on every backup in this order:
   the setting BackupFolder of System Settings (see "The backup folder" below), else the Web.config
   appSetting `BackupFolder`, else SQL Server's default backup folder. SQL Server itself writes the
   file, so the SQL Server service account must be able to write to that folder, and the path is a
   path on the SQL Server machine. Nothing is written under the site.
5. When the backup has returned, one row is written to Audit_Trail_SqlBackup (file name, user, time,
   IP address, server URL) and the list on the page is refreshed.

On success the page shows "The database was backed up to the file [name]." (the file name only) and
the new row in the list. The note above the button reads "Note : Backup files are saved in the backup
folder of the database server, not on this web server. Your database administrator can copy them from
there. The folder is set in System Settings, under Backup folder." (no path). To find the default folder, look at the server's properties in SQL Server Management
Studio (Database Settings, Backup) or read the file in msdb (`msdb.dbo.backupmediafamily`, the latest
row with the name `SqlBackup-...`, or `SqlBakup-...` for a backup made before step SX2).

A backup holds all the data of BMMS; keep the backup folder and any copies where only authorised
people can read them. Since step SX5 the folder in use must be empty or a full path (a drive path such as
`D:\SQLBackup` or a UNC share `\\server\share`) outside the site folder. Otherwise Backup is turned off: the note reads
"Note : Backup is turned off: the backup folder set for BMMS is not a full folder path. Save a full folder path
outside the web site in System Settings, under Backup folder." or "Note : Backup is turned off: the backup folder set
for BMMS is inside the web site's folder, where a backup file could be downloaded. Save a backup folder outside the web
site in System Settings, under Backup folder." (the texts since step SX8), the button is greyed, and a press from a page shown before the change answers "The database was not backed
up: ... Nothing was written. ..." with the same reason. At each start of the site one error-log line (Class "Global",
Method "Application_Start") says which of the two it is, and where the folder comes from, without the value: "[The
backup folder saved in System Settings / The BackupFolder setting in Web.config] is not a full folder path; Backup
Database is turned off until it names a full folder path outside the site." or "[...] is inside the web site's folder;
Backup Database is turned off until it names a folder outside the site.". A
relative value is not allowed because SQL Server reads it under its own default backup folder (seen in the owner's
test of step SX5: error 3201 on a path under the SQL Server Backup folder). The check compares the paths as text: an 8.3
short name, a junction, symlink or mapped drive into the site, or a UNC path to the web server itself (for example
`\\localhost\c$\...`) is not seen (Known items), so check the folder yourself. The other way round, a device path or a
value that cannot be read as a path turns Backup off even when it points elsewhere: `\\?\` and `\\.\` paths and
unreadable values are reported as "inside the web site's folder", `\??\` paths as "not a full folder path". Write
the folder as a plain drive path or UNC share. Backups of before step SP2 are in `<site>\Files\SqlBackup`, which stays hidden
from browsers (BMMS/Web.config hides the path segment `SqlBackup`, as it hides `Log` and `PDF`); move them
to the backup folder and keep them there.

On a database that cannot be backed up from the page (SERVERPROPERTY EngineEdition other than 1 to 4,
for example Azure SQL Database, edition 5) the note reads "Note : Backup is not available on this
database. Ask your database administrator or hosting provider about backups." and the button is greyed;
a posted click is checked again and sends no BACKUP statement. On Azure the provider's automatic
backups are used.

### The backup folder

Since step SX8 (database step 72) the backup folder is a setting, the App_Setting row BackupFolder ('' = not set).
Backup Database reads it on every backup; when it is empty, the Web.config appSetting `BackupFolder` is used, else SQL
Server's own default backup folder (chapter 06). There are two ways to set it.

1. System Settings, card "Backup folder" (an Admin). The Admin types a folder on a drive of the database server, presses
   Check folder, then Save. Both run the same checks, in the page and again in spr_SetBackupFolder: at most 200
   characters, no character a path cannot have, a full drive path with no "." or ".." part, and a folder SQL Server
   sees there; the page alone also checks that the folder is outside the web site's folder (the procedure cannot know
   the site's folder). Only a folder that passes is saved; saving the box empty clears the
   setting. A change writes one Audit_Trail_Master row and one governance change log row (type ST, Source
   'spr_SetBackupFolder/page'). The page refuses a network folder (`\\server\share`, also typed with /) before any
   lookup: "Enter a folder on a drive of the SQL Server machine, for example `D:\BMMS-Backups`. A network folder can be set
   only by the server administrator. Nothing was saved."
2. Database/BMMS-Set-BackupFolder.sql (a member of the sysadmin server role, on the database server). It calls the same
   procedure as the protected system account, with the same checks, and it is the only way to set a network folder:
   the procedure lets a network folder through only when the script flag is set and the login of the connection is a
   sysadmin (the flag alone is not trusted). The governance change log row has the Source 'spr_SetBackupFolder/script:'
   followed by the login that ran it (ORIGINAL_LOGIN(), cut to 64 characters), and the script prints that login. An
   empty value clears the setting.
   - In SSMS: select the BMMS database, turn on Query > SQLCMD Mode, add a first line with the folder, for example
     `:setvar BackupFolder "D:\BMMS-Backups"` (or `\\<server>\<share>\BMMS-Backups` for a network folder; `""` to clear),
     and run the script.
   - From a command line: `sqlcmd -S <server> -d <database> -E -C -I -b -v BackupFolder="D:\BMMS-Backups" -i BMMS-Set-BackupFolder.sql`.
   - Type the path yourself; do not paste it from a message or a ticket (sqlcmd puts the value into the script as
     text). It must not hold a quote mark (') and must not end with a backslash.
   - The script does not check that the folder is outside the web site's folder (it cannot know the site's folder):
     choose one outside it. Backup Database and System Settings check it when they open.
   - It stops if the database name does not start with BMMS, if step 72 is not installed, or if a transaction is open.

Check folder needs SQL Server 2017 or later. SQL Server is asked through sys.dm_os_file_exists (in the internal
procedure spr_GetBackupFolderSeen), which answers as the SQL Server service and the same for every login; xp_fileexist
is not used, because it answers "no folder" to a login that is not a sysadmin, such as the site's login (the owner's
test D of step SX8). On an older SQL Server, and on Azure SQL Database, the lookup does not exist: Check folder and Save
answer "BMMS could not look for folders on this database server (this needs SQL Server 2017 or later, and is not
available on Azure SQL Database), so the folder could not be checked. ..." and save nothing, and the script gets the
same answer. There, leave the setting empty and use the Web.config appSetting `BackupFolder`. On Azure SQL Database
Backup Database is turned off anyway (see above).

What a check proves: "Folder found" means that SQL Server sees a folder at that path. It does not prove that the SQL
Server service account may write there: make one backup after a change. "SQL Server does not see a folder" means it does
not exist, or the SQL Server service may not open it. Use a dedicated backup folder, for example `D:\BMMS-Backups`: create
it on the database server and give the SQL Server service account (for example `NT SERVICE\MSSQL$<instance>`) Modify on
that folder only. Never give the service account rights on a user's profile folder, a drive root, or a folder in or near
the web site's folder; if an Admin typed such a folder, have them choose the dedicated folder instead.

A network folder set by the script is shown on System Settings with the note "Set by the server administrator (network
folder). You can replace it with a drive folder or clear it."; Backup Database uses it as before (full path, outside the
site, compared as text: a share on the web server that leads into the site's folder is not detected, so choose a share
elsewhere); no page asks SQL Server to look it up. The SQL Server service account must have write access to the share.

### When the backup fails

Since step UI3b `btnBackupDatabase_Click` catches the failure of the backup itself (for example a folder
the SQL Server service account cannot write, or the 600-second timeout). The role
check (`RequireRole`) comes first, outside the `try`, so a refused user still gets "Access denied".

- What the user sees: the same page (HTTP 200, not the error page) with the message "The database could
  not be backed up. Try again; if it happens again, tell BMMS support." (since step SX2; before it the text
  named the error log). No new row in the list.
- Where it is logged: one entry in the error log of the day (`<site>\Log\yyyy_MM_dd_ErrorLog.txt`) with
  Class Name "BackupDatabase", Method Name "btnBackupDatabase_Click", and in Description the exception
  text (the SQL Server message, for example error 3201 "Cannot open backup device ... Operating system
  error 5(Access is denied.)"), the page path and the user id. No "Global" / "Application_Error" entry.
- What is not written: no Audit_Trail_SqlBackup row, because the row is written only after the backup
  returned.

To find the cause, read the Description of that entry: a message about access to the file or folder
(error 3201 with operating system error 5) points to the permissions of the SQL Server service account
on the backup folder (the default folder or `BackupFolder`); a timeout points to the size of the database or a busy server.

If the backup file is written but the audit row then cannot be written, the page says so on the same page
(since step PS1 the audit call has its own `try`): a refusal shows "The backup file [name] was written, but
it was not recorded because your session or role changed. Sign in again."; a database error is written to
the error log (Class "BackupDatabase", Method "btnBackupDatabase_Click") and shows "The backup file [name] was
written, but it could not be recorded in the list; the file stays in the backup folder. Try again later; if
it happens again, tell BMMS support." The file is in the folder and the list has no row for it.

A backup that ends on the 600-second timeout shows the failure message, but SQL Server may still leave a
partial or complete file in the backup folder, with no row in the list. Treat such a file as unverified: keep it
only when `RESTORE VERIFYONLY FROM DISK = N'<the file>' WITH CHECKSUM` succeeds on the database server, and
delete it otherwise (Known item of step SX2).

To test the message without touching the real BMMS, point `BackupFolder` of a test site copy to a test
folder on the SQL Server machine and deny the SQL Server service account write access on it (for example
`icacls C:\BMMS-BackupTest /deny "NT SERVICE\MSSQL$SQLEXPRESS:(OI)(CI)W"`), press Backup, and remove the
deny and the setting afterwards (`icacls C:\BMMS-BackupTest /remove:d "NT SERVICE\MSSQL$SQLEXPRESS"`).
### Backups outside BMMS and restore

The Backup Database page is a manual button only. Regular backups of BMMS by SQL Server itself are
not part of the application. They are the client's: the client's Admin owns them (owner decision,
LR1). The recommendation is one full backup every day at a fixed time, outside working hours:

- SQL Server Express has no SQL Server Agent. Use Windows Task Scheduler on the SQL Server machine to
  run sqlcmd once a day with a `BACKUP DATABASE [BMMS] TO DISK = N'<file>' WITH CHECKSUM` statement,
  under an account that may back up the database. As with the Backup Database page, SQL Server writes
  the file, so the SQL Server service account must be able to write to its folder.
- SQL Server Standard or Enterprise: a SQL Server Agent job (or a maintenance plan) with the same
  backup, scheduled daily.
- Either way: keep the backups of several days, not one file overwritten each day; keep a copy away
  from the SQL Server machine; and keep them where only authorised people can read them (a backup
  holds all the data of the BMMS database). Restore one now and then under another BMMS name to prove
  that it works (03-Deployment-and-Installation, "Safe way to install any step").
- A database backup does not include the Files folder of the site (`<site>\Files`: the agenda
  attachments and agenda text files, the member photos and resumes, and the organisation logo); copy
  that folder with every backup and keep the copy with the backup, under the same access rules.

Restore, the backup before every database step and the way back from a step are in other chapters:

- 03-Deployment-and-Installation, "Safe way to install any step": restore a backup under another
  BMMS name for a test, never over BMMS or an existing test database; back up BMMS before every step.
- 03-Deployment-and-Installation, "Upgrading an existing installation" and "Rolling back a step":
  the Rollback scripts of steps 33 to 70, their order and refusals; for steps 1 to 31 and D1 the
  backup taken before the step is the only way back.
- 03-Deployment-and-Installation, "Folders the application writes to": `Files\SqlBackup` (backups of before
  step SP2 only) and who wrote it; chapter 06, the appSetting `BackupFolder`.
- 04-Database, "Reset Database and backup": the two backup procedures and the table.

A restore on a new server follows the same SSMS steps as in 03 (Restore Database, the database name
and the two file names), then the connection settings of 02-Development-Environment, "Connection
settings (placeholders only)". A restore carries the rights of the application's database user with it
(since step 70: no table right; chapter 08, "Database rights of the application user"), but not the link
to its login: relink it (`ALTER USER bmms_app WITH LOGIN = bmms_app`, 02-Development-Environment, "After
a database is restored"), then run BMMS-Check-InstalledSteps.sql and look at its step 70 row.

## Logs

BMMS writes two log files and several log tables.

| Log | Where | Written by | One entry |
|---|---|---|---|
| Error log | `<site>\Log\yyyy_MM_dd_ErrorLog.txt`, one file per day | `Utilities.WriteErrorLog` (BMMSBAL/Utilities.cs) | A line of 125 dashes; "Date & Time : " (long date and long time); "Class  Name : "; "Method Name : "; "Description : "; a closing line of dashes |
| Page access log | `<site>\App_Data\PageAccessLog-yyyy-MM.txt`, one file per month | PageAccessModule (BMMS/PageAccessModule.cs) | One line of six columns separated by tabs: time (yyyy-MM-dd HH:mm:ss), action, user ("Name (login)"), role, page, reason |
| Mail log | Table Audit_Trail_SendMail | Mail_Mgr after the mail server accepted a mail | 07-Mail, "Mail log" |
| Audit tables, change log, history tables | Audit_Trial_Login, Audit_Trail_Master, Audit_Trail_SqlBackup, Governance_Change_Log and others | The procedures | 08-Security, "Audit trail"; 04-Database, "The audit tables" |

The error log. Every error a user meets ends here, by one of three paths: an error caught by the page
(the Error page with Exit), an error not caught (the short fixed page), or an error in an
UpdatePanel postback (the message bar). The paths and their texts are in 05-Application-Code, "Error
handling" and "Utilities.WriteErrorLog and the log file". Mail failures are written here too, with
the cause (07-Mail, "Mail failure after a save"). The folder `Log` is created when it is missing and
is hidden from browsers (Web.config, segment `Log`). Two requests never write at the same moment (a
lock), and a failure to write the log never stops the request.

The page access log. The action word of a line is one of: DENIED (a request refused by PageAccess.xml,
or, with the reason "policy not loaded ...", refused because PageAccess.xml could not be read) and
DENIED-PAGE (a request refused by the page's own role check), both answered with the "Access denied" page,
DENIED-FILE (since step SP3b1: a request for a file under Files refused, answered with the "Access denied" page;
the role column is empty when nobody is signed in; the reason is "no session state for the request", "not signed
in", "the session is waiting for a new password (ChangePasswordFirst)", "the session no longer matches the
database: ..." or "session check failed (database error, see the error log)"; a request for a script or
configuration file there gets 404 from IIS and writes no line),
SESSION-ENDED (the session check ended a session because the user's status, role or departments
changed; the reason column says which), SESSION-CHECK-ERROR (the database could not be read during the
session check; the request got the error page and nothing was ended) and POLICY-NOT-LOADED
(PageAccess.xml is missing, cannot be read, is not valid XML or its mode is not Enforce; written once per
attempt to read it: normally at most one line per 30 seconds, and one more each time the file changes while still broken; since step SP3a every page but the sign-in page, Logout
and the error page is then refused). Until step SP3a there was also WOULD-DENY (the former LogOnly mode: a
request that would have been refused); older monthly files can still hold such lines. Control characters in a value are
replaced by a space, so one request is always one line. Since step SP3b1 a page or file path longer than 260
characters is cut to 260, followed by " [cut: n characters]" with its full length; the address limit of ASP.NET
(260 characters for the path) already refuses longer addresses before the module, so the cut is a second guard. `App_Data` is never served by IIS. The modes
and the rules are in 08-Security, "Page access".

What the logs never hold:

- The error log: no form values (so no password and no mail password), and the value a user typed
  that request validation refused is written as "(value not logged)". It does hold the exception text
  and stack, the page path without the query string, and the user id.
- The page access log: no form values and no query string; it holds the user's name and login, the
  role and the page.
- The mail log: no mail that failed (only the error log has it), and not the Bcc (07-Mail, "Mail
  log").
- No log holds a password, a password hash or the SMTP password.

Both log files hold personal data all the same: the error log holds user ids, the exception texts
(which can quote values from the data) and the mail addresses that were skipped as not valid; the page
access log holds names and logins. Keep them, and clear them, like the backups: readable by authorised
people only.

Retention. Since step LR1 BMMS deletes its own old log files. One System Setting, LogRetentionDays
(the card "Log files" on System Settings; 06-Configuration-and-Settings), applies to both logs: a
whole number of days from 30 to 730, 90 by default. How it works (BMMSBAL/LogRetention.cs):

- When. Once a day for each log: after the first line written to that log that day, inside the same
  lock as the writing. A day with no line in a log deletes nothing from that log.
- What. Only the files of that log in its own folder, found by their exact name: in `Log`,
  `yyyy_MM_dd_ErrorLog.txt`; in `App_Data`, `PageAccessLog-yyyy-MM.txt`. Sub-folders, links and any
  other file are never touched. A file is deleted when its last day is older than today less the
  retention days; a monthly file's last day is the last day of its month, so the file of a month
  goes only when the whole month is past the retention.
- The value. Read from the database at the start of the site (`Application_Start`) and set again
  when an Admin saves the card. A missing row, or a value that is not a whole number from 30 to 730,
  means 90.
- When the database cannot be read at the start, nothing is deleted. The error log gets one entry
  (Class "LogRetention", Method "Load") and the clean-up pauses until the next start of the site or
  the next save of the card. An application pool recycle starts the site again (IIS recycles it by
  default about once a day), so the pause normally ends within a day.
- A failure to delete a file (for example a file open in an editor) is skipped quietly and tried
  again the next day; it never stops the writing of the log or the request.

The old file `App_Data\PageAccessLog.txt` (one file for all months, before step LR1) is left in place:
BMMS never deletes it. It holds personal data (names and logins), so remove it by hand once nothing
from before the switch-over to the monthly files is needed any more.

The log tables have no purge procedure; Reset Database clears the audit tables and the mail log
(08-Security, "Audit trail").

## Common support cases

Users are told in their manuals to tell their Admin, or the organisation's BMMS support, and that the
details are in the error log. This table is the support side of the same cases.

| Symptom (what the user reports) | Where to look | Cause and fix |
|---|---|---|
| "... was saved, but the mail could not be sent. If it happens again, tell your Admin." (any page), or every mail fails | Error log of the day: the Mail_Mgr entry | The item or decision is saved; only the mail failed. A new or reset database has the safe mail default (localhost, port 25, no login), so every mail fails until real settings are entered on SMTP Configuration. With "Use secure connection (STARTTLS)" ticked, the mail server must support TLS 1.2 (since step SX5 BMMS uses TLS 1.2 only; 07-Mail): an entry about the handshake or the secure channel points to a server that offers only TLS 1.0 or 1.1. Otherwise the entry names the cause: the settings, skipped addresses, or a recipient procedure that refused (07-Mail, "Mail failure after a save") |
| "Access denied" with "Your role does not have access to this page." | Page access log: a DENIED or DENIED-PAGE line with the user, role and page | The user's role does not use that page (PageAccess.xml). Nothing to fix unless the role is wrong; the Admin changes the role in User Master |
| "Access denied" with "Your role does not have access to this page." on every page for every user, the Dashboard included, right after a sign-in (the sign-in page itself opens; "Back to home" leads to the Dashboard, which shows "Access denied" again) | Page access log: POLICY-NOT-LOADED lines (the error in the reason column) and DENIED lines with the reason "policy not loaded ..." | The page text blames the role, but when several users with different roles get it on the Dashboard, suspect the file, not the roles: the log lines are the evidence. `<site>\XML\PageAccess.xml` is missing, unreadable, not valid XML or its root element does not say `mode="Enforce"`. Put the file of the deployed build back (03-Deployment-and-Installation, "Web application install"); the site reads it again at once, at the latest after 30 seconds, with no recycle. Until then nobody can work, and a user who must choose a new password cannot reach that page either (08-Security, "Page access") |
| "Access denied" with "Please sign in again to open this file." after a click on an attachment, an agenda text, a photo, a resume or a Send Mail attachment, or after pasting the address of such a file | Page access log: a DENIED-FILE line with the file and the reason | The browser had no valid sign-in for the file: the session had ended (10 minutes without a request, Logout, a restart of the site), the user had not yet chosen a new password, or the Admin changed the account. The user signs in again and opens the file from its page. Since step SP3b1 every file under Files needs a sign-in; an address sent by mail or kept in a bookmark opens only after a sign-in |
| The same "Please sign in again to open this file." for every file and every user, also right after a sign-in, typically after an update | Page access log: DENIED-FILE lines with the reason "no session state for the request" (the user and role columns are empty, so the log does not show that the user had signed in); they come also right after a sign-in | Not the users: the runtime Web.config lacks the `Session` module lines of step SP3b1 (`remove` and `add` of `Session` with `preCondition=""` under `system.webServer/modules`), so a request for a file has no session. Add the lines of the deployed build's Web.config and recycle the application pool (03-Deployment-and-Installation, "Upgrading an existing installation", point 5) |
| "Your access has changed. Please sign in again." or "Your account is inactive. Contact your Admin." | Page access log: a SESSION-ENDED line; the reason column | The Admin changed the user's status, role or departments, and the session check ended the session. The user signs in again; an inactive user is activated by the Admin |
| The short "Error" page ("This action could not be completed because of an error on the server ...") or the Error page with Exit | Error log: the entry at that time, with the page and the user id | Read the Description. A database error names the procedure; a missing procedure after a deploy means a database step is not installed (run BMMS-Check-InstalledSteps.sql; 03-Deployment-and-Installation) |
| A message bar "This action could not be completed ... Reload the page ..." or "The server did not answer in time ..." | Error log: an "AsyncPostBack" entry | An error or a timeout in an UpdatePanel postback; read the Description as above |
| Backup Database: "The database could not be backed up." | Error log: Class "BackupDatabase", Method "btnBackupDatabase_Click" | The backup failed; see "When the backup fails" above |
| Backup Database: "Backup is turned off: the backup folder set for BMMS is not a full folder path" or "... is inside the web site's folder", the button greyed | Error log: one line of Class "Global", Method "Application_Start" at each start of the site | The folder in use is not a full path, or is inside the site. The error-log line says whether it is the folder saved in System Settings or the Web.config appSetting `BackupFolder`. Save another folder in System Settings (card "Backup folder"), or save the box empty there; for the Web.config value, set a full folder path outside the site and recycle the application pool (see "The Backup Database page" and "The backup folder") |
| System Settings, Backup folder: "SQL Server does not see a folder ..." for a folder that exists | No log line; the message on the card | The SQL Server service account may not open the folder, or the path differs on the database server. Correct the path, or use a dedicated backup folder and give the service account Modify on that folder only, never on a profile folder, a drive root or the web site (see "The backup folder") |
| System Settings, Backup folder: "BMMS could not look for folders on this database server ..." | No log line; the message on the card | The server is older than SQL Server 2017, or Azure SQL Database. Leave the setting empty and use the Web.config appSetting `BackupFolder` (see "The backup folder") |
| Member Master: "Nothing was saved. The chosen file could not be stored on the server. ..." | Error log: Class "Member", Method "StageUpload" | The web site's account could not write to `<site>\Files\MemberPhoto` or `<site>\Files\MemberResume`; check the folder and its permissions. A `*.upload-*.tmp` file left in those folders (Method "DiscardUpload" in the error log) holds no data a row points to; delete it only when it is older than a few minutes, so that no member save is still using it (step SX2) |
| Reset Database: "Nothing was changed. The reset did not run because of an error. Try again. If it happens again, contact BMMS support." | Error log: Class "ResetDatabase", Method "btnResetDatabase_Click" | Nothing was changed (one transaction). A permission error at DBCC CHECKIDENT (error 2557; since step 70 it names Audit_Trail_Master) means the application login may not reset identity counters. This is expected (owner decision D2 of AR1; Known item GM1a gate B): do not grant db_ddladmin, db_owner or a table right to the application login. See "Reset Database" |
| The generic "BMMS - Error" page on every page right after an update | The site's `bin` folder; the error log | The build was not deployed with the update (the DLLs are not in `bin`); deploy the matching build (Known item AZ1, ux) |
| Every page shows the error page and SESSION-CHECK-ERROR lines appear | Page access log; error log | The site cannot read the database: check the connection settings and that the database is online (02-Development-Environment, "Connection settings (placeholders only)" and "After a database is restored") |
| "Not saved: this Manager is still needed.", "This is the last active Controller ..." and other refusals | The message itself | These are rules, not errors: nothing was changed. The user manuals give the step to take (04-Admin, "Common problems") |

## Reset Database

Reset Database (Admin menu) deletes the data of the database the site is connected to and
re-creates the default data. What it deletes, keeps and seeds is in 04-Database, "Reset Database and
backup"; the steps of the procedure are not repeated here.

What the page does (BMMS/Master/ResetDatabase.aspx.cs):

- Only an Admin can open the page (anyone else gets "Access denied" before the page runs, and a visitor
  who is not signed in goes to the sign-in page); the button is shown to an Admin only, and the role is
  checked again on the click.
- The page shows the name of the current database and the number of files in the upload and backup
  folders. A reset does not remove those files.
- The name of the database must be typed. The browser, the page and the procedure each compare it
  (without regard to case). A wrong name: "The name you typed is not the name of this database.
  Nothing was changed."
- The confirm dialog says what will be deleted, that the organisation settings are kept, that the
  mail settings are replaced by a safe default (localhost, port 25, no login, a sender address that
  is not real; 07-Mail, "The safe default (step 30)"), that uploaded files are not removed, and that you then sign in as admin
  with the default password and choose a new one.
- The card "What a reset does" also says (since step 61) that the other default users, one for each role, start with the default
  password and belong to the department Admin, and that each must get a new password, or be deactivated, before the site opens to
  users.
- On success the session is cleared and the login page opens. Since step SP1 every other open session ends at its next click
  (the seed users get new sign-in stamps; the other users no longer exist), and the six default users must choose a new password
  at their first sign-in.
- On an error or a timeout: "Nothing was changed. The reset did not run because of an error. Try again. If it
  happens again, contact BMMS support." The reset runs in one transaction, so nothing is half done.
- As the application login the reset always ends this way: it stops at its first DBCC CHECKIDENT (error 2557;
  since step 70 the error names Audit_Trail_Master) and changes nothing. This is not fixed (owner decision D2 of
  AR1; Database/README.md, Known items). A reset that is really wanted runs as dbo from SQL Server Management
  Studio ("First install").

Where it is used today: Database/README.md (step 29) has the real reset through the page tried on a
separate database, never on BMMS_Test or BMMS; on BMMS_Test only the rolled-back Test script runs. The
pictures of the user manuals are taken on BMMS_Demo, rebuilt with Reset Database
(10-Testing-and-Release, "Release checklist for v1.1.0", item 2).

### First install

Since step 61 (RD1) a reset leaves what a new site needs to start: the protected system account admin, one default login for each
of the other five roles (Controller, Manager, User, Management, Executive), all in the one department Admin, every role,
designation, member, decision and subject type, and the committee Board of Directors. The login names are in the procedure text
and in Database/README.md (section Step RD1); they are not written here. All six start with the application's default password.

1. Install the database and the site: the numbered steps in their run order (03-Deployment-and-Installation, "Database install:
   run order of the numbered steps") and the build ("Web application install"). The application's database user gets
   CONNECT, EXECUTE on schema dbo and, on SQL Server, db_backupoperator only, never db_datareader, db_datawriter, db_owner or
   db_ddladmin; step 70 then denies it the procedures that no page calls (03-Deployment-and-Installation, "Installing step 70
   on a test database", a client's fresh install). Step 70 refuses a database named exactly BMMS: there it waits for a later
   step, the user keeps only the rights above, and the Check script reads step 70 Missing.
2. Reset the new database once, as dbo, from SQL Server Management Studio (not from the page): as the application login the reset
   stops at its first DBCC CHECKIDENT and changes nothing (Database/README.md, Known items). In the new database:
   `EXEC dbo.spr_sys_ResetDatabase @ActingUserId = <the UserId of an active Admin>, @ConfirmDatabaseName = N'<the database name>';`
   It must end with Result 1. Afterwards admin is UserId 1.
3. Sign in as each of the six default logins, or deactivate on User Master the logins that will not be used. Since step SP1 (database
   step 63) the seeded logins must change their password: the first sign-in opens only the change-password page, and after the
   change the login signs in again with the new password (chapter 08, "The default password and the first sign-in"). Do this before
   the site opens to users, because until then each default login opens with the default password.
4. Enter the real mail settings on SMTP Configuration (until then every mail fails) and the organisation details on System Settings.
5. Before the first meeting, create the members and tag them to the Board of Directors (as the Controller or the Admin: Member Master, then
   Committee Member Tag / UnTag), and add any further departments and committees the client needs.

Before a reset on any database with data that matters, take a backup ("Backup and restore").

### The sign-in pause

Since step SP1 five wrong passwords in a row pause sign-in for that User ID for 15 minutes; during the pause even the right password
gets the failure text "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." (it
never says that the account is paused). A wrong old password on Change Password and on the first-sign-in page counts toward the same
pause. Each failed try is a row of Sign_In_Failure, with the time and the client's address (no page shows it; chapter 08, "Failed
sign-ins and the pause").

A pause ends by itself after 15 minutes, or earlier:

- By Reset Password (an Admin, Admin menu): the reset ends the pause and sets the default password; the user chooses a new password
  at the next sign-in. The Reset Password page shows "Paused after 5 failed tries, until [date and time]. Resetting the password ends
  the pause." in the user details while a pause runs.
- From SQL Server Management Studio, as a member of db_owner (the application login is not one), without changing the password:
  `EXEC dbo.spr_sys_UnlockUser @LoginName = N'<User ID>';` It writes one audit row by the protected system account when a pause was
  running.

The protected admin is paused like every account, and no Admin may reset its password. Repeated wrong tries can therefore keep it
paused (15 minutes after each fifth try); the owner accepted this. Unlock it with spr_sys_UnlockUser from SQL Server Management
Studio, as above. Before you unlock during repeated pauses, read the recent rows of Sign_In_Failure in SSMS (FailedOn, ClientAddress,
Kind) to find where the tries come from, and block that address at the firewall or web server if the tries are not the owner's.
Unlocking alone does not stop the tries.

## Support contact

BMMS support: support@bmms.co.in.

When you write, give the organisation, the screen, what was done, the message shown, and the date
and time. Never send a password, the connection file or a backup file by mail.
