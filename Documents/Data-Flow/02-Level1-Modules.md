# Data-Flow Level 1 Modules

- Title: Data-Flow Level 1 Modules
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: LR1 (the matrix: the new row of spr_SetLogRetentionDays (step 60) in Settings); WF2g (two notes under the two matrix tables that list spr_UpdateAlertByMeetingId); WF2f (the matrix: the new rows of spr_GetConfirmedFollowupMinutes (step 58) and spr_GetManagerItemCreationMailId (step 59), the User_Role read of spr_AddEditAgendaByController in its Through column, the User_Role line of the summary by table); WF2e4 (the whole file: the modules diagrams, Flows, the process-by-table matrix of all modules, the summary by table); UD1c (step 54: the User_Department cell of the Manager's Agenda Entry row, now in the Agenda tables); UD1b (step 53: the rows of the matrix that the step changed, kept and re-checked); user-ud1a
- Commit: 32a068b
- Last updated by: LR1, based on 32a068b (one matrix row); WF2g, based on 553677c (two notes); WF2f, based on 3cd5e12 (the three matrix changes named in Applies to); WF2e4, based on fc7320a
- Status: Draft
- Verified against: for LR1: Database/BMMS-Fix-LogRetention-Step60.sql (the text of spr_SetLogRetentionDays: Users and Roles read for the acting user, App_Setting read and written, Audit_Trail_Master written); for WF2g: Database/README.md (Known item: spr_UpdateAlertByMeetingId is created by no script), BMMS/Master/MinutesUpdate.aspx.cs (the only caller); for WF2f: the module texts of spr_GetConfirmedFollowupMinutes, spr_GetManagerItemCreationMailId and spr_AddEditAgendaByController in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12 (step 59); the rest as before: the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: the text of every procedure and function named in the matrix, the INSERT, UPDATE and DELETE statements of all 252 modules, the FROM and JOIN lines of the tables Alert_Type, Agenda_Status, State_Master, SysCodeSetting, Audit_Trail_SendMail, Audit_Trail_SqlBackup, Audit_Trial_Login, Governance_Change_Log, Decision_Type, Subject_Type, Designation, Action_Item_Status_History, Member_Type and Meeting_Member, and the full rows of spr_DeleteUserByUserId, spr_sys_ResetDatabase, spr_AddEditUser, spr_UpdateAgendaByAgendaId, fn_AgendaWaitingFor, spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_GetAlertMailId, spr_GetDashboardApprovals, spr_GetMeetingEditLockByMeetingId, spr_GetNextAgendaNo, spr_UpdateAttendance, fn_WorkflowState and fn_FunctionalUsers); the "Tables read and written" sections of Data-Flow/03-Program-to-Program/01 to 15; BMMSBAL/Mail_Mgr.cs and BMMS/Master/SMTPServerConfig.aspx.cs (who calls the SMTP settings procedures); for UD1b: Database/BMMS-Fix-DepartmentApprovers-Step53.sql, System-Manual/04-Database (the Step 53 section), Database/README.md (section Step UD1b)
- To confirm: the R cells of the tables Users, Roles, Meeting, Agenda, Minutes, Alert_Master, Alert_User_Map, User_Department, Department, Committee, Committee_Member, Member, Attendance, App_Setting, Action_Item, ActionItem_User_Map, Audit_Trail_Master and User_Role, and the cells marked as reached through another object, come from the scratch script's list of table hits that are not in comments (see the change record); they were confirmed in the catalog text for the objects named in "Verified against" and not line by line for every other object. Reading the remaining rows in full would settle it
- Change record (WF2e4): the file was a skeleton with the matrix of step UD1b only. The two modules diagrams, the Flows tables, the matrix of all modules and the summary by table are written. The UD1b matrix was split into the module tables and re-checked against the step 57 catalog. Corrected, with the old cell and the new one: Agenda Entry by a User (spr_AddEditAgenda): Agenda, Alert_Master and Alert_User_Map were W, they are RW (each is read before it is written). Agenda Entry by a Manager (spr_AddEditAgendaByManager) and by the Controller (spr_AddEditAgendaByController): Agenda and Alert_Master were W, they are RW; for the Manager also Alert_User_Map W is now RW; App_Setting was blank, it is read through fn_AgendaChangeRefusal. Approval (spr_UpdateAgendaByAgendaId): Agenda and Alert_Master were W, they are RW. Meeting save (spr_AddEditMeeting): Meeting was W, it is RW. System Settings, Department without an active Manager (spr_SetDepartmentManagerRule): App_Setting was W, it is RW; Users and Roles were blank, they are read (the acting-user check). The User_Department and App_Setting cells that said R now say (R) with the function through which the read happens. The statement "a blank cell means nothing was read for this step" is replaced by the notation below. The CONFIRM about the long save procedures is narrowed (To confirm above) instead of closed. The summary of the P2P files' "Tables read and written" sections disagrees with the catalog in the places listed in the record of the step (the other files are not changed). Consistency pass (WF2e4): the row of spr_GetActiveUserList (the Bcc of a Manager's or the Controller's new item, in 14-Mail-Sending.md) was missing from Notices and mail and is added (Department, Roles and Users read through View_Users); the introduction of that module now says that all recipient procedures and the two SMTP settings procedures are in 14 (it said that some were in no file yet); the save of the SMTP settings (spr_UpdateSMTPMaster, SMTP Configuration page) is drawn in diagram 1 and listed in its Flows table; the path of the catalog module files in "Drawn from" is written with a forward slash in a code span (a backslash path was read as raw TeX by the export)
- Change record (WF2g): one note under each of the two matrix tables that list spr_UpdateAlertByMeetingId says that the procedure is in no Database/ script (Known item of Database/README.md). No cell changed.
- Change record (WF2f): two rows are added, each cell read in the step 58 and step 59 text of the procedure: spr_GetConfirmedFollowupMinutes (step 58) in the two Minutes and Followup tables (Minutes R, Agenda R; Action_Item R, Roles R, Users R) and spr_GetManagerItemCreationMailId (step 59) in Notices and mail (Roles R, Users R). The row of spr_AddEditAgendaByController names User_Role in its Through column (fn_UserRoleOn, since step 59: the table has no User_Role column), and the User_Role line of "Summary by table" adds Agenda (through). The rest of the matrix is still the step 57 reading; the cells of the other procedures were not re-read against the step 59 export.

## Level 1 diagram

The modules are the thirteen groups of procedures that the Program-to-Program files describe (the file of each is named in the matrix below). A module is drawn as a rectangle, a data store as a cylinder (several tables in one cylinder where they are written together), as in 00-Notation.md. Two diagrams keep each readable: the agenda to minutes chain first, then the supporting modules. The Users and Roles tables are read by almost every module for the acting-user check; they are not drawn from every module. The full table-by-module picture is the matrix below.

