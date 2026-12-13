# Program to Program: Dashboard and Alerts

- Title: Program to Program: Dashboard and Alerts
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX7 (database step 71 and code: one Reason and one text for each refusal of spr_OpenDashboardActionItem and spr_SaveDashboardActionText: Reason 4 only for an item that does not exist, 38 for a role without the right, 42 for an item outside the acting user's scope: the save diagram and the refusal rows of the Action Items sections of steps 43 and 48, two rule rows); SX2 (code only: "Removed from your list." (D1); the Controller's read-only greyed boxes with the reason as tooltip (D2); one message per open of an alert or a My approvals row (D3)); PS1 (database step 69: spr_RemoveAlertForUser with a result row and Reasons 8 and 38, the Remove text "This item no longer exists."; spr_UpdateAlertByUserId with the acting user and Reason 4; the opened alert with no own row shows nothing; spr_GetAlertMailId and spr_GetAgendaUpdateMailId with the acting user; the subject number covered by the approval; the change record); UI3c (the Agenda Alert panel title without "::"); UI3a (the read-only look row of the Followup page: the panel title without "::"); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); WF2f (the "Tables read and written" tables: fn_AgendaWaitingFor, spr_UpdateAlertByUserId, spr_SaveFollowupConfirmed (steps 46 and 47), spr_UpdateActionItem); UD1d (step 59: the new section "The AMN row: a Manager's new item shown to the other Managers" and the listing rule row of fn_DashboardAlerts); WF2e1 (the new section "The Agenda Alert panel and the Approve and Reject flow, end to end"; two corrections, see the change record); UD1b (step 53): the new section "Handled alert rows: one Manager decides, the others' alerts are closed" and two rows of the UN6c1 and UN6c2a rule tables; MR1 (step 52): Reason 28 in the refusal paths and the rule row for the meeting date in the database; UN6e (step 50): two rows of the Action Items tables (the list is no longer kept in ViewState); FU2a (step 48): the new section "The Action Items card and panel: a confirmed followup is final, the status line, Reopened"; FU1 (step 47): the Followup page (list, Submit, Reopen, status history) in the new section after the UN6d section; UN6d (step 46): the Action Item Details panel Submit and the Followup page saves; UN6c2b (step 45): the summary cards, the Committee filter on every card, the Action Items filters; UN6c2a (step 44): the My approvals panel, the Waiting for me column and the Approve and Reject buttons; UN6c1 (step 43): the Alerts card, the header count and the Action Items card; UN6b (step 42): the Meetings card; the rest not written yet
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX7, based on 264c608 (the parts named under Applies to); SX2, based on 06dc583 (the parts named under Applies to); PS1, based on c3a45bb (the parts named under Applies to); UI3c, based on 26471a2 (the panel title); UI3a, based on 0348409 (one table row); RN1, based on 59d93af (the role name and code); WF2f, based on 3cd5e12 (the four table rows named in Applies to); UD1d, based on 871901c (the AMN section); WF2e1, based on 31c81ab (earlier: UD1b, based on db1d641)
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_OpenDashboardActionItem, spr_SaveDashboardActionText), git diff against 264c608 of BMMS/DashBoard/DashBoard.aspx.cs, Database/README.md section Step SX7; for SX2: git diff against 06dc583 of BMMS/DashBoard/DashBoard.aspx.cs, BMMS/RichTextEditor.cs, BMMS/CSS/bmms-workbench.css (wb-locked), Tests/packs/dashboard (check 6); owner tests of 2026-12-12 (D1, D2, D3 passed); for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (spr_RemoveAlertForUser, spr_UpdateAlertByUserId, spr_GetAlertMailId, spr_GetAgendaUpdateMailId, spr_GenerateSubjectNoByMeetingId), BMMS/DashBoard/DashBoard.aspx.cs, BMMSBAL/AlertMgr.cs and BMMSDAL/AlertDB.cs (git diff against c3a45bb), Tests/packs/dashboard (the Remove text), Database/README.md (section Step PS1); for UI3c: the step's diff (git diff of 26471a2 against the working tree) and Database/README.md section Step UI3c; for UI3a: the step's diff (git diff of 0348409 against the working tree), Database/README.md section Step UI3a, the build checks, the reviewer records, the tester run 2026-12-04_164113 and the owner's tests of 2026-12-04 on BMMS_Test; for WF2f: the module texts of fn_AgendaWaitingFor, fn_DepartmentManagers, spr_UpdateAlertByUserId, spr_UpdateActionItem and spr_SaveFollowupConfirmed in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12, Database/BMMS-Fix-FollowupSave-Step46.sql (the update of the map rows); for step UD1d: Database/BMMS-Fix-ManagerNewItem-Step59.sql (fn_DashboardAlerts read in full, the insert of spr_AddEditAgendaByManager and the move in spr_AddEditAgendaByController) and Database/README.md (section Step UD1d); for step WF2e1: BMMS/DashBoard/DashBoard.aspx.cs (BindAgendaDetails, lnkSource_Click, lnkApproval_Click, btnApprove_Click, btnReject_Click, TryGetAgenda, TryGetApprovalState, GenerateMail, ShowAgendaPanelMessage, ShowItemGone, ShowAlert, ShowCommentCaptions, HandledCaption, btnDeleteAlert_Click, ClearAgendaEditors) and BMMS/DashBoard/DashBoard.aspx (the Agenda Alert panel, its fields and buttons), BMMSBAL/AgendaMgr.cs, MeetingMgr.cs (IsAgendaOpen, RefusalMessage, MeetingChangeReason) and AlertMgr.cs, BMMSDAL/AgendaDB.cs (GetAgendaApprovalState) and AlertDB.cs (GetAlertMailId), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_GetAgendaApprovalState, fn_AgendaWaitingFor, spr_UpdateAgendaByAgendaId, spr_GetAlertMailId, spr_GetMeetingStatusByMeetingId, spr_CheckAgendaFinalizeByMeetingId; parameters.txt for spr_GetDashboardAlerts; indexes.txt for Agenda); no Test script was read; for the two drift corrections: Documents/Audit/DA-20261119-5f8c4fe/Drift-Register.md; for step UD1b: BMMS/DashBoard/DashBoard.aspx and .aspx.cs and BMMS/CSS/bmms-workbench.css (diff), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_DashboardAlerts, spr_SetManagerAlertRows, spr_GetDashboardAlerts, spr_GetAlertCount read), Database/README.md (section Step UD1b), Tests/packs/two-approvers/README.md; for step MR1: BMMSBAL/MeetingMgr.cs (diff: Reason 28 text), Database/README.md (section Step MR1: spr_UpdateAgendaByAgendaId); the Fix script itself was not read line by line; for step UN6e: BMMS/DashBoard/DashBoard.aspx.cs (diff: LoadActionItemGRV, OnPagingAction), Database/README.md (section Step UN6e); for the step FU2a section: BMMS/DashBoard/DashBoard.aspx and .aspx.cs (diff), BMMS/FollowupStatusText.cs, BMMS/Master/Followup.aspx.cs (diff), BMMS/CSS/bmms-workbench.css (diff), Database/BMMS-Fix-DashboardFollowupFinal-Step48.sql (the Reason lines of the three procedures), Database/README.md (section Step FU2a and its Known items), the Test result of step 48 (43 of 43) and the tester run 2026-11-16_181041 as given;
  for the step FU1 section: BMMS/Master/Followup.aspx and .aspx.cs (read in full), BMMSBAL/ActionItemMgr.cs and BMMSDAL/ActionItemDB.cs (diff), Database/README.md (section Step FU1 and its Known items), the Test result of step 47 (95 of 95) and the tester run of 2026-11-16 as given;
  for the step UN6d section: git diff ce7358a 276e402 of BMMS/DashBoard/DashBoard.aspx and .aspx.cs, BMMS/Master/Followup.aspx and .aspx.cs, BMMSBAL/ActionItemMgr.cs, BMMSDAL/ActionItemDB.cs, Database/BMMS-Fix-FollowupSave-Step46.sql (read in full), Database/README.md (section Step UN6d and its Known items), the Test script result of step 46 (56 of 56) and the tester runs of 2026-11-15 as given;
  for the step UN6c2b section: git diff f3cbd7e~1 f3cbd7e of BMMS/DashBoard/DashBoard.aspx and .aspx.cs, BMMS/UserControl/MeetingSummary.ascx and .ascx.cs, BMMSBAL/AgendaMgr.cs and ActionItemMgr.cs, BMMSDAL/AgendaDB.cs,
  Database/BMMS-Fix-DashboardSummary-Step45.sql (read), Database/README.md (section Step UN6c2b and its Known items), the tester run of 2026-11-15 and the owner's tests as given;
  for the step UN6c2a section: BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs (diff; BindAgendaDetails, btnApprove_Click and btnReject_Click read in full),
  BMMS/UserControl/MeetingSummary.ascx and .ascx.cs (diff), BMMSBAL/AgendaMgr.cs and MeetingMgr.cs (diff), BMMSDAL/AgendaDB.cs and MeetingDB.cs (diff),
  Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (all five objects), BMMS-Rollback-AgendaWaitingFor-Step44.sql, BMMS-Test-AgendaWaitingFor-Step44.sql (header, comparison),
  Database/README.md (section Step UN6c2a, Known items), the tester run of 2026-11-14 and the owner's tests as given;
  for the Alerts card, the header count and the Action Items card (step UN6c1): BMMS/DashBoard/DashBoard.aspx and
  DashBoard.aspx.cs (the Alerts and Action Items regions, message constants, lnkActionItem_Click, lnkSource_Click),
  BMMS/MasterPage/Main.Master.cs (alert count), BMMSBAL/AlertMgr.cs and ActionItemMgr.cs, BMMSDAL/AlertDB.cs and
  ActionItemDB.cs (diff), Database/BMMS-Fix-DashboardAlerts-Step43.sql (all objects), BMMS-Rollback-DashboardAlerts-Step43.sql,
  BMMS-Test-DashboardAlerts-Step43.sql (header), Database/README.md (section Step UN6c1), the owner's test result as given;
  for the Meetings card (step UN6b): BMMS/UserControl/MeetingSummary.ascx, .ascx.cs, BMMS/DashBoard/DashBoard.aspx
  (card titles, grid headings), DashBoard.aspx.cs (diff: MeetingSummary1.Reload after Approve and Reject, FormatDate,
  FormatTimeOfDay, AlertDetails), BMMSBAL/MeetingMgr.cs and DepartmentMgr.cs (diff), BMMSDAL/MeetingDB.cs and
  DepartmentDB.cs (diff), Database/BMMS-Fix-DashboardMeetings-Step42.sql (all five objects),
  BMMS-Rollback-DashboardMeetings-Step42.sql, BMMS-Test-DashboardMeetings-Step42.sql (header), Database/README.md
  (section Step UN6b), the owner's test result as given for the step (71 of 71, not re-run)
- To confirm:
- Change record (WF2e1): (1) the Agenda Alert panel and the Approve and Reject flow end to end are new (the section after "My approvals, Waiting for me and the Approve and Reject buttons (step UN6c2a)"); the open CONFIRM point in the Scope and the To confirm line that said they were still to be drawn are closed. (2) Corrected: "The Agenda table has only its primary key ... an index is a later step (UN6e)" was outdated; step 50 (UN6e) created IX_Agenda_MeetingId; the measured numbers are kept as measured on 2026-11-12 and are now said to be taken before the index. (3) Corrected: the row for spr_GetDashboardAlerts in the Alerts table said "Six OUTPUT values" while listing five; it now says five (catalog parameters.txt: @Result, @Reason, @TotalRows, @UnreadCount, @PageShown). The rest of the text is unchanged.

## Scope

This file covers the flow of the Dashboard's Meetings card (step UN6b): how the page asks the database for the
meeting list and the department list, what the procedures decide, and what happens when they refuse. The card
shows the Scheduled and the Completed (last 10) meetings with a status label and, for four roles, four counts
(Items, Approved, Rejected and In progress; before step 45 "Pending" for some roles). Everything is read only: the card writes nothing.

The Alerts card, the header count and the Action Items card (step UN6c1) are in the section "Alerts card, header
count and Action Items card (step UN6c1)" below.

The My approvals panel, the Waiting for me column and the Approve and Reject buttons (step UN6c2a) are in the
section "My approvals, Waiting for me and the Approve and Reject buttons (step UN6c2a)" below.

The summary cards and the Committee filter on every card (step UN6c2b) are in the section "Summary cards and the
Committee filter on every card (step UN6c2b)" below.

The Submit of the Action Item Details panel and the saves of the Followup page (Master/Followup.aspx) (step UN6d) are
in the section "Action Item Details panel and the Followup page saves (step UN6d)" below.

The status line, the "Reopened" chip and the read-only panel of a confirmed followup (step FU2a) are in the section
"The Action Items card and panel: a confirmed followup is final, the status line, Reopened (step FU2a)" below. It
replaces the Action Items parts of the sections of steps 43 and 46 where they differ.

The Agenda Alert panel (what it shows, when Approve and Reject show) and the Approve and Reject flow of the Dashboard from the
open panel to the mail and the finalised-agenda refusal are in the section "The Agenda Alert panel and the Approve and Reject flow,
end to end" below; the rules of the approval itself are in 05-Approval.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| DashBoard/DashBoard.aspx(.cs) | Page | Hosts the user control; after a successful Approve or Reject it calls `MeetingSummary1.Reload()` |
| UserControl/MeetingSummary.ascx(.cs) | User control | Reads the acting user id from `Session["UserId"]`, calls the two BAL methods, builds the filters, titles, columns and messages from the answers |
| CommitteeMgr.GetCommitteeList(1) | BAL | The active committees for the Committee drop-down |
| DepartmentMgr.GetDashboardDepartments, DepartmentDB.GetDashboardDepartments | BAL, DAL | Call spr_GetDashboardDepartments; return the table and the refusal Reason |
| MeetingMgr.GetDashboardMeetings, MeetingDB.GetDashboardMeetings | BAL, DAL | Call spr_GetDashboardMeetings; return the table, the Reason, StatisticsShown and ActingRoleCode |
| spr_GetDashboardMeetings | Procedure | Reads role and departments of the acting user, checks the two filters, lists the meetings and counts the items |
| spr_GetDashboardDepartments | Procedure | Lists the departments of a Manager or a User |
| fn_MeetingDashboardState, fn_UserDepartmentScope, fn_AgendaStatusGroup | Inline table functions | The one definition of the status colour, of a user's departments and of the item groups |

## Main flow

