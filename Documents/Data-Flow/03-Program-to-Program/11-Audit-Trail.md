# Program to Program: Audit Trail

- Title: Program to Program: Audit Trail
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: WF2f (Tables read and written: the reads of the two login procedures); WF2e3 (the whole file written: the four audit tables, who writes and reads each, the Audit Trail page, the governance change log pointer, the list of actions that write no audit row; closes DA-G-013); user-ud1a
- Commit: 3cd5e12
- Last updated by: WF2f, based on 3cd5e12 (one table row split in two); WF2e3, based on dcc4cf8
- Status: Draft
- Verified against: for WF2f: the module texts of spr_RecordLoginByUserId and spr_AddEditAuditTrialLogin in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12, Documents/Data-Flow/03-Program-to-Program/01-Login-and-Session.md (the table of tables, line 333); for WF2e3: BMMS/Report/AuditTrail.aspx and .aspx.cs, BMMS/Master/BackupDatabase.aspx.cs (btnBackupDatabase_Click, BindSqlBackup), BMMS/Default.aspx.cs (RecordLogin call), Logout.aspx.cs and Global.asax.cs (Session_End), BMMS/PageAccessModule.cs (RequireRole, EndSession), BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, BMMSBAL/AuditTrail_Mgr.cs, Mail_Mgr.cs (SendWebEmail), Common.cs (SaveSendMail), Utilities.cs (AddEditAuditTrialLogin), UserMgr.cs (RecordLogin, WithUserDisplayName, AddUserDisplayColumn), BMMSDAL/AuditTrail_DB.cs, AgendaDB.cs, ActionItemDB.cs, MinutesDB.cs, UserDB.cs, UtilitiesDB.cs; the catalog of BMMS_Test at step 57 (catalog-20261128-3172059), searched in all 252 module texts for the four audit tables and for Action_Item_Status_History and spr_WriteGovernanceChange; read in full: spr_GetAuditTrailMasterByUserId, spr_UpdateAgendaShortText, spr_UpdateMinutes (to the due date part), spr_SetAppSetting, spr_SetDepartmentManagerRule, spr_SetOrganisationSettings, spr_RecordOrganisationLogo, spr_RerouteWaitingAgendas (the insert), the audit inserts of spr_AddEditAgenda, spr_AddEditAgendaByController and spr_UpdateAgendaByAgendaId, the audit part of spr_sys_ResetDatabase; Documents/System-Manual/04-Database.md (sections "Audit trail" and "The audit tables"), 08-Security.md ("Audit trail"), and the Data-Flow files 04 to 08 as pointers only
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
| spr_GetAuditTrailMasterByUserId | Procedure | Reads Audit_Trail_Master for one user or for all users in a date range |
| The writers of Audit_Trail_Master | Procedures | See "Which actions write Audit_Trail_Master" |
| spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin | Procedures | Write Audit_Trial_Login |
| spr_SaveSendMail | Procedure | Writes Audit_Trail_SendMail (called by Common.SaveSendMail from Mail_Mgr.SendWebEmail) |
| spr_AddEditAuditTrailSqlBackup, spr_GetAuditTrailSqlBackup | Procedures | Write and read Audit_Trail_SqlBackup (Backup Database page) |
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
| AuditTrail.aspx | AuditTrail_Mgr | User id (0 means All), from date, to date | Called on the first load and on Submit; a header sort sorts the rows kept in ViewState and does not read them again |
| AuditTrail_DB | spr_GetAuditTrailMasterByUserId | The same three values | One call |
| spr_GetAuditTrailMasterByUserId | AuditTrail.aspx | Audit_Trail_Maser_Id, Audit_Type, Audit_Table, Key_Field, Key_Value, Field_Name, Old_Value, New_Value, Update_By, Update_On, the login name of Update_By | Newest first. For one user: Update_On from the from date to the day after the to date. For All: the same range |
| AuditTrail.aspx | Admin | The grid | Shows Audit Table, Key Field, Key Value, Field Name, Update By ("Name (login)", " (inactive)" added, "(unknown user)" for a user that no longer exists) and Update On. The old value, the new value and the audit type are returned by the procedure; the grid has no column for them |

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
| Approval | A Controller's approval or rejection (also each item the agenda finalisation rejects) | spr_UpdateAgendaByAgendaId | Two UP rows: ControllerApprovedStatus and ControllerComments |
| Minutes | The Short Text edited in the panel of the minutes page, when it changed | spr_UpdateAgendaShortText | One UP row, ShortText |
| Minutes | Save minutes: a change of the stored due date | spr_UpdateMinutes | One UP row, Audit_Table Minutes, Key_Field AgendaNo, Field_Name DueDate, the old and new date as dd-Mon-yyyy (empty for none) |
| Routing | The one-time move of items waiting at AC to AMA | spr_RerouteWaitingAgendas (not called from the code; run by BMMS-Fix-AgendaRouting-Step20.sql) | One UP row for each item moved, Field_Name AgendaStatusCode, Update_By the system account |
| System Settings | A change of the Agenda option (AgendaControllerBypass) | spr_SetAppSetting | One UP row, Audit_Table App_Setting, Key_Field SettingCode, Field_Name SettingValue; none when the value is the same |
| System Settings | A change of "Department without an active Manager" | spr_SetDepartmentManagerRule | The same kind of row |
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
| Audit_Trail_SqlBackup | spr_AddEditAuditTrailSqlBackup, called by BackupDatabase.aspx.cs after the backup file is written (file name, user, time, IP address, server URL) | BackupDatabase.aspx.cs (BindSqlBackup, spr_GetAuditTrailSqlBackup) and spr_DeleteUserByUserId | The Backup Database page is Admin only |

The Audit Trail page reads Audit_Trail_Master only. None of the four tables has a purge procedure; Reset Database empties all four
(Audit_Trail_Master gets its one row after the reset).

