# Program to Program: Audit Trail

- Title: Program to Program: Audit Trail
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX8 (database step 72: a change of the backup folder writes an audit row and a governance row; Backup Database reads the folder from System Settings first; Up and Down of the three masters write no audit row); SX7 (database step 71: Save minutes writes an audit row when the Short Text changed; the two rows of each item the agenda finalisation rejects are written by spr_AgendaFinalizeByMeetingId itself: two rows of "What is written", one new row, two rows of "What writes no row"); SX2 (code only: Audit Trail Change Type, Old Value and New Value columns and the "(hidden)" mask (R12); Backup Database: the prefix "SqlBackup-" (U8), one backup at a time and the stale-page refusal (U9), the failure texts without the error log; the stale "Files/SqlBackup under the site folder" corrected); PS1 (database step 69: spr_GetAuditTrailMasterByUserId with the acting user, Admin only, no rows when refused; spr_AddEditAuditTrailSqlBackup with the acting user, Admin only, and its result row; the backup texts when the row is not written; spr_SaveSendMail with the acting user; the change record); UI3b (Backup Database: the failure path in the diagram, the confirm and the messages, the closing paragraph); WF2g (the new section "Backup Database"; Programs involved, "The other audit tables" and Tables read and written for the backup); WF2f (Tables read and written: the reads of the two login procedures); WF2e3 (the whole file written: the four audit tables, who writes and reads each, the Audit Trail page, the governance change log pointer, the list of actions that write no audit row; closes DA-G-013); user-ud1a
- Commit: 304cf8b
- Last updated by: SX8, based on 304cf8b (the parts named under Applies to); SX7, based on 264c608 (the parts named under Applies to); SX2, based on 06dc583 (the parts named under Applies to); PS1, based on c3a45bb (the parts named under Applies to); UI3b, based on f8c38e5 (the Backup Database section); WF2g, based on 553677c (the Backup Database section and three tables); WF2f, based on 3cd5e12 (one table row split in two); WF2e3, based on dcc4cf8
- Status: Draft
- Verified against: for SX8: Database/BMMS-Fix-MasterOrder-Step72.sql (spr_SetBackupFolder, the move procedures), BMMSBAL/Sql_Backup_Mgr.cs (diff), Database/README.md section Step SX8; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_UpdateMinutes, spr_AgendaFinalizeByMeetingId), Database/README.md section Step SX7; for SX2: git diff against 06dc583 of BMMS/Report/AuditTrail.aspx(.cs), BMMS/Master/BackupDatabase.aspx(.cs), BMMS/CSS/bmms-workbench.css (.wb-cell-text); BMMSBAL/Sql_Backup_Mgr.cs (read); the distinct Audit_Type of Audit_Trail_Master on BMMS_Test (IN, UP); owner tests of 2026-12-12 (R12, U8/U9 passed); for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (spr_GetAuditTrailMasterByUserId, spr_AddEditAuditTrailSqlBackup, spr_SaveSendMail), BMMS/Report/AuditTrail.aspx.cs, BMMS/Master/BackupDatabase.aspx.cs, BMMSBAL/AuditTrail_Mgr.cs, BMMSDAL/AuditTrail_DB.cs and BMMSBAL/Common.cs (git diff against c3a45bb), Database/README.md (section Step PS1); for UI3b: git diff of BMMS/Master/BackupDatabase.aspx.cs (f8c38e5 against the working tree), Database/README.md section Step UI3b, the forced-failure proof (2026-12-04); for WF2g: BMMS/Master/BackupDatabase.aspx and .aspx.cs (read in full), BMMSBAL/Sql_Backup_Mgr.cs (read in full), BMMSDAL/AuditTrail_DB.cs (the two backup calls), BMMSBAL/Utilities.cs (GetLocalIPAddress, lines 337 to 349), BMMS/Web.config (lines 66 to 75, requestFiltering hiddenSegments, segment SqlBackup), the text of spr_AddEditAuditTrailSqlBackup and spr_GetAuditTrailSqlBackup on BMMS_Test (as read by the main session), Database/BMMS-Fix-GovernanceLog-Step56.sql (the user delete check, as quoted in the requirement), Database/README.md (Known items); for WF2f: the module texts of spr_RecordLoginByUserId and spr_AddEditAuditTrialLogin in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12, Documents/Data-Flow/03-Program-to-Program/01-Login-and-Session.md (the table of tables, line 333); for WF2e3: BMMS/Report/AuditTrail.aspx and .aspx.cs, BMMS/Master/BackupDatabase.aspx.cs (btnBackupDatabase_Click, BindSqlBackup), BMMS/Default.aspx.cs (RecordLogin call), Logout.aspx.cs and Global.asax.cs (Session_End), BMMS/PageAccessModule.cs (RequireRole, EndSession), BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, BMMSBAL/AuditTrail_Mgr.cs, Mail_Mgr.cs (SendWebEmail), Common.cs (SaveSendMail), Utilities.cs (AddEditAuditTrialLogin), UserMgr.cs (RecordLogin, WithUserDisplayName, AddUserDisplayColumn), BMMSDAL/AuditTrail_DB.cs, AgendaDB.cs, ActionItemDB.cs, MinutesDB.cs, UserDB.cs, UtilitiesDB.cs; the catalog of BMMS_Test at step 57 (catalog-20261128-3172059), searched in all 252 module texts for the four audit tables and for Action_Item_Status_History and spr_WriteGovernanceChange; read in full: spr_GetAuditTrailMasterByUserId, spr_UpdateAgendaShortText, spr_UpdateMinutes (to the due date part), spr_SetAppSetting, spr_SetDepartmentManagerRule, spr_SetOrganisationSettings, spr_RecordOrganisationLogo, spr_RerouteWaitingAgendas (the insert), the audit inserts of spr_AddEditAgenda, spr_AddEditAgendaByController and spr_UpdateAgendaByAgendaId, the audit part of spr_sys_ResetDatabase; Documents/System-Manual/04-Database.md (sections "Audit trail" and "The audit tables"), 08-Security.md ("Audit trail"), and the Data-Flow files 04 to 08 as pointers only
- To confirm: nothing open
- Change record (WF2e3): WF2e3 correction (consistency pass): the Reset Database row names the system account as Update_By instead of a number; the System-Manual links are in one form; one sentence in Scope points to the list of actions that write no audit row, which agrees with 01, 02, 03, 12 and 13. The file written. Corrected against the earlier drafts of this step's brief: the Followup Submit (spr_SaveFollowupConfirmed) writes Confirm history rows in Action_Item_Status_History, and the Action Text save writes no history row either; the comment changes of the decisions are audited, only those made on Agenda Entry are not (see "Actions that write no audit row").