```mermaid
sequenceDiagram
    participant U as Any signed-in role
    participant P as DashBoard.aspx
    participant C as MeetingSummary.ascx.cs
    participant B as DepartmentMgr and MeetingMgr
    participant D as DepartmentDB and MeetingDB
    participant SD as spr_GetDashboardDepartments
    participant SM as spr_GetDashboardMeetings

    U->>P: opens the Dashboard (or changes a drop-down)
    P->>C: Page_Load on first load, Filter_Changed, Reload after Approve or Reject
    C->>B: GetDashboardDepartments(acting user id)
    B->>D: acting user id
    D->>SD: ActingUserId
    SD-->>D: departments with Result and Reason
    D-->>C: department table and Reason
    C->>B: GetDashboardMeetings(acting user id, committee id, department id)
    B->>D: three values
    D->>SM: ActingUserId, CommitteeId, DepartmentId
    SM-->>D: rows plus Reason, StatisticsShown, ActingRoleCode
    D-->>C: meeting table, Reason, StatisticsShown, role code
    C->>C: role table picks the drop-downs, titles and last column header
    C-->>P: Scheduled grid, Completed grid, subtitle and title
    P-->>U: the Meetings card
    alt Reason 8 - acting user missing or inactive
        SM-->>C: no rows, Reason 8
        C-->>U: "The meeting list is not available: your account is not active. Sign in again."
    else Reason 4 - role outside the six, committee not found, department not the user's
        SM-->>C: no rows, Reason 4
        C-->>U: "The meeting list is not shown for this choice." and the choices
    else a database error, timeout, no free connection or no memory
        C-->>U: failure message, filters hidden
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Role (any) | DashBoard.aspx | Opens the page, or picks a committee or department | The two drop-downs post back on every change |
| DashBoard.aspx | MeetingSummary | Page_Load on the first load; Reload() after Approve or Reject | Reload() is called after the approval is saved and the mail result is shown |
| MeetingSummary | DepartmentMgr.GetDashboardDepartments | Acting user id | Read again on every load; Reason 4 for the roles that have no department list is not an error here, the list is simply not used |
| DepartmentMgr / DepartmentDB | spr_GetDashboardDepartments | @ActingUserId | OUTPUT @Result and @Reason are turned into one Reason number |
| spr_GetDashboardDepartments | DepartmentDB | DepartmentId, DepartmentName, IsHome | Home department first, then by name; only for Manager and User |
| MeetingSummary | MeetingMgr.GetDashboardMeetings | Acting user id, committee id (0 = all), department id (0 = all of the user's) | A chosen department that is no longer in the user's list falls back to 0 before the call |
| MeetingMgr / MeetingDB | spr_GetDashboardMeetings | @ActingUserId, @CommitteeId, @DepartmentId | Four OUTPUT values (five since step 44: @WaitingShown) |
| spr_GetDashboardMeetings | MeetingDB | Rows with MeetingId, CommitteeName, MeetingNo, MeetingDate, MeetingTime, AgendaSubmissionDate, ListCode, StateCode, StateLabel, Items, Approved, Rejected, Pending (and, since step 44, WaitingForMe); @Reason, @StatisticsShown, @ActingRoleCode (and, since step 44, @WaitingShown) | ListCode S or C; the counts are NULL when the statistics are not shown |
| MeetingDB | MeetingSummary | Table, Reason, StatisticsShown, ActingRoleCode | StatisticsShown is true only when the Reason is 0 and the procedure said 1 |
| MeetingSummary | DashBoard.aspx (the card) | The two grids, the subtitle, the card title, the messages | The role code from the procedure picks the view in the role table, not the session role |
| spr_GetDashboardMeetings | MeetingSummary | Reason 8 | Refusal: acting user missing, 0 or inactive |
| spr_GetDashboardMeetings | MeetingSummary | Reason 4 | Refusal: a role outside admin, controller, manager, user, mgmt, executive; a committee that does not exist; a department that is not one of a Manager's or a User's, or any department for another role |

## Refusal paths

| Reason | Raised by | Meaning | Message the card shows |
|---|---|---|---|
| 8 | spr_GetDashboardMeetings, spr_GetDashboardDepartments | The acting user is missing, 0 or not active | "The meeting list is not available: your account is not active. Sign in again." |
| 4 | spr_GetDashboardMeetings | Role outside the six; committee id that does not exist (or below 0); department id for a role other than Manager and User, not one of the user's departments, or below 0 | "The meeting list is not shown for this choice." followed by the filters that are shown: "Choose All committees or All my departments." (both filters), "Choose All committees." (committee only), "Choose All my departments." (department only), or with no filter shown "The meeting list is not shown for your role." (this last text replaces the first sentence) |
| 4 | spr_GetDashboardDepartments | The role is not Manager or User | None: the page does not use the list, the Committee drop-down and the titles follow the role table |
| (none) | The page | A database error (written to the error log), or SqlException -2, 8645 or 701, no free connection in the pool in time, or an OutOfMemoryException on the web server | "The meeting list could not be loaded. Reload the page to try again." For the timeout and memory cases: "The server is busy and the meeting list could not be loaded. Wait a moment, then reload the page." After any failure no filter, no subtitle and the title "Meetings" are shown; the alerts still load |
| (none) | The page | Session["UserId"] missing or not a number | The Reason 8 text, no filters |

A refused call returns the same columns with no rows. The role code of an active user is returned even when a
filter is refused, so the page can word its message by the role.

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Who may call, and which role gets which statistics (Controller, Management, Manager, User: yes; Executive: yes since step 45, read-only; Admin: no) | MeetingSummary.ascx.cs reads StatisticsShown from the answer | spr_GetDashboardMeetings (role read from Users and Roles for an active user; @StatisticsShown) |
| Scheduled means the meeting date is today or later, or there is no date (today is the database server's date) | none | fn_MeetingDashboardState (IsScheduled) |
| Status colour and label, the first rule that fits: grey (minutes F or C), red (date before today), green (agenda not Open), orange (submission date before today), blue | MeetingSummary.StateCssClass turns the colour name into the chip class | fn_MeetingDashboardState (StateCode, StateLabel) |
| A user's departments: open User_Department rows and the home department | none | fn_UserDepartmentScope |
| The groups: approved ACA, rejected AMR and ACR, in progress AC and AMA, other (AF and any other code, counted in Items only) | none | fn_AgendaStatusGroup |
| Every scheduled meeting, no cap; the last 10 completed meetings, newest first, for every role | Rows() splits the table by ListCode | spr_GetDashboardMeetings (TOP 10, ORDER BY date, time, id) |
| Manager and User: a completed meeting only with an item of their department(s); counts over those items | none | spr_GetDashboardMeetings (@Dept from fn_UserDepartmentScope) |
| Filters checked against the user's scope | Department fallback to 0 when no longer listed (LoadMeetings) | spr_GetDashboardMeetings (Reason 4) |
| What each role sees: Committee drop-down, Department drop-down (Manager with two or more departments), subtitle, card titles, last column header ("In progress" for every role since step 45; before, "In progress" for the User and "Pending" for the others; the User has the Committee drop-down since step 45) | MeetingSummary.ascx.cs: RoleViews (one place), ShowTitles, BindCommittees, BindDepartments | spr_GetDashboardDepartments gives the departments |
| Counts follow an Approve or Reject | DashBoard.aspx.cs calls MeetingSummary1.Reload() after a successful approve and reject | none |
| Messages and the server-busy test | MeetingSummary.ascx.cs: the five message constants, IsServerBusy, ShowFailure | none |

## Tables read and written

Read only; the card writes nothing.

| Object | Reads |
|---|---|
| spr_GetDashboardMeetings | Users and Roles (the acting user's role), Committee, Meeting, Agenda, and User_Department and Users again through fn_UserDepartmentScope |
| spr_GetDashboardDepartments | Users, Roles, User_Department (through fn_UserDepartmentScope), Department |
| fn_MeetingDashboardState | Meeting |
| fn_UserDepartmentScope | User_Department, Users |
| fn_AgendaStatusGroup | Agenda |
| CommitteeMgr.GetCommitteeList(1) | The active committees for the drop-down (its own procedure, not read for this file) |

Measured on BMMS_Test on 2026-11-12 (17 meetings, 66 items, warm runs), before step 50 (UN6e) created the index below:
373 logical reads for the Controller, 405 for a Manager with one department, 613 for a Manager with two, 404 for a
User, no physical reads, 7 to 33 ms elapsed. At that time the Agenda table had only its primary key, so the counts
scanned it once per listed meeting. Since step 50 (UN6e) the table has the nonclustered index IX_Agenda_MeetingId, with
MeetingId as its key and DepartmentId and AgendaStatusCode as included columns (catalog of BMMS_Test at step 57,
indexes.txt). The numbers above were not measured again after the index.

## Alerts card, header count and Action Items card (step UN6c1)

Added in step UN6c1 (database step 43). Both cards and the header count read through the acting user id
(`Session["UserId"]`); the page never sends a role. The procedures read the role from Users and Roles, so a changed
page or a forged post-back cannot widen what a person sees.

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| DashBoard/DashBoard.aspx(.cs) | Page | Alerts card (`LoadAlertGRV`, the three links, paging, `lnkSource_Click`, Remove from my list), Action Items card (`LoadActionItemGRV`, open, Submit), `RefreshHeaderCount` |
| MasterPage/Main.Master(.cs) | Master page | The header "Alerts (n)": `OnPreRender` on a full page load, `RefreshAlertCount()` when the Dashboard asks |
| AlertMgr, AlertDB | BAL, DAL | GetDashboardAlerts, GetAlertCount, RemoveAlertForUser; UpdateAlertByUserId (marks an opened alert read; since step 69 with the session user as acting user and a result row) |
| ActionItemMgr, ActionItemDB | BAL, DAL | GetDashboardActionItems, OpenDashboardActionItem, SaveDashboardActionText |
| spr_GetDashboardAlerts, spr_GetAlertCount, spr_RemoveAlertForUser | Procedures | One page of the alert list; the unread count; the removal of one row of the acting user |
| spr_GetDashboardActionItems, spr_OpenDashboardActionItem, spr_SaveDashboardActionText | Procedures | The list, the opening (read row) and the save of the action text, each by the scope rule |
| fn_DashboardAlerts, fn_DashboardActionItems | Inline table functions | The one listing rule of the alerts and the one scope rule of the action items |

### Main flow

```mermaid
sequenceDiagram
    participant U as Signed-in role
    participant P as DashBoard.aspx.cs
    participant M as Main.Master.cs
    participant B as AlertMgr and ActionItemMgr
    participant SA as spr_GetDashboardAlerts
    participant SC as spr_GetAlertCount
    participant SI as spr_GetDashboardActionItems
    participant SO as spr_OpenDashboardActionItem
    participant SS as spr_SaveDashboardActionText

    U->>P: opens the Dashboard, or clicks Recent, Unread or All
    P->>B: GetDashboardAlerts(acting user id, mode R/U/A, page)
    B->>SA: ActingUserId, Mode, PageNo
    SA-->>B: one page of 10 rows, TotalRows, UnreadCount, PageShown
    B-->>P: table and Reason
    P->>M: RefreshAlertCount() on a postback
    M->>B: GetAlertCount(acting user id)
    B->>SC: ActingUserId
    SC-->>M: UnreadCount
    M-->>U: header "Alerts (n)"
    P->>B: GetDashboardActionItems(acting user id)
    B->>SI: ActingUserId
    SI-->>P: the whole list with ReadStatus and IsOverdue
    P-->>U: Alerts card and Action Items card
    U->>P: opens an action item
    P->>B: OpenDashboardActionItem(acting user id, item id)
    B->>SO: ActingUserId, ActionItemId
    SO-->>P: the item row, the person's read row written
    U->>P: Submit in the Action Item Details panel
    P->>B: SaveDashboardActionText(acting user id, item id, text)
    B->>SS: ActingUserId, ActionItemId, ActionText
    alt Reason 38 - Management, Executive, Admin (since step 71, before it Reason 4)
        SS-->>P: nothing saved
        P-->>U: "You can read this action item. Your role cannot change it. Nothing was saved."
    else Reason 42 - an item outside the scope (since step 71, before it Reason 4)
        SS-->>P: nothing saved
        P-->>U: "You cannot change this action item: it is not an item of your departments, or its minutes are not finalized. Nothing was saved."
    else Reason 4 - the item does not exist
        SS-->>P: nothing saved
        P-->>U: "This action item no longer exists. Nothing was saved."
    else Reason 8 - acting user missing or inactive
        SS-->>P: nothing saved
        P-->>U: "Your account is not active. Nothing was saved. Sign in again."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Role (any) | DashBoard.aspx | Opens the page, or clicks Recent, Unread, All, a page number, an alert, an item, Remove from my list or Submit | The mode and the page number are kept in ViewState; the procedure checks both |
| DashBoard.aspx | AlertMgr.GetDashboardAlerts | Acting user id, mode (R, U or A), page number | Only the page shown is read; Recent is the default |
| AlertMgr / AlertDB | spr_GetDashboardAlerts | @ActingUserId, @Mode, @PageNo | Five OUTPUT values: @Result, @Reason, @TotalRows, @UnreadCount, @PageShown |
| spr_GetDashboardAlerts | AlertDB | Rows with AlertUserId, AlertId, ReadStatus, SourceType, SourceTypeId, AlertTypeName, CommitteeName, DepartmentName, DisplayText, EventOn, ActorName, ActorLogin | Newest event first, 10 to a page (ROW_NUMBER, compatibility level 100) |
| DashBoard.aspx | Main.Master.RefreshAlertCount | A call, after the alert list is reloaded on a postback (Approve, Reject, Remove, the links, paging) and after an alert was opened | Not on the first load of the page: the master reads the count in `OnPreRender` |
| Main.Master | AlertMgr.GetAlertCount | Acting user id | A Reason other than 0 or an exception: the header shows "Alerts" without a number, and the error log holds the cause |
| AlertMgr / AlertDB | spr_GetAlertCount | @ActingUserId | OUTPUT @Result, @Reason, @UnreadCount, by fn_DashboardAlerts |
| DashBoard.aspx | AlertMgr.UpdateAlertByUserId | Acting user id, alert id | Marks the opened alert read; only the row of that user |
| DashBoard.aspx | AlertMgr.RemoveAlertForUser | Acting user id, the alert row id from the hidden field | StatusId 0 on the person's own row, nothing deleted |
| DashBoard.aspx | ActionItemMgr.GetDashboardActionItems | Acting user id | The whole list comes back and the links Show All, Read and Unread filter it in the page; since step UN6e it is not kept in ViewState, and paging reads it again with the acting user and the filters |
| ActionItemMgr / ActionItemDB | spr_GetDashboardActionItems | @ActingUserId | OUTPUT @Result, @Reason; rows newest meeting first |
| DashBoard.aspx | ActionItemMgr.OpenDashboardActionItem | Acting user id, action item id | Writes the person's own read row (creates it when missing, never a second); nothing of the item changes |
| DashBoard.aspx | ActionItemMgr.SaveDashboardActionText | Acting user id, action item id, the action text | Writes Action_Item.ActionText only, inside the scope |