```mermaid
flowchart TB
    bAgenda["Agenda"]
    bApproval["Approval"]
    bMeetings["Meetings"]
    bMinutes["Minutes and Followup"]
    bDash["Dashboard and alerts"]
    bReports["Reports"]
    bNotices["Notices and mail"]
    tAgenda[("Agenda, Agenda_Status")]
    tAlerts[("Alert_Master, Alert_User_Map")]
    tMeeting[("Meeting, Meeting_Member, Attendance")]
    tMinutes[("Minutes, Action_Item, ActionItem_User_Map, Action_Item_Status_History")]
    tMail[("Audit_Trail_SendMail, SMTP_Master")]
    aSmtp(["SMTP server"])

    bAgenda -->|"item rows, subject numbers"| tAgenda
    bAgenda -->|"alert rows of a new item"| tAlerts
    bAgenda -->|"minutes rows of approved items"| tMinutes
    bAgenda -->|"agenda status and subject status of the meeting"| tMeeting
    tMeeting -->|"meeting status and dates"| bAgenda
    tAgenda -->|"items waiting"| bApproval
    bApproval -->|"decision, status code, comments"| tAgenda
    bApproval -->|"alert type, handled marks"| tAlerts
    bMeetings -->|"meetings, members, attendance, chairman"| tMeeting
    bMeetings -->|"meeting and committee alerts"| tAlerts
    tAgenda -->|"items of the meeting"| bMeetings
    bMinutes -->|"decisions, action items, Followup status"| tMinutes
    tMinutes -->|"minutes, action items"| bMinutes
    bMinutes -->|"minutes status"| tMeeting
    bMinutes -->|"short text, resolution of an item"| tAgenda
    tAlerts -->|"alerts and who has them"| bDash
    tMinutes -->|"action items in scope"| bDash
    bDash -->|"alert handled, action item read, action text"| tAlerts
    bDash -->|"action item read rows, action text"| tMinutes
    tAgenda -->|"items, status"| bReports
    tMeeting -->|"meetings, attendance"| bReports
    tMinutes -->|"minutes, Followup rows"| bReports
    tAlerts -->|"recipients of an alert"| bNotices
    tMail -->|"mail server settings"| bNotices
    bNotices -->|"mail log row, mail server settings saved"| tMail
    bNotices -->|"mail"| aSmtp
```

```mermaid
flowchart TB
    bLogin["Login and users"]
    bMasters["Masters"]
    bSettings["Settings"]
    bAudit["Audit"]
    bGov["Governance"]
    bReset["Reset Database"]
    tUsers[("Users, Roles, User_Role, User_Department")]
    tCodes[("Department, Designation, Subject_Type, Decision_Type, Member_Type, SysCodeSetting")]
    tCommittee[("Committee, Committee_Member, Member")]
    tSettings[("App_Setting")]
    tAudit[("Audit_Trail_Master, Audit_Trail_SqlBackup, Audit_Trial_Login")]
    tGov[("Governance_Change_Log")]
    tMail[("SMTP_Master")]

    bLogin -->|"user, role and department rows, password"| tUsers
    bLogin -->|"sign-in and sign-out rows"| tAudit
    bLogin -->|"user and department changes"| tGov
    bMasters -->|"codes and departments"| tCodes
    bMasters -->|"committees, members and their links"| tCommittee
    bMasters -->|"department changes"| tGov
    bSettings -->|"setting rows"| tSettings
    bSettings -->|"audit row of a change, logo audit row"| tAudit
    bSettings -->|"setting changes"| tGov
    tSettings -->|"setting values"| bGov
    tGov -->|"history of settings, departments and people"| bGov
    tUsers -->|"roles and departments by day"| bGov
    bGov -->|"change rows (through the write procedure)"| tGov
    tAudit -->|"audit rows, backup rows"| bAudit
    bAudit -->|"backup record"| tAudit
    bReset -->|"clears and re-creates"| tUsers
    bReset -->|"clears and re-creates"| tCodes
    bReset -->|"clears and re-creates"| tCommittee
    bReset -->|"clears, writes one audit row"| tAudit
    bReset -->|"clears"| tGov
    bReset -->|"the one safe default row"| tMail
```

## Flows

Diagram 1 (the chain):

| From | To | Data | Notes |
|---|---|---|---|
| Agenda | Agenda, Agenda_Status | Item rows, subject numbers | Three save procedures by role, Delete, subject numbering; Agenda_Status is only read |
| Agenda | Alert_Master, Alert_User_Map | The alert rows of a new or changed item | Recipients per save procedure: P2P/04-Agenda-Entry-and-Routing.md |
| Agenda | Minutes | The minutes rows of the approved items | Written at the agenda finalisation (and for an item added after it) |
| Agenda | Meeting | Agenda status, subject status | At finalisation and subject numbering |
| Meeting | Agenda | Meeting status and dates | The lock after finalisation reads it |
| Agenda | Approval | Items waiting | The approval module reads Agenda, Meeting and the users that could decide |
| Approval | Agenda | Decision, status code, comments | spr_UpdateAgendaByAgendaId |
| Approval | Alert_Master, Alert_User_Map | Alert type, handled marks | P2P/05-Approval.md |
| Meetings | Meeting, Meeting_Member, Attendance | Meetings, members, attendance, chairman | P2P/07-Meeting.md |
| Meetings | Alert_Master, Alert_User_Map | Meeting and committee alerts | The committee alert is written by the Masters module (spr_AddEditCommittee) |
| Agenda | Meetings | Items of the meeting | Read for the locks and counts |
| Minutes and Followup | Minutes and the action item tables | Decisions, action items, Followup status | P2P/08-Minutes.md |
| Minutes and the action item tables | Minutes and Followup | Minutes, action items | |
| Minutes and Followup | Meeting | Minutes status | Finalise and Confirm |
| Minutes and Followup | Agenda | Short text and resolution of an item | spr_UpdateMinutes, spr_UpdateAgendaShortText |
| Alert tables | Dashboard and alerts | Alerts and who has them | fn_DashboardAlerts |
| Minutes tables | Dashboard and alerts | Action items in scope | fn_DashboardActionItemScope |
| Dashboard and alerts | Alert_User_Map | Alert handled, read | spr_RemoveAlertForUser, spr_UpdateAlertByUserId |
| Dashboard and alerts | Action item tables | Action item read rows, action text | spr_OpenDashboardActionItem, spr_SaveDashboardActionText |
| Agenda, Meeting and Minutes tables | Reports | Items, meetings, attendance, minutes, Followup rows | The report procedures write nothing |
| Alert_User_Map | Notices and mail | Recipients of an alert | spr_GetAlertMailId, spr_GetAgendaUpdateMailId |
| SMTP_Master | Notices and mail | Mail server settings | Read for each send |
| Notices and mail | Audit_Trail_SendMail | Mail log row | One row for each send |
| Notices and mail | SMTP_Master | Mail server settings saved | spr_UpdateSMTPMaster, from the SMTP Configuration page (Admin only) |
| Notices and mail | SMTP server | Mail | Mail_Mgr; P2P/14-Mail-Sending.md |

Diagram 2 (the supporting modules):

| From | To | Data | Notes |
|---|---|---|---|
| Login and users | Users, Roles, User_Role, User_Department | User, role and department rows, password | spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_ResetPasswordByUserId |
| Login and users | Audit_Trial_Login | Sign-in and sign-out rows | |
| Login and users | Governance_Change_Log | User and department changes | Through spr_WriteGovernanceUserChanges |
| Masters | Department, Designation, Subject_Type, Decision_Type, Member_Type | Codes and departments | |
| Masters | Committee, Committee_Member, Member | Committees, members and their links | |
| Masters | Governance_Change_Log | Department changes | Through spr_WriteGovernanceChange |
| Settings | App_Setting | Setting rows | |
| Settings | Audit_Trail_Master | The audit row of a change, the logo audit row | |
| Settings | Governance_Change_Log | Setting changes | Through spr_WriteGovernanceChange |
| App_Setting | Governance | Setting values | |
| Governance_Change_Log | Governance | History of settings, departments and people | |
| Users, Roles, User_Role, User_Department | Governance | Roles and departments by day | |
| Governance | Governance_Change_Log | Change rows | spr_WriteGovernanceChange, spr_WriteGovernanceUserChanges |
| Audit tables | Audit | Audit rows, backup rows | |
| Audit | Audit_Trail_SqlBackup | Backup record | spr_AddEditAuditTrailSqlBackup |
| Reset Database | Users and masters tables, the audit tables, the governance log | Clears and re-creates | P2P/13-Reset-Database.md; App_Setting is not touched |
| Reset Database | SMTP_Master | The one safe default row | spr_sys_SetSmtpDefault |