## Scope

This file covers the audit tables of BMMS: which actions write Audit_Trail_Master rows (by area), the three other audit tables
(Audit_Trial_Login, Audit_Trail_SendMail, Audit_Trail_SqlBackup), who writes and who reads each, the governance change log in one
paragraph, and the one page that reads Audit_Trail_Master: Report/AuditTrail.aspx (menu Admin, Audit Trail). It ends with the actions that
write no audit row. The table names are spelled as in the database (Audit_Trial_Login with "Trial", and the key column
Audit_Trail_Maser_Id).

Audit_Trail_Master holds one row for each field that changed: Audit_Type (IN for a field of a new item, UP for a change),
Audit_Table, Key_Field, Key_Value (for example AgendaNo, or SettingCode), Field_Name, Old_Value, New_Value, Update_By, Update_On.
No procedure of the catalog updates or deletes these rows except the one DELETE of Reset Database (13-Reset-Database.md).
The actions of User Master, Reset Password, Change Password and the master lists write no row here (see "Actions that write no audit row"); the user changes go to the governance change log.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Report/AuditTrail.aspx(.cs) | Page | The filter (user, from date, to date), the list; Admin only |
| AuditTrail_Mgr, AuditTrail_DB | BAL, DAL | GetAuditTrailMasterByUserId calls spr_GetAuditTrailMasterByUserId; the same classes call the backup log procedures |
| UserMgr (GetUserList, WithUserDisplayName, AddUserDisplayColumn) | BAL | The user list of the filter, and the text of "Update By" |
| spr_GetAuditTrailMasterByUserId | Procedure | Reads Audit_Trail_Master for one user or for all users in a date range; since step 69 only for an active Admin as acting user |
| The writers of Audit_Trail_Master | Procedures | See "Which actions write Audit_Trail_Master" |
| spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin | Procedures | Write Audit_Trial_Login |
| spr_SaveSendMail | Procedure | Writes Audit_Trail_SendMail (called by Common.SaveSendMail from Mail_Mgr.SendWebEmail with the session user as acting user, step 69) |
| Master/BackupDatabase.aspx(.cs) | Page | The Backup Database button and the list of earlier backups; Admin only |
| Sql_Backup_Mgr | BAL | BackupDatabase: the T-SQL BACKUP DATABASE of the connected database into the .bak file |
| spr_AddEditAuditTrailSqlBackup | Procedure | Writes one Audit_Trail_SqlBackup row (called through AuditTrail_Mgr and AuditTrail_DB); since step 69 only for an active Admin as acting user, with a result row |
| spr_GetAuditTrailSqlBackup | Procedure | Reads Audit_Trail_SqlBackup with Users, newest first; writes nothing |
| spr_WriteGovernanceChange, spr_WriteGovernanceUserChanges | Procedures | Write Governance_Change_Log (15-Governance-Matrix.md) |

