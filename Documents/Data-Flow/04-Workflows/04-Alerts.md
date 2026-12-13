# Workflow: Alerts

- Title: Workflow: Alerts
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX7 (database step 71: the Controllers who get an alert row are read by the role code controller, no longer as RoleId 2 (one decision row, two diagram labels, one table row); the rejections of the agenda finalisation are written by spr_AgendaFinalizeByMeetingId itself (two diagram nodes, one table row, one decision row)); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); WF2g (the AMN decision row after Agenda Finalisation, the Save minutes call of spr_UpdateAlertByMeetingId, the line number); UD1d (step 59: the decision rows "Who is alerted when a Manager enters a new item" and "What happens to the AMN rows later", the move row and the AMN row of the Managers' alerts, the row of the item entered or updated, the code finding 3); WF2e4 (the new section "Alerts written by every action": the creation of every alert type, which action writes which alert to whom; the four existing flowcharts now run top-down, the fourth split in two; the introduction points to the new section); WF2e1 (the new section "Alerts written when an agenda item is entered or updated": the recipients of each save procedure, the alert rows made unread again, the Update mail, Delete; the decision row of step 54 corrected; the row "Whether an edited item alerts again" completed); IU1 (step 55): two rows of the first decision points table (who gets the meeting and committee alert and mail, who gets an action item row at finalisation); UD1c (step 54): one decision row of the section "Alerts of the Managers of a department" (a Manager's new item alerts the other Managers of its department); UD1b (step 53): the new section "Alerts of the Managers of a department: created, handled, closed" and two changed decision rows; MR1 (step 52): two rows of the decision points of the section "Approval from the Dashboard"; UN6c2b (step 45): the Unread alerts card and the note that the filters do not apply to the Alerts card; UN6c2a (step 44): the section "Approval from the Dashboard: My approvals and Approve or Reject"; UN6c1 (step 43): how an alert is listed, read, removed and counted; the rest not written yet
- Commit: 264c608
- Last updated by: SX7, based on 264c608 (the parts named under Applies to); RN1, based on 59d93af (the role name and code); WF2g, based on 553677c; UD1d, based on 871901c; WF2e4, based on fc7320a (earlier: WF2e1, based on 31c81ab)
- Status: Draft
- Verified against: for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_AddEditAgendaByManager, spr_UpdateAgendaByAgendaId, spr_AgendaFinalizeByMeetingId), git diff against 264c608 of BMMS/Master/AgendaFinalization.aspx.cs, Database/README.md section Step SX7; for WF2g: BMMS/Master/MinutesUpdate.aspx.cs (lines 655 to 661), BMMSDAL/AlertDB.cs, the text of spr_UpdateAlertByMeetingId on BMMS_Test (as read by the main session), BMMS/Master/AgendaFinalization.aspx.cs (RejectAgenda, GenerateMail), Database/BMMS-Fix-DepartmentApprovers-Step53.sql, Database/BMMS-Fix-ManagerNewItem-Step59.sql (fn_DashboardAlerts), Database/README.md (Known items); for UD1d: Database/BMMS-Fix-ManagerNewItem-Step59.sql (the insert of spr_AddEditAgendaByManager, the move in spr_AddEditAgendaByController, fn_DashboardAlerts, the clean-up), Database/README.md (section Step UD1d); for WF2e4: the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_UpdateAgendaByAgendaId, spr_AddEditAgenda, spr_AddEditAgendaByManager and spr_AddEditAgendaByController (alert type lines), spr_AddEditMeeting, spr_AddEditCommittee, spr_AgendaFinalizeByMeetingId, spr_MinutesFinalizeByMeetingId, spr_UpdateMinutes, spr_UpdateAlertByMeetingId, spr_RerouteWaitingAgendas, spr_GetAlertMailId, spr_GetAgendaUpdateMailId, spr_GetMeetingCommitteeMailId, fn_FunctionalUsers, the Alert_Type rows in spr_sys_ResetDatabase, foreign-keys.txt, constraints.txt), Database/BMMS-Fix-ResetDatabase-Seeds.sql (the Alert_Type insert, line 137), Database/BMMS-Fix-AgendaRouting-Step20.sql (the one call of spr_RerouteWaitingAgendas, line 766), BMMS/Master/AgendaFinalization.aspx.cs (btnFinalize_Click, RejectAgenda), BMMS/Master/MinutesUpdate.aspx.cs (the call of AlertMgr.UpdateAlertByMeetingId, line 661), BMMS/Master/Meeting.aspx.cs and Committee.aspx.cs (btnSave_Click), a search of every .cs file for the callers of the alert procedures, System-Manual/07-Mail.md; for WF2e1: BMMS/Master/Agenda.aspx.cs (btnSave_Click, grvAgenda_RowCommand, GenerateUpdateMail), BMMSBAL/AgendaMgr.cs, the BMMS_Test catalog of step 57 (modules spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController, spr_SetManagerAlertRows, fn_DepartmentManagers, fn_DashboardAlerts, spr_GetAgendaUpdateMailId, spr_DeleteAgendaByAgendaId; foreign keys), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (the Alert_User_Map insert of spr_AddEditAgendaByManager, line 1927; fn_DashboardAlerts, line 608), Database/BMMS-Fix-ManagerScope-Step54.sql (the same insert, line 690), Database/BMMS-Fix-ResetDatabase-Seeds.sql (lines 109-110, the Roles insert at line 228; no Users row read) and Database/BMMS-Fix-GovernanceLog-Step56.sql (the Roles insert, line 2639), Documents/Data-Flow/03-Program-to-Program/04-Agenda-Entry-and-Routing.md; for IU1: Database/BMMS-Fix-InactiveUsers-Step55.sql (fn_FunctionalUsers and its readers, by Database/README.md), BMMS-Test-InactiveUsers-Step55.sql (the parts named in the README), Database/README.md (section Step IU1); for UD1c: Database/BMMS-Fix-ManagerScope-Step54.sql (the comment block of spr_AddEditAgendaByManager; the alert insert itself read at WF2e1), Database/README.md (section Step UD1c, owner answer 6); for UD1b: Database/BMMS-Fix-DepartmentApprovers-Step53.sql (the functions and procedures named in the section's "Drawn from"), BMMS/Master/User.aspx.cs and BMMSBAL/UserMgr.cs (diff), Database/README.md (section Step UD1b), Tests/packs/two-approvers/README.md; for MR1: Database/README.md (section Step MR1), BMMSBAL/UserMgr.cs and MeetingMgr.cs (diff); the Fix script was not read line by line; for UN6c2b: BMMS/DashBoard/DashBoard.aspx and .aspx.cs (the note of the Alerts card, SetUnreadAlerts in LoadAlertGRV), BMMS/UserControl/MeetingSummary.ascx.cs (SetUnreadAlerts, SetCount), Database/README.md (section Step UN6c2b); for UN6c2a: BMMS/DashBoard/DashBoard.aspx.cs (LoadApprovals, lnkApproval_Click, BindAgendaDetails, btnApprove_Click, btnReject_Click), Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (read in full), Database/README.md (section Step UN6c2a, Known items), the tester run of 2026-11-14 and the owner's tests as given; for UN6c1: BMMS/DashBoard/DashBoard.aspx.cs (alert region, lnkSource_Click, Remove), BMMS/MasterPage/Main.Master.cs
  (alert count), Database/BMMS-Fix-DashboardAlerts-Step43.sql (fn_DashboardAlerts, spr_GetDashboardAlerts, spr_GetAlertCount,
  spr_RemoveAlertForUser, the two mail procedures), Database/README.md (section Step UN6c1), the owner's test result as given
- To confirm: nothing open for the flow
- Change record (WF2g): WF2g, based on 553677c: the AMN decision row said Agenda Finalisation removes the rows from the list; it does not (the finalisation rejects each pending item as ACR, so the rows show ACR, unread, with the mail). Only the first committed Save minutes on Update Minutes hides the agenda alert rows of the meeting (spr_UpdateAlertByMeetingId). The From, to, data row and the decision row of that call now say "once, after a committed Save minutes (before step FU3: after each saved row)"; the procedure is in no Database/ script (Known item of Database/README.md); the line number in Verified against is 661, not 609.
- Change record: UD1d, based on 871901c: the line "Differs from the UD1c/UD1b requirement" is removed from the decision row "Who is alerted when a Manager enters a new item" (the code now follows the requirement); the AMN rows, the move and the later life of the rows are added. WF2e4, based on fc7320a. Corrected: nothing in the earlier text was wrong. Changed: the four flowcharts say `flowchart TB` where they said `LR`, with the same nodes and edges; the fourth (agenda item entered or updated, 16 nodes in five lanes) is split in two diagrams, one for a new item and one for an Update and a Delete, with the same node ids; the "To confirm" line that said the creation of the other alerts was not drawn is replaced by the new section. Added: the section "Alerts written by every action" and a sentence in the introduction. The rest is kept. Consistency pass (WF2e4): the alert type codes had no meaning at first use; a paragraph in the introduction now gives them (as in 14-Mail-Sending.md and 01-Agenda-Life-Cycle.md); the recipients of each alert and mail were compared with 14-Mail-Sending.md and 02-Level1-Modules.md and agree. Earlier, WF2e1, based on 31c81ab. Corrected: (1) the decision row "Who is alerted when a Manager enters a new item (step 54)" said "besides the step 53 recipients, the other active Managers of the item's department" from the comment block of spr_AddEditAgendaByManager; the Alert_User_Map statement was read and the row now states the recipients as the code has them, per save procedure, with the one line that says where they differ from the UD1c and UD1b requirement; (2) the row "Whether an edited item alerts again" said an edit shows the alert unread again: it does so only when a saved field changed, and not for the person who saved, rows marked as handled and rows of inactive users (read from the three save procedures). Added: the section "Alerts written when an agenda item is entered or updated" and the sentence in the introduction that points to it. The rest is kept.
This workflow follows an alert after it exists: who sees it, how it is read, removed and counted. The writing
of alerts (an agenda item entered, approved or rejected, a meeting or a committee saved) is done by the save
procedures of the other areas and is described in their files. For an agenda item that is entered or updated it is drawn in the
section "Alerts written when an agenda item is entered or updated" below (the program-to-program file is
[Agenda Entry and Routing](../03-Program-to-Program/04-Agenda-Entry-and-Routing.md)). The creation of every alert type, with the
action that writes it and the people it goes to, is gathered in the section "Alerts written by every action" at the end.

The alert type codes used below: for an agenda item AC Agenda Creation (waits for the Managers of the department), AMA Manager
Approved (waits for the Controller), AMR Manager Rejected, ACA Controller Approved, ACR Controller Rejected, AF Agenda Finalized
(never written); MC Meeting Created, MU Meeting Updated, CC Committee Created, CU Committee Updated; MF Minutes Finalized (never
written). The same codes are the status codes of an agenda item in [01 Agenda Life Cycle](01-Agenda-Life-Cycle.md); the mails that go with
the alerts are in [14 Mail Sending](../03-Program-to-Program/14-Mail-Sending.md).

Since step 45 (UN6c2b) the Dashboard also shows the unread count as the "Unread alerts" summary card (for the
Controller, Management, Manager and User). It is the unread count of the Alerts card's own list (the rule of the
header count), a dash when the list cannot be read, and it follows no filter: the Committee and Department drop-downs
at the top do not apply to the Alerts card, which says "Your own alerts, for every committee. The filters at the top
do not apply."