### Refusal paths

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 8 | spr_GetDashboardAlerts, spr_GetAlertCount, spr_RemoveAlertForUser (until step 69), spr_GetDashboardActionItems, spr_OpenDashboardActionItem, spr_SaveDashboardActionText | The acting user is missing, 0 or inactive; no rows, nothing changes | Alerts: "The alerts are not available: your account is not active. Sign in again."; Action Items: "The action items are not available: your account is not active. Sign in again."; Submit: "Your account is not active. Nothing was saved. Sign in again."; the header: "Alerts" without a number |
| 4 | spr_GetDashboardAlerts | A mode other than R, U or A, or a page number below 1 | "The alerts could not be loaded. Reload the page to try again." (the page only sends R, U or A) |
| 4 | spr_RemoveAlertForUser | The alert row is another user's, or does not exist | "This item no longer exists." (since step 69, PS1; until then "This alert is not in your list."). A removal that succeeds shows "Removed from your list." (success; since step SX2, D1; before it no message) |
| 8, 38 | spr_RemoveAlertForUser, spr_UpdateAlertByUserId (since step 69) | The acting user is missing, 0, NULL or inactive (8), or the role is not allowed (38; the Dashboard allows every role, so this is not reached today); nothing changes | The refusal text: "Your session is no longer valid. Please log in again." (8), or the role text (38) |
| 4 | spr_UpdateAlertByUserId (since step 69) | The acting user has no row of the opened alert | None: the item is shown as it is. "This item no longer exists." comes only when the item itself is not found. Since step SX2 (D3) `lnkSource_Click` and `lnkApproval_Click` write one message, once, at the end: the refusal text of Reason 8 or 38 when there is one, otherwise "This item no longer exists." when the item is not found (before SX2 the not-found text was written first and then replaced by the refusal text in the same box) |
| 4 | spr_GetDashboardActionItems | A role without the card (Executive, Admin, the system account) | None: the page hides the Action Items card; the Alerts card, the Meetings card and the header are not touched |
| 38 | spr_OpenDashboardActionItem (since step 71; before it Reason 4) | A role without the card (Executive, Admin); no row, nothing written | "Your role has no action items." The panels are closed as for an item that is gone |
| 4 | spr_OpenDashboardActionItem | The action item does not exist (since step 71 only this); no row, nothing written | "This item no longer exists." (`ShowItemGone`) |
| 42 | spr_OpenDashboardActionItem (step 71; before it Reason 4) | The item exists but is outside the acting user's scope (fn_DashboardActionItemScope); no row, nothing written | "This action item is not in your list: it is not an item of your departments, or its minutes are not finalized. Nothing was changed." The panels are closed |
| 38 | spr_SaveDashboardActionText (since step 71; before it Reason 4) | Management, Executive or Admin; nothing saved | "You can read this action item. Your role cannot change it. Nothing was saved." |
| 4 | spr_SaveDashboardActionText | The action item does not exist (since step 71 only this); nothing saved | "This action item no longer exists. Nothing was saved." |
| 42 | spr_SaveDashboardActionText (step 71; before it Reason 4) | The item exists but is outside the acting user's scope; nothing saved | "You cannot change this action item: it is not an item of your departments, or its minutes are not finalized. Nothing was saved." Until step 71 Reasons 38, 4 and 42 were one Reason 4 with "You cannot change this action item: your role can only read it, or it is not an item of your department. Nothing was saved."; the page keeps that text for a Reason it does not know |
| (none) | The page | A database error, a timeout, no free connection or no memory | Alerts: "The alerts could not be loaded. Reload the page to try again." or, when the server is busy, "The server is busy and the alerts could not be loaded. Wait a moment, then reload the page."; the same two for the Action Items card ("The action items ..."); a failed Remove: "The alert could not be removed from your list. Try again."; a failed save: "The action text could not be saved. Nothing was saved. Try again." (busy: "The server is busy and the action text could not be saved. Nothing was saved. Wait a moment, then try again."). The grid and its pager are hidden |

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Who sees which alert: the Admin role none of the functional types (eleven before step 59, twelve with AMN); a Controller not ACA and ACR; a Manager not AMA and AMR, except an AMN row (step 59, see "The AMN row" below); removed rows (StatusId 0) never; since step 53 a row marked as handled is listed whatever its type, under All only (see "Handled alert rows" below) | DashBoard.aspx.cs only displays | fn_DashboardAlerts |
| Recent: every unread alert and the read ones whose event date is today or in the seven days before (database server date); Unread; All | AlertMode in ViewState (R by default), `AlertMode_Click` | spr_GetDashboardAlerts (@Mode, @From) |
| Event date and person of an alert (entry, decision, edit more than one minute after a decision, or no recorded approver: a dash) | `ActorName` shows a dash when empty | fn_DashboardAlerts (EventOn, ActorUserId) |
| A page of 10, the page after the last gives the last | `AllowCustomPaging`, `VirtualItemCount` | spr_GetDashboardAlerts (ROW_NUMBER, @PageShown) |
| The header count | Main.Master.cs `ShowAlertCount`, `RefreshAlertCount`; DashBoard.aspx.cs `RefreshHeaderCount` | spr_GetAlertCount |
| Remove from my list: only the person's own row | `hdnAlertUserId` carries the row id | spr_RemoveAlertForUser |
| Action Items scope: not confirmed; Controller and Management every item; Manager and User the items of their departments whose minutes are finalised or confirmed; Executive and Admin none | `cardActionItems` hidden on Reason 4 | fn_DashboardActionItems, spr_GetDashboardActionItems |
| Unread for a person without a read row; opening creates the row | `LoadActionItemGRV`, bold row | spr_OpenDashboardActionItem, fn_DashboardActionItems (ReadStatus) |
| Overdue: due date before the database server's date and the item neither complied nor confirmed | `IsOverdue` shows the red chip | fn_DashboardActionItems (IsOverdue) |
| Who may change the action text: Controller, Manager and User, inside the scope | `ActionItemReadOnlySaveMessage`, `ActionItemOutOfScopeSaveMessage`, `ActionItemGoneSaveMessage` (step SX7) and the other save messages | spr_SaveDashboardActionText (Reasons 38, 42, 4) |
| No functional mail for the Admin role | none | spr_GetAlertMailId, spr_GetAgendaUpdateMailId |

### Tables read and written