## Main flow

The Audit Trail page.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as AuditTrail.aspx.cs
    participant U as UserMgr
    participant M as AuditTrail_Mgr and AuditTrail_DB
    participant S as spr_GetAuditTrailMasterByUserId
    participant T as Audit_Trail_Master, Users

    A->>P: opens Audit Trail
    P->>P: RequireRole admin (role read from the database)
    P->>U: the user list
    U-->>P: every user as "Name (login)", " (inactive)" added, after "- All -"
    P->>M: user id (0 for All), from date, to date
    M->>S: user id, from date, to date
    S->>T: the rows of the user, or of all users, in the range
    S-->>M: the rows, newest first
    M-->>P: the rows
    P->>U: add the Update By text to each row
    P-->>A: the list (Audit Table, Key Field, Key Value, Field Name, Update By, Update On)
    A->>P: Submit (another user or range), or a header click (sort)
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | AuditTrail.aspx | The user, the from date, the to date | Both dates start as today; the dates are picked with the calendar |
| AuditTrail.aspx | UserMgr | The user list | Every user is offered, the inactive ones and the protected system account included, sorted by name then login |
| AuditTrail.aspx | AuditTrail_Mgr | User id (0 means All), from date, to date, the session user (step 69) | Called on the first load and on Submit; a header sort sorts the rows kept in ViewState and does not read them again |
| AuditTrail_DB | spr_GetAuditTrailMasterByUserId | The same four values | One call. Since step 69 no rows unless the acting user is an active Admin (the grid is then empty) |
| spr_GetAuditTrailMasterByUserId | AuditTrail.aspx | Audit_Trail_Maser_Id, Audit_Type, Audit_Table, Key_Field, Key_Value, Field_Name, Old_Value, New_Value, Update_By, Update_On, the login name of Update_By | Newest first. For one user: Update_On from the from date to the day after the to date. For All: the same range |
| AuditTrail.aspx | Admin | The grid | Shows Audit Table, Key Field, Key Value, Field Name, Change Type, Old Value, New Value, Update By ("Name (login)", " (inactive)" added, "(unknown user)" for a user that no longer exists) and Update On. Since step SX2 (R12): Change Type (sortable on Audit_Type) is "Added" for IN and "Changed" for UP (`AuditTypeText`; any other code is shown as it is, HTML-encoded; IN and UP are the only codes on BMMS_Test); Old Value and New Value are shown in full, HTML-encoded, in a `.wb-cell-text` block that wraps (pre-wrap, overflow-wrap break-word, at least 14em wide), not sortable. A row whose Field_Name contains password, pwd, hash, token or secret (any case) shows "(hidden)" for both values: `MaskSecretValues` replaces them in the table before it is kept in ViewState, so the values never leave the server, and `AuditValueText` masks again when the grid is drawn. Before SX2 the grid had no column for the three values |