## Process-by-table R/W matrix

### How to read the tables

- One group of tables per module, in the order of the Program-to-Program files of the module (the file number is in the heading). A module whose tables are more than about nine has two or three tables with the same rows; an object appears in a table only where it has a cell.
- A cell is R (the object reads the table), W (it writes it, insert, update or delete), or RW. A cell in parentheses, (R), (W) or (RW), is reached only through another object that the object calls (a function, a view or a procedure); the column "Through" names it. R (W) means the object reads the table itself and writes it through a called procedure; W (R) means it writes the table itself and reads it through a called function. An empty cell means the object does not touch the table.
- An object named in several files is in the module that owns it (the file whose flow it serves); the recipients procedures are in Notices and mail. The objects shared by several modules are in "Shared functions" at the end of the tables.
- Views are not table cells: the tables a view reads are the cells, with the view in "Through". The views named are View_Agenda, View_Minute, View_Meeting, View_Meeting_Member, View_Member, View_Committee_Member, View_Attendance, View_Action_Item and View_Users.
- Not objects: the shortened mentions in the P2P files (spr_DeleteMeetingMemberBy*, spr_GetGovernance*, spr_Write*, spr_WriteGovernance*) stand for spr_DeleteMeetingMemberByMeetingMemberId, the five spr_GetGovernance procedures (ChangeLog, Departments, LogUsers, Matrix, Settings) and the two write procedures (spr_WriteGovernanceChange, spr_WriteGovernanceUserChanges); they are in the rows of those names.
- Where a P2P file names a procedure that is run once or has no caller, the row says so in "Through".

### Login and users (P2P/01, 02)

People tables:

| Object | Users | Roles | Designation | Department | User_Department | User_Role | Audit_Trial_Login | Through |
|---|---|---|---|---|---|---|---|---|
| fn_UserChangeRefusal | R | R |  |  |  |  |  |  |
| spr_AddEditAuditTrialLogin |  |  |  |  |  |  | W |  |
| spr_GetUserAccessState | (R) | (R) | (R) | (R) | R |  |  | View_Users (all but User_Department); shared with Masters and Reports |
| spr_GetUserByLoginName | R | R | R |  |  |  |  |  |
| spr_GetUserByUserId | (R) | (R) | (R) | (R) |  |  |  | View_Users |
| spr_RecordLoginByUserId | R |  |  |  |  |  | W |  |
| spr_ResetPasswordByUserId | W (R) | (R) |  |  |  |  |  | fn_UserChangeRefusal |
| fn_ManagerReleaseRefusal | (R) | (R) |  | R | (R) |  |  | fn_AgendaWaitingFor (Users, Roles), fn_AgendaWaitingFor then fn_DepartmentManagers (User_Department) |
| fn_ReportingPersonAllowed | R | R |  |  | (R) |  |  | fn_DepartmentManagers |
| spr_AddEditUser | RW | R |  | R | RW | W |  |  |
| spr_CheckUserChange | (R) | (R) |  |  |  |  |  | fn_UserChangeRefusal |
| spr_GetMgrControllerByDeptId | (R) | (R) | (R) | (R) |  |  |  | View_Users |
| spr_GetReportingPersonList | R | R |  |  | (R) |  |  | fn_ReportingPersonAllowed then fn_DepartmentManagers (User_Department) |
| spr_GetUserDepartmentMap |  |  |  | R | R |  |  |  |
| spr_GetUserListForUserPage | R | (R) | (R) | (R) |  |  |  | fn_UserChangeRefusal (Roles), View_Users (Designation, Department) |
| spr_SetUserStatusByUserId | RW | R |  | R | RW | RW |  |  |

Alerts, agenda and governance log (the same objects):

| Object | Agenda | Meeting | Alert_Master | Alert_User_Map | Governance_Change_Log | Through |
|---|---|---|---|---|---|---|
| fn_ManagerReleaseRefusal | R | R |  |  |  |  |
| spr_AddEditUser | R | (R) | R | R (W) | (W) | fn_ManagerReleaseRefusal (Meeting), spr_SetManagerAlertRows (Alert_User_Map write), spr_WriteGovernanceUserChanges then spr_WriteGovernanceChange (Governance_Change_Log) |
| spr_SetUserStatusByUserId | R | (R) | R | R (W) | (W) | the same |