| Object | Reads | Writes |
|---|---|---|
| fn_DashboardAlerts | Alert_User_Map, Alert_Master, Users, Roles, Alert_Type, Committee, Department, Agenda | none |
| spr_GetDashboardAlerts, spr_GetAlertCount | Users, and the rows of fn_DashboardAlerts | none |
| spr_RemoveAlertForUser | Users, Roles (fn_ActingUserRefusal, step 69), Alert_User_Map | Alert_User_Map (StatusId 0) |
| fn_DashboardActionItems | Users, Roles, Action_Item, Minutes, Agenda, Decision_Type, Meeting, Committee, Department, ActionItem_User_Map, and User_Department through fn_UserDepartmentScope | none |
| spr_GetDashboardActionItems | Users, Roles, and the rows of fn_DashboardActionItems | none |
| spr_OpenDashboardActionItem | Users, Roles, and fn_DashboardActionItems | ActionItem_User_Map (the person's own row: ReadStatus 1, row created when missing) |
| spr_SaveDashboardActionText | Users, Roles, and fn_DashboardActionItems | Action_Item (ActionText) |
| spr_UpdateAlertByUserId | Users and Roles (fn_ActingUserRefusal, step 69), Alert_User_Map (locked) | Alert_User_Map (the acting user's rows of the alert marked read) |
| spr_GetAlertMailId, spr_GetAgendaUpdateMailId | as before (the Admin role is left out of the addresses); since step 69 Users and Roles for the acting user (no rows when refused) | none |

Drawn from (UN6c1): BMMS/DashBoard/DashBoard.aspx and .aspx.cs, BMMS/MasterPage/Main.Master.cs, BMMSBAL/AlertMgr.cs
and ActionItemMgr.cs (diff), BMMSDAL/AlertDB.cs and ActionItemDB.cs (diff), Database/BMMS-Fix-DashboardAlerts-Step43.sql
(all objects), BMMS-Rollback-DashboardAlerts-Step43.sql, BMMS-Test-DashboardAlerts-Step43.sql (header), Database/README.md
(section Step UN6c1), the owner's test result as given (128 numbered checks passed; owner's tests passed).

## My approvals, Waiting for me and the Approve and Reject buttons (step UN6c2a)

Added in step UN6c2a (database step 44). One database function, fn_AgendaWaitingFor, is the only rule for who may
approve or reject an agenda item; four things read it, so they always agree: the My approvals panel
(spr_GetDashboardApprovals), the Waiting for me column of the Scheduled list (spr_GetDashboardMeetings), the
Approve and Reject buttons and the check before a decision (spr_GetAgendaApprovalState) and the approval itself
(spr_UpdateAgendaByAgendaId). The page sends the acting user id (`Session["UserId"]`), the committee and department
last chosen at the top, and a page number; the role is read from the database. Every caller passes the database
server's date to the function.

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| DashBoard/DashBoard.aspx(.cs) | Page | The panel (`LoadApprovals`, paging, `lnkApproval_Click`), the buttons (`BindAgendaDetails`, `TryGetApprovalState`), the checks in `btnApprove_Click` and `btnReject_Click`, the panel message (`ShowAgendaPanelMessage`) |
| UserControl/MeetingSummary.ascx(.cs) | User control | Gives the page the filters (`CommitteeId`, `DepartmentId`, event `FiltersChanged`); the Waiting for me column from the answer of `GetDashboardMeetings` |
| AgendaMgr, AgendaDB | BAL, DAL | `GetDashboardApprovals`, `GetAgendaApprovalState` (the flags are true only when the Reason is 0); `UpdateAgendaByAgendaId` (as before) |
| MeetingMgr, MeetingDB | BAL, DAL | `GetDashboardMeetings` with the extra output `WaitingShown` |
| spr_GetDashboardApprovals, spr_GetAgendaApprovalState | Procedures | The panel rows (a page of 10); the four flags of one item |
| spr_GetDashboardMeetings | Procedure | The column WaitingForMe (last) and `@WaitingShown` |
| spr_UpdateAgendaByAgendaId | Procedure | Approve and Reject; its test "may this user act" reads the function |
| fn_AgendaWaitingFor | Inline table function | The one rule (CanApprove, CanReject, AgendaOpen, DateOpen, IsWaiting) |

### Main flow

```mermaid
sequenceDiagram
    participant U as Controller or Manager
    participant P as DashBoard.aspx.cs
    participant C as MeetingSummary.ascx.cs
    participant B as AgendaMgr and MeetingMgr
    participant SP as spr_GetDashboardApprovals
    participant SM as spr_GetDashboardMeetings
    participant SS as spr_GetAgendaApprovalState
    participant SU as spr_UpdateAgendaByAgendaId
    participant F as fn_AgendaWaitingFor

    U->>P: opens the Dashboard, or changes the Committee or Department drop-down
    P->>C: filters (committee id, department id)
    C->>B: GetDashboardMeetings(acting user id, filters)
    B->>SM: ActingUserId, CommitteeId, DepartmentId
    SM->>F: user id, database server date
    F-->>SM: items with IsWaiting
    SM-->>C: Scheduled rows with WaitingForMe, WaitingShown
    P->>B: GetDashboardApprovals(acting user id, committee id, department id, page)
    B->>SP: ActingUserId, CommitteeId, DepartmentId, PageNo
    SP->>F: user id, database server date
    F-->>SP: items with IsWaiting
    SP-->>P: a page of 10 rows, TotalRows, PageShown
    P-->>U: My approvals (n), the Scheduled list with Waiting for me
    U->>P: clicks an item in My approvals
    P->>B: UpdateAlertByUserId(acting user id, alert id of the row)
    P->>B: GetAgendaApprovalState(acting user id, agenda id)
    B->>SS: ActingUserId, AgendaId
    SS->>F: user id, database server date
    F-->>SS: CanApprove, CanReject
    SS-->>P: CanApprove, CanReject, AgendaOpen, DateOpen
    P-->>U: the Agenda Alert panel with or without Approve and Reject
    U->>P: Approve or Reject
    P->>B: GetAgendaApprovalState again (the date)
    P->>B: UpdateAgendaByAgendaId(item, action word, acting user id)
    B->>SU: parameters
    SU->>F: user id, database server date
    F-->>SU: the item's row, CanApprove or CanReject
    SU-->>P: Result 1
    P->>P: mail, then the lists load again (panel, Alerts card, Meetings card)
    P-->>U: the panel without the item, new counts
    alt Reason 14 - the rule does not allow it
        SU-->>P: Result 0, Reason 14
        P-->>U: "You cannot approve or reject this agenda item at its current stage ([status name]). Reload the Dashboard to see its current state."
    else Reason 28 - a Manager, meeting date passed (step 52, rarely reached)
        SU-->>P: Result 0, Reason 28
        P-->>U: "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized."
    else the meeting date has passed (DateOpen 0)
        SS-->>P: DateOpen 0
        P-->>U: "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized."
    else the state cannot be read
        SS-->>P: Reason other than 0, or an error
        P-->>U: "The item could not be checked, so nothing was changed. Try again."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller or Manager | DashBoard.aspx | Opens the page, changes a drop-down, clicks a row, Approve, Reject, a page number | A change of the drop-downs reloads the panel from page 1 (`FiltersChanged`) |
| MeetingSummary | DashBoard.aspx | Committee id and department id as the last load of the Meetings card used them | Kept in the control's ViewState; the procedures check them again |
| DashBoard.aspx | AgendaMgr.GetDashboardApprovals | Acting user id, committee id, department id, page number | Called on the first load, on paging, after a filter change and after every Approve, Reject and row click |
| AgendaMgr / AgendaDB | spr_GetDashboardApprovals | @ActingUserId, @CommitteeId, @DepartmentId, @PageNo | OUTPUT @Result, @Reason, @TotalRows, @PageShown |
| spr_GetDashboardApprovals | fn_AgendaWaitingFor | User id, database server date | Rows with IsWaiting = 1 only, then the committee and department filters; newest meeting first |
| spr_GetDashboardApprovals | DashBoard.aspx | RowNo, AgendaId, AgendaNo, SubjectNo, ShortText, AgendaStatusCode, CommitteeId, CommitteeCode, CommitteeName, MeetingId, MeetingNo, MeetingDate, DepartmentId, DepartmentName, AlertId | The title shows "My approvals ([n])" from TotalRows; the page number shown is the one the server answers with |
| DashBoard.aspx | AlertMgr.UpdateAlertByUserId | Acting user id, the alert id of the row | Only when the row has an alert; marks the acting user's own row read; the Alerts card and the header count follow |
| DashBoard.aspx | AgendaMgr.GetAgendaApprovalState | Acting user id, agenda id | Read when an item is opened and again before Approve and Reject |
| spr_GetAgendaApprovalState | fn_AgendaWaitingFor | User id, database server date | CanApprove and CanReject; AgendaOpen and DateOpen are worked out in the procedure from the item's meeting |
| spr_GetAgendaApprovalState | DashBoard.aspx | CanApprove, CanReject, AgendaOpen, DateOpen | The page shows Approve and Reject only when CanApprove and AgendaOpen are both 1, and, if DateOpen is 0, the meeting-date message instead |
| DashBoard.aspx | AgendaMgr.UpdateAgendaByAgendaId | The item, the action word (Manager or Controller), acting user id | Called only after the state says the date is open; the procedure decides who may act |
| spr_UpdateAgendaByAgendaId | fn_AgendaWaitingFor | User id, database server date | A Manager's row must allow CanApprove; a Controller's row CanApprove for Approved and CanReject for Rejected |
| MeetingSummary | DashBoard.aspx | Scheduled rows with WaitingForMe, WaitingShown | The column shows the count and is empty where it is 0; it is shown only when WaitingShown is 1 |

### Refusal paths

| Reason | Raised by | Meaning | What the page shows |
|---|---|---|---|
| 12 | spr_GetDashboardApprovals, spr_GetAgendaApprovalState | The acting user is the protected system account (checked as a system account, before the role) | The panel is hidden; the item opens read-only with no message for the system account |
| 8 | spr_GetDashboardApprovals, spr_GetAgendaApprovalState | The acting user is missing, 0 or inactive | Panel: "The approvals are not available: your account is not active. Sign in again."; item: read-only with "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again." (Controller or Manager) |
| 4 | spr_GetDashboardApprovals | A role other than Controller and Manager; an unknown or negative committee; a department for a Controller or one that is not the Manager's; a page below 1 | A role without the panel: the panel is hidden. A person who has the panel and a refused filter: "The approvals cannot be shown for this choice." followed by the hint of the page (since step 45: " Choose All committees." or, where the Department drop-down is shown, " Choose All committees or All my departments."; an inactive committee is refused too) |
| 4 | spr_GetAgendaApprovalState | The item does not exist | The item is gone ("This item no longer exists." as for the other opens) |
| 14 | spr_UpdateAgendaByAgendaId | The acting user may not approve or reject the item by the function (ReasonDetail the status name) | "You cannot approve or reject this agenda item at its current stage ([status name]). Reload the Dashboard to see its current state." |
| 28 | spr_UpdateAgendaByAgendaId | Step 52: a Manager's approve or reject after the meeting date; nothing saved, no alert, no mail (the page's own meeting-date check normally stops it first) | "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." |
| 5 | spr_UpdateAgendaByAgendaId | The agenda is finalised | The existing finalised-agenda message |
| (none) | The page | DateOpen is 0 | In the panel: "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." above the buttons; before a decision, the same text in the page's message box and nothing is saved |
| (none) | The page | The state cannot be read before a decision | "The item could not be checked, so nothing was changed. Try again." |
| (none) | The page | The panel cannot be loaded (error, timeout, no memory) | "The approvals could not be loaded. Reload the page to try again." or "The server is busy and the approvals could not be loaded. Wait a moment, then reload the page."; since step 45 the heading reads "My approvals (-)" with a dash and the hidden text "count not available" (before, no count) |

A refused call returns the same columns with no rows and changes nothing.

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Who may decide an item: a Manager an item at AC of whose department he is an active Manager, not the creator (since step 53, UD1b; before: routed to him by the creator's manager or an alert row of the item, also one he removed from his list); a Controller approves at AMA and rejects at AC or AMA; no one else; not the system account or an inactive user | none | fn_AgendaWaitingFor (CanApprove, CanReject) |
| What waits for a person: CanApprove, agenda Open, meeting date today or later (or no date) | none | fn_AgendaWaitingFor (IsWaiting, AgendaOpen, DateOpen) |
| The date is the database server's | none | `CAST(GETDATE() AS DATE)` in spr_GetDashboardApprovals, spr_GetAgendaApprovalState and spr_GetDashboardMeetings, passed to the function |
| The My approvals rows: IsWaiting, committee, department, newest meeting first, 10 to a page | `LoadApprovals`, `OnPagingApprovals` | spr_GetDashboardApprovals |
| Which roles have the panel: Controller and Manager | `cardApprovals.Visible` from the Reason | spr_GetDashboardApprovals (Reason 4 for the rest) |
| Waiting for me: Scheduled meetings only, Controller and Manager; for a Manager within the chosen department | `grvScheduled.Columns[WaitingColumn].Visible` from WaitingShown; `WaitingText` | spr_GetDashboardMeetings (WaitingForMe, @WaitingShown) |
| Approve and Reject shown: CanApprove and the agenda Open | `BindAgendaDetails` (controller and manager cases) | spr_GetAgendaApprovalState |
| Meeting date passed: read-only item and the message inside the panel; no decision | `BindAgendaDetails`, `ShowAgendaPanelMessage`, `btnApprove_Click`, `btnReject_Click` | spr_GetAgendaApprovalState (DateOpen). Since step 52 the approval procedure checks it too, for a Manager (Reason 28, below); the page's check comes first |
| Manager's decision after the meeting date, in the database (since step 52): refused, nothing saved, no alert row, no mail; the Controller's reject is not refused | `MeetingMgr` Reason 28 text | spr_UpdateAgendaByAgendaId (fn_AgendaWaitingFor DateOpen 0), after Reason 14 |
| Opening a row marks only the person's own alert read; no own row (Reason 4) shows nothing | `lnkApproval_Click` | spr_UpdateAlertByUserId (the acting user's row; since step 69 Reasons 8 and 38 show the refusal text) |
| Panel, lists and header follow a decision | `LoadApprovals`, `LoadAlertGRV`, `MeetingSummary1.Reload()` | none |

### Tables read and written

| Object | Reads | Writes |
|---|---|---|
| fn_AgendaWaitingFor | Users, Roles, Agenda, Meeting, and through fn_DepartmentManagers User_Department (it reads neither Alert_Master nor Alert_User_Map) | none |
| spr_GetDashboardApprovals | Users, Roles, Committee, Agenda, Meeting, Department, Alert_Master, and fn_AgendaWaitingFor and fn_UserDepartmentScope | none |
| spr_GetAgendaApprovalState | Users, Agenda, Meeting, and fn_AgendaWaitingFor | none |
| spr_GetDashboardMeetings | as in step 42, and fn_AgendaWaitingFor | none |
| spr_UpdateAgendaByAgendaId | as before (Agenda, Meeting, Users, Roles, Agenda_Status, Alert_Master, Alert_User_Map), and fn_AgendaWaitingFor | as before: Agenda (comments, approved status, who and when, AgendaStatusCode), Alert_Master (AlertTypeCode), Alert_User_Map, Audit_Trail_Master |

Drawn from (UN6c2a): BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs (diff, BindAgendaDetails,
btnApprove_Click, btnReject_Click read in full), BMMS/UserControl/MeetingSummary.ascx and .ascx.cs (diff),
BMMSBAL/AgendaMgr.cs and MeetingMgr.cs (diff), BMMSDAL/AgendaDB.cs and MeetingDB.cs (diff),
Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (all five objects), BMMS-Rollback-AgendaWaitingFor-Step44.sql,
BMMS-Test-AgendaWaitingFor-Step44.sql (header, the 1352-case comparison), Database/README.md (section Step UN6c2a,
Known items), the tester run of 2026-11-14 as given.

## The Agenda Alert panel and the Approve and Reject flow, end to end

Added in the documentation step WF2e1 (code and database as of step 57; no behaviour changed). The panel is the one the Controller
and the Manager decide in; the rules of the decision (who may decide, the Reasons and their order, the alert rows, the subject number)
are in 05-Approval and are not repeated here. This section is about what the panel shows and the path of one decision through the
page. The finalisation of the agenda is in 06-Finalisation-and-Mail.

### The Agenda Alert panel (BindAgendaDetails)

The panel, headed "Agenda Alert", opens from an agenda alert (`lnkSource_Click`, source type Agenda) or from a row of My approvals
(`lnkApproval_Click`); both then mark the acting user's own alert row read (`AlertMgr.UpdateAlertByUserId`) and read the lists again.
`BindAgendaDetails(AgendaId)` fills it. It returns false, and the page shows "This item no longer exists." with the panels closed, when
`AgendaMgr.GetAgendaByAgendaId` (spr_GetAgendaByAgendaId) returns no row or the item's MeetingId is not a number.

```mermaid
sequenceDiagram
    participant U as Controller or Manager
    participant P as DashBoard.aspx.cs
    participant B as AgendaMgr
    participant SG as spr_GetAgendaByAgendaId
    participant SF as spr_CheckAgendaFinalizeByMeetingId
    participant SS as spr_GetAgendaApprovalState

    U->>P: opens an alert or a My approvals row
    P->>B: GetAgendaByAgendaId(item)
    B->>SG: AgendaId
    SG-->>P: the item with committee, meeting, department, texts, files, comments
    P->>B: CheckAgendaFinalizeByMeetingId(meeting)
    B->>SF: MeetingId
    SF-->>P: a row only when the meeting's agenda is Open
    P->>B: GetAgendaApprovalState(acting user, item)
    B->>SS: ActingUserId, AgendaId
    SS-->>P: CanApprove, CanReject, AgendaOpen, DateOpen (or a Reason)
    P-->>U: the panel, with or without Approve and Reject
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller or Manager | DashBoard.aspx | Opens an alert (Source link) or a My approvals row | `lnkSource_Click`, `lnkApproval_Click`; a person who cannot decide opens the same panel read-only |
| DashBoard.aspx | AgendaMgr.GetAgendaByAgendaId | Item id | The item is read for the fields below; no row means "This item no longer exists." |
| DashBoard.aspx | AgendaMgr.CheckAgendaFinalizeByMeetingId | Meeting id of the item | No row (the agenda is not Open): every field read-only, no Approve and Reject, "Remove from my list" shown |
| DashBoard.aspx | AgendaMgr.GetAgendaApprovalState | Acting user id, item id | Read only when the session holds a usable user id. A Reason other than 0 or an exception is logged and counts as "not read" |
| DashBoard.aspx | Controller or Manager | The panel | See the two lists below |

What the panel shows (fields and links): Agenda No, Subject No, Committee Name, Meeting No, Meeting Date, Department, Subject Type, Short
Text, Agenda Text (the text, or a View link to the file when the item's AgendaType is not Entry), Proposed Resolution, Files to be Attached
(links), Manager's comment and Controller's comment, each with a line "who, date and time" under its label where the comment has an author
(`ShowCommentCaptions`). The text fields are cleaned for display (HtmlCleaner). The buttons are Approve, Reject, Close, "Remove from my
list" and the X in the header (Close). A line above the buttons (`pAgendaPanelMessage`) says why a decision is not offered. When the panel
is opened from an alert row marked as handled, the same line shows the handled text ("Handled by [name] ([login]) on [date]", "No longer
Manager of the department ([date])" or "Item moved to another department ([date])"); the panel is then read-only as for anyone who may not
decide the item.

When Approve and Reject show (the one rule is the server's, spr_GetAgendaApprovalState; the page adds the role and the date):

| Case | Approve and Reject | The rest of the panel |
|---|---|---|
| The meeting's agenda is not Open (no row from spr_CheckAgendaFinalizeByMeetingId) | Hidden | Every field read-only, "Remove from my list" shown |
| Role controller or manager, CanApprove and AgendaOpen are 1, DateOpen is 1 | Shown ("Remove from my list" hidden) | Manager: the Manager's comment is editable. Controller: the Controller's comment is editable. A comment is editable only for the role that writes it and only while the buttons show |
| As above but DateOpen is 0 | Hidden | Read-only, "Remove from my list" shown, and in the panel: "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." |
| Role controller or manager, the state could not be read | Hidden | Read-only, and in the panel: "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again." |
| Role controller, item not at AMA (for example at AC) | Hidden: CanApprove is 0 there | Read-only since step SX2 (D2): see the paragraph below the table (before SX2 the Controller's Short Text and Proposed Resolution were left editable although no button saved them) |
| Role manager who is not a Manager of the item's department, or the creator, or an item not at AC | Hidden | Read-only |
| Role user, mgmt, executive, admin | Hidden | Read-only, "Remove from my list" shown |
| The protected system account (`Common.IsSystemAccountSession`) | Hidden | "Remove from my list" shown; no panel message |

Since step SX2 (D2), for the role controller (not the system account) whenever the buttons are hidden, `BindAgendaDetails` sets
Short Text and Proposed Resolution read-only and `SetControllerLock` gives Short Text, Proposed Resolution and Controller's
comment the class `wb-locked` (greyed by bmms-workbench.css) and the reason as their tooltip (RichTextEditor writes ToolTip as
the title attribute since SX2): "This item is not waiting for your approval, so it cannot be changed here.", "The agenda is
finalized: this item can no longer be changed here.", "The meeting date has passed: this item can no longer be changed here."
or "Whether you can approve this item could not be read, so it cannot be changed here. Reload the page." (in this order: the
state could not be read, agenda not open, date passed, otherwise not waiting). The lock is cleared at the start of every bind.

### The decision from the open panel

```mermaid
sequenceDiagram
    participant U as Controller or Manager
    participant P as DashBoard.aspx.cs
    participant B as AgendaMgr and MeetingMgr
    participant SS as spr_GetAgendaApprovalState
    participant SU as spr_UpdateAgendaByAgendaId
    participant SN as spr_GenerateSubjectNoByMeetingId
    participant SA as spr_GetAlertMailId
    participant X as Mail_Mgr

    U->>P: Approve or Reject
    P->>P: session user, rich-text limit
    P->>B: GetAgendaByAgendaId(item)
    alt the item cannot be read
        P-->>U: "This item no longer exists."
    end
    P->>B: IsAgendaOpen(meeting)
    alt the agenda is finalised
        P-->>U: alert box with the finalised-agenda text, panel closed
    end
    P->>B: GetAgendaApprovalState(acting user, item)
    B->>SS: ActingUserId, AgendaId
    alt the state cannot be read
        P-->>U: "The item could not be checked, so nothing was changed. Try again."
    else DateOpen is 0
        P-->>U: "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized."
    end
    P->>B: UpdateAgendaByAgendaId(item, decision of the role, acting user)
    B->>SU: texts, comments, status, acting user
    alt Result 1
        SU-->>P: Result 1
        opt Approve
            P->>B: GenerateSubjectNoByMeetingId(meeting, item)
            B->>SN: MeetingId, AgendaId
        end
        P->>SA: AMA, AMR, ACA or ACR, acting user, item
        SA-->>P: the addresses
        P->>X: SendWebEmail(to, subject, body, Bcc)
        X-->>P: Success or Error
        P-->>U: panel closed, lists and counts read again
    else Reason 4
        SU-->>P: Reason 4
        P-->>U: "This item no longer exists."
    else any other Reason
        SU-->>P: Result 0, Reason, ReasonDetail
        P-->>U: alert box with the text of the Reason
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller or Manager | DashBoard.aspx | Approve or Reject | `btnApprove_Click`, `btnReject_Click`; the two methods differ only in the decision word and the mail codes |
| DashBoard.aspx | Itself | Session user id and role code; the rich-text limit | No session user: back to the sign-in page. Over the limit: "The text is too long. Shorten it or attach the document as a file." in the message box, nothing saved, the panel stays open |
| DashBoard.aspx | AgendaMgr.GetAgendaByAgendaId | Item id from the hidden field | The item before the save, kept for the comment row of the mail. Not readable: "This item no longer exists.", lists read again |
| DashBoard.aspx | MeetingMgr.IsAgendaOpen | Meeting id of the item | spr_GetMeetingStatusByMeetingId, a NULL status read as Open there. Not Open: the finalised-agenda text in an alert box, the panel closed, lists read again, no state check, no save, no mail |
| DashBoard.aspx | AgendaMgr.GetAgendaApprovalState | Acting user id, item id | Asked again, because the date may have passed since the panel opened. Not read: warning "The item could not be checked, so nothing was changed. Try again." DateOpen 0: warning "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." For every role. Panel closed, lists read again |
| DashBoard.aspx | AgendaMgr.UpdateAgendaByAgendaId | Short Text, Proposed Resolution, both comments, MgrApprovedStatus or ControllerApprovedStatus (Approved or Rejected, by the session role), acting user | The procedure decides who may act and what is written (05-Approval) |
| AgendaMgr | DashBoard.aspx | Result, Reason, ReasonDetail | Result 1 continues. Reason 4: "This item no longer exists." Any other Reason: the text of `MeetingChangeResult.RefusalMessage` in an alert box (Reasons 12, 8, 5, 14, 28: 05-Approval, "Refusal paths") |
| DashBoard.aspx | AgendaMgr.GenerateSubjectNoByMeetingId | Meeting id, item id | After an approval with Result 1, before the mail, so a mail problem cannot leave the number out. No acting user: covered by the approval (step 69, D7). See 05-Approval, "Subject numbers" |
| DashBoard.aspx | AlertMgr.GetAlertMailId, Mail_Mgr.SendWebEmail | Code AMA or ACA (approve), AMR or ACR (reject), acting user, item | The To is the acting user's own address, the Bcc the recipients of the procedure (05-Approval; System-Manual/07-Mail, "Who gets which mail"). The item is read again after the save for the Subject No and the comment row; if that read fails the mail still goes out without the comment row |
| DashBoard.aspx | Controller or Manager | After Result 1: the panel closes (`ClearAgendaEditors`, `pnlAgenda` hidden), `MeetingSummary1.Reload()`, `LoadAlertGRV()`, `LoadApprovals()` | A mail that failed: warning "The item was approved, but the mail could not be sent. If it happens again, tell your Admin." or "The item was rejected, but the mail could not be sent. If it happens again, tell your Admin." On success nothing is shown. The decision stays saved either way |

### The refusal of a finalised agenda

A finalised agenda is refused in three places, so no later step is reached:

| Place | What happens | Text |
|---|---|---|
| Opening the panel: spr_CheckAgendaFinalizeByMeetingId gives no row | The panel is read-only, with no Approve and Reject | None in the panel |
| Before the decision: `MeetingMgr.IsAgendaOpen` is false | Nothing is saved, no mail, the panel closes, the lists are read again | Alert box: "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted." |
| In the procedure: Reason 5 (ReasonDetail "Finalized") | Nothing is saved, no mail | The same alert box text (the " Controller changes after finalization are switched off in System Settings." addition belongs to ReasonDetail "BypassOff", which this procedure does not set) |

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| What the panel shows and which fields are editable | `BindAgendaDetails`, `ShowCommentCaptions`, `HandledCaption` | spr_GetAgendaByAgendaId (the item), spr_CheckAgendaFinalizeByMeetingId, spr_GetAgendaApprovalState |
| Approve and Reject shown | `BindAgendaDetails` (controller and manager cases, `mayApprove`, `stateDateOpen`) | spr_GetAgendaApprovalState (fn_AgendaWaitingFor) |
| The order of the page's checks before a decision | `btnApprove_Click`, `btnReject_Click` | none |
| The finalised-agenda refusal | `MeetingMgr.IsAgendaOpen`, `ShowAlert` | spr_GetMeetingStatusByMeetingId, spr_UpdateAgendaByAgendaId (Reason 5) |
| The decision, the Reasons, the alert rows | `AgendaMgr.UpdateAgendaByAgendaId`, `MeetingChangeResult.RefusalMessage` | spr_UpdateAgendaByAgendaId (05-Approval) |
| Mail after a saved decision | `GenerateMail` of the page | spr_GetAlertMailId |
| The panel closes and the lists follow | `ClearAgendaEditors`, `LoadApprovals`, `LoadAlertGRV`, `MeetingSummary1.Reload()` | none |

### Tables read and written

The page writes nothing itself. The procedures it calls read and write the tables named in 05-Approval ("Tables read and written");
spr_GetAgendaApprovalState reads Users, Agenda, Meeting and fn_AgendaWaitingFor, and spr_CheckAgendaFinalizeByMeetingId reads Meeting;
neither writes. The text of spr_GetAgendaByAgendaId was not read for this section.

Drawn from (WF2e1): BMMS/DashBoard/DashBoard.aspx.cs (BindAgendaDetails, lnkSource_Click, lnkApproval_Click, btnApprove_Click,
btnReject_Click, TryGetAgenda, TryGetApprovalState, GenerateMail, ShowAgendaPanelMessage, ShowItemGone, ShowAlert,
ShowCommentCaptions, HandledCaption, ClearAgendaEditors), BMMS/DashBoard/DashBoard.aspx (the Agenda Alert panel), BMMSBAL/AgendaMgr.cs
and MeetingMgr.cs, BMMSDAL/AgendaDB.cs, the catalog of BMMS_Test at step 57 (spr_GetAgendaApprovalState, fn_AgendaWaitingFor,
spr_UpdateAgendaByAgendaId, spr_GetAlertMailId, spr_GetMeetingStatusByMeetingId, spr_CheckAgendaFinalizeByMeetingId).

## Summary cards and the Committee filter on every card (step UN6c2b)

Added in step UN6c2b (database step 45). The Meetings card (MeetingSummary) also asks for the two item cards, and
hands the Unread alerts card the count the Alerts card read. One function, fn_DashboardCommitteeFilter, is the only
rule for the Committee filter (0, or an active committee); the four Dashboard procedures read it: the meeting list,
the summary, My approvals and the Action Items card. The Action Items card now also takes the Committee and the
Department filter. The page sends the acting user id; the role and the departments are read from the database.

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| UserControl/MeetingSummary.ascx(.cs) | User control | `LoadSummary` (after the department list, before the meeting list), `SetUnreadAlerts`, `ShowSummaryDashes`, `ChoiceHint`, `InProgressMeaningFor`; the role table (`RoleViews`) |
| DashBoard/DashBoard.aspx(.cs) | Page | `LoadAlertGRV` gives the unread count to `SetUnreadAlerts` (null on a failed load); `LoadActionItemGRV` sends both filters and shows its own refusal message; `MeetingSummary1_FiltersChanged` reloads My approvals and the Action Items card from page 1; `ShowApprovalsMessage` |
| AgendaMgr.GetDashboardSummary, AgendaDB.GetDashboardSummary | BAL, DAL | Call spr_GetDashboardSummary; return the Reason and two nullable counts (null unless the Reason is 0) |
| ActionItemMgr.GetDashboardActionItems, ActionItemDB.GetDashboardActionItems | BAL, DAL | The new overload with committee id and department id; the old one sends 0 and 0 |
| spr_GetDashboardSummary | Procedure | The counts of items in progress and rejected of scheduled meetings |
| spr_GetDashboardMeetings, spr_GetDashboardApprovals, spr_GetDashboardActionItems | Procedures | Replaced: they read the committee rule; the meeting list also gives the Executive the statistics; the Action Items procedure has the two new filters |
| fn_DashboardCommitteeFilter | Inline table function | Allowed 1 for committee 0 or an active committee |
| fn_AgendaStatusGroup, fn_MeetingDashboardState, fn_UserDepartmentScope | Inline table functions | As in step 42: the item groups, the Scheduled rule, a user's departments |

### Main flow

```mermaid
sequenceDiagram
    participant U as Controller, Management, Manager or User
    participant C as MeetingSummary.ascx.cs
    participant P as DashBoard.aspx.cs
    participant B as AgendaMgr and ActionItemMgr
    participant SS as spr_GetDashboardSummary
    participant SA as spr_GetDashboardActionItems
    participant F as fn_DashboardCommitteeFilter

    U->>C: opens the Dashboard, or changes the Committee or Department drop-down
    C->>B: GetDashboardSummary(acting user id, committee id, department id)
    B->>SS: ActingUserId, CommitteeId, DepartmentId
    SS->>F: committee id
    F-->>SS: Allowed
    SS-->>C: InProgress, Rejected, Reason
    C-->>U: Items in progress and Items rejected, or dashes with a message
    P->>P: the Alerts card read its unread count (spr_GetDashboardAlerts)
    P->>C: SetUnreadAlerts(unread count, or null)
    C-->>U: Unread alerts, or a dash
    C->>P: FiltersChanged
    P->>B: GetDashboardActionItems(acting user id, committee id, department id)
    B->>SA: ActingUserId, CommitteeId, DepartmentId
    SA->>F: committee id
    SA-->>P: rows, or Reason 4
    P-->>U: Action Items card, or its message for the choice
    alt Reason 4 - the committee is not active or unknown, or the department is outside the scope
        SS-->>C: no counts, Reason 4
        C-->>U: dashes and "The counts cannot be shown for this choice." plus the hint
    else Reason 8 - the acting user is missing or inactive
        SS-->>C: no counts, Reason 8
        C-->>U: no cards (the meeting list shows its own Reason 8 message)
    else a database error, timeout or no memory
        C-->>U: dashes and "The counts could not be loaded. Reload the page to try again."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Role | MeetingSummary | Opens the page, picks a committee or department | The User now has the Committee drop-down (all active committees) |
| MeetingSummary | AgendaMgr.GetDashboardSummary | Acting user id, committee id, department id | Called from `LoadSummary`, on every load of the Meetings card, with the same filters as the meeting list |
| AgendaMgr / AgendaDB | spr_GetDashboardSummary | @ActingUserId, @CommitteeId, @DepartmentId | OUTPUT @Result, @Reason, @InProgress, @Rejected; both counts are null unless the Reason is 0 |
| spr_GetDashboardSummary | MeetingSummary | InProgress, Rejected | Items of Scheduled meetings (today or later, or no date) by fn_AgendaStatusGroup: in progress AC and AMA, rejected AMR and ACR; equal to the totals of the In progress and Rejected columns of the Scheduled list for the same filters |
| DashBoard.aspx | MeetingSummary.SetUnreadAlerts | The unread count of the Alerts card's load, or null | The Unread alerts card follows no filter: the rule of the Alerts card and the header count. A dash when no load ran or it failed |
| MeetingSummary | DashBoard.aspx | Event `FiltersChanged` | The page reloads My approvals from page 1 and the Action Items card from its first page |
| DashBoard.aspx | ActionItemMgr.GetDashboardActionItems | Acting user id, committee id, department id | The old call without filters gave the rows of step 43; with 0 and 0 the new call gives the same rows |
| ActionItemMgr / ActionItemDB | spr_GetDashboardActionItems | @ActingUserId, @CommitteeId, @DepartmentId | The two new parameters are last and optional (default 0) |
| spr_GetDashboardMeetings | MeetingSummary | The statistics also for the Executive | StatisticsShown 1, no WaitingForMe; the page shows a line "In progress: ..." under the lists where no card carries the meaning |

### Refusal paths

| Reason | Raised by | Meaning | What the page shows |
|---|---|---|---|
| 12 | spr_GetDashboardSummary | The protected system account | No cards |
| 8 | spr_GetDashboardSummary | The acting user is missing, 0 or inactive | No cards; the meeting list shows its Reason 8 message |
| 4 | spr_GetDashboardSummary | A role without the cards (Executive, Admin); a committee that is not active, unknown or below 0; a department below 0, for a Controller or Management, or not one of the user's | A role without cards: none (hidden). Where the cards were already shown (`HasSummaryCards`): dashes and "The counts cannot be shown for this choice." followed by the hint |
| 4 | spr_GetDashboardMeetings, spr_GetDashboardApprovals | A committee that is not active (since step 45; before, any existing committee) | The meeting list: "The meeting list is not shown for this choice." and the hint; My approvals: "The approvals cannot be shown for this choice." and the hint |
| 4 | spr_GetDashboardActionItems | A role without the card (Executive, Admin, the system account); since step 45 also a committee that is not active, or a department outside the scope | A role without the card: the card is hidden. A person who has it (`HasActionItemsCard`): "The action items cannot be shown for this choice." followed by the hint |
| (none) | The page | The summary cannot be loaded (error, timeout, no memory) | Dashes and "The counts could not be loaded. Reload the page to try again." or "The server is busy and the counts could not be loaded. Wait a moment, then reload the page."; the cards keep their place for the four roles that have them |

The hint (`ChoiceHint`) is " Choose All committees." for every role, and " Choose All committees or All my
departments." only where the Department drop-down is shown (a Manager with two or more departments). A count that
cannot be read shows a dash (en dash) with the hidden text "count not available", never 0.

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| The Committee filter: 0, or an active committee | none (the page offers the active committees; the server checks again) | fn_DashboardCommitteeFilter, read by spr_GetDashboardMeetings, spr_GetDashboardSummary, spr_GetDashboardApprovals and spr_GetDashboardActionItems. "All committees" still lists meetings of inactive committees |
| Who has the summary cards: Controller, Management, Manager, User | `SummaryRoles` (only to show dashes when no answer came), `divSummaryCards.Visible` from the Reason | spr_GetDashboardSummary (Reason 4 for the rest) |
| What the cards count: items of Scheduled meetings, in progress AC and AMA, rejected AMR and ACR; a Manager and a User over the chosen department(s) | none | spr_GetDashboardSummary with fn_AgendaStatusGroup, fn_MeetingDashboardState, fn_UserDepartmentScope |
| The Unread alerts value: the unread count of the Alerts card's list, no filter | `SetUnreadAlerts`, called by `LoadAlertGRV` | spr_GetDashboardAlerts (@UnreadCount) |
| Card labels and scope line: "Items", "[department] items", "Items of my departments" + " in progress" or " rejected"; "Scheduled meetings, all committees" or the committee name | `ItemsOf`, `LoadSummary` | none |
| The meaning of "In progress": the second sentence only for the Controller and the Manager | `InProgressMeaningFor` (by the role code the server returned): tooltip of the header, the In progress card, and the line under the lists when no card is shown | none |
| The hint of a refused choice | `ChoiceHint` (is the Department drop-down shown) | none |
| The Action Items card follows both filters and shows a message for a refused choice | `LoadActionItemGRV`, `HasActionItemsCard`, `ActionItemsFilterMessage` | spr_GetDashboardActionItems (@CommitteeId, @DepartmentId) |
| "My approvals (n)" keeps its count through every postback; a dash on a failed or refused load | `litApprovalCount` keeps its text in ViewState; `ShowApprovalsMessage` | none |
| The role table: "In progress" for every role; the Committee drop-down for the User | `RoleViews` | none |
| Narrow windows: at 1240 px and below the Meetings grid is one column and the cells are tighter; below 960 px the table scrolls inside its box with the Meeting column fixed; the page never scrolls sideways | none | none (bmms-workbench.css) |

### Tables read and written

Read only; nothing is written.

| Object | Reads |
|---|---|
| fn_DashboardCommitteeFilter | Committee |
| spr_GetDashboardSummary | Users, Roles, Meeting, Committee, and fn_AgendaStatusGroup, fn_MeetingDashboardState, fn_UserDepartmentScope, fn_DashboardCommitteeFilter |
| spr_GetDashboardMeetings, spr_GetDashboardApprovals | as before, and fn_DashboardCommitteeFilter |
| spr_GetDashboardActionItems | as in step 43, and fn_DashboardCommitteeFilter, fn_UserDepartmentScope |

Drawn from (UN6c2b): BMMS/DashBoard/DashBoard.aspx and .aspx.cs (diff), BMMS/UserControl/MeetingSummary.ascx and
.ascx.cs (diff), BMMSBAL/AgendaMgr.cs and ActionItemMgr.cs (diff), BMMSDAL/AgendaDB.cs (diff),
Database/BMMS-Fix-DashboardSummary-Step45.sql (fn_DashboardCommitteeFilter, spr_GetDashboardSummary, and the header
comments and Reason checks of the three replaced procedures), BMMS-Rollback-DashboardSummary-Step45.sql,
Database/README.md (section Step UN6c2b and its Known items), the tester run of 2026-11-15 (dashboard pack, 388
checks) and the owner's tests as given.

## Action Item Details panel and the Followup page saves (step UN6d)

Added in step UN6d (database step 46). Two flows that write Action_Item: the Submit of the Dashboard's Action Item
Details panel (the save of step 43, with a new reaction of the page) and the two saves of the Followup page
(Master/Followup.aspx, the page where the Controller records the follow-up decisions and the Confirmed ticks).
The Followup page is not a report: Data-Flow/03-Program-to-Program/10-Reports.md covers Report/Followup.aspx (the
read-only reports) and has no section for Master/Followup.aspx, so the page is described here, next to the other
save of Action_Item. Both flows send the acting user id (`Session["UserId"]`); the role is read from the database.

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| DashBoard/DashBoard.aspx(.cs) | Page | Action Item Details panel: buttons by session role (`canSave`), the line `pActionItemPanelMessage`, `btnActionItemApprove_Click`, `LoadActionItemGRV` after a done or refused Submit |
| Master/Followup.aspx(.cs) | Page | The Followup list, the Action Text panel, the Is Confirmed ticks and Submit; `CanSave` (session role, for what is shown), `btnActionTextSave_Click`, `btnSubmit_Click`, `HasSessionUser` |
| ActionItemMgr, ActionItemDB | BAL, DAL | SaveDashboardActionText (step 43); SaveFollowupActionText and SaveFollowupConfirmed (new; the list built with XmlWriter, the text cleaned with HtmlCleaner.Clean); the UpdateActionItem wrappers are removed |
| spr_SaveDashboardActionText | Procedure | Step 43, not changed |
| spr_SaveFollowupActionText, spr_SaveFollowupConfirmed | Procedures | New in step 46: only an active Controller, not the system account |
| spr_UpdateActionItem | Procedure | Step 31, not changed; no caller since step UN6d |

### Main flow

```mermaid
sequenceDiagram
    participant U as Signed-in role
    participant D as DashBoard.aspx.cs
    participant F as Followup.aspx.cs
    participant B as ActionItemMgr
    participant SD as spr_SaveDashboardActionText
    participant SF as spr_SaveFollowupActionText
    participant SC as spr_SaveFollowupConfirmed

    U->>D: Submit in the Action Item Details panel (Controller, Manager, User only)
    D->>B: SaveDashboardActionText(acting user id, item id, text)
    B->>SD: ActingUserId, ActionItemId, ActionText
    SD-->>D: Reason 0, 4 or 8
    D->>D: closes the panel, LoadActionItemGRV (link, page and filters kept)
    D-->>U: "The action text was saved." (Reason 0), or the refusal message

    U->>F: Save in the Action Text panel (Controller)
    F->>B: SaveFollowupActionText(acting user id, item id, text)
    B->>SF: ActingUserId, ActionItemId, ActionText cleaned
    SF-->>F: Reason 0, 12, 8 or 4
    F-->>U: panel closed, "The action text was saved." (Reason 0), or the refusal message

    U->>F: Submit under the list (Controller)
    F->>B: SaveFollowupConfirmed(acting user id, all rows: item id and tick)
    B->>SC: ActingUserId, Items XML (one element per row)
    SC-->>F: Reason 0, 12, 8 or 4, and Saved
    F-->>U: "The confirmations were saved." (Reason 0), or the refusal message
```

| From | To | Data | Notes |
|---|---|---|---|
| Role | DashBoard.aspx | Submit | The page shows Submit and Cancel to the session roles controller, manager and user; every other role sees Close and the line "You can read this action item. Your role cannot change it." The server decides the save |
| DashBoard.aspx | ActionItemMgr.SaveDashboardActionText | Acting user id, item id, text | As in step 43; after a done or refused save the panel closes, the list is read again and the message is shown |
| Role | Followup.aspx | Save (Action Text panel), Submit | The page shows Save and Submit only when the session role is controller; a role that only reads sees "View", disabled ticks and the line "You can read the followups. Your role cannot change them." The server decides the save |
| Followup.aspx | ActionItemMgr.SaveFollowupActionText | Acting user id, item id (int.TryParse), the text | HtmlCleaner.Clean before the call; writes Action_Item.ActionText only |
| Followup.aspx | ActionItemMgr.SaveFollowupConfirmed | Acting user id, the item id and tick of every row of the list | One call; a row whose id cannot be read stops the Submit before anything is sent |
| ActionItemMgr / ActionItemDB | spr_SaveFollowupActionText | @ActingUserId, @ActionItemId, @ActionText | OUTPUT @Result, @Reason |
| ActionItemMgr / ActionItemDB | spr_SaveFollowupConfirmed | @ActingUserId, @Items XML `<items><i id=".." c="0|1"/>...</items>` | OUTPUT @Result, @Reason, @Saved; one transaction, all rows or none |

### Refusal paths

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 4 | spr_SaveFollowupActionText | A role other than Controller, or an item that does not exist; nothing saved | Followup: "You cannot change the followups: your role can only read them, or an item on the list no longer exists. Nothing was saved. Click View to read the list again." (the same text for every role) |
| 4 | spr_SaveFollowupConfirmed | A role other than Controller; or a list that cannot be read (another root, an element other than i, an id that is not a whole number of at most 10 digits that fits an INT, an id given twice, a tick other than 0 or 1, no list); or one row whose item does not exist: the whole Submit is refused, no row is written | The same text |
| 12 | both | The protected system account | The same text as Reason 4 |
| 8 | both | The acting user is missing, 0 or inactive | "Your account is not active. Nothing was saved. Sign in again." |
| (none) | The page | A database error, a timeout, or a busy server | Action Text: "The action text could not be saved. Nothing was saved. Try again." or "The server is busy and the action text could not be saved. Nothing was saved. Wait a moment, then try again." on a line inside the open panel; Submit: "The confirmations could not be saved. Nothing was saved. Try again." or "The server is busy and the confirmations could not be saved. Nothing was saved. Wait a moment, then try again."; the cause goes to the error log and there is no error page. The Dashboard panel shows its own failure texts on the line inside the panel |
| (none) | The page | A text over the limit | "The text is too long. Shorten it or attach the document as a file." on the line inside the panel |
| (none) | The page | No usable user id in the session | The page redirects to the sign-in page (`HasSessionUser`) |

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Only an active Controller saves on Followup; the role is read from the database | `HasSessionUser`; `CanSave` decides only what is shown | spr_SaveFollowupActionText, spr_SaveFollowupConfirmed |
| Submit is all or nothing | One call with every row (`SaveFollowupConfirmed`) | spr_SaveFollowupConfirmed (own transaction when the caller has none; UPDLOCK, HOLDLOCK on the rows) |
| What a save writes: the Action Text writes ActionText only; the Submit writes IsComplied 0 and IsConfirmed = the tick, and for a ticked row StatusId 0 on every mapping row of the item | none | spr_SaveFollowupActionText, spr_SaveFollowupConfirmed |
| Submit and Cancel on the Dashboard panel only for Controller, Manager and User | `canSave` in the open-item handler | spr_SaveDashboardActionText decides every save (step 43) |
| The read-only look of the Followup page (View, disabled ticks, the lines, "View Action Text" with Close; the panel title without "::" since step UI3a) | `CanSave`, `grvFollowup_RowDataBound`, `grvFollowup_RowCommand` | none |

### Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_SaveFollowupActionText | Users, Roles, Action_Item | Action_Item (ActionText) |
| spr_SaveFollowupConfirmed | Users, Roles, Action_Item, ActionItem_User_Map | Action_Item (IsComplied, IsConfirmed), ActionItem_User_Map (StatusId 0 for a ticked row) |
| spr_UpdateActionItem | Action_Item | Action_Item, ActionItem_User_Map, Minutes. It has no caller since step UN6d |

Drawn from (UN6d): BMMS/DashBoard/DashBoard.aspx and .aspx.cs (diff), BMMS/Master/Followup.aspx and .aspx.cs (diff),
BMMSBAL/ActionItemMgr.cs and BMMSDAL/ActionItemDB.cs (diff), Database/BMMS-Fix-FollowupSave-Step46.sql (both
procedures, read in full), Database/README.md (section Step UN6d and its Known items), the Database Test script
of step 46 (56 of 56 PASS on BMMS_Test), the tester runs of 2026-11-15 and the owner's tests as given.

Step FU1 (database step 47) replaces the Followup parts of this section: the Is Confirmed ticks, the Submit with every
row and the tick c, and the two procedures' texts. The section below says what holds now; the Dashboard parts above
are unchanged.

## The Followup page: a confirmed followup is final, Reopen, the status history (step FU1)

Added in step FU1 (database step 47). The page Master/Followup.aspx lists the followups, and the Controller confirms
them, reopens them and saves their Action Text; the Executive reads the list. Every call sends the acting user
id (`Session["UserId"]`); the role is read from the database. A confirmed followup is final: the only way back is
Reopen, with a reason, and each confirm and each reopen is recorded in Action_Item_Status_History.

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/Followup.aspx(.cs) | Page | The filter, the list with the Status column, the Action Text panel, the Reopen panel; `BindFollowup`, `grvFollowup_RowDataBound`, `btnSubmit_Click`, `btnReopenSave_Click`, `btnActionTextSave_Click`; the script `FollowupReopenCheck` in the page |
| ActionItemMgr, ActionItemDB | BAL, DAL | GetFollowupList, SaveFollowupConfirmed (the list of ids, out Saved and Skipped), ReopenFollowup (the BAL trims the reason and never sends a blank one or one over 500 characters), SaveFollowupActionText |
| spr_GetFollowupList | Procedure | New in step 47: the list for the Controller and the Executive |
| spr_SaveFollowupConfirmed, spr_SaveFollowupActionText | Procedures | Replaced in step 47 |
| spr_ReopenFollowup | Procedure | New in step 47: only an active Controller |
| Action_Item_Status_History | Table | New in step 47: one row per confirm and per reopen |

### Main flow

```mermaid
sequenceDiagram
    participant U as Signed-in role
    participant F as Followup.aspx.cs
    participant B as ActionItemMgr
    participant GL as spr_GetFollowupList
    participant SC as spr_SaveFollowupConfirmed
    participant SF as spr_SaveFollowupActionText
    participant RO as spr_ReopenFollowup
    participant H as Action_Item_Status_History

    U->>F: View (Controller or Executive)
    F->>B: GetFollowupList(acting user id, filters)
    B->>GL: ActingUserId, filters
    GL-->>F: Reason 0 and the rows with the latest history row of each item, or Reason 12, 8, 4 and no rows
    F-->>U: the list, Pending rows with a drop-down for the Controller, Submit only while a row is Pending

    U->>F: Submit (Controller)
    F->>F: collects the Pending rows changed to Confirmed, none changed: nothing is sent and the page says so
    F->>B: SaveFollowupConfirmed(acting user id, ids)
    B->>SC: ActingUserId, Items XML (id only)
    SC->>H: one Confirm row per row confirmed now
    SC-->>F: Reason 0, Saved, Skipped (or 12, 8, 4)
    F-->>U: the count confirmed and the count already confirmed, the list read again

    U->>F: Save in the Action Text panel (Controller)
    F->>B: SaveFollowupActionText(acting user id, item id, text)
    B->>SF: ActingUserId, ActionItemId, ActionText cleaned
    SF-->>F: Reason 0, or 26 (confirmed), 12, 8, 4
    F-->>U: "The action text was saved." or the refusal message

    U->>F: Save in the Reopen panel (Controller)
    F->>F: reason trimmed, not blank, at most 500 characters, the browser has already refused the forbidden characters
    F->>B: ReopenFollowup(acting user id, item id, reason)
    B->>RO: ActingUserId, ActionItemId, ReopenReason
    RO->>H: one Reopen row with the reason
    RO-->>F: Reason 0, or 27 (not confirmed), 12, 8, 4
    F-->>U: "The followup was reopened." and the list read again, or the refusal message
```

| From | To | Data | Notes |
|---|---|---|---|
| Role | Followup.aspx | View | The Controller and the Executive get rows; the page shows the Status drop-down, Submit, Reopen and Save only when the session role is controller (display only) |
| Followup.aspx | ActionItemMgr.GetFollowupList | Acting user id, the seven filter values kept at View | The meeting date boxes are not used, as before |
| ActionItemMgr / ActionItemDB | spr_GetFollowupList | @ActingUserId, the filters | OUTPUT @Result, @Reason; always one result set; the rows are those of View_Action_Item with the filters and order of the earlier query, plus StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin, StatusByActive |
| Followup.aspx | ActionItemMgr.SaveFollowupConfirmed | Acting user id, the ids of the rows changed to Confirmed | One call; rows left Pending and rows already confirmed (as read) are not sent |
| ActionItemMgr / ActionItemDB | spr_SaveFollowupConfirmed | @ActingUserId, @Items XML `<items><i id=".."/>...</items>` | OUTPUT @Result, @Reason, @Saved, @Skipped; one transaction, all rows or none; a row confirmed in between is skipped and counted |
| Followup.aspx | ActionItemMgr.SaveFollowupActionText | Acting user id, item id, the text | HtmlCleaner.Clean before the call |
| ActionItemMgr / ActionItemDB | spr_SaveFollowupActionText | @ActingUserId, @ActionItemId, @ActionText | OUTPUT @Result, @Reason; refused for a confirmed item |
| Followup.aspx | ActionItemMgr.ReopenFollowup | Acting user id, item id, the reason (trimmed, at most 500 characters) | The Reopen button is shown to the Controller on a confirmed row only |
| ActionItemMgr / ActionItemDB | spr_ReopenFollowup | @ActingUserId, @ActionItemId, @ReopenReason NVARCHAR(500) | OUTPUT @Result, @Reason |

### Refusal paths

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 4 | spr_SaveFollowupActionText; spr_SaveFollowupConfirmed; spr_ReopenFollowup | A role other than Controller, or an item that does not exist; for the Submit also a list that cannot be read, including an attribute other than id (the build of step 46 sent c, so its Submit is refused); for Reopen also a NULL or blank reason | "You cannot change the followups: your role can only read them, or an item on the list no longer exists. Nothing was saved. Click View to read the list again." |
| 4, 12, 8 | spr_GetFollowupList | A role other than Controller and Executive; the system account; an inactive or unknown user: no rows | "You cannot read the followups: your role has no access to them."; Reason 8: "Your account is not active. Sign in again." |
| 12 | the three saves | The protected system account | The same text as Reason 4 |
| 8 | the three saves | The acting user is missing, 0, NULL or inactive | "Your account is not active. Nothing was saved. Sign in again." |
| 26 | spr_SaveFollowupActionText | The item is confirmed (confirmed in between, or before a stale page was read); nothing saved | "This followup is confirmed and can no longer be changed. Nothing was saved. Click View to read the list again." |
| 27 | spr_ReopenFollowup | The item is not confirmed (reopened in between); nothing written | "This followup is no longer confirmed. Nothing was saved. Click View to read the list again." |
| (none) | The page | No row changed to Confirmed: nothing is sent | "No followup was changed to Confirmed. Nothing was saved." |
| (none) | The page | Every row sent was already confirmed (Reason 0, Saved 0) | "No followup was confirmed. [m] had already been confirmed." (warning) |
| (none) | The page | The reason is empty, over 500 characters, or holds "<" followed by a letter, "!", "/" or "?", or "&#" | Inside the Reopen panel: "Enter the reason for reopening." or "The reason can be at most 500 characters."; in the browser, nothing sent: Remove the "<" or "&#" from the reason, then save again. |
| (none) | The page | A database error, a timeout, or a busy server | Submit and Action Text: the texts of step 46; Reopen: "The followup could not be reopened. Nothing was saved. Try again." or "The server is busy and the followup could not be reopened. Nothing was saved. Wait a moment, then try again." inside the panel; the cause goes to the error log |

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Only an active Controller saves; only an active Controller or Executive reads the list | `HasSessionUser`; `CanSave` decides only what is shown | spr_GetFollowupList, spr_SaveFollowupConfirmed, spr_SaveFollowupActionText, spr_ReopenFollowup |
| A confirmed followup is final | `grvFollowup_RowDataBound` (no drop-down, View), `grvFollowup_RowCommand` (read-only panel) | spr_SaveFollowupActionText (Reason 26), spr_SaveFollowupConfirmed (skips), spr_ReopenFollowup is the only way back |
| Submit writes only the rows changed to Confirmed; none changed sends nothing | `btnSubmit_Click` | spr_SaveFollowupConfirmed (UPDLOCK, HOLDLOCK; Saved and Skipped) |
| The reason is mandatory and at most 500 characters | `btnReopenSave_Click`, `ActionItemMgr.ReopenReasonMaxLength`, `FollowupReopenCheck` for "<" and "&#" | spr_ReopenFollowup (Reason 4 for a blank reason; a longer text is cut by the parameter type) |
| Each confirm and each reopen is recorded | none | spr_SaveFollowupConfirmed (Confirm row), spr_ReopenFollowup (Reopen row) |
| Who and when are shown as "Name (login)" and dd-MMM-yyyy HH:mm; "Confirmed (before history)" when no history row exists | `ActedByName`, `ActedOnText`, `grvFollowup_RowDataBound`; every text HtmlEncoded | the latest history row of each item (spr_GetFollowupList) |
| A reopened item counts as not confirmed everywhere | none | IsConfirmed 0: fn_DashboardActionItems, View_Action_Item, spr_GetFollowupReportForManagement (not changed) |

### Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_GetFollowupList | Users, Roles, View_Action_Item, Action_Item_Status_History, Users (name and login of the actor) | none |
| spr_SaveFollowupConfirmed | Users, Roles, Action_Item, ActionItem_User_Map | Action_Item (IsComplied 0, IsConfirmed 1), ActionItem_User_Map (StatusId 0), Action_Item_Status_History (Confirm) |
| spr_SaveFollowupActionText | Users, Roles, Action_Item | Action_Item (ActionText) |
| spr_ReopenFollowup | Users, Roles, Action_Item | Action_Item (IsConfirmed 0), Action_Item_Status_History (Reopen) |

Drawn from (FU1): BMMS/Master/Followup.aspx and .aspx.cs (read in full), BMMSBAL/ActionItemMgr.cs and
BMMSDAL/ActionItemDB.cs (diff), Database/README.md (section Step FU1 and its Known items; the procedure texts of step
47 as described there), the Test script result of step 47 (95 of 95 PASS on BMMS_Test), the tester run of 2026-11-16 and
the owner's tests as given.

## The Action Items card and panel: a confirmed followup is final, the status line, Reopened (step FU2a)

Added in step FU2a (database step 48). Step FU1 made a confirmed followup final on Master/Followup.aspx. The
Dashboard's Action Items card and Action Item Details panel now follow it: the card still lists no confirmed item,
but the panel can open one (a stale row, or a panel opened before the confirm) read-only, the Submit of a confirmed
item is refused for every role with Reason 26, and the card and the panel show who confirmed or reopened an item.
The page sends the acting user id; the role and the scope are read from the database. This section replaces the
Action Items parts of the sections of steps 43 and 46 where they differ (the Reason 4 of an open and of a save for
a confirmed item; the panel buttons). Report/Followup.aspx, Report/FollowupActionTaken.aspx and
ReportsMgr.GetFollowupReport are not changed (FU2b, later).

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| DashBoard/DashBoard.aspx(.cs) | Page | `lnkActionItem_Click` and `SetActionItemPanelMode` (editor and buttons), `ActionItemStatusCaption` and `ShowActionItemStatus` (the line `pActionItemStatus`), `IsReopened` (the chip `phReopened`), `ShowConfirmedAfterSave` (after Reason 26), `btnActionItemApprove_Click` |
| FollowupStatusText.cs | Class (BMMS namespace) | The one place of the status texts, used by this page and by Master/Followup.aspx.cs: `Caption`, `ConfirmedLine`, `ReopenedLine`, `ActedByName`, `ActedOnText`, `IsSet` |
| ActionItemMgr, ActionItemDB | BAL, DAL | GetDashboardActionItems, OpenDashboardActionItem, SaveDashboardActionText (the methods are not changed; the result sets carry seven more columns) |
| fn_DashboardActionItemScope | Inline table function | New in step 48: the scope rule of step 43 without the filter on confirmed items, with the status columns of the latest history row |
| fn_DashboardActionItems | Inline table function | Replaced: the scope function without the confirmed items; the same rows as before, 35 columns |
| spr_GetDashboardActionItems, spr_OpenDashboardActionItem, spr_SaveDashboardActionText | Procedures | Replaced in step 48 |

### Main flow

```mermaid
sequenceDiagram
    participant U as Signed-in role
    participant P as DashBoard.aspx.cs
    participant B as ActionItemMgr
    participant SI as spr_GetDashboardActionItems
    participant SO as spr_OpenDashboardActionItem
    participant SS as spr_SaveDashboardActionText
    participant FS as fn_DashboardActionItemScope
    participant T as FollowupStatusText

    U->>P: opens the Dashboard
    P->>B: GetDashboardActionItems(acting user id, committee id, department id)
    B->>SI: ActingUserId, CommitteeId, DepartmentId
    SI-->>P: rows without confirmed items, with IsReopened and the status columns
    P-->>U: Action Items card, "Reopened" beside the date of a reopened Pending item

    U->>P: opens an item
    P->>B: OpenDashboardActionItem(acting user id, item id)
    B->>SO: ActingUserId, ActionItemId
    SO->>FS: acting user id, database server date
    FS-->>SO: the item, confirmed or not, if it is in the scope
    SO-->>P: the item with IsConfirmed and the status columns, the person's read row written
    P->>T: Caption(IsConfirmed, action, reason, date, name, login, active)
    T-->>P: the status line, or empty
    P-->>U: the panel: editable, or read-only with Close and the confirmed line

    U->>P: Submit
    P->>B: SaveDashboardActionText(acting user id, item id, text)
    B->>SS: ActingUserId, ActionItemId, ActionText
    SS->>FS: item under UPDLOCK, HOLDLOCK
    alt Reason 26 - the item is confirmed
        SS-->>P: nothing saved
        P->>B: OpenDashboardActionItem (item read again)
        P-->>U: panel open, read-only, saved text, status line, "This followup is confirmed and can no longer be changed. Nothing was saved."
    else Reason 0
        SS-->>P: text saved
        P-->>U: panel closed, "The action text was saved."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| DashBoard.aspx | ActionItemMgr.GetDashboardActionItems | Acting user id, committee id, department id | Unchanged call; the rows come back with the seven new columns (the reason of a reopened item, at most 500 characters, included); they travelled in ViewState until step UN6e and no longer do |
| spr_GetDashboardActionItems | DashBoard.aspx | The columns of step 43, and IsReopened, StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin, StatusByActive | IsReopened is 1 when the latest history row is a Reopen and the item is not confirmed (R19). The page reads the seven columns only when they are there (a database where step 43 or 45 was run again has none: no chip, no line, no error) |
| DashBoard.aspx | ActionItemMgr.OpenDashboardActionItem | Acting user id, item id | Now returns an item of the person's scope that is confirmed too, with IsConfirmed 1; the person's read row is written as for any item (R21); a row it creates gets StatusId 0 for a confirmed item, 1 otherwise |
| DashBoard.aspx | FollowupStatusText.Caption | IsConfirmed and the status columns of the opened item | Confirmed: "Confirmed by [name (login)] on [dd-MMM-yyyy HH:mm]" or "Confirmed (before history)"; not confirmed with a Reopen row: "Reopened by [name (login)] on [dd-MMM-yyyy HH:mm]: [reason]"; otherwise no line. " (inactive)" follows the name of an inactive account. The text is plain and the page encodes it (InnerText) |
| DashBoard.aspx | Panel | IsConfirmed | A confirmed item: editor read-only, Submit and Cancel hidden, Close shown, the line "This followup is confirmed and can no longer be changed." (for every role, in place of Management's read-only line) (R18). A role that only reads and an item not confirmed: the line "You can read this action item. Your role cannot change it." |
| DashBoard.aspx | ActionItemMgr.SaveDashboardActionText | Acting user id, item id, text | After Reason 26 the page reads the item again so the editor shows the saved text; when that read fails the panel stays open, read-only, with the message and no status line |

### Refusal paths

| Reason | Raised by | Meaning | What the page shows |
|---|---|---|---|
| 8 | spr_GetDashboardActionItems, spr_OpenDashboardActionItem, spr_SaveDashboardActionText | The acting user is missing, 0 or inactive | As in step 43 |
| 38, 4, 42 | spr_SaveDashboardActionText | Since step 71: 38 for the role Management, Executive or Admin (checked first); then, under the lock on the item, 4 for an item that does not exist and 42 for an item outside the person's scope, whether confirmed or not (in step 48 all three were Reason 4) | The three texts of the step 43 table above |
| 26 | spr_SaveDashboardActionText | The item is confirmed (in scope); nothing saved, for every role that may save | "This followup is confirmed and can no longer be changed. Nothing was saved." in the open panel (read-only, with the status line) |
| 38, 4, 42 | spr_OpenDashboardActionItem | Since step 71: 38 for a role without the card, 4 for an item that does not exist, 42 for an item outside the scope (in step 48 all three were Reason 4; a confirmed item in the scope is no longer refused) | The three texts of the step 43 table above |
| (none) | The page | A database error while the item is read again after Reason 26 | The panel stays open, read-only, with the Reason 26 message and no status line |

Management has no Submit in the panel, so it cannot reach the Reason 26 message; its save is refused by the role check
(Reason 38 since step 71, before it Reason 4) in any case.

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| The scope: Controller and Management every item; Manager and User the items of their departments with finalised or confirmed minutes; other roles none; confirmed items included | none | fn_DashboardActionItemScope |
| The card lists no confirmed item; the rows are those of step 43 (R20) | `LoadActionItemGRV` | fn_DashboardActionItems (the scope function without the confirmed items), spr_GetDashboardActionItems |
| An item of the scope may be opened, confirmed or not; the read row (StatusId 0 for a confirmed item) | `lnkActionItem_Click` | spr_OpenDashboardActionItem (R21) |
| A confirmed item cannot be saved, for every role: role checks first (Reason 8, then 38; before step 71 Reason 4), then under the lock the item exists (Reason 4) and is in the scope (Reason 42; before step 71 Reason 4), then Reason 26, then the update; the item is locked (UPDLOCK, HOLDLOCK) in a transaction of the procedure's own only when the caller has none | `btnActionItemApprove_Click` (Reason 26 to `ShowConfirmedAfterSave`) | spr_SaveDashboardActionText (R16) |
| The panel's look for a confirmed item | `SetActionItemPanelMode`, `CanSaveActionText` | none (R18) |
| The status line and its texts, the same as the Followup page | `ActionItemStatusCaption`, `ShowActionItemStatus`, FollowupStatusText | the latest history row, read by fn_DashboardActionItemScope (R17) |
| The "Reopened" chip: a Pending item whose latest history row is a Reopen; with "Overdue" when both apply; no "Confirmed" chip | `IsReopened`, the placeholder `phReopened` | fn_DashboardActionItemScope (IsReopened) (R19) |

### Tables read and written

| Object | Reads | Writes |
|---|---|---|
| fn_DashboardActionItemScope | Users, Roles, Action_Item, Minutes, Agenda, Decision_Type, Meeting, Committee, Department, ActionItem_User_Map, Action_Item_Status_History, Users (name and login of the actor), and User_Department through fn_UserDepartmentScope | none |
| fn_DashboardActionItems, spr_GetDashboardActionItems | the rows of fn_DashboardActionItemScope | none |
| spr_OpenDashboardActionItem | Users, Roles, and fn_DashboardActionItemScope | ActionItem_User_Map (the person's own row: ReadStatus 1, created when missing with StatusId 0 for a confirmed item, 1 otherwise) |
| spr_SaveDashboardActionText | Users, Roles, Action_Item (locked), and the scope rule | Action_Item (ActionText) |

Drawn from (FU2a): BMMS/DashBoard/DashBoard.aspx and .aspx.cs (diff), BMMS/FollowupStatusText.cs (read in full),
BMMS/Master/Followup.aspx.cs (diff), BMMS/CSS/bmms-workbench.css (diff), Database/BMMS-Fix-DashboardFollowupFinal-Step48.sql
(Reason lines of the three procedures), Database/README.md (section Step FU2a), the Test script result of step 48 (43 of
43 PASS on BMMS_Test), the tester run 2026-11-16_181041 and the owner's tests as given.

## Handled alert rows: one Manager decides, the others' alerts are closed (step UD1b)

Added in step UD1b (database step 53). Every active Manager of an item's department may approve or reject it at AC; the
first decision wins. The other Managers' rows on the item's alert are then marked handled, and the Dashboard lists a marked
row under All only, greyed, with a line that says why. A marked row is never counted as unread and never becomes unread again.
Other causes mark a row too: a Manager who leaves a department, and a Controller who moves the item to another department.

### Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| DashBoard/DashBoard.aspx(.cs) | Page | `HandledCaption` builds the line; `lblHandled` shows it; the row gets the class `bmms-row-handled`; `lnkSource_Click` repeats the line in the Agenda Alert panel; Approve and Reject (`btnApprove_Click`, `btnReject_Click`) as before |
| AgendaMgr.UpdateAgendaByAgendaId, AlertMgr.GetDashboardAlerts, AlertMgr.GetAlertCount | BAL | Unchanged calls |
| spr_UpdateAgendaByAgendaId | Procedure | A Manager's decision: marks the other Managers' unmarked rows 'H' (HandledBy the deciding Manager, HandledOn now, read) in the same transaction |
| spr_SetManagerAlertRows | Internal procedure | Marks 'N' (a Manager leaves a department), opens 'N' and 'M' rows again, gives a Manager his rows; called by other procedures only |
| spr_AddEditAgendaByController | Procedure | A Controller's move of an item at AC to another department marks the other Managers' rows 'M'; a move back opens them |
| spr_AddEditUser, spr_SetUserStatusByUserId | Procedures | Mark 'N' when rule 12 allows a Manager to leave a department; give a new, re-activated or newly mapped Manager his rows |
| fn_DashboardAlerts, spr_GetDashboardAlerts, spr_GetAlertCount | Function, procedures | List a marked row (under All only), return HandledReason, HandledOn, HandledByName, HandledByLogin; count only unmarked unread rows |

### Main flow

```mermaid
sequenceDiagram
    participant M1 as Manager 1
    participant M2 as Manager 2 (same department)
    participant P as DashBoard.aspx.cs
    participant S as spr_UpdateAgendaByAgendaId
    participant T as Alert_User_Map
    participant L as spr_GetDashboardAlerts

    M1->>P: Approve or Reject in the Agenda Alert panel
    P->>S: item, decision, acting user (M1)
    S->>S: lock the item, check the rule (Reasons 12, 8, 4, 5, 14, 28)
    S->>T: M2's unmarked rows on the item's alert: HandledReason H, HandledBy M1, HandledOn now, read
    S-->>P: Result 1
    M2->>P: opens the Dashboard
    P->>L: acting user (M2), mode R, U or A
    L-->>P: the marked row under All only, never in the unread count
    P-->>M2: grey row, line "Handled by [Name (login)] on [dd-MMM-yyyy]"
    alt Reason 14 - M2 decides second
        M2->>P: Approve or Reject
        P->>S: item, decision, acting user (M2)
        S-->>P: Reason 14, nothing saved
        P-->>M2: "You cannot approve or reject this agenda item at its current stage ([status name]). Reload the Dashboard to see its current state."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Manager 1 | DashBoard.aspx | Approve or Reject | Shown only when fn_AgendaWaitingFor says he may decide; the meeting-date rules of steps M6a and 52 apply as before |
| DashBoard.aspx | spr_UpdateAgendaByAgendaId | Item, decision, acting user | Through AgendaMgr and AgendaDB, as before |
| spr_UpdateAgendaByAgendaId | Alert_User_Map | HandledReason 'H', HandledBy, HandledOn, ReadStatus 1 on the other Managers' rows | Same transaction as the decision; a row already marked ('H', 'N' or 'M') is left as it is |
| spr_GetDashboardAlerts | DashBoard.aspx | Rows with HandledReason, HandledOn, HandledByName, HandledByLogin | A marked row is in mode A only; @UnreadCount leaves it out |
| DashBoard.aspx | Manager 2 | The grey row and its line | "Handled by [Name (login)] on [dd-MMM-yyyy]" (a missing name reads "another Manager"); "No longer Manager of the department ([dd-MMM-yyyy])"; "Item moved to another department ([dd-MMM-yyyy])" |
| Manager 2 | DashBoard.aspx | Opens the marked row | The Agenda Alert panel is read-only for him when he may not decide, and shows the same line (joined by a space to any other panel line); "Remove from my list" works on it |

### Refusal paths

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 14 | spr_UpdateAgendaByAgendaId | The second Manager decides after the first: the item is no longer at AC | The existing "current stage" text above |
| 28 | spr_UpdateAgendaByAgendaId | A Manager decides after the meeting date (step 52) | Unchanged |

### Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Who may decide: every active Manager of the item's department, not the creator | none (the page asks the server) | fn_AgendaWaitingFor, fn_DepartmentManagers |
| The other Managers' rows become handled when one decides | none | spr_UpdateAgendaByAgendaId |
| A Manager who leaves a department: his waiting rows of it become 'N' | `UserMgr` (message), User.aspx.cs | spr_SetManagerAlertRows (@Release 1), called from spr_AddEditUser and spr_SetUserStatusByUserId |
| A Controller's move to another department: the other Managers' rows become 'M'; a move back opens them | none | spr_AddEditAgendaByController, spr_SetManagerAlertRows |
| A marked row is listed under All only and is never unread | `HandledCaption`, `bmms-row-handled` (display only) | fn_DashboardAlerts, spr_GetDashboardAlerts, spr_GetAlertCount |
| The words of the line | DashBoard.aspx.cs `HandledCaption` | none |

### Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_UpdateAgendaByAgendaId | Users, Roles, Agenda, Meeting, Alert_Master, Alert_User_Map, and fn_AgendaWaitingFor | Agenda, Alert_Master (type), Alert_User_Map (marked, unread, the creator added), Audit_Trail_Master |
| spr_SetManagerAlertRows | Users, Roles, User_Department, Agenda, Meeting, Alert_Master, Alert_User_Map | Alert_User_Map (new rows; marked or opened rows) |
| fn_DashboardAlerts | Alert_User_Map (including the three handled columns), Alert_Master, Users (also the handling person), Roles, Alert_Type, Committee, Department, Agenda | none |

Drawn from (UD1b): BMMS/DashBoard/DashBoard.aspx and .aspx.cs (diff: `HandledCaption`, `lblHandled`, the row class, `lnkSource_Click`),
BMMS/CSS/bmms-workbench.css (diff), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_DashboardAlerts, spr_SetManagerAlertRows,
spr_GetDashboardAlerts, spr_GetAlertCount read; the comment of spr_UpdateAgendaByAgendaId and the move of spr_AddEditAgendaByController
read), Database/README.md (section Step UD1b), Tests/packs/two-approvers/README.md, the Test and tester results as given.

### The AMN row: a Manager's new item shown to the other Managers (step UD1d)

Added in step UD1d (database step 59). A Manager's new item is saved at AMA and its alert is AMA; fn_DashboardAlerts hides an unmarked AMA or AMR row from the
Manager role. Since step 59 an Alert_User_Map row can carry RowAlertTypeCode 'AMN' (alert type AMN, "New item by another Manager"); the type is on the row, not on
Alert_Master (the item still has one alert). The listing rule for it:

- The row is listed as type AMN (AlertTypeCode and AlertTypeName are the type shown) only while the item's alert is AMA. When the alert has another type (ACA, ACR, AF) the row shows that type, as every row does.
- A Manager sees the AMN row (the hiding rule for his other AMA and AMR rows is unchanged); it is listed under Recent, Unread and All and counted in the header count while unread. The Admin role still sees none of the types, AMN included (the filter tests the type shown; the list is now twelve types).
- The event date and the acting person of the row are those of the AMA alert (the creator). The Agenda Alert panel opens the item read-only, without Approve or Reject, because fn_AgendaWaitingFor is unchanged: the item waits for the Controller. "Close" and "Remove from my list" work as on any row.
- An edit makes the row unread again by the existing refresh; the Update mail still leaves a Manager out at AMA (spr_GetAgendaUpdateMailId unchanged).
- A Controller's move of the item to another department marks the AMN rows of the old department 'M' (the line "Item moved to another department") and gives the other Managers of the new department AMN rows (spr_AddEditAgendaByController).
- After the Controller's decision the alert is ACA or ACR and the same row shows that type, unread, with the decision mail, as before.

| From | To | Data | Notes |
|---|---|---|---|
| spr_AddEditAgendaByManager (Save) | Alert_User_Map | One unread row for each other active, non-system Manager of the item's department (fn_DepartmentManagers), RowAlertTypeCode 'AMN' | No row for the creator |
| spr_GetDashboardAlerts | DashBoard.aspx | The row with AlertTypeCode 'AMN' | Through fn_DashboardAlerts |
| DashBoard.aspx | the Manager | The row "New item by another Manager" | Read-only panel |

Drawn from (UD1d): Database/BMMS-Fix-ManagerNewItem-Step59.sql (fn_DashboardAlerts, the insert of spr_AddEditAgendaByManager, the move in spr_AddEditAgendaByController), Database/README.md (section Step UD1d); no C# of the Dashboard changed in the step.

## Change record (PS1)

- PS1, based on c3a45bb: the step 69 rows of the Dashboard alerts (Remove: result row, Reasons 8 and 38, the text
  "This item no longer exists."; the opened alert: the acting user, Reason 4 shows nothing), the Programs row of AlertMgr, the
  Tables rows of spr_RemoveAlertForUser, spr_UpdateAlertByUserId and the two mail reads, the rule row of lnkApproval_Click,
  and the subject number covered by the approval.

## Change record (WF2f)

- Tables read and written (step 59 text of the procedures in the catalog export of 2026-11-29): fn_AgendaWaitingFor reads Users, Roles, Agenda, Meeting and, through fn_DepartmentManagers, User_Department; it reads neither Alert_Master nor Alert_User_Map (the table said it did).
- spr_SaveFollowupConfirmed (the step 46 and step 47 tables): ActionItem_User_Map added to the Reads (the rows of the map are matched to set StatusId).
- New rows: spr_UpdateAlertByUserId in the UN6c1 table (reads none, writes the acting user's row of Alert_User_Map as read) and spr_UpdateActionItem in the UN6d table (it has no caller since step UN6d; reads Action_Item, writes Action_Item, ActionItem_User_Map and Minutes).

## Drawn from

BMMS/UserControl/MeetingSummary.ascx and .ascx.cs; BMMS/DashBoard/DashBoard.aspx.cs (the two Reload calls);
BMMSBAL/MeetingMgr.cs (GetDashboardMeetings) and DepartmentMgr.cs (GetDashboardDepartments); BMMSDAL/MeetingDB.cs
(GetDashboardMeetings) and DepartmentDB.cs (GetDashboardDepartments); Database/BMMS-Fix-DashboardMeetings-Step42.sql
(fn_MeetingDashboardState, fn_UserDepartmentScope, fn_AgendaStatusGroup, spr_GetDashboardMeetings,
spr_GetDashboardDepartments); Database/BMMS-Test-DashboardMeetings-Step42.sql (header: what it checks);
Database/README.md (section Step UN6b).