### Who can see it

Admin only. PageAccess.xml lists Report/AuditTrail.aspx for the role admin; the menu shows Audit Trail in the Admin menu, which only the
Admin sees; the page calls RequireRole("admin") first in Page_Load (the role is read from the database, so it holds also for a
session opened before a role change). The procedure takes no acting user and makes no role check.

### Which actions write Audit_Trail_Master

| Area | Action | Procedure | Rows |
|---|---|---|---|
| Agenda Entry | A new item | spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController | Audit_Table Agenda, Key_Field AgendaNo, Audit_Type IN: one row for each of SubjectTypeName, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath |
| Agenda Entry | An edit | The same three | Audit_Type UP: one row for each of SubjectTypeName, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution that changed |
| Approval | A Manager's approval or rejection | spr_UpdateAgendaByAgendaId | Two UP rows: MgrComments and MgrApprovedStatus |
| Approval | A Controller's approval or rejection on the Dashboard | spr_UpdateAgendaByAgendaId | Two UP rows: ControllerApprovedStatus and ControllerComments |
| Agenda Finalisation | Each item the finalisation rejects (since step 71 inside the finalize; before it by spr_UpdateAgendaByAgendaId, called for each item by the page) | spr_AgendaFinalizeByMeetingId | The same two UP rows (Audit_Table Agenda, Key_Field AgendaNo): ControllerApprovedStatus and ControllerComments, Update_By the acting Controller. Written only when the finalize succeeds |
| Minutes | The Short Text edited in the panel of the minutes page, when it changed | spr_UpdateAgendaShortText | One UP row, ShortText |
| Minutes | Save minutes: a change of the stored due date | spr_UpdateMinutes | One UP row, Audit_Table Minutes, Key_Field AgendaNo, Field_Name DueDate, the old and new date as dd-Mon-yyyy (empty for none) |
| Minutes | Save minutes: a change of the Short Text (since step 71) | spr_UpdateMinutes | One UP row, Audit_Table Agenda, Key_Field AgendaNo, Field_Name ShortText, the old and new text, Update_By the acting user: the row the Short Text panel writes |
| Routing | The one-time move of items waiting at AC to AMA | spr_RerouteWaitingAgendas (not called from the code; run by BMMS-Fix-AgendaRouting-Step20.sql) | One UP row for each item moved, Field_Name AgendaStatusCode, Update_By the system account |
| System Settings | A change of the Agenda option (AgendaControllerBypass) | spr_SetAppSetting | One UP row, Audit_Table App_Setting, Key_Field SettingCode, Field_Name SettingValue; none when the value is the same |
| System Settings | A change of "Department without an active Manager" | spr_SetDepartmentManagerRule | The same kind of row |
| System Settings | A change of the backup folder (since step 72; the card "Backup folder" or BMMS-Set-BackupFolder.sql) | spr_SetBackupFolder | One UP row, Audit_Table App_Setting, Key_Value BackupFolder, Field_Name SettingValue, the old and new folder; none when the value is the same; Check folder writes none |
| System Settings | Organisation details | spr_SetOrganisationSettings | One row for each of the 12 values that changed, in one transaction with the save |
| System Settings | Organisation logo upload or removal | spr_RecordOrganisationLogo | One UP row, Key_Value OrganisationLogo, Field_Name LogoFile, New_Value "Uploaded: [file detail]" or "Removed" |
| Reset Database | A reset | spr_sys_ResetDatabase | First the table is emptied, then one row is written: Audit_Table Database, Field_Name Reset, New_Value "Reset by [login]", Update_By the system account (13-Reset-Database.md) |

The System Settings rows and the logo row are in 12-System-Settings.md. The agenda writers are in 04-Agenda-Entry-and-Routing.md,
05-Approval.md and 06-Finalisation-and-Mail.md; the minutes writers in 08-Minutes.md.

### The other audit tables