spr_DeleteUserByUserId: a delete refused when the user still appears in a row of another table. Its cells, by table (R: the check; W: the delete of the user's own rows):

| Table | Cell | Table | Cell | Table | Cell |
|---|---|---|---|---|---|
| Action_Item | R | Committee_Member | R | Meeting_Member | R |
| Action_Item_Status_History | R | Decision_Type | R | Member | R |
| ActionItem_User_Map | W | Department | R | Member_Type | R |
| Agenda | R | Designation | R | Minutes | R |
| Alert_Master | R | Governance_Change_Log | R (W) | Roles | R |
| Alert_Type | R | Meeting | R | Subject_Type | R |
| Alert_User_Map | W | User_Department | RW | User_Role | RW |
| Attendance | R | Users | RW | Audit_Trail_Master | R |
| Audit_Trail_SendMail | R | Audit_Trail_SqlBackup | R | Audit_Trial_Login | R |
| Committee | R |  |  |  |  |

Through for spr_DeleteUserByUserId: Governance_Change_Log (W) through spr_WriteGovernanceUserChanges then spr_WriteGovernanceChange.

### Masters (P2P/03)

Committees and members:

| Object | Committee | Committee_Member | Member | Member_Type | Meeting | Meeting_Member | Attendance | Through |
|---|---|---|---|---|---|---|---|---|
| spr_AddEditCommittee | W |  |  |  |  |  |  |  |
| spr_AddEditCommitteeMember |  | RW |  | R |  |  |  |  |
| spr_AddEditMember |  | W | W |  |  |  |  |  |
| spr_AddEditMemberType |  | R |  | RW |  | R |  |  |
| spr_DeleteCommitteeByCommitteeId | W | R |  |  | R |  |  |  |
| spr_DeleteCommitteeMemberByCommitteeMemberId |  | RW |  |  |  |  | R |  |
| spr_DeleteDesignationByDesignationId |  |  | R |  |  |  |  |  |
| spr_DeleteMemberByMemberId |  | R | W |  | R | R |  |  |
| spr_DeleteMemberTypeByMemberTypeId |  | R |  | RW |  | R |  |  |

Codes and departments:

| Object | Department | Designation | Subject_Type | Decision_Type | Agenda | Minutes | User_Department | Through |
|---|---|---|---|---|---|---|---|---|
| spr_AddEditDecisionType |  |  |  | W |  |  |  |  |
| spr_AddEditDepartment | RW |  |  |  |  |  |  |  |
| spr_AddEditDesignation |  | W |  |  |  |  |  |  |
| spr_AddEditSubjectType |  |  | W |  |  |  |  |  |
| spr_DeleteDecisionTypeByDecisionTypeId |  |  |  | W |  | R |  |  |
| spr_DeleteDepartmentByDeptId | W |  |  |  | R |  | R |  |
| spr_DeleteDesignationByDesignationId |  | W |  |  |  |  |  |  |
| spr_DeleteSubjectTypeBySubjectTypeId |  |  | W |  | R |  |  |  |

Users, alerts and the governance log:

| Object | Users | Roles | Alert_Master | Alert_User_Map | Governance_Change_Log | Through |
|---|---|---|---|---|---|---|
| spr_AddEditCommittee | R | (R) | W | W |  | fn_FunctionalUsers (Roles) |
| spr_AddEditDepartment | R | R |  |  | (W) | spr_WriteGovernanceChange |
| spr_AddEditMemberType | R | R |  |  |  |  |
| spr_DeleteDepartmentByDeptId | R |  |  |  |  |  |
| spr_DeleteDesignationByDesignationId | R |  |  |  |  |  |
| spr_DeleteMemberTypeByMemberTypeId | R | R |  |  |  |  |

### Agenda (P2P/04, 06)

The rows are the objects of 04-Agenda-Entry-and-Routing.md and the finalisation objects of 06-Finalisation-and-Mail.md. spr_RerouteWaitingAgendas is named in 11-Audit-Trail.md and the System Manual; it has no caller in the code (run once by a database step script).

Agenda tables:

| Object | Agenda | Agenda_Status | Meeting | Minutes | Committee | Subject_Type | Decision_Type | Action_Item | Department | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| spr_AddEditAgenda | RW |  | R | W (R) | R | R | (R) |  | (R) | View_Minute (Minutes read, Decision_Type), fn_AgendaRoute (Department) |
| spr_AddEditAgendaByController | RW |  | R | W (R) | R | R | (R) |  | (R) | View_Minute (Minutes read, Decision_Type, Department) |
| spr_AddEditAgendaByManager | RW |  | R | W (R) | R | R | (R) |  | R | View_Minute (Minutes read, Decision_Type) |
| spr_DeleteAgendaByAgendaId | RW |  | R | RW |  |  |  | W |  |  |
| spr_GenerateSubjectNoByMeetingId | RW |  | W |  |  |  |  |  |  |  |
| spr_GetAgendaByMeetingIdDeptId | (R) | (R) | (R) |  | (R) | (R) |  |  | (R) | View_Agenda, fn_ManagerDepartments (Department) |
| spr_GetNextAgendaNo | R |  | R |  | R |  |  |  |  |  |
| spr_UpdateSubjectNoByAgendaId | RW |  | R |  |  |  |  |  |  |  |
| spr_AgendaFinalizeByMeetingId | R |  | RW | RW |  |  |  | W |  |  |
| spr_CheckAgendaApprovedByMeetingId | (R) | (R) | (R) |  | (R) | (R) |  |  | (R) | View_Agenda |
| spr_CheckAgendaByMeetingId | R |  |  |  |  |  |  |  |  |  |
| spr_CheckAgendaFinalizeByMeetingId |  |  | R |  |  |  |  |  |  |  |
| spr_GetAgendaByAgendaId | (R) | (R) | (R) |  | (R) | (R) |  |  | (R) | View_Agenda |
| spr_GetAgendaLockByMeetingId |  |  | (R) |  |  |  |  |  |  | fn_AgendaChangeRefusal |
| spr_GetManagerDepartments |  |  |  |  |  |  |  |  | R |  |
| fn_AgendaChangeRefusal |  |  | R |  |  |  |  |  |  |  |
| fn_AgendaRoute |  |  |  |  |  |  |  |  | R |  |
| fn_ManagerDepartments |  |  |  |  |  |  |  |  | R |  |
| spr_RerouteWaitingAgendas | RW |  | R |  |  |  |  |  | (R) | fn_AgendaRoute (Department); no caller in the code |

Alerts, audit, settings and people:

| Object | Alert_Master | Alert_User_Map | Audit_Trail_Master | App_Setting | Roles | Users | User_Department | Through |
|---|---|---|---|---|---|---|---|---|
| spr_AddEditAgenda | RW | RW | W | (R) | R | R | (R) | fn_AgendaChangeRefusal (App_Setting), fn_AgendaRoute then fn_DepartmentManagers (User_Department) |
| spr_AddEditAgendaByController | RW | RW | W | (R) | R | R | (R) | fn_AgendaChangeRefusal (App_Setting), fn_DepartmentManagers (User_Department), fn_UserRoleOn (User_Role, since step 59) |
| spr_AddEditAgendaByManager | RW | RW | W | (R) | R | R | (R) | fn_AgendaChangeRefusal (App_Setting), fn_DepartmentManagers (User_Department) |
| spr_DeleteAgendaByAgendaId | W |  |  | (R) | (R) | (R) |  | fn_AgendaChangeRefusal; Alert_User_Map rows go with the alert row (see P2P/04) |
| spr_GetAgendaByMeetingIdDeptId |  |  |  |  | (R) | R | (R) | fn_ManagerDepartments then fn_DepartmentManagers |
| spr_GetAgendaLockByMeetingId |  |  |  | (R) | (R) | (R) |  | fn_AgendaChangeRefusal |
| spr_GetManagerDepartments |  |  |  |  | R | R | (R) | fn_ManagerDepartments then fn_DepartmentManagers |
| spr_UpdateSubjectNoByAgendaId |  |  |  | (R) | (R) | (R) |  | fn_AgendaChangeRefusal |
| fn_AgendaChangeRefusal |  |  |  | R | R | R |  |  |
| fn_AgendaRoute |  |  |  | R | R | R | (R) | fn_DepartmentManagers |
| fn_ManagerDepartments |  |  |  |  | (R) | (R) | (R) | fn_DepartmentManagers |
| spr_RerouteWaitingAgendas | RW | RW | W | (R) | R | R | (R) | fn_AgendaRoute then fn_DepartmentManagers |

### Approval (P2P/05)

spr_AddEditAgendaByController (also in 05) is in Agenda; the recipient procedure spr_GetAlertMailId is in Notices and mail; fn_ManagerReleaseRefusal is in Login and users.

| Object | Agenda | Agenda_Status | Meeting | Alert_Master | Alert_User_Map | Audit_Trail_Master | Roles | Users | User_Department | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| fn_AgendaWaitingFor | R |  | R |  |  |  | R | R | (R) | fn_DepartmentManagers |
| spr_GetAgendaApprovalState | R |  | R |  |  |  | (R) | R | (R) | fn_AgendaWaitingFor (Roles), fn_AgendaWaitingFor then fn_DepartmentManagers (User_Department) |
| spr_SetManagerAlertRows | R |  | R | R | RW |  | (R) | R | (R) | fn_DepartmentManagers (Roles, User_Department); called by spr_AddEditUser and spr_SetUserStatusByUserId |
| spr_UpdateAgendaByAgendaId | RW | R | R | RW | RW | W | R | R | (R) | fn_AgendaWaitingFor then fn_DepartmentManagers |

### Meetings (P2P/07)

spr_GetMeetingStatusByMeetingId, spr_GetMeetingByCommitteeId, spr_GetMeetingByMeetingId and spr_GetAttendanceByMeetingId are used by several modules (Approval, Dashboard, Minutes, Reports); they are in this module.

Meeting and member tables:

| Object | Meeting | Meeting_Member | Attendance | Committee | Committee_Member | Member | Member_Type | Designation | State_Master | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| spr_AddEditMeeting | RW |  | R | R |  |  |  |  |  |  |
| spr_AddEditMeetingMember | R | RW |  |  |  |  | R |  |  |  |
| spr_CheckMeetingHeldByMeetingId | R |  |  |  |  |  |  |  |  |  |
| spr_DeleteMeetingByMeetingId | RW | R | R |  |  |  |  |  |  |  |
| spr_DeleteMeetingMemberByMeetingMemberId | R | RW | R |  |  |  |  |  |  |  |
| spr_GetAttendanceByMeetingId | (R) |  | (R) | (R) |  | (R) |  | (R) |  | View_Attendance |
| spr_GetCommitteeMemberByCommitteeId | R |  | R | (R) | (R) | (R) | (R) | (R) |  | View_Committee_Member |
| spr_GetCommitteeMemberByMeetingId | R |  | R | (R) | (R) | (R) | (R) | (R) | (R) | View_Committee_Member, View_Member (State_Master) |
| spr_GetCompanySecretary | (R) | (R) |  | (R) |  | (R) | (R) | (R) | (R) | View_Meeting_Member |
| spr_GetLastMeetingByCommitteeId | (R) |  |  | (R) |  | (R) |  | (R) |  | View_Meeting |
| spr_GetMeetingByCommitteeId | (R) |  |  | (R) |  | (R) |  | (R) |  | View_Meeting |
| spr_GetMeetingByMeetingId | (R) |  |  | (R) |  | (R) |  | (R) |  | View_Meeting |
| spr_GetMeetingChairman | (R) |  |  | (R) |  | (R) |  | (R) |  | View_Meeting |
| spr_GetMeetingEditLockByMeetingId | R |  | R |  |  |  |  |  |  |  |
| spr_GetMeetingMemberByMeetingId | (R) | (R) |  | (R) |  | (R) | (R) | (R) | (R) | View_Meeting_Member |
| spr_GetMeetingStatusByMeetingId | R |  |  |  |  |  |  |  |  |  |
| spr_GetMeetingWorkflowState | (R) |  | (R) |  |  |  |  |  |  | fn_WorkflowState |
| spr_GetNextMeetingNo | R |  |  | R |  |  |  |  |  |  |
| spr_GetUnTagMemberByMeetingId |  | R |  |  | R | R |  | (R) | (R) | View_Member (Designation, State_Master) |
| spr_UpdateAttendance | R |  | RW |  | R |  |  |  |  |  |
| spr_UpdateMeetingChairman | RW |  | (R) |  | R | R |  |  |  | fn_WorkflowState (Attendance) |
| fn_WorkflowState | R |  | R |  |  |  |  |  |  |  |

Agenda state, alerts and people:

| Object | Agenda | Minutes | App_Setting | Alert_Master | Alert_User_Map | Roles | Users | Through |
|---|---|---|---|---|---|---|---|---|
| spr_AddEditMeeting | R |  |  | W | W | (R) | R | fn_FunctionalUsers (Roles) |
| spr_DeleteMeetingByMeetingId | R |  |  | RW | RW |  |  |  |
| spr_GetMeetingEditLockByMeetingId | R |  |  |  |  |  |  |  |
| spr_GetMeetingWorkflowState | (R) | (R) | (R) |  |  |  |  | fn_WorkflowState |
| spr_UpdateAttendance | (R) | (R) | (R) |  |  |  |  | fn_WorkflowState |
| spr_UpdateMeetingChairman | (R) | (R) | (R) |  |  |  |  | fn_WorkflowState |
| fn_WorkflowState | R | R | R |  |  |  |  |  |

### Minutes and Followup (P2P/08)

Minutes and meeting tables:

| Object | Minutes | Meeting | Agenda | Committee | Decision_Type | Department | Subject_Type | Attendance | App_Setting | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| spr_CheckMinutesByMeetingId | R |  | R |  |  |  |  |  |  |  |
| spr_CheckMinutesConfirmByMeetingId |  | R |  |  |  |  |  |  |  |  |
| spr_CheckMinutesFinalizeByMeetingId |  | R |  |  |  |  |  |  |  |  |
| spr_GetConfirmedFollowupMinutes | R |  | R |  |  |  |  |  |  |  |
| spr_GetFollowupList | (R) | (R) | (R) | (R) | (R) | (R) | (R) |  |  | View_Action_Item |
| spr_GetMinutesByMeetingId | (R) | (R) | (R) | (R) | (R) | (R) |  |  |  | View_Minute |
| spr_GetMinutesByMeetingIdAgendaId | (R) | (R) | (R) | (R) | (R) | (R) |  |  |  | View_Minute |
| spr_MinutesConfirmByMeetingId |  | RW |  |  |  |  |  |  |  |  |
| spr_MinutesFinalizeByMeetingId | R | RW | R |  |  |  |  | (R) | (R) | fn_WorkflowState |
| spr_UpdateAgendaShortText | (R) | R | RW |  |  |  |  | (R) | (R) | fn_WorkflowState |
| spr_UpdateAlertByMeetingId |  |  | R |  |  |  |  |  |  |  |
| spr_UpdateMinutes | RW | R | RW | (R) | (R) | (R) |  | (R) | (R) | View_Minute (Committee, Decision_Type, Department), fn_WorkflowState (Attendance, App_Setting) |

Note: spr_UpdateAlertByMeetingId is in no Database/ script (Database/README Known item); the row above was read from the procedure text on BMMS_Test.

Action items, audit, alerts and people:

| Object | Action_Item | ActionItem_User_Map | Action_Item_Status_History | Audit_Trail_Master | Alert_Master | Alert_User_Map | Roles | Users | Through |
|---|---|---|---|---|---|---|---|---|---|
| spr_GetConfirmedFollowupMinutes | R |  |  |  |  |  | R | R |  |
| spr_GetFollowupList | (R) |  | R |  |  |  | R | R | View_Action_Item (Action_Item) |
| spr_MinutesFinalizeByMeetingId | RW | RW |  |  |  |  | (R) | (R) | fn_FunctionalUsers |
| spr_ReopenFollowup | RW |  | W |  |  |  | R | R |  |
| spr_SaveFollowupActionText | RW |  |  |  |  |  | R | R |  |
| spr_SaveFollowupConfirmed | RW | RW | W |  |  |  | R | R |  |
| spr_UpdateAgendaShortText |  |  |  | W |  |  |  |  |  |
| spr_UpdateAlertByMeetingId |  |  |  |  | R | W |  |  |  |
| spr_UpdateMinutes | RW | W |  | W |  |  | R | R |  |
| fn_FollowupStatusLatest |  |  | R |  |  |  |  | R |  |

Note: spr_UpdateAlertByMeetingId is in no Database/ script (Database/README Known item); the row above was read from the procedure text on BMMS_Test.

### Notices and mail (P2P/14)

The recipient procedures of all mails are here. spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId, spr_GetAlertMailId, spr_GetMeetingCommitteeMailId, spr_GetResetPasswordMail, spr_GetActiveUserList (the Bcc of a Manager's or the Controller's new item), spr_GetSMTPMaster (the mail server settings, read by Mail_Mgr and by the SMTP Configuration page), spr_UpdateSMTPMaster (written by the SMTP Configuration page) and spr_SaveSendMail (the mail log) are all described in 14-Mail-Sending.md. The addresses of the committee members for the notice and the free mail come from spr_GetCommitteeMemberByMeetingId, spr_GetCommitteeMemberByCommitteeId and spr_GetCompanySecretary, which are in Meetings.

| Object | Agenda | Alert_Master | Alert_User_Map | App_Setting | Department | User_Department | Roles | Users | Audit_Trail_SendMail | SMTP_Master | Through |
|---|---|---|---|---|---|---|---|---|---|---|---|
| spr_GetAgendaCreationMailId |  |  |  | (R) | (R) | (R) | R | R |  |  | fn_AgendaRoute (App_Setting, Department), fn_AgendaRoute then fn_DepartmentManagers (User_Department) |
| spr_GetAgendaUpdateMailId |  | R | R |  |  |  | R | R |  |  |  |
| spr_GetActiveUserList |  |  |  |  | (R) |  | (R) | (R) |  |  | View_Users (Designation too) |
| spr_GetAlertMailId | R | R | R |  |  | (R) | R | R |  |  | fn_DepartmentManagers |
| spr_GetManagerItemCreationMailId |  |  |  |  |  |  | R | R |  |  |  |
| spr_GetMeetingCommitteeMailId |  |  |  |  |  |  | R | R |  |  |  |
| spr_GetResetPasswordMail |  |  |  |  |  |  | (R) | R |  |  | fn_UserChangeRefusal |
| spr_SaveSendMail |  |  |  |  |  |  |  |  | W |  |  |
| spr_GetSMTPMaster |  |  |  |  |  |  |  |  |  | R |  |
| spr_UpdateSMTPMaster |  |  |  |  |  |  |  |  |  | W |  |

### Dashboard and alerts (P2P/09)

The Followup procedures that 09 also describes are in Minutes and Followup. spr_UpdateActionItem has no caller since step UN6d (09-Dashboard-and-Alerts.md).

Action item tables:

| Object | Action_Item | Action_Item_Status_History | ActionItem_User_Map | Minutes | Decision_Type | Agenda | Committee | Department | Meeting | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| fn_DashboardActionItemScope | R | R | R | R | R | R | R | R | R |  |
| fn_DashboardActionItems | (R) | (R) | (R) | (R) | (R) | (R) | (R) | (R) | (R) | fn_DashboardActionItemScope |
| spr_GetDashboardActionItems | (R) | (R) | (R) | (R) | (R) | (R) | (R) | (R) | (R) | fn_DashboardActionItems then fn_DashboardActionItemScope |
| spr_OpenDashboardActionItem | R | (R) | RW | (R) | (R) | (R) | (R) | (R) | (R) | fn_DashboardActionItemScope |
| spr_SaveDashboardActionText | RW | (R) | (R) | (R) | (R) | (R) | (R) | (R) | (R) | fn_DashboardActionItemScope |
| spr_UpdateActionItem | RW |  | W | W |  |  |  |  |  | no caller since step UN6d |

Alerts, summary and people (for the action item objects only the Roles, Users and User_Department cells are here; their other cells are above):

| Object | Agenda | Alert_Master | Alert_Type | Alert_User_Map | Committee | Department | Meeting | Roles | User_Department | Users | Through |
|---|---|---|---|---|---|---|---|---|---|---|---|
| fn_AgendaStatusGroup | R |  |  |  |  |  |  |  |  |  |  |
| fn_DashboardActionItemScope |  |  |  |  |  |  |  | R | (R) | R | fn_UserDepartmentScope |
| fn_DashboardActionItems |  |  |  |  |  |  |  | (R) | (R) | (R) | fn_DashboardActionItemScope (then fn_UserDepartmentScope) |
| fn_DashboardAlerts | R | R | R | R | R | R |  | R |  | R |  |
| fn_DashboardCommitteeFilter |  |  |  |  | R |  |  |  |  |  |  |
| fn_MeetingDashboardState |  |  |  |  |  |  | R |  |  |  |  |
| fn_UserDepartmentScope |  |  |  |  |  |  |  |  | R | R |  |
| spr_GetAlertCount | (R) | (R) | (R) | (R) | (R) | (R) |  | (R) |  | R | fn_DashboardAlerts |
| spr_GetDashboardActionItems |  |  |  |  |  |  |  | R | (R) | R | fn_DashboardActionItems then fn_DashboardActionItemScope then fn_UserDepartmentScope (User_Department) |
| spr_GetDashboardAlerts | (R) | (R) | (R) | (R) | (R) | (R) |  | (R) |  | R | fn_DashboardAlerts |
| spr_GetDashboardApprovals | R | R |  |  | R | R | R | R | (R) | R | fn_AgendaWaitingFor then fn_DepartmentManagers (User_Department) |
| spr_GetDashboardDepartments |  |  |  |  |  | R |  | R | (R) | R | fn_UserDepartmentScope |
| spr_GetDashboardMeetings | R |  |  |  | R |  | R | R | (R) | R | fn_AgendaWaitingFor then fn_DepartmentManagers (User_Department) |
| spr_GetDashboardSummary | (R) |  |  |  | R |  | R | R | (R) | R | fn_AgendaStatusGroup (Agenda), fn_UserDepartmentScope (User_Department) |
| spr_OpenDashboardActionItem |  |  |  |  |  |  |  | R | (R) | R | fn_DashboardActionItemScope then fn_UserDepartmentScope |
| spr_RemoveAlertForUser |  |  |  | RW |  |  |  |  |  | R |  |
| spr_SaveDashboardActionText |  |  |  |  |  |  |  | R | (R) | R | fn_DashboardActionItemScope then fn_UserDepartmentScope |
| spr_UpdateAlertByUserId |  |  |  | W |  |  |  |  |  |  |  |

### Reports (P2P/10)

All report procedures read only. spr_GetFollowupReportForManagement is no longer called by a page (10-Reports.md). The Meeting, Committee and Attendance reads are the views named in "Through".

Meeting, attendance and member reports:

| Object | Attendance | Committee | Committee_Member | Designation | Meeting | Member | Member_Type | State_Master | SysCodeSetting | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| spr_GetAttendanceByMemberId | (R) | (R) |  | (R) | (R) | (R) |  |  |  | View_Attendance |
| spr_GetAttendanceMembersByDesignId | (R) | (R) |  | (R) | (R) | (R) |  |  |  | View_Attendance |
| spr_GetCommittee |  | R |  |  |  |  |  |  | R |  |
| spr_GetCommitteeMember |  | (R) | (R) | (R) |  | (R) | (R) |  |  | View_Committee_Member |
| spr_GetDesignation |  |  |  | R |  |  |  |  | R |  |
| spr_GetMeeting |  | (R) |  | (R) | (R) | (R) |  |  |  | View_Meeting |
| spr_GetMeetingByFromToDate |  | (R) |  | (R) | (R) | (R) |  |  |  | View_Meeting |
| spr_GetMemberByMemberId |  |  |  | (R) |  | (R) |  | (R) |  | View_Member |
| spr_GetMinutesReportMeetings |  | (R) |  | (R) | (R) | (R) |  |  |  | View_Meeting |
| spr_GetMinutesReportMeetingsAllStatus |  | (R) |  | (R) | (R) | (R) |  |  |  | View_Meeting |
| spr_GetSittingFeesApplicable | (R) | (R) | (R) | (R) | (R) | (R) | (R) |  |  | View_Attendance, View_Committee_Member (Committee_Member, Member_Type) |
| spr_GetSysCodeSetting |  |  |  |  |  |  |  |  | R |  |
| spr_GetTotAmtByMemberId | (R) | (R) |  | (R) | (R) | (R) |  |  |  | View_Attendance |

Agenda, minutes and Followup reports:

| Object | Action_Item | Action_Item_Status_History | Agenda | Agenda_Status | Decision_Type | Department | Minutes | Subject_Type | Meeting | Through |
|---|---|---|---|---|---|---|---|---|---|---|
| spr_GetActionItemByMeetingIdDeptId | (R) |  | (R) |  | (R) | (R) | (R) | (R) | (R) | View_Action_Item |
| spr_GetAgendaByMeetingId |  |  | (R) | (R) |  | (R) |  | (R) | (R) | View_Agenda |
| spr_GetAgendaReport |  |  | (R) | (R) |  | (R) |  | (R) | (R) | View_Agenda, fn_ManagerDepartments (Department) |
| spr_GetFollowupByDepartmentReport | (R) | (R) | (R) |  | (R) | (R) | (R) | (R) | (R) | View_Action_Item, fn_FollowupStatusLatest (Action_Item_Status_History) |
| spr_GetFollowupReport | (R) | (R) | (R) |  | (R) | (R) | (R) | (R) | R | View_Action_Item, fn_FollowupStatusLatest (Action_Item_Status_History) |
| spr_GetFollowupReportForManagement | (R) |  | (R) |  | (R) | (R) | (R) | (R) | R | View_Action_Item; no page calls it |
| spr_GetMinutesReport |  |  | (R) |  | (R) | (R) | (R) |  | R | View_Minute |
| spr_GetMinutesReportAllStatus |  |  | (R) |  | (R) | (R) | (R) |  | R | View_Minute |
| spr_GetMinutesReportByUser |  |  | (R) |  | (R) | (R) | (R) |  | R | View_Minute, fn_ManagerDepartments (Department) |
| spr_GetMinutesReportMeetingsAllStatus |  |  | (R) |  | (R) | (R) | (R) |  |  | View_Minute |
| spr_GetReportSubjectNos |  |  | (R) |  | (R) | (R) | (R) |  | (R) | View_Minute, fn_ManagerDepartments (Department) |

Committee and people (the same objects):

| Object | Committee | Roles | User_Department | Users | Through |
|---|---|---|---|---|---|
| spr_GetActionItemByMeetingIdDeptId | (R) |  |  |  | View_Action_Item |
| spr_GetAgendaByMeetingId | (R) |  |  | R | View_Agenda |
| spr_GetAgendaReport | (R) | R | (R) | R | View_Agenda, fn_ManagerDepartments then fn_DepartmentManagers (User_Department) |
| spr_GetFollowupByDepartmentReport | (R) | R |  | R | View_Action_Item |
| spr_GetFollowupReport | (R) | R |  | R | View_Action_Item |
| spr_GetFollowupReportForManagement | (R) | R |  | R | View_Action_Item |
| spr_GetMinutesReport | (R) |  |  |  | View_Minute |
| spr_GetMinutesReportAllStatus | (R) | R |  | R | View_Minute |
| spr_GetMinutesReportByUser | (R) | R | (R) | R | View_Minute, fn_ManagerDepartments then fn_DepartmentManagers (User_Department) |
| spr_GetMinutesReportMeetingsAllStatus |  | R |  | R |  |
| spr_GetReportSubjectNos | (R) | R | (R) | R | View_Minute, fn_ManagerDepartments then fn_DepartmentManagers (User_Department) |

### Audit (P2P/11)

The writers of Audit_Trail_Master are in the module of the action they record (the matrix shows them there). spr_AddEditAuditTrialLogin and spr_RecordLoginByUserId are in Login and users, spr_SaveSendMail in Notices and mail, spr_GetAppSetting and spr_GetOrganisationSettings in Settings.

| Object | Audit_Trail_Master | Audit_Trail_SqlBackup | Users | Through |
|---|---|---|---|---|
| spr_AddEditAuditTrailSqlBackup |  | W |  |  |
| spr_GetAuditTrailMasterByUserId | R |  | R |  |
| spr_GetAuditTrailSqlBackup |  | R | R |  |

### Settings (P2P/12)

| Object | App_Setting | Audit_Trail_Master | Department | Governance_Change_Log | Roles | Users | Through |
|---|---|---|---|---|---|---|---|
| spr_GetAppSetting | R | R |  |  |  | R |  |
| spr_GetOrganisationSettings | R | R |  |  |  | R |  |
| spr_RecordOrganisationLogo |  | W |  |  | R | R |  |
| spr_SetAppSetting | RW | W | (R) | (W) | R | R | spr_WriteGovernanceChange |
| spr_SetDepartmentManagerRule | RW | W | (R) | (W) | R | R | spr_WriteGovernanceChange |
| spr_SetLogRetentionDays | RW | W |  |  | R | R |  |
| spr_SetOrganisationSettings | RW | W |  |  | R | R |  |

fn_AgendaRoute, fn_AgendaChangeRefusal and the other objects of 12-System-Settings.md that belong to the agenda flow are in Agenda.

### Reset Database (P2P/13)

Taken from 13-Reset-Database.md (spr_sys_ResetDatabase is not part of the script input) and checked against the catalog text (the prechecks, the DELETE and INSERT statements, and the call of spr_sys_SetSmtpDefault). Rows are tables here because the procedure touches 31. W covers the clearing, and for the tables listed in the seed step also the re-created rows.

| Table | spr_sys_ResetDatabase | spr_sys_SetSmtpDefault | Table | spr_sys_ResetDatabase | spr_sys_SetSmtpDefault |
|---|---|---|---|---|---|
| Action_Item | W |  | Governance_Change_Log | W |  |
| Action_Item_Status_History | W (cascade of the Action_Item delete) |  | Meeting | W |  |
| ActionItem_User_Map | W |  | Meeting_Member | W |  |
| Agenda | W |  | Member | W |  |
| Agenda_Status | W |  | Member_Type | W |  |
| Alert_Master | W |  | Minutes | W |  |
| Alert_Type | W |  | Roles | RW |  |
| Alert_User_Map | W |  | SMTP_Master | (W) | W |
| Attendance | W |  | Subject_Type | W |  |
| Audit_Trail_Master | W |  | SysCodeSetting | W |  |
| Audit_Trail_SendMail | W |  | User_Department | W |  |
| Audit_Trail_SqlBackup | W |  | User_Role | W |  |
| Audit_Trial_Login | W |  | Users | RW |  |
| Committee | W |  | Department | W |  |
| Committee_Member | W |  | Designation | W |  |
| Decision_Type | W |  |  |  |  |

Not touched: App_Setting, State_Master, and the source types (13-Reset-Database.md). Through for SMTP_Master: spr_sys_SetSmtpDefault, called inside the reset transaction.

### Governance (P2P/15)

| Object | App_Setting | Audit_Trail_Master | Department | Governance_Change_Log | Roles | User_Department | User_Role | Users | Through |
|---|---|---|---|---|---|---|---|---|---|
| fn_DepartmentActiveOn |  |  | R | R |  |  |  |  |  |
| fn_GovernanceDeptList |  |  |  |  |  | R |  | R |  |
| fn_GovernanceHistoryStart | R | R |  |  |  |  | R |  |  |
| fn_GovernanceMatrixPeople | (R) | (R) | R | (R) | R | (R) | (R) | R | fn_AgendaRoute (App_Setting), fn_GovernanceHistoryStart (Audit_Trail_Master), fn_ReportingPersonOn (Governance_Change_Log), fn_AgendaRoute then fn_DepartmentManagers (User_Department), fn_DepartmentManagersOn then fn_UserRoleOn (User_Role) |
| fn_GovernanceRefusal | (R) | (R) | | | R |  | (R) | R | fn_GovernanceHistoryStart |
| fn_GovernanceRoleHolders |  |  |  |  | R |  | (R) | R | fn_UserRoleOn |
| fn_SettingOn | R |  |  | R |  |  |  |  |  |
| spr_GetGovernanceChangeLog | (R) | (R) |  | R | (R) |  | (R) | R | fn_GovernanceRefusal (Roles), fn_GovernanceRefusal then fn_GovernanceHistoryStart (App_Setting, Audit_Trail_Master, User_Role) |
| spr_GetGovernanceDepartments | (R) | (R) | R | (R) | (R) |  | (R) | (R) | fn_GovernanceRefusal then fn_GovernanceHistoryStart (App_Setting, Audit_Trail_Master, User_Role), fn_DepartmentActiveOn (Governance_Change_Log), fn_GovernanceRefusal (Roles, Users) |
| spr_GetGovernanceLogUsers | (R) | (R) |  | R | (R) |  | (R) | R | fn_GovernanceRefusal (Roles), fn_GovernanceRefusal then fn_GovernanceHistoryStart (App_Setting, Audit_Trail_Master, User_Role) |
| spr_GetGovernanceMatrix | (R) | (R) | (R) | (R) | (R) | (R) | (R) | R | fn_GovernanceMatrixPeople and what it calls |
| spr_GetGovernanceSettings | R | (R) |  | (R) | (R) |  | (R) | (R) | fn_GovernanceHistoryStart (Audit_Trail_Master, User_Role), fn_SettingOn (Governance_Change_Log), fn_GovernanceRefusal (Roles, Users) |
| spr_WriteGovernanceChange |  |  | R | W |  |  |  | R |  |
| spr_WriteGovernanceUserChanges |  |  | R | (W) | R | (R) |  | R | spr_WriteGovernanceChange (Governance_Change_Log), fn_GovernanceDeptList (User_Department) |

### Shared functions

Called by several modules; each is in this table once.

| Object | Roles | User_Department | Users | Through |
|---|---|---|---|---|
| fn_DepartmentManagers | R | R | R | Called by fn_AgendaRoute, fn_AgendaWaitingFor, fn_ManagerDepartments, spr_AddEditAgendaByController, spr_AddEditAgendaByManager, spr_GetAlertMailId, spr_SetManagerAlertRows and others |
| fn_FunctionalUsers | R |  | R | Called by spr_AddEditCommittee, spr_AddEditMeeting, spr_MinutesFinalizeByMeetingId |

### Summary by table

One row per table. The modules are those of the tables above; "through" marks a module that reaches the table only through a called object. Source_Type is touched by no procedure of the matrix.

| Table | Written by (modules) | Read by (modules) |
|---|---|---|
| Action_Item | Agenda, Minutes and Followup, Dashboard and alerts, Reset Database | Login and users (the delete check), Minutes and Followup, Dashboard and alerts, Reports (through) |
| Action_Item_Status_History | Minutes and Followup, Reset Database (cascade) | Login and users (the delete check), Minutes and Followup, Dashboard and alerts, Reports (through) |
| ActionItem_User_Map | Login and users (the delete of a user), Minutes and Followup, Dashboard and alerts, Reset Database | Minutes and Followup, Dashboard and alerts |
| Agenda | Agenda, Approval, Minutes and Followup, Reset Database | Login and users, Masters, Agenda, Approval, Meetings, Minutes and Followup, Notices and mail, Dashboard and alerts, Reports (through) |
| Agenda_Status | Reset Database | Agenda (through), Approval, Reports (through) |
| Alert_Master | Masters, Agenda, Approval, Meetings, Reset Database | Login and users, Agenda, Approval, Meetings, Minutes and Followup, Notices and mail, Dashboard and alerts |
| Alert_Type | Reset Database | Login and users (the delete check), Dashboard and alerts |
| Alert_User_Map | Login and users (through, and the delete of a user), Masters, Agenda, Approval, Meetings, Minutes and Followup, Dashboard and alerts, Reset Database | Login and users, Agenda, Approval, Meetings, Notices and mail, Dashboard and alerts |
| App_Setting | Settings | Agenda, Meetings (through), Minutes and Followup (through), Notices and mail (through), Settings, Governance |
| Attendance | Meetings, Reset Database | Login and users (the delete check), Masters, Meetings, Minutes and Followup (through), Reports (through) |
| Audit_Trail_Master | Agenda, Approval, Minutes and Followup, Settings, Reset Database | Login and users (the delete check), Audit, Settings, Governance |
| Audit_Trail_SendMail | Notices and mail, Reset Database | Login and users (the delete check) |
| Audit_Trail_SqlBackup | Audit, Reset Database | Login and users (the delete check), Audit |
| Audit_Trial_Login | Login and users, Reset Database | Login and users (the delete check) |
| Committee | Masters, Reset Database | Masters, Agenda, Meetings, Minutes and Followup (through), Dashboard and alerts, Reports (through), Login and users (the delete check) |
| Committee_Member | Masters, Reset Database | Login and users (the delete check), Masters, Meetings, Reports (through) |
| Decision_Type | Masters, Reset Database | Login and users (the delete check), Agenda (through), Minutes and Followup (through), Dashboard and alerts, Reports (through) |
| Department | Masters, Reset Database | Login and users, Masters, Agenda, Minutes and Followup (through), Notices and mail (through), Dashboard and alerts, Reports (through), Settings (through), Governance |
| Designation | Masters, Reset Database | Login and users, Meetings (through), Reports |
| Governance_Change_Log | Login and users (through), Masters (through), Settings (through), Governance, Reset Database | Login and users (the delete check), Governance |
| Meeting | Agenda, Meetings, Minutes and Followup, Reset Database | Login and users (through), Masters, Agenda, Approval, Meetings, Minutes and Followup, Dashboard and alerts, Reports |
| Meeting_Member | Meetings, Reset Database | Login and users (the delete check), Masters, Meetings |
| Member | Masters, Reset Database | Login and users (the delete check), Masters, Meetings, Reports (through) |
| Member_Type | Masters, Reset Database | Login and users (the delete check), Masters, Meetings, Reports (through) |
| Minutes | Agenda, Minutes and Followup, Dashboard and alerts, Reset Database | Login and users (the delete check), Masters, Agenda, Meetings (through), Minutes and Followup, Dashboard and alerts, Reports (through) |
| Roles | Reset Database | Login and users, Masters, Agenda, Approval, Meetings, Minutes and Followup, Notices and mail, Dashboard and alerts, Reports, Settings, Governance, Reset Database |
| SMTP_Master | Notices and mail, Reset Database | Notices and mail |
| State_Master | none | Meetings (through), Reports (through) |
| Subject_Type | Masters, Reset Database | Login and users (the delete check), Agenda, Minutes and Followup (through), Reports (through) |
| SysCodeSetting | Reset Database | Reports |
| User_Department | Login and users, Reset Database | Login and users, Masters, Agenda (through), Approval (through), Notices and mail (through), Dashboard and alerts, Reports (through), Governance |
| User_Role | Login and users, Reset Database | Login and users, Agenda (through), Governance |
| Users | Login and users, Reset Database | Every module |

## Drawn from

The catalog of BMMS_Test at step 57 (`modules/dbo.<name>.sql`: the procedures, functions and views named in the matrix; columns.txt and foreign-keys.txt were not needed for a cell), Data-Flow/03-Program-to-Program/01-Login-and-Session.md to 15-Governance-Matrix.md ("Tables read and written" and the Scope of each), Data-Flow/00-Notation.md, Data-Flow/01-Context.md, BMMSBAL/Mail_Mgr.cs and BMMS/Master/SMTPServerConfig.aspx.cs (the callers of the SMTP settings procedures), Database/BMMS-Fix-DepartmentApprovers-Step53.sql, System-Manual/04-Database.md (the Step 53 section and the entry of spr_RerouteWaitingAgendas), Database/README.md (section Step UD1b).