### The governance change log

Step 56 (GM1a) added the table Governance_Change_Log. The procedures that change users (spr_AddEditUser, spr_SetUserStatusByUserId,
spr_DeleteUserByUserId), the status of a department (spr_AddEditDepartment) and a setting (spr_SetAppSetting,
spr_SetDepartmentManagerRule) write one row of the kind of change (role, home department, Manager departments, Reporting Person,
activated, deactivated, deleted, setting changed) in the same transaction, only when something changed. The log is read on the
Governance Matrix page by the Admin and the Controller, not on the Audit Trail page. The change types, the writing rule and the
reading are in 15-Governance-Matrix.md; the System Settings rows (type ST) are in 12-System-Settings.md.

## Refusal paths

| Case | Where | What happens |
|---|---|---|
| A role other than Admin opens the page | PageAccessModule (PageAccess.xml), RequireRole in Page_Load | The "Access denied" page (HTTP 403); nothing is read |
| A date the page cannot read | AuditTrail.aspx.cs LoadAuditTrail | The error page (Utilities.GoToErrPage); the procedure is not called |
| A row whose Update_By has no user in the user list | AuditTrail.aspx.cs (AddUserDisplayColumn) | The row is shown with "(unknown user)" in Update By |
| The read fails | AuditTrail.aspx.cs | The error page |

The procedure has no Reason: it returns rows only.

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
| spr_GetAuditTrailMasterByUserId | Audit_Trail_Master, Users (the login name) | none |
| The writers of Audit_Trail_Master (table above) | the table each reads for its own work | Audit_Trail_Master |
| spr_GetAppSetting, spr_GetOrganisationSettings | Audit_Trail_Master (the last change of a setting: the newest App_Setting row of the key) | none |
| spr_RecordLoginByUserId | Users (the login name); it does not read Audit_Trial_Login | Audit_Trial_Login |
| spr_AddEditAuditTrialLogin | none | Audit_Trial_Login |
| spr_SaveSendMail | none | Audit_Trail_SendMail |
| spr_AddEditAuditTrailSqlBackup, spr_GetAuditTrailSqlBackup | Audit_Trail_SqlBackup, Users | Audit_Trail_SqlBackup |
| spr_DeleteUserByUserId | all four audit tables (a user with a row cannot be deleted) | none |
| spr_sys_ResetDatabase | none | empties the four tables; writes its own row |

### Actions that write no audit row

Each item was checked against the text of the procedure in the catalog (step 57) and against the C# call; the search of all 252
module texts finds an insert into Audit_Trail_Master only in the writers listed above.

| Action | Procedure | What it writes instead, if anything |
|---|---|---|
| The agenda Delete | spr_DeleteAgendaByAgendaId | nothing |
| The agenda finalisation (the finalisation itself) | spr_AgendaFinalizeByMeetingId | The items it rejects are each rejected by spr_UpdateAgendaByAgendaId, which writes two rows (see above) |
| The minutes finalisation and the minutes confirmation | spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId | nothing (the meeting status changes) |
| The Followup Submit (Confirm) | spr_SaveFollowupConfirmed | One Confirm row for each item in Action_Item_Status_History (who, when) |
| The Followup Reopen | spr_ReopenFollowup | One Reopen row in Action_Item_Status_History (who, when, the reason) |
| The Followup Action Text save | spr_SaveFollowupActionText | nothing |
| The Short Text written by Save minutes (Code All) | spr_UpdateMinutes | nothing for the Short Text, the decision and the action item; only a due date change writes a row. The Short Text panel (spr_UpdateAgendaShortText) does write a row |
| A change of the Manager or Controller comment on Agenda Entry | spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController | nothing; the comments written with a decision are audited (see above) |
| A change of the Subject No | spr_UpdateSubjectNoByAgendaId | nothing |
| The master list saves and deletes (Department, Designation, Member Type, Subject Type, Decision Type, Member, Committee, Committee Member) | the procedures of 03-Masters.md | nothing; a department's change between active and inactive is in Governance_Change_Log |
| Meeting, Meeting - Member and Attendance saves and deletes | spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, the member and attendance procedures | nothing |
| The user saves (add, edit, Activate, Deactivate, delete) | spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId | Governance_Change_Log rows (15-Governance-Matrix.md) |
| The password change and the password reset | spr_ResetPasswordByUserId | nothing |

A Backup Database writes Audit_Trail_SqlBackup, not Audit_Trail_Master. The sign-in and sign-out write Audit_Trial_Login.

## Change record (WF2f)

- Tables read and written: the row of spr_RecordLoginByUserId and spr_AddEditAuditTrialLogin is split. Audit_Trial_Login is written only: spr_RecordLoginByUserId reads Users (the login name), spr_AddEditAuditTrialLogin reads nothing. This now agrees with 01-Login-and-Session.

## Drawn from

BMMS/Report/AuditTrail.aspx and .aspx.cs (Page_Load, BindUsers, LoadAuditTrail, the grid columns), BMMSBAL/AuditTrail_Mgr.cs,
BMMSDAL/AuditTrail_DB.cs, BMMS/PageAccessModule.cs, BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx,
BMMS/Master/BackupDatabase.aspx.cs, BMMS/Default.aspx.cs, Logout.aspx.cs, Global.asax.cs, BMMSBAL/Mail_Mgr.cs and Common.cs,
BMMSDAL/ActionItemDB.cs and AgendaDB.cs (the procedure names), the catalog texts of the procedures named in the tables,
`System-Manual/04-Database.md, sections "Audit trail" and "The audit tables"`, `System-Manual/08-Security.md, section "Audit trail"`. The earlier Data-Flow
files 04 to 08 were used as pointers only.