| Table | Written by | Read by | Notes |
|---|---|---|---|
| Audit_Trial_Login | spr_RecordLoginByUserId (Default.aspx.cs, a successful sign-in: every earlier row of the user is set to closed, then one open row is inserted); spr_AddEditAuditTrialLogin (Logout.aspx.cs and Global.asax.cs Session_End: closes the user's open rows and sets the logout time) | No page. spr_DeleteUserByUserId looks for rows of the user | A session the page access module ends (PageAccessModule EndSession) is closed by Session_End like a normal sign-out. Sign-in and session are in 01-Login-and-Session.md |
| Audit_Trail_SendMail | spr_SaveSendMail, called by Common.SaveSendMail from Mail_Mgr.SendWebEmail after the mail was handed to the mail server (To, subject, body, attachment path, time, the signed-in user as sender) | No page. spr_DeleteUserByUserId looks for rows of the user | 14-Mail-Sending.md |
| Audit_Trail_SqlBackup | spr_AddEditAuditTrailSqlBackup, called by BackupDatabase.aspx.cs after the backup returned (file name, user, server URL, IP address; the time is set by the procedure) | BackupDatabase.aspx.cs (BindSqlBackup, spr_GetAuditTrailSqlBackup) and spr_DeleteUserByUserId | The Backup Database page is Admin only. The row is written only after the backup returned. The IP address is the web server's own address (the last address of the web server's own host name), not the browser's. See "Backup Database" below |

The Audit Trail page reads Audit_Trail_Master only. None of the four tables has a purge procedure; Reset Database empties all four
(Audit_Trail_Master gets its one row after the reset).

### The governance change log

Step 56 (GM1a) added the table Governance_Change_Log. The procedures that change users (spr_AddEditUser, spr_SetUserStatusByUserId,
spr_DeleteUserByUserId), the status of a department (spr_AddEditDepartment) and a setting (spr_SetAppSetting,
spr_SetDepartmentManagerRule; since step 72 spr_SetBackupFolder, whose Source names the page or, for BMMS-Set-BackupFolder.sql,
the login that ran it) write one row of the kind of change (role, home department, Manager departments, Reporting Person,
activated, deactivated, deleted, setting changed) in the same transaction, only when something changed. The log is read on the
Governance Matrix page by the Admin and the Controller, not on the Audit Trail page. The change types, the writing rule and the
reading are in 15-Governance-Matrix.md; the System Settings rows (type ST) are in 12-System-Settings.md.

## Backup Database

The page Master/BackupDatabase.aspx (menu Admin) writes a backup of the connected database and one Audit_Trail_SqlBackup row. SQL Server
writes the file on the database server, into its own default backup folder or the backup folder set for BMMS (Sql_Backup_Mgr,
since step SP2: the Web.config setting BackupFolder; since step 72 the folder saved on System Settings comes first, read on every
backup; never under the site folder), as "SqlBackup-" followed by the date and time
(yyyy-MM-dd-HH-mm-ss) and ".bak" (since step SX2, U8; before it "SqlBakup-", which older files and rows keep).