## Lanes

- Recipient (any role except Admin): opens the Dashboard, chooses Recent, Unread or All, opens an alert, removes it
  from the list.
- Controller and Manager: the same, and approve or reject the item from the alert's panel. A Controller does not
  see ACA and ACR alerts (the Controller's own decisions); a Manager does not see AMA and AMR alerts (the
  Manager's own decisions).
- Admin: has no functional alerts. The card says "No alerts.", the header "Alerts (0)", and no functional mail goes
  to the Admin.
- Database: lists by one rule from the acting user id, marks read, hides the person's own row, counts.

## Workflow diagram

```mermaid
flowchart TB
    subgraph Recipient
        r1(["Opens the Dashboard"])
        r2{"Which link?"}
        r3(["Opens an alert"])
        r4{"Remove from my list?"}
    end
    subgraph Controller_and_Manager["Controller and Manager"]
        c1(["Approve or Reject in the alert's panel"])
    end
    subgraph Admin
        a1(["Sees No alerts. and Alerts (0)"])
    end
    subgraph Database
        d1["List by fn_DashboardAlerts: role from the database"]
        d2["Recent: all unread and read of the last 7 days"]
        d3["Unread or All: one page of 10"]
        d4["Mark the person's row read"]
        d5["Hide the person's own row, nothing deleted"]
        d6["Count the unread: header Alerts (n)"]
    end

    r1 --> d1
    d1 -->|"Admin role: no rows"| a1
    d1 --> r2
    r2 -->|"Recent (default)"| d2
    r2 -->|"Unread, All"| d3
    d2 --> r3
    d3 --> r3
    r3 --> d4
    d4 --> d6
    r3 --> r4
    r3 --> c1
    c1 --> d6
    r4 -->|"yes"| d5
    d5 --> d6
    r4 -->|"no"| d6
```

| From | To | Data | Notes |
|---|---|---|---|
| Recipient | Database | Acting user id, mode, page number | The role comes from the database, never from the page |
| Database (list) | Admin | No rows | The Admin role gets none of the eleven functional alert types; the rows stay in the tables |
| Recipient | Database | Recent, Unread or All | Recent: every unread alert and the read ones whose event date is today or in the seven days before; All: everything not removed |
| Recipient | Database (mark) | Alert id | Only the row of that user; the list is read again in the mode chosen |
| Controller or Manager | Database (count) | Approve or Reject | The header count is read again after the decision |
| Recipient | Database (hide) | The alert row id | StatusId 0 on the person's own row; another user's or an unknown id gives Reason 4 and changes nothing |
| Database (hide) | Recipient | The alert gone from the list | An edit of the item (step 36) shows the alert again, unread |
| Database (count) | Recipient | Unread count | "Alerts (n)", or "Alerts" without a number when the count cannot be read |

## Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Which alerts a person may see | Database | Admin none; Controller not ACA and ACR; Manager not AMA and AMR, except a row marked as handled, which is listed whatever its type (since step 53); removed rows never | fn_DashboardAlerts |
| Which alerts Recent shows | Recipient (by link) | Every unread alert and the read alerts of the last 7 days (database server date); Unread and All as named | spr_GetDashboardAlerts (@Mode) |
| The date and the person on an alert | Database | The event: entry, decision, or an edit more than one minute after the decision; a dash where no approver is recorded (before step 35) | fn_DashboardAlerts (EventOn, ActorUserId) |
| Whether a row may be removed | Database | Only the acting user's own row | spr_RemoveAlertForUser |
| Whether the Admin gets functional mail | Database | No: the Admin role is left out of both recipient procedures | spr_GetAlertMailId, spr_GetAgendaUpdateMailId |
| Whether an edited item alerts again | Database | An edit that changes a saved field shows the alert unread again, also one removed from a list (step 36), for every recipient except the person who saved; rows marked as handled and rows of inactive users stay as they are; an edit that changes nothing leaves the alert as it is (step 53) | the Update branches of spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController |
| Who gets the alert row and the mail of a meeting or committee saved (MC, MU, CC, CU; step 55) | Database | The same users for both: active, not the protected system account, not the Admin role, not the person who saved; a user without an address keeps the alert and gets no mail; with nobody to mail, no mail is sent | fn_FunctionalUsers (read by spr_AddEditMeeting, spr_AddEditCommittee, spr_GetMeetingCommitteeMailId) |
| Who gets an action item row at minutes finalisation (step 55) | Database | The users of fn_FunctionalUsers: no row for the Admin role; no back-fill for a user made active later; rows already saved for the Admin role or now-inactive users are kept and not shown | spr_MinutesFinalizeByMeetingId |

## Approval from the Dashboard: My approvals and Approve or Reject (step UN6c2a)

A Controller and a Manager see what waits for them in the My approvals panel and in the Waiting for me column, and
decide from the Agenda Alert panel. One database rule (fn_AgendaWaitingFor) decides who may decide an item, so the
panel, the column, the buttons and the approval agree. The other roles have no panel: the User, Management, Executive
and the Admin see items and alerts but are never offered Approve or Reject.

### Lanes

- Controller: sees the items at AMA in My approvals (by the rule he may also reject an item at AC, but the panel and
  the buttons are about AMA); opens one; Approve or Reject; the decision is saved, the mail goes out, the lists load
  again.
- Manager: sees the items at AC of his departments, other than his own (since step 53 every active Manager of the
  item's department; before: the items routed to him by the creator's manager or an alert row); the same steps. A Manager sees only what the server lets him approve.
- Other roles (User, Management, Executive, Admin): no panel; an opened item is read-only.
- Database: lists by the rule from the acting user id and the database server's date; answers what the person may do
  with an opened item; refuses what the rule does not allow.

### Workflow diagram

```mermaid
flowchart TB
    subgraph Controller
        c1(["Opens My approvals (items at AMA)"])
        c2{"Open the item"}
        c3{"Approve or Reject?"}
    end
    subgraph Manager
        m1(["Opens My approvals (items routed to him at AC)"])
        m2{"Open the item"}
        m3{"Approve or Reject?"}
    end
    subgraph Other_roles["User, Management, Executive, Admin"]
        o1(["No panel; an item is read-only"])
    end
    subgraph Database
        d1["List by fn_AgendaWaitingFor: agenda open, meeting date not passed"]
        d2["Mark the person's own alert read"]
        d3["Answer: CanApprove, agenda open, date open"]
        d4{"Date open and may approve?"}
        d5["Save the decision, mail, alert for the creator"]
        d6["Refuse: Reason 14, or nothing saved"]
        d7["Read-only panel with the meeting-date message"]
        d8["Lists load again: panel, Waiting for me, Alerts, header count"]
    end

    c1 --> d1
    m1 --> d1
    d1 -->|"Role other than Controller and Manager: Reason 4"| o1
    d1 --> c2
    d1 --> m2
    c2 --> d2
    m2 --> d2
    d2 --> d3
    d3 --> d4
    d4 -->|"yes"| c3
    d4 -->|"yes"| m3
    d4 -->|"date passed"| d7
    c3 --> d5
    m3 --> d5
    d5 -->|"Reason 14 or a changed state"| d6
    d5 --> d8
    d6 --> d8
    d7 --> d8
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller or Manager | Database (list) | Acting user id, committee and department last chosen, page number | The panel follows both drop-downs; a Manager's department must be one of his |
| Database (list) | Other roles | Reason 4, no rows | The panel is hidden; the system account gets Reason 12 and the panel is hidden too |
| Controller or Manager | Database (mark) | The alert id of the row | Opening marks the person's own alert read, no other person's |
| Database (answer) | Controller or Manager | CanApprove, CanReject, AgendaOpen, DateOpen | Approve and Reject are shown when he may approve and the agenda is open; with the date passed the item is read-only and the message "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." shows above Close and "Remove from my list" |
| Controller or Manager | Database (save) | Approve or Reject, the comments | The page asks the state again for the date; the procedure checks the rule again |
| Database (save) | Controller or Manager | Result 1, or Reason 14 | After Result 1 the mail is sent; a mail failure leaves the decision saved |
| Database (save) | Controller or Manager | The lists | The panel, the Waiting for me counts, the Alerts card and the header count are read again |

### Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Whether a person has the My approvals panel | Database | Controller and Manager only (Reason 4 for every other role, Reason 12 for the system account) | spr_GetDashboardApprovals |
| Which items are in the panel and in Waiting for me | Database | The person may approve it, the meeting's agenda is Open and the meeting date is today or later (database server's date) | fn_AgendaWaitingFor (IsWaiting) |
| Which items a Manager may decide | Database | At AC, and he is an active Manager of the item's department, not the creator; the Reporting Person and the alert rows no longer decide (since step 53; before: the creator's manager, or any alert row of the item) | fn_AgendaWaitingFor |
| Which items a Controller may decide | Database | Approve at AMA; reject at AC or AMA. The panel and the buttons are shown at AMA only | fn_AgendaWaitingFor; DashBoard.aspx.cs `BindAgendaDetails` |
| Whether Approve and Reject are shown | Database | May approve and the agenda Open; with the meeting date passed, read-only with the message | spr_GetAgendaApprovalState |
| Whether a decision is saved | Database | The rule again (Reason 14 when not allowed); since step 52 a Manager's decision after the meeting date is also refused by the procedure (Reason 28, nothing saved, no mail, no alert); the page checks the date first (step M6a); the Controller's reject after the meeting date stays possible | spr_UpdateAgendaByAgendaId; DashBoard.aspx.cs |
| Whether a Manager may be released (role changed away from Manager, a department removed, Deactivate) | Database | Refused (Reason 24) while items routed to him wait: open ones (meeting date not passed, or no date) and past ones (date passed, agenda never finalized, which only the Controller's Agenda Finalization closes), and while he is the last active Manager of a department with items waiting. The personal part reads the same rule as the panel | fn_ManagerReleaseRefusal (reads fn_AgendaWaitingFor); spr_AddEditUser; spr_SetUserStatusByUserId |
| What the person sees when the state cannot be read | Page | Read-only, with "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again." (before a decision: "The item could not be checked, so nothing was changed. Try again.") | DashBoard.aspx.cs |
| What happens to an item of a meeting whose date has passed | Database | It is not listed in My approvals or counted in Waiting for me; nobody can approve it; the message tells the person it will be rejected when the agenda is finalised (Agenda Finalize, as the Glossary records) | fn_AgendaWaitingFor; DashBoard.aspx.cs (message text) |

## Alerts of the Managers of a department: created, handled, closed (step UD1b)

Since step 53 an item waiting at AC has one alert, and every active Manager of the item's department has a row on it. The rows
are written and changed in the database; each Manager sees only his own row.

### Lanes

- User: saves a new item. By the route, the item waits at AC (every Manager of the department gets an unread row), or goes to the
  Controllers (they get the alert), or is refused (no alert).
- Manager (any of the department): sees the item under Unread; decides it; or finds his row greyed under All when another Manager
  decided, when he left the department, or when the Controller moved the item.
- Controller: may move an item at AC to another department; decides at AMA.
- Admin: changes a Manager's role, departments or status in User Master; gets no alert of any kind of the agenda, meeting or
  committee.
- Database: writes the rows, marks them, lists them.

### Workflow diagram

```mermaid
flowchart TB
    subgraph User
        u1(["Saves a new item"])
    end
    subgraph Manager
        m1(["Sees the item under Unread"])
        m2{"Decides it?"}
        m3(["Sees a grey row under All with the line"])
    end
    subgraph Controller
        c1(["Moves the item at AC to another department"])
    end
    subgraph Admin
        a1(["Changes a Manager: role, department removed, or Deactivate"])
    end
    subgraph Database
        d1{"Route of the item"}
        d2["Unread row for every active Manager of the department"]
        d3["Alert for the active Controllers"]
        d4["Refused: Reason 29, 11 or 15"]
        d5["Other Managers' rows: Handled by [Name (login)]"]
        d6["Rule 12 allows it: his waiting rows: No longer Manager of the department"]
        d7["Rows of the old department's Managers: Item moved to another department; rows of the new department's Managers"]
    end

    u1 --> d1
    d1 -->|"M: the department has an active Manager"| d2
    d1 -->|"C: Reporting Person is an active Controller, or no Manager and the setting says Controller"| d3
    d1 -->|"I or R, or C with no active Controller"| d4
    d2 --> m1
    m1 --> m2
    m2 -->|"first decision"| d5
    d5 --> m3
    a1 --> d6
    d6 --> m3
    c1 --> d7
    d7 --> m3
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Database | New item, department | The route is read for the item's department (fn_AgendaRoute) |
| Database | Manager | One unread row on route M | spr_SetManagerAlertRows; the creator is left out; no row for the Admin role |
| Manager | Database | Approve or Reject | The first decision wins; a second Manager gets Reason 14 |
| Database | Other Managers | Rows marked 'H' (HandledBy the deciding Manager) | Same transaction as the decision; read; never unread again |
| Admin | Database | Role change, department removed, Deactivate | Allowed only when another Manager of the department could decide the waiting items |
| Database | The Manager who leaves | His waiting rows of those departments marked 'N' | User Master says "User [name] was updated. [n] waiting approval alert(s) of [departments] were closed; the other Managers of the department still have them." |
| Controller | Database | A move of an item at AC to another department | The other Managers' rows 'M'; the new department's Managers get rows; a move back opens the 'M' rows. A Manager's new item at AMA (step 59): the old department's AMN rows 'M', the new department's other Managers get AMN rows |
| Database | The other Managers of the department | An AMN row for a Manager's new item (step 59) | Unread, shown while the alert is AMA, read-only panel; the creator gets no row |
| Database | A new, re-activated or newly mapped Manager | Unread rows of the waiting items of his departments | Items on open agendas whose meeting date is today or later; his own 'N' or 'M' row opens again, an 'H' row never |

### Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Whether an item waits for the Managers, goes to the Controllers or is refused | Database | Reporting Person inactive: refused; an active Controller: Controllers; department with an active Manager other than the creator: Managers; else the setting "Department without an active Manager" (Refused or Sent to the Controller) | fn_AgendaRoute |
| Who gets a row on route M | Database | Every active Manager of the department except the creator; never the Admin role | spr_SetManagerAlertRows, fn_DepartmentManagers |
| What happens to the other Managers' rows at a decision | Database | Marked handled 'H' with the deciding Manager and the time | spr_UpdateAgendaByAgendaId |
| Whether a handled row is counted or shown unread | Database | Never; listed under All only | fn_DashboardAlerts, spr_GetDashboardAlerts, spr_GetAlertCount |
| Whether a row can come back to life | Database | 'N' and 'M' rows open again when the Manager is mapped to the department again or the item moves back; 'H' never | spr_SetManagerAlertRows |
| Whether a Manager may leave a department | Database | Refused (Reason 24) only when no other Manager of the department could decide an item waiting for him; otherwise allowed, and his waiting rows of it are closed | fn_ManagerReleaseRefusal |
| Who gets mail of the item later | Database | A handled Manager gets no later mail of the item | spr_GetAlertMailId, spr_GetAgendaUpdateMailId |
| Who is alerted when a Manager enters a new item (steps 53, 54 and 59) | Database | spr_AddEditAgendaByManager, Save: rows (AMA) for the Controllers (since step 71 the users whose role has the role code controller; before it the users of RoleId 2), for every user whose home department is the item's department, and for the users of fn_DepartmentManagers for the item's department, whatever their home department; active, not the system account, never the Admin role. Since step 59 the creator is left out (he gets his row at the Controller's decision, as before) and the row of every other Manager of the department is marked AMN, "New item by another Manager", shown to him while the alert is AMA. spr_AddEditAgendaByController, Save: rows (ACA) only for the users whose home department is the item's department (no Controller group, same filters). Until step 71 the Controllers were read as RoleId 2, the Controller as the reset seed makes the roles (Database/BMMS-Fix-ResetDatabase-Seeds.sql); the role code does not depend on the number | spr_AddEditAgendaByManager (the Alert_User_Map insert of the Save branch), spr_AddEditAgendaByController, fn_DepartmentManagers |
| What happens to the AMN rows later (step 59) | Database | An edit makes them unread again (existing refresh), with no Update mail; the Controller's decision makes the alert ACA or ACR and the row shows that type, unread, with the decision mail; the Controller's move of the item to another department marks the old department's AMN rows 'M' ("Item moved to another department") and gives the new department's other Managers AMN rows; Delete removes the rows. Agenda Finalisation does not remove them: an item still waiting is rejected (ACR), and the rows show that type, unread, with the mail. The first committed Save minutes of the meeting on Update Minutes hides them (spr_UpdateAlertByMeetingId, which no Database/ script creates; Database/README Known item); an item never decided keeps the row until it is read or removed | spr_AddEditAgendaByController, spr_UpdateAgendaByAgendaId (unchanged), spr_DeleteAgendaByAgendaId, spr_UpdateAlertByMeetingId, MinutesUpdate.aspx.cs, fn_DashboardAlerts |

Drawn from (UD1b): Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_AgendaRoute, fn_DepartmentManagers, spr_SetManagerAlertRows,
fn_DashboardAlerts, spr_GetAlertMailId, spr_GetAgendaUpdateMailId; the comment blocks of spr_AddEditAgenda, spr_UpdateAgendaByAgendaId,
spr_AddEditAgendaByController, spr_AddEditUser and spr_SetUserStatusByUserId), BMMS/Master/User.aspx.cs and BMMSBAL/UserMgr.cs (the Released
message), Database/README.md (section Step UD1b), Tests/packs/two-approvers/README.md.

## Alerts written when an agenda item is entered or updated (step WF2e1)

The alert of an agenda item is written by the save procedure of the role that saves it (the page chooses the procedure by the
role in the session). A new item gets one alert and one row for each recipient; an Update writes no new row, it only makes the existing
rows unread again. The recipients of each procedure are in the decision point "Who is alerted when a Manager enters a new item" above and in
the decision points of this section. The program-to-program view is
[Agenda Entry and Routing](../03-Program-to-Program/04-Agenda-Entry-and-Routing.md).

### Lanes

- User: saves a new item (route M or C, or refused, as in the section on step 53) or updates an item he entered.
- Manager: saves a new item in one of his active departments (it starts at AMA, approved by himself) or updates an item of his departments
  or one he entered.
- Controller: saves a new item (it starts at ACA, approved by himself), updates any item, may move an item at AC to another department,
  and is the only role that deletes an item.
- Recipient: the person who has a row. A Manager does not see AMA and AMR rows (unless marked as handled), a Controller does not see ACA
  and ACR rows; the Admin role has none.
- Database: writes the rows, makes them unread again, removes them with the item.

### Workflow diagram

Diagram 1: a new item.

```mermaid
flowchart TB
    subgraph User
        u1(["Saves a new item"])
    end
    subgraph Manager
        m1(["Saves a new item in his department"])
    end
    subgraph Controller
        c1(["Saves a new item"])
    end
    subgraph Database
        d1["spr_AddEditAgenda: route M gives the department's Managers rows, route C the Controllers"]
        d2["spr_AddEditAgendaByManager: rows for the Controllers, the home department and the Managers of the department"]
        d3["spr_AddEditAgendaByController: rows for the users of the home department"]
    end
    subgraph Recipient
        r1(["Sees the alert under Unread, or not: the Manager role does not see AMA and AMR"])
    end

    u1 --> d1
    m1 --> d2
    c1 --> d3
    d1 --> r1
    d2 --> r1
    d3 --> r1
```

Diagram 2: an Update and a Delete.

```mermaid
flowchart TB
    subgraph User
        u2(["Updates an item"])
    end
    subgraph Manager
        m2(["Updates an item"])
    end
    subgraph Controller
        c2(["Updates an item"])
        c3(["Deletes an item"])
    end
    subgraph Database
        d4{"A saved field changed?"}
        d5["Rows unread and shown again, except the person who saved, handled rows and inactive users"]
        d6["Alert left as it is, no mail"]
        d7["Update mail to the users of the refreshed alert"]
        d8["Alert removed with the item, its rows go with it"]
    end
    subgraph Recipient
        r1(["Sees the alert under Unread, or not: the Manager role does not see AMA and AMR"])
    end

    u2 --> d4
    m2 --> d4
    c2 --> d4
    d4 -->|"yes"| d5
    d4 -->|"no"| d6
    d5 --> d7
    d5 --> r1
    c3 --> d8
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Database | A new item | spr_AddEditAgenda; the route decides the recipients (section on step 53) |
| Manager | Database | A new item in one of his active departments | spr_AddEditAgendaByManager; rows by the decision point of step 54 above |
| Controller | Database | A new item | spr_AddEditAgendaByController; rows only for the users whose home department is the item's department |
| User, Manager, Controller | Database | An Update of the item | Each role's own procedure; the Update compares the saved values with the new ones |
| Database | Recipient | Rows unread again | Only when a saved field changed; not the person who saved, not rows marked as handled ('H', 'N', 'M'), not inactive users; a row the person had removed from his list is shown again |
| Database | Recipient | The Update mail | spr_GetAgendaUpdateMailId, the same users as the refreshed rows who have an address; the Admin role is left out; a Controller on an ACA or ACR alert and a Manager on an AMA or AMR alert are left out |
| Controller | Database | A Delete | The alert of the item is removed and its rows with it; nobody is told |

### Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Which procedure writes the alert | Page | By the role in the session: Controller, Manager, any other role spr_AddEditAgenda | Agenda.aspx.cs `btnSave_Click` |
| Who gets the rows of a new item | Database | By procedure: see the decision points "Who gets a row on route M" and "Who is alerted when a Manager enters a new item" above; route C of spr_AddEditAgenda gives the active Controllers rows (alert type AMA) | the three save procedures; spr_SetManagerAlertRows |
| Whether the creator has a row on his own item | Database | Not on route M; yes on a Manager's item and on a Controller's item when the creator is in the recipient list of his procedure | the Alert_User_Map inserts |
| Whether an Update alerts again | Database | Only when one of Subject Type, Subject No, Short Text, Agenda Type, Agenda Text, the agenda text file name, Proposed Resolution, the attachment names, the Manager's comment or the Controller's comment changed (the Controller's procedure also the department); text is compared exactly | the Update branches of the three save procedures |
| Whether an Update sends mail | Page, Database | Not when nothing changed or when nobody with an address is left; the person who saved is the To address | Agenda.aspx.cs `GenerateUpdateMail`; spr_GetAgendaUpdateMailId |
| Whether the rows are shown | Database | A row is listed unless the filter of the role hides it (Manager: AMA and AMR unless handled; Controller: ACA and ACR unless handled; Admin: all functional types) | fn_DashboardAlerts |
| What a Delete does to the alert | Database | The alert of the item is deleted, the rows with it (foreign key cascade); the minutes row and action items of the item go too | spr_DeleteAgendaByAgendaId |

Drawn from (WF2e1): BMMS/Master/Agenda.aspx.cs (btnSave_Click, grvAgenda_RowCommand, GenerateUpdateMail), the BMMS_Test catalog of step 57 (spr_AddEditAgenda,
spr_AddEditAgendaByManager, spr_AddEditAgendaByController, spr_SetManagerAlertRows, spr_GetAgendaUpdateMailId, spr_DeleteAgendaByAgendaId,
fn_DashboardAlerts, the foreign keys of Alert_User_Map), Documents/Data-Flow/03-Program-to-Program/04-Agenda-Entry-and-Routing.md.

## Alerts written by every action (step WF2e4)

An alert is one row of Alert_Master (the event, with its type code) and one row of Alert_User_Map for each person it goes to. Eleven
types are seeded by Reset Database (table Alert_Type): CC, CU, MC, MU, AC, AMA, AMR, ACA, ACR, AF and MF. Nine are written by the
procedures below. AF (Agenda Finalized) and MF (Minutes Finalized) are seeded, but no procedure of the database writes them: the
finalisation of an agenda and of minutes writes no alert. The action items of the minutes are not alerts: they are rows of
ActionItem_User_Map, shown on the Action Items card. The agenda part is described in more detail in
[01 Agenda Life Cycle](01-Agenda-Life-Cycle.md) ("Who is alerted and who is mailed"), the meeting part in
[02 Meeting Life Cycle](02-Meeting-Life-Cycle.md) ("Mails and alerts per stage"), the minutes part in
[03 Minutes Life Cycle](03-Minutes-Life-Cycle.md); the mails that go with the alerts in
[14 Mail Sending](../03-Program-to-Program/14-Mail-Sending.md). This section lists every type once.

### Lanes

- User: saves or updates an agenda item (alert types AC or AMA).
- Manager: saves a new item (AMA), approves or rejects an item at AC (AMA, AMR).
- Controller: saves a new item (ACA), approves at AMA or rejects at AC or AMA (ACA, ACR), finalises the agenda (each pending item is
  rejected, ACR), updates minutes, finalises minutes, and, as the Admin does, saves meetings and committees (MC, MU, CC, CU).
- Admin: saves meetings and committees (the same procedures as the Controller). The Admin role is never given an alert row.
- Database: writes the alert and the rows in the procedure that saves the change.
- Recipient: a person who gets a row; who sees it is decided by the filters of the first decision point above.

### Workflow diagram 1: agenda alerts

```mermaid
flowchart TB
    subgraph User
        u1(["Saves a new item"])
    end
    subgraph Manager
        m1(["Saves a new item"])
        m2(["Approves or rejects at AC"])
    end
    subgraph Controller
        c1(["Saves a new item"])
        c2(["Approves at AMA, or rejects at AC or AMA"])
        c3(["Finalizes the agenda"])
    end
    subgraph Database
        d1["spr_AddEditAgenda: new alert, type AC on route M, type AMA on route C"]
        d2["spr_AddEditAgendaByManager: new alert, type AMA"]
        d3["spr_AddEditAgendaByController: new alert, type ACA"]
        d4["spr_UpdateAgendaByAgendaId, Manager: the alert changes to AMA or AMR"]
        d5["spr_UpdateAgendaByAgendaId, Controller: the alert changes to ACA or ACR"]
        d6["spr_AgendaFinalizeByMeetingId: each pending item is rejected as above, type ACR. No alert of its own"]
    end
    subgraph Recipient
        r1(["Gets an unread row"])
    end

    u1 --> d1
    m1 --> d2
    c1 --> d3
    m2 --> d4
    c2 --> d5
    c3 -->|"one rejection for each pending item"| d6
    d6 --> d5
    d1 -->|"route M: Managers of the department. Route C: the Controllers"| r1
    d2 -->|"Controllers, home department, Managers of the department"| r1
    d3 -->|"users of the home department"| r1
    d4 -->|"AMA: Controllers and the creator. AMR: the creator"| r1
    d5 -->|"the creator, and every unmarked row again"| r1
```

### Workflow diagram 2: meeting, committee and minutes

```mermaid
flowchart TB
    subgraph Controller_and_Admin["Controller and Admin"]
        a1(["Saves or updates a meeting"])
        a2(["Saves or updates a committee"])
    end
    subgraph Controller
        c1(["Saves minutes: a Followup decision"])
        c2(["Finalizes the minutes"])
        c3(["Finalizes the agenda"])
    end
    subgraph Database
        d1["spr_AddEditMeeting: a new alert each time, type MC or MU"]
        d2["spr_AddEditCommittee: a new alert each time, type CC or CU"]
        d3["spr_UpdateMinutes: an action item row for the item's creator"]
        d4["spr_UpdateAlertByMeetingId: the agenda alert rows of the meeting no longer shown"]
        d5["spr_MinutesFinalizeByMeetingId: action item rows for the functional users, no alert"]
        d6["spr_AgendaFinalizeByMeetingId: no alert of its own"]
    end
    subgraph Recipient
        r1(["Gets an alert row: the Alerts card"])
        r2(["Gets an action item row: the Action Items card"])
    end

    a1 --> d1
    a2 --> d2
    d1 -->|"fn_FunctionalUsers, not the person who saved"| r1
    d2 -->|"fn_FunctionalUsers, not the person who saved"| r1
    c1 --> d3
    c1 --> d4
    d3 -->|"the creator, or the Controllers when the creator is inactive"| r2
    c2 --> d5
    d5 -->|"fn_FunctionalUsers, one row for each action item"| r2
    c3 --> d6
```

### From, to, data

| From | To | Data | Notes |
|---|---|---|---|
| User | spr_AddEditAgenda | A new item | Type AC on route M, one unread row for every active Manager of the item's department other than the creator (spr_SetManagerAlertRows); type AMA on route C, one row for each active Controller; refused (no alert): Reason 11, 29 or 15 |
| Manager | spr_AddEditAgendaByManager | A new item | Type AMA; the rows by the decision point "Who is alerted when a Manager enters a new item" above (since step 59: no row for the creator, an AMN row for each other Manager of the department) |
| Controller | spr_AddEditAgendaByController | A new item | Type ACA; rows for the users whose home department is the item's department |
| Manager | spr_UpdateAgendaByAgendaId | Approve or Reject at AC | The one alert of the item changes type (AMA or AMR); no new Alert_Master row. The other Managers' rows are marked handled; every unmarked row is set unread; new rows: for AMA the active Controllers (the role code controller since step 71, before it RoleId 2) and the creator, for AMR the creator only; the deciding Manager's row is marked read |
| Controller | spr_UpdateAgendaByAgendaId | Approve at AMA, Reject at AC or AMA | The alert changes type (ACA or ACR); the creator's row is deleted and written again unread while he is active, not the system account and not of the Admin role; every unmarked row is set unread; the deciding Controller's row is marked read |
| Controller | spr_AgendaFinalizeByMeetingId (since step 71; before it spr_UpdateAgendaByAgendaId, once for each pending item) | Agenda Finalize | Type ACR for each item at AC or AMA, with the rows of a Controller's rejection, in the transaction of the finalize; no alert for the finalisation itself. A refused finalize changes no alert. A meeting without items rejects nothing and alerts nobody |
| Controller, Admin | spr_AddEditMeeting | Save or Update | Type MC on Save, MU on an Update the checks accept; a new alert each time, also for an Update that changes nothing; rows for fn_FunctionalUsers other than the person who saved |
| Controller, Admin | spr_AddEditCommittee | Save or Update | Type CC on Save, CU on Update; a new alert each time; the same recipients |
| Controller | spr_UpdateMinutes | Save minutes, decision Followup | An action item row (not an alert) for the creator of the agenda item when active and not the system account; when the creator is inactive or the system account, a row for each active Controller; an item that already has an action item gets its Directions updated and its rows set read |
| Controller | spr_UpdateAlertByMeetingId | Once, after a Save minutes that was committed (before step FU3: after each saved row); not called when the Save is refused | The agenda alert rows of every item of the meeting get StatusId 0: they are no longer shown. Nothing is written for anybody else. The procedure is in no Database/ script (Database/README Known item) |
| Controller | spr_MinutesFinalizeByMeetingId | Finalize Minutes | Action item rows (not alerts) for fn_FunctionalUsers, one for each action item of the meeting the user has none for; no MF alert |
| spr_UpdateAgendaByAgendaId | the mail | Mail code AMA, AMR, ACA or ACR | The recipients of the mail are read from the same rows ([14 Mail Sending](../03-Program-to-Program/14-Mail-Sending.md)) |

One alert type has no writer of its own in the pages: spr_RerouteWaitingAgendas moved items waiting at AC to AMA once, when database
step 20 was installed (type AMA, rows for the active Controllers that had none); no .cs file calls it.

### Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Which type a new agenda item gets | Database | By the role that saves it and the route: User route M AC, User route C AMA, Manager AMA, Controller ACA | spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController |
| Whether a decision writes a new alert | Database | No: an approval or rejection changes the type of the item's one alert and writes or renews rows | spr_UpdateAgendaByAgendaId |
| Whether a meeting or committee Update writes a new alert | Database | Yes, each Update adds an alert of type MU or CU with its rows, whether or not a field changed (unlike an agenda Update, which writes no new alert and only makes the existing rows unread again) | spr_AddEditMeeting, spr_AddEditCommittee |
| Who gets a meeting or committee alert | Database | The users of fn_FunctionalUsers other than the person who saved (active, not the system account, not the Admin role) | fn_FunctionalUsers |
| Whether the finalisation of the agenda or of the minutes writes an alert | Database | No. The agenda finalisation rejects each pending item as a Controller rejection (ACR; since step 71 inside spr_AgendaFinalizeByMeetingId); the minutes finalisation writes action item rows | spr_AgendaFinalizeByMeetingId, spr_MinutesFinalizeByMeetingId |
| Whether a refused change writes an alert | Database | No: the refusals (for example Reason 14, 28 or 12 of a decision) come before any write | spr_UpdateAgendaByAgendaId, the save procedures |
| Whether action items are alerts | Database | No: they are rows of ActionItem_User_Map, read by the Action Items card | spr_UpdateMinutes, spr_MinutesFinalizeByMeetingId |
| Whether a minutes save ends the agenda alerts of the meeting | Database | Yes: once after a committed Save minutes the agenda alert rows of the meeting's items are no longer shown (the Agenda Finalisation does not do it) | spr_UpdateAlertByMeetingId |
| Who is never given an alert row | Database | The Admin role, the protected system account and inactive users, in every alert procedure above. The creator's action item row of spr_UpdateMinutes (not an alert) names only "active" and "not the system account" | the procedures above |

Code findings of this section. (1) The type AMA is written for three different situations: a Manager's approval, a Manager's own new
item, and a User's item sent straight to the Controllers; the seed describes it as "Agenda Manager Approved". (2) The types AF and MF
are seeded and never written. (3) Since step 59 the recipients of a Manager's new item follow the UD1c and UD1b requirement (the creator left out, the
other Managers of the department with an AMN row); the alert type AMN is on the row (Alert_User_Map.RowAlertTypeCode), not on Alert_Master.

Drawn from (WF2e4): the catalog of BMMS_Test at step 57 (spr_UpdateAgendaByAgendaId, spr_AddEditAgenda, spr_AddEditAgendaByManager,
spr_AddEditAgendaByController, spr_AddEditMeeting, spr_AddEditCommittee, spr_AgendaFinalizeByMeetingId, spr_MinutesFinalizeByMeetingId,
spr_UpdateMinutes, spr_UpdateAlertByMeetingId, spr_RerouteWaitingAgendas, fn_FunctionalUsers, the Alert_Type rows of spr_sys_ResetDatabase,
the foreign keys and the check constraints of Alert_User_Map), BMMS/Master/AgendaFinalization.aspx.cs (btnFinalize_Click; RejectAgenda until step SX7),
MinutesUpdate.aspx.cs (the call of AlertMgr.UpdateAlertByMeetingId), Meeting.aspx.cs, Committee.aspx.cs, BMMS/XML/PageAccess.xml (who
may open Meeting, Committee and the minutes pages), Database/BMMS-Fix-AgendaRouting-Step20.sql (the call of spr_RerouteWaitingAgendas).

## Drawn from

BMMS/DashBoard/DashBoard.aspx.cs (LoadAlertGRV, AlertMode_Click, lnkSource_Click, Remove from my list),
BMMS/MasterPage/Main.Master.cs (alert count), Database/BMMS-Fix-DashboardAlerts-Step43.sql (fn_DashboardAlerts,
spr_GetDashboardAlerts, spr_GetAlertCount, spr_RemoveAlertForUser, spr_GetAlertMailId, spr_GetAgendaUpdateMailId),
Database/README.md (section Step UN6c1). For the section on step UN6c2a: BMMS/DashBoard/DashBoard.aspx.cs
(LoadApprovals, lnkApproval_Click, BindAgendaDetails, btnApprove_Click, btnReject_Click, ShowAgendaPanelMessage),
Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (fn_AgendaWaitingFor, spr_GetAgendaApprovalState,
spr_GetDashboardApprovals, spr_UpdateAgendaByAgendaId), Database/README.md (section Step UN6c2a, Known items).