Since step SX2 (U9) one backup runs at a time. The click takes a lock held by the web application (`Monitor.TryEnter` on a
static object, released in `finally`): while another backup runs the press is refused with "A backup is already running.
Nothing new was started. Wait until it has finished; its file then shows in the list below." The page also remembers, in
ViewState, the count of backups made by the application when it was shown; when a backup was made since, the press is
refused with "A backup was made after this page was opened (the file [name]). Nothing new was started. If you still need
another backup, press Backup Database again." and the list is read again. A refused press writes no file and no audit row.
In the browser the button is greyed and reads "Backing up..." after OK to the question (`UseSubmitBehavior="false"`); the
server renders it enabled again with its own text. The lock and the count live in the memory of one application: they do
not cover a web farm or web garden, nor a backup running while the application pool recycles.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as BackupDatabase.aspx.cs
    participant B as Sql_Backup_Mgr
    participant Q as SQL Server
    participant F as the .bak file
    participant W as spr_AddEditAuditTrailSqlBackup
    participant R as spr_GetAuditTrailSqlBackup

    A->>P: Backup Database, and OK to the question
    P->>P: RequireRole admin (role read from the database)
    alt another backup runs, or a backup was made since the page was shown
        P-->>A: the refusal text, no file and no row
    end
    P->>B: the name of the new .bak file
    B->>Q: BACKUP DATABASE of the connected database, TO DISK the path, WITH INIT and CHECKSUM
    Q->>F: SQL Server writes the file
    alt the backup fails
        Q-->>B: SQL Server error (for example 3201, access denied)
        B-->>P: exception
        P->>P: one error-log entry, BackupDatabase / btnBackupDatabase_Click
        P-->>A: the same page: The database could not be backed up (no row written)
    else the backup returns
        Q-->>B: done (timeout 600 seconds)
    end
    P->>W: file name, IP address, server URL, the session user
    W-->>P: Result 1 and one row inserted, or Result 0 (Reason 8 or 38) and no row
    P->>R: the list is read again
    R-->>P: the rows, newest first, with the user
    P-->>A: The database was backed up to the file (name), and the list (Backup File Name, Backup By, Backup Date Time, User IP Address). A refused or failed audit row - the file is written, the page says it was not recorded
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | BackupDatabase.aspx | The button "Backup Database" | The browser asks "Do you want to back up the database now? This can take a few minutes." first. The page is Admin only: RequireRole admin in Page_Load and again first in the click, outside the try (a refused user gets "Access denied", not the failure message) |
| BackupDatabase.aspx.cs | Sql_Backup_Mgr | The name of the new file | File name "SqlBackup-" + yyyy-MM-dd-HH-mm-ss + ".bak" (step SX2; was "SqlBakup-"); Sql_Backup_Mgr joins it with the BackupFolder setting, or passes the name alone so that SQL Server uses its default backup folder |
| Sql_Backup_Mgr | SQL Server | BACKUP DATABASE [the connected database] TO DISK = path WITH INIT, CHECKSUM, NAME = N'BMMS Archive' | Plain T-SQL, not a procedure; no folder is created or read on the web server; timeout 600 seconds. SQL Server's service account writes the .bak file, so the folder must be writable by that account |
| BackupDatabase.aspx.cs | AuditTrail_Mgr and AuditTrail_DB | File name, User_IP_Address, Server_Url, the session user as acting user (step 69; the row's User_Id is the acting user) | The IP address is Utilities.GetClientAddress: the browser's address as the web server saw it (REMOTE_ADDR, since step SP1). The server URL is the page's absolute address |
| AuditTrail_DB | spr_AddEditAuditTrailSqlBackup | The four values | Checks the acting user (an active Admin, step 69), then inserts one Audit_Trail_SqlBackup row (Backup_File_Name, User_Id = the acting user, Backup_Date_Time = the time of the insert, User_IP_Address, Server_Url) and returns Result, Reason, ReasonDetail; refused: no row |
| BackupDatabase.aspx.cs | spr_GetAuditTrailSqlBackup | none | Reads Audit_Trail_SqlBackup with Users (UserName, LoginName), newest first; writes nothing. UserMgr.AddUserDisplayColumn makes the "Backup By" text. Done on the first load too; a header click sorts the rows kept in ViewState |

When the backup fails (since step UI3b): only the call to Sql_Backup_Mgr is in the try. The catch (ThreadAbortException is passed on) writes one error-log entry with Utilities.LogUnhandledError (Class "BackupDatabase", Method "btnBackupDatabase_Click"), shows "The database could not be backed up. Try again; if it happens again, tell BMMS support." (since step SX2; before it "... The error is in the error log. Try again; if it fails again, ask your BMMS support to check the backup folder of the database server.") on the same page and returns, so no audit row is written and the list is not read again. On success the page shows "The database was backed up to the file [name].". Since step 69 (PS1) the audit call has its own try: a refusal (Reason 8 or 38) shows "The backup file [name] was written, but it was not recorded because your session or role changed. Sign in again."; a database error writes one error-log entry and shows "The backup file [name] was written, but it could not be recorded in the list; the file stays in the backup folder. Try again later; if it happens again, tell BMMS support." (since step SX2; before it "... was not recorded; the details are in the error log."). The list read is outside the try: if it fails, the error still goes to Application_Error (Known item). Since step SP2 the backups lie in the backup folder of the database server, not under the site folder.

## Refusal paths

| Case | Where | What happens |
|---|---|---|
| A role other than Admin opens the page | PageAccessModule (PageAccess.xml), RequireRole in Page_Load | The "Access denied" page (HTTP 403); nothing is read |
| A date the page cannot read | AuditTrail.aspx.cs LoadAuditTrail | The error page (Utilities.GoToErrPage); the procedure is not called |
| A row whose Update_By has no user in the user list | AuditTrail.aspx.cs (AddUserDisplayColumn) | The row is shown with "(unknown user)" in Update By |
| The read fails | AuditTrail.aspx.cs | The error page |
| The acting user is not an active Admin (since step 69, for example deactivated during the session) | spr_GetAuditTrailMasterByUserId | No rows: the grid is empty, the same as a period without changes |

The procedure has no Reason: it returns rows only (none for a refused acting user, step 69).

## Where each rule lives

| Rule | C# | Procedure |
|---|---|---|
| Admin only | RequireRole admin in Page_Load; PageAccess.xml; the menu | none |
| The date range includes the whole to date | none | spr_GetAuditTrailMasterByUserId (the to date plus one day) |
| One user or all users (0) | AuditTrail.aspx.cs (the "- All -" value 0) | spr_GetAuditTrailMasterByUserId |
| The Update By text and the inactive mark | UserMgr.WithUserDisplayName, AddUserDisplayColumn | none (the procedure returns the login name only) |
| The rows are written in the transaction of the change | none | Each writer in the table above; a procedure that refuses writes none |
| No purge | none | none; spr_sys_ResetDatabase is the only DELETE |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_GetAuditTrailMasterByUserId | Audit_Trail_Master, Users (the login name; the acting user and role, step 69) | none |
| The writers of Audit_Trail_Master (table above) | the table each reads for its own work | Audit_Trail_Master |
| spr_GetAppSetting, spr_GetOrganisationSettings | Audit_Trail_Master (the last change of a setting: the newest App_Setting row of the key) | none |
| spr_RecordLoginByUserId | Users (the login name); it does not read Audit_Trial_Login | Audit_Trial_Login |
| spr_AddEditAuditTrialLogin | none | Audit_Trial_Login |
| spr_SaveSendMail | Users and Roles (the acting user, step 69) | Audit_Trail_SendMail |
| Sql_Backup_Mgr.BackupDatabase (T-SQL BACKUP DATABASE, not a procedure) | the whole connected database; the setting BackupFolder (spr_GetAppSetting, since step 72) | the .bak file in the backup folder on the database server (since step SP2; before it Files/SqlBackup under the site folder); no BMMS table |
| spr_AddEditAuditTrailSqlBackup | Users and Roles (the acting user, step 69) | Audit_Trail_SqlBackup (one row) |
| spr_GetAuditTrailSqlBackup | Audit_Trail_SqlBackup, Users | none |
| spr_DeleteUserByUserId | all four audit tables (a user with a row cannot be deleted) | none |
| spr_sys_ResetDatabase | none | empties the four tables; writes its own row |

### Actions that write no audit row

Each item was checked against the text of the procedure in the catalog (step 57) and against the C# call; the search of all 252
module texts finds an insert into Audit_Trail_Master only in the writers listed above.

| Action | Procedure | What it writes instead, if anything |
|---|---|---|
| The agenda Delete | spr_DeleteAgendaByAgendaId | nothing |
| The agenda finalisation (the finalisation itself) | spr_AgendaFinalizeByMeetingId | nothing for the closing of the agenda and the Minutes rows; since step 71 it writes the two rows of each item it rejects (see above) |
| The minutes finalisation and the minutes confirmation | spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId | nothing (the meeting status changes) |
| The Followup Submit (Confirm) | spr_SaveFollowupConfirmed | One Confirm row for each item in Action_Item_Status_History (who, when) |
| The Followup Reopen | spr_ReopenFollowup | One Reopen row in Action_Item_Status_History (who, when, the reason) |
| The Followup Action Text save | spr_SaveFollowupActionText | nothing |
| The decision and the action item written by Save minutes (Code All) | spr_UpdateMinutes | nothing for the decision and the action item; a due date change and, since step 71, a Short Text change write a row each (before step 71 the Short Text of Save minutes wrote none; the Short Text panel, spr_UpdateAgendaShortText, always did) |
| A change of the Manager or Controller comment on Agenda Entry | spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController | nothing; the comments written with a decision are audited (see above) |
| A change of the Subject No | spr_UpdateSubjectNoByAgendaId | nothing |
| The master list saves and deletes (Department, Designation, Member Type, Subject Type, Decision Type, Member, Committee, Committee Member) | the procedures of 03-Masters.md | nothing; a department's change between active and inactive is in Governance_Change_Log |
| Up and Down on Department Master, Subject Type and Member Type (since step 72) | spr_MoveDepartment, spr_MoveSubjectType, spr_MoveMemberType | nothing (the order is not audited, as an Edit of these masters is not) |
| Meeting, Meeting - Member and Attendance saves and deletes | spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, the member and attendance procedures | nothing |
| The user saves (add, edit, Activate, Deactivate, delete) | spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId | Governance_Change_Log rows (15-Governance-Matrix.md) |
| The password change and the password reset | spr_ResetPasswordByUserId | nothing |

A Backup Database writes Audit_Trail_SqlBackup, not Audit_Trail_Master. The sign-in and sign-out write Audit_Trial_Login.

## Change record (PS1)

- The acting user (step 69) in the Programs rows, the Audit Trail call rows, the refusal row of the Audit Trail, the Backup
  Database diagram and table rows, the closing paragraph with the two not-recorded texts, and the Tables rows of the three
  procedures.

## Change record (UI3b)

- Backup Database: the sequence diagram has the failure path (alt block) and the success message; the first table row has the new confirm text and the role check outside the try; the closing paragraph describes the caught failure, the error-log entry, the on-page messages and the audit row that is still not written.

## Change record (WF2g)

- Backup Database: the new section "Backup Database" (sequence diagram and From/To/Data table); Programs involved: BackupDatabase.aspx(.cs) and Sql_Backup_Mgr added, the procedure row split into the writer and the reader; "The other audit tables": the row is written only after the backup returned, the IP address is the web server's own, the time is set by the procedure; Tables read and written: the combined row is split in three (the T-SQL backup, the writer, the reader), as the login row was in WF2f. The closing sentence of "Backup Database" adds that the folder is a hidden segment in Web.config (step 26).

## Change record (WF2f)

- Tables read and written: the row of spr_RecordLoginByUserId and spr_AddEditAuditTrialLogin is split. Audit_Trial_Login is written only: spr_RecordLoginByUserId reads Users (the login name), spr_AddEditAuditTrialLogin reads nothing. This now agrees with 01-Login-and-Session.

## Drawn from

BMMS/Report/AuditTrail.aspx and .aspx.cs (Page_Load, BindUsers, LoadAuditTrail, the grid columns), BMMSBAL/AuditTrail_Mgr.cs,
BMMSDAL/AuditTrail_DB.cs, BMMS/PageAccessModule.cs, BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx,
BMMS/Master/BackupDatabase.aspx(.cs), BMMSBAL/Sql_Backup_Mgr.cs, BMMSBAL/Utilities.cs (GetLocalIPAddress), BMMS/Default.aspx.cs, Logout.aspx.cs, Global.asax.cs, BMMSBAL/Mail_Mgr.cs and Common.cs,
BMMSDAL/ActionItemDB.cs and AgendaDB.cs (the procedure names), the catalog texts of the procedures named in the tables,
`System-Manual/04-Database.md, sections "Audit trail" and "The audit tables"`, `System-Manual/08-Security.md, section "Audit trail"`. The earlier Data-Flow
files 04 to 08 were used as pointers only.
