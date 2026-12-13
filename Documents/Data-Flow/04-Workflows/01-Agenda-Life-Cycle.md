# Workflow: Agenda Life Cycle

- Title: Workflow: Agenda Life Cycle
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX7 (database step 71 and code: the finalisation rejects and finalises in one transaction or does nothing (Reason 41), the mails after the commit: diagram 2, five rows of its table, the finalisation row of "Who is alerted and who is mailed", three decision rows; the Controllers are read by the role code controller: the CONFIRM point about RoleId 2 closed, four places); SX3 (code only: A6, A7 and A8 at finalisation, A24 the no-Controller-address note: four table rows); WF2g (the decision row on the AMN row after Agenda Finalisation corrected); UD1d (step 59: the alerted-and-mailed rows of a Manager's save, of the Controller's move and decision, the decision rows and the change record; the two "Differs" notes removed); WF2e4 (header only: the text was checked against the code again, no product file changed since 31c81ab, no text change); WF2e1 (the whole life cycle: edit, delete, the Controller's decision, finalisation, the status codes, who is alerted and mailed; one decision row corrected and one added for the alerts of a Manager's new item); UD1c (step 54: one decision-points row, the department of a Manager's new item and his Update); UD1b (step 53: the route of a new item and the Manager's approval); user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX7, based on 264c608 (the parts named under Applies to); SX3, based on bb500ff (four table rows); WF2g, based on 553677c; UD1d, based on 871901c; WF2e4, based on fc7320a (header only); WF2e1, based on 31c81ab
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_AgendaFinalizeByMeetingId; the role code in spr_UpdateAgendaByAgendaId, spr_GetAlertMailId and spr_AddEditAgendaByManager), git diff against 264c608 of BMMS/Master/AgendaFinalization.aspx.cs, Database/README.md section Step SX7 and the owner's tests of 2026-12-12 on BMMS_Test; for SX3: git diff against bb500ff of BMMS/Master/AgendaFinalization.aspx.cs, BMMS/Master/Agenda.aspx.cs, BMMS/DashBoard/DashBoard.aspx.cs and BMMSBAL/AgendaMail.cs, Database/README.md section Step SX3 and the owner's tests of 2026-12-12 on BMMS_Test; for WF2g: BMMS/Master/MinutesUpdate.aspx.cs (line 661, the only caller of AlertMgr.UpdateAlertByMeetingId), BMMSDAL/AlertDB.cs, the text of spr_UpdateAlertByMeetingId on BMMS_Test (as read by the main session), BMMS/Master/AgendaFinalization.aspx.cs (RejectAgenda, GenerateMail), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (spr_UpdateAgendaByAgendaId, spr_GetAlertMailId, as quoted in the requirement), Database/BMMS-Fix-ManagerNewItem-Step59.sql (fn_DashboardAlerts), Database/README.md (Known items); for UD1d: Database/BMMS-Fix-ManagerNewItem-Step59.sql (the insert of spr_AddEditAgendaByManager, the move in spr_AddEditAgendaByController, fn_DashboardAlerts, spr_GetManagerItemCreationMailId), BMMS/Master/Agenda.aspx.cs (GenerateMail), Database/README.md (section Step UD1d); for WF2e1: catalog of BMMS_Test at step 57 (spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController, spr_UpdateAgendaByAgendaId, spr_DeleteAgendaByAgendaId, spr_AgendaFinalizeByMeetingId, spr_CheckAgendaApprovedByMeetingId, spr_CheckAgendaByMeetingId, spr_CheckAgendaFinalizeByMeetingId, spr_GetAgendaApprovalState, spr_GetAgendaLockByMeetingId, spr_GenerateSubjectNoByMeetingId, spr_SetManagerAlertRows, spr_RerouteWaitingAgendas, spr_GetAlertMailId, spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId, spr_GetActiveUserList, fn_AgendaRoute, fn_AgendaWaitingFor, fn_AgendaChangeRefusal, fn_AgendaStatusGroup, fn_DepartmentManagers, fn_DashboardAlerts, foreign-keys.txt), BMMS/Master/Agenda.aspx.cs (grvAgenda_RowCommand, btnSave_Click, CheckItemAccess, CheckNewItemRoute, GenerateMail, GenerateUpdateMail), BMMS/Master/AgendaFinalization.aspx.cs (btnFinalize_Click, RejectAgenda, GenerateMail, LoadAgenda), BMMS/DashBoard/DashBoard.aspx.cs (btnApprove_Click, btnReject_Click, GenerateMail), BMMSBAL/AgendaMgr.cs, BMMSBAL/MeetingMgr.cs (MeetingChangeReason, IsMeetingOpenForChange, IsAgendaOpen, GetMeetingsToActOn), BMMS/XML/PageAccess.xml, Database/BMMS-Fix-ResetDatabase-Seeds.sql (the Agenda_Status and Roles rows only), Database/BMMS-Fix-ManagerScope-Step54.sql (the alert insert of spr_AddEditAgendaByManager), Database/README.md (Step UD1c, owner answer 6); for UD1c: Database/BMMS-Fix-ManagerScope-Step54.sql (the comment block and the Reason 30 checks of spr_AddEditAgendaByManager), Database/README.md (section Step UD1c); for UD1b: Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_AgendaRoute, fn_AgendaWaitingFor, the comment blocks of spr_AddEditAgenda and spr_UpdateAgendaByAgendaId), Database/README.md (section Step UD1b), System-Manual/04-Database (the routing and approval tables)
- To confirm: (1) the Bcc of the "has been Created" mail of the Controller's new item is his Reporting Person only; whether that is intended (WF2e1; a Manager's item is settled by step 59); (2) the status AF is seeded but no procedure sets it (WF2e1); (3) closed by step 71 (SX7): the alert and mail procedures read the Controller role by its role code, no longer as RoleId 2

## Lanes

- User: saves a new item. The system routes it by the item's department, not by the user's Reporting Person alone. Edits an item
  he entered, until a Manager or the Controller has decided it.
- Manager (every active Manager of the item's department): approves or rejects an item that waits at AC, never his own. The
  first decision wins. Saves a new item in a department he is an active Manager of (it starts at AMA, approved by himself), and
  edits the items of his departments and the items he entered.
- Controller: receives the item straight from a User whose Reporting Person is an active Controller, or when the department has
  no active Manager and the setting says Sent to the Controller; decides at AMA (approve or reject); may reject at AC. Saves a
  new item (it starts at ACA), edits any item and may move it to another department, deletes items, and finalises the agenda of a
  meeting on Agenda Finalization (the page is open to the Controller only).
- Admin: nominates the Managers (User Master) and sets what happens to an item of a department without a Manager (System
  Settings, "Department without an active Manager"). Also sets the System Settings option "Controller can add, edit and delete
  agenda items after the agenda is finalized". The Admin role takes no part in an item and is never alerted or mailed about one.
- Database: decides the route, writes the alerts, locks the item at a decision, copies the approved items to the minutes at
  finalisation.

The pages check some rules that the procedures do not check again (who may open an item, that a User or Manager cannot edit an
item the Controller has decided, the meeting date for a Delete and a Dashboard decision). They are named in the decision points
below with "page only".

## Status codes of an agenda item

The code is Agenda.AgendaStatusCode and is copied to the alert type of the item's alert (Alert_Master.AlertTypeCode). The names are
the rows of Agenda_Status in the reset seed. The group is the one of fn_AgendaStatusGroup, used by the Dashboard statistics.

| Code | Name | Meaning | Set by | Group |
|---|---|---|---|---|
| AC | Agenda Creation | A new item that waits for every Manager of its department | spr_AddEditAgenda, Save, route M | in progress |
| AMA | Manager Approved | The item waits for the Controller | spr_UpdateAgendaByAgendaId when a Manager approves an item at AC; spr_AddEditAgendaByManager, Save (a Manager's own new item, saved as approved by him); spr_AddEditAgenda, Save, route C (a User's item that goes straight to the Controller: no Manager approved it, RouteNote 'N' when the department had no Manager); spr_RerouteWaitingAgendas (a one-time script, called by no page) | in progress |
| AMR | Manager Rejected | A Manager rejected the item at AC. No procedure moves it on | spr_UpdateAgendaByAgendaId, Manager Reject | rejected |
| ACA | Controller Approved | The Controller approved the item. It gets the next Subject No of the meeting and goes to the minutes at finalisation | spr_UpdateAgendaByAgendaId, Controller Approve at AMA; spr_AddEditAgendaByController, Save | approved |
| ACR | Controller Rejected | The Controller rejected the item at AC or AMA, or the item was rejected at finalisation. No procedure moves it on | spr_UpdateAgendaByAgendaId, Controller Reject | rejected |
| AF | Finalized | In Agenda_Status and as an alert type in the seed, but no procedure of the catalog sets it: finalising an agenda is Meeting.AgendaStatus 'Close', not an item status [[CONFIRM: whether AF is kept for later or can go (WF2e1)]] | none | other (as any other or empty code) |

Moves: AC to AMA or AMR (Manager) or ACR (Controller); AMA to ACA or ACR (Controller); a new item of a Manager starts at AMA, a new
item of the Controller at ACA. An Update never changes the status. AMA is shown as "Manager Approved" also when no Manager
approved the item (route C): the label belongs to the code.

## Workflow diagram 1: entry and the Manager's decision

```mermaid
flowchart TB
    subgraph User
        u1(["Saves a new item"])
        u2(["Told: not saved"])
        u3(["Edits an item he entered"])
    end
    subgraph Manager["Manager of the department"]
        m0(["Saves a new item in a department of his"])
        m1{"Approve or Reject?"}
        m2(["Edits an item of his departments or one he entered"])
        m3(["Told: not saved"])
    end
    subgraph Controller
        c1(["Item at AMA, from route C or after a Manager approved"])
        c2(["Rejects an item at AC or AMA"])
    end
    subgraph Admin
        a1(["Nominates a Manager, sets the department rule"])
    end
    subgraph Database
        d1{"Route of the item"}
        d2["AC: waits for all Managers of the department"]
        d3["AMA: straight to the Controllers"]
        d4["First decision: AMA or AMR, the others' alerts handled"]
        d5["Second Manager: Reason 14, nothing saved"]
        d6["AMA: saved as approved by the Manager"]
        d7["Update saved, alert of the item opened again, update mail"]
    end

    u1 --> d1
    d1 -.->|"Reporting Person inactive: Reason 11. No active Manager and Refused: Reason 29. No active Controller: Reason 15"| u2
    d1 -->|"department has an active Manager other than the creator"| d2
    d1 -->|"Reporting Person is an active Controller, or no Manager and Sent to the Controller"| d3
    a1 -.->|"a Manager for the department"| d1
    d2 --> m1
    m1 -->|"first"| d4
    m1 -->|"second"| d5
    d4 -->|"Approve: AMA"| c1
    d3 --> c1
    d2 --> c2
    c1 --> c2
    m0 --> d6
    d6 --> c1
    m0 -.->|"Reason 30: not an active Manager of that department"| m3
    u3 --> d7
    m2 --> d7
    m2 -.->|"Reason 30: item of another department"| m3
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Database | New item, department | Route read by fn_AgendaRoute |
| Database | User | Refusal Reason 11, 15 or 29 | Nothing is saved; no alert, no mail |
| Database | Manager | Alert row on route M | One unread row for every active Manager of the department except the creator |
| Manager | Database | Approve or Reject | At AC only; the meeting date and the open agenda are checked (step 52, M6a) |
| Database | Other Managers | Alert rows marked handled | See 04-Alerts.md |
| Database | Controller | Alert on route C | The active Controllers get it |
| Database | Controller | Alert after a Manager approved | The active Controllers and the creator get a new row; after a Manager rejected only the creator gets one |
| Database | Manager | Second decision refused, Reason 14 | The first decision locks the item (the lock on the item is taken first) |
| Manager | Database | New item in a department | spr_AddEditAgendaByManager; status AMA, saved as approved by the Manager (who and when are recorded); the department must be an active department of which he is an active Manager |
| Database | Manager | Reason 30, nothing saved | Message: "Not saved: you are not a Manager of that department." Also for an Update of an item that is neither his own nor of one of his departments. For a new item in one of his departments that is inactive: "Nothing was saved. The department [name] is inactive, so no new agenda item can be entered for it. Ask your Admin to activate it." (SX10); when that is his only department the page note "You have no active department, so you cannot add agenda items. Ask your Admin to activate your department, or to give you another one in User Master." shows as well |
| User, Manager | Database | Update of an item | spr_AddEditAgenda, spr_AddEditAgendaByManager; the status, the department and the creator are not written; a Manager's Update stamps who and when only when the text of the Manager comment changes |
| Database | Users holding a row | Alert opened again, update mail | Only when a saved field changed; see "Who is alerted and who is mailed" |
| Controller | Database | Reject | At AC or AMA, as before |

Drawn from: catalog spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_UpdateAgendaByAgendaId, spr_SetManagerAlertRows, fn_AgendaRoute,
fn_AgendaWaitingFor; BMMS/Master/Agenda.aspx.cs (grvAgenda_RowCommand, btnSave_Click, CheckItemAccess, CheckNewItemRoute);
Database/BMMS-Fix-DepartmentApprovers-Step53.sql and BMMS-Fix-ManagerScope-Step54.sql (comment blocks).

## Workflow diagram 2: the Controller, delete and finalisation

```mermaid
flowchart TB
    subgraph Controller
        k1(["Item waits at AMA or AC"])
        k2{"Approve or Reject?"}
        k3(["Saves a new item as Controller"])
        k4(["Edits an item, may change its department"])
        k5(["Deletes an item"])
        k6(["Agenda Finalization: picks committee and meeting, confirms"])
        k7(["Told: not done"])
    end
    subgraph Database
        e1["ACA: Controller approved, Subject No given"]
        e2["ACR: Controller rejected"]
        e3["ACA: saved as approved by the Controller"]
        e4["Update saved, alert of the item opened again"]
        e5["Item at AC moved: the new department's Managers get rows, the other Managers' rows marked M"]
        e6["Item, its alert, minutes and action items deleted"]
        e7["Each item still at AC or AMA rejected as ACR"]
        e8["Minutes rows made from the ACA items, meeting agenda Close (one transaction with the rejections)"]
    end
    subgraph Mail
        f1[/"Decision mail to the users holding an open row"/]
        f2[/"Update mail"/]
    end

    k1 --> k2
    k2 -->|"Approve at AMA"| e1
    k2 -->|"Reject at AC or AMA"| e2
    k2 -.->|"Reason 14: not allowed at this stage. Reason 5: agenda finalized"| k7
    e1 --> f1
    e2 --> f1
    k3 --> e3
    k4 --> e4
    e4 --> e5
    e4 --> f2
    k5 --> e6
    k5 -.->|"Reason 5: finalized and the option is off. Reason 1: minutes finalized"| k7
    k6 --> e7
    e7 --> e8
    e8 -->|"after the commit: one mail for each rejected item"| f1
    k6 -.->|"Reason 3, 4 or 41: nothing rejected, nothing finalized"| k7
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Database | Approve | spr_UpdateAgendaByAgendaId; only at AMA (a Controller's row in fn_AgendaWaitingFor has CanApprove at AMA only); the creator's own item included |
| Controller | Database | Reject | At AC or AMA; on the Dashboard the meeting date must not have passed (page only, message "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized.") |
| Database | Controller | Reason 14 | Not allowed at this stage; the status name is in the message; an inactive user gets Reason 8, the system account Reason 12 |
| Database | Mail | Decision mail | Page sends it after the save; subject "Agenda ([number]) has been [approved or rejected] by Controller"; a mail failure does not undo the decision |
| Controller | Database | New item | spr_AddEditAgendaByController; status ACA, Subject No the next number of the approved items; after finalisation the Minutes row is made at once (decision type 3) |
| Controller | Database | Update | spr_AddEditAgendaByController; the only Update that writes the department; the Controller comment is stamped with who and when only when its text changes |
| Database | Database | Item at AC moved to another department | The Managers of the new department get rows (spr_SetManagerAlertRows), unmarked rows of other Managers are marked M by the Controller |
| Controller | Database | Delete | Page: Controller only (message "Only the Controller can delete agenda items. Nothing was deleted."), meeting date not passed (message "The meeting date has passed, so agenda items can no longer be edited or deleted."); procedure: spr_DeleteAgendaByAgendaId |
| Database | Database | Delete cascade | The alert (its user rows go with it), the action items and the Minutes row of the item, then the item; the Subject Nos of other items are not renumbered (the renumbering in the page is commented out) |
| Controller | Database | Finalize | Agenda Finalization lists the meetings whose agenda is still Open (since step SX3 also a NULL AgendaStatus); the confirm text counts the approved items and the items to be rejected; since step SX7 (database step 71) the page passes the ids of both to spr_AgendaFinalizeByMeetingId, which checks them under its locks (step SX3 checked them in the page) |
| Database | Database | Each pending item rejected | Since step 71 spr_AgendaFinalizeByMeetingId rejects each item at AC or AMA itself (ControllerComments "Agenda rejected by Controller on agenda finalized."), as a Controller's reject writes it, in the transaction of the finalize; before it the page saved one rejection for each item, each with its mail, and finalised afterwards |
| Database | Database | Finalize | Deletes the meeting's old minutes and their action items, makes a Minutes row for every item with ControllerApprovedStatus 'Approved' (decision type 3, Proposed Resolution as Actual Resolution), sets Meeting.AgendaStatus to 'Close'. No alert and no mail of its own |
| Database | Mail | Decision mail of each rejected item | Sent by the page after the finalize has committed, one for each item the procedure rejected; a mail that fails is named in the message (its agenda number) and undoes nothing |
| Database | Controller | Reason 3, 4 or 41 | Agenda not Open (the status is in the detail), meeting not found, or (41) the pending or approved items are not the ones the page showed. Since step 71 nothing is rejected and nothing finalised: "Nothing was rejected or changed: this agenda was already finalized.", "Nothing was rejected or changed: this meeting no longer exists.", or the items-changed text; Reason 8 or 38 for the acting user likewise |

Drawn from: catalog spr_UpdateAgendaByAgendaId, spr_AddEditAgendaByController, spr_DeleteAgendaByAgendaId,
spr_AgendaFinalizeByMeetingId, spr_CheckAgendaApprovedByMeetingId, spr_CheckAgendaByMeetingId, spr_CheckAgendaFinalizeByMeetingId,
spr_GetAgendaApprovalState, spr_GenerateSubjectNoByMeetingId, fn_AgendaWaitingFor, fn_AgendaChangeRefusal, foreign-keys.txt
(Alert_User_Map and Minutes cascade); BMMS/DashBoard/DashBoard.aspx.cs (btnApprove_Click, btnReject_Click, GenerateMail);
BMMS/Master/AgendaFinalization.aspx.cs; BMMS/Master/Agenda.aspx.cs (grvAgenda_RowCommand); BMMS/XML/PageAccess.xml.

## Who is alerted and who is mailed

"Alerted" means an Alert_User_Map row on the item's alert. "Mailed" is the Bcc of the mail the page sends after the save; the
person who saved is the To address of every agenda mail. In every case only active users are alerted and mailed, never the
protected system account and never a user of the Admin role (a user without an address is skipped in a mail). A mail failure never
undoes the save.

| Action | Alerted (rows written) | Mailed (Bcc) | Source |
|---|---|---|---|
| Save by a User, route M (the department has an active Manager other than the creator and the Reporting Person is not an active Controller) | Alert type AC. Every active Manager of the item's department, unread; the creator is left out; no Controller | The same Managers that have an address ("Agenda ([number]) has been Created"), the creator excluded | spr_AddEditAgenda, spr_SetManagerAlertRows, spr_GetAgendaCreationMailId |
| Save by a User, route C (the Reporting Person is an active Controller, or the department has no Manager and the setting says Sent to the Controller) | Alert type AMA. Every active Controller | The active Controllers with an address, the creator excluded; when the department had no Manager the mail and the page add "Sent to the Controller: the department had no active Manager." | spr_AddEditAgenda, spr_GetAgendaCreationMailId |
| Save by a User, route I or R, or route C with no active Controller | Nobody: Reason 11, 29 or 15, nothing saved | Nobody | spr_AddEditAgenda, Agenda.aspx.cs (CheckNewItemRoute) |
| Save by a Manager (since step 59) | Alert type AMA. The active Controllers (since step 71 read by the role code controller) and the active users whose home department is the item's department, as before; every other active Manager of the department (fn_DepartmentManagers) gets an unread row marked AMN, "New item by another Manager"; the creator gets no row (he gets his row at the Controller's decision) | To the creator; Bcc his Reporting Person, when that person is active and not of the Admin role, and the active, non-system Controllers with an address, each address once ("Agenda ([number]) has been Created"). The other Managers get the alert row, not the mail | spr_AddEditAgendaByManager, spr_GetManagerItemCreationMailId, Agenda.aspx.cs (GenerateMail) |
| Save by the Controller | Alert type ACA. The active users whose home department is the item's department only (the Controllers and the department's Managers are not added) | His Reporting Person, when that person is active and not of the Admin role | spr_AddEditAgendaByController, Agenda.aspx.cs (GenerateMail) |
| Update, by any role | No new row. When a saved field changed: every unmarked row of the item's alert of an active user, except the acting user's, is set unread and shown again; rows marked handled (H, N, M) and rows of inactive users stay as they are | The users of those rows with an address, the acting user left out, "Agenda ([number]) has been Updated" with one line per changed field; Controllers are left out when the item is at ACA or ACR, Managers when it is at AMA or AMR; no mail when nothing changed or nobody is left | spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController, spr_GetAgendaUpdateMailId, Agenda.aspx.cs (GenerateUpdateMail) |
| Update by the Controller that moves an item at AC to another department | As an Update, and: the unmarked rows of Managers who are not Managers of the new department are marked M (item moved), and every active Manager of the new department gets a row (a row marked N or M of his is opened again) | As the Update | spr_AddEditAgendaByController, spr_SetManagerAlertRows |
| Update by the Controller that moves a Manager's new item (at AMA) to another department (since step 59) | As an Update, and: the unhandled AMN rows of the users who are not Managers of the new department are marked M (item moved to another department), and every other active Manager of the new department gets an unread AMN row (a row marked M, or unmarked, is used again; H and N rows are left) | As the Update (the AMN holders get no Update mail) | spr_AddEditAgendaByController |
| Manager approves (AC to AMA) | The other Managers' rows (not the creator's) are marked H (another Manager decided) and read; every other unmarked row is set unread; new rows for the active Controllers and for the creator; the deciding Manager's row is marked read | The active Controllers, the creator, and every active Manager of the item's department except the deciding Manager ("approved by Manager") | spr_UpdateAgendaByAgendaId, spr_GetAlertMailId (AMA) |
| Manager rejects (AC to AMR) | As an approval, but the only new row is the creator's; no row is added for a Controller | The creator and every active Manager of the item's department except the deciding Manager ("rejected by Manager"); no Controller | spr_UpdateAgendaByAgendaId, spr_GetAlertMailId (AMR) |
| Controller approves (AMA to ACA) or rejects (AC or AMA to ACR) | No new row for anyone but the creator: his row is deleted and written again, unread, while he is active and not of the Admin role; every unmarked row is set unread; the deciding Controller's row is marked read. So the users already holding an unmarked row (the Controllers, the department's users, the Managers not yet handled, the other Managers' AMN rows of a Manager's new item) are alerted again; an AMN row then shows ACA or ACR | Every user who holds an unmarked row on the item's alert, including the creator ("approved by Controller" or "rejected by Controller") | spr_UpdateAgendaByAgendaId, spr_GetAlertMailId (ACA, ACR) |
| Finalisation of the agenda | Each pending item (AC or AMA) is rejected as above, so as a Controller rejection (since step 71 written by spr_AgendaFinalizeByMeetingId itself, with the same rows). The closing of the agenda writes no alert | One decision mail for each rejected item, subject "Agenda ([number]) has been rejected by Controller on agenda finalized", to the users of the unmarked rows; none for the approved items and none for the finalisation. Since step SX7 the mails go out after the finalize has committed | AgendaFinalization.aspx.cs, spr_AgendaFinalizeByMeetingId, spr_GetAlertMailId (ACR) |
| Delete | None: the item's alert and its rows are deleted | None | spr_DeleteAgendaByAgendaId |

What the Dashboard shows is narrower than the rows: a Controller does not see unmarked ACA and ACR rows, a Manager does not see
unmarked AMA and AMR rows (except, since step 59, an AMN row while the item's alert is AMA), the Admin role sees none of the agenda types, and a row marked H, N or M is shown to its Manager whatever
the type is now (fn_DashboardAlerts). The rows are written all the same, and the mail sets above read the rows, not the Dashboard.
Since step 71 (SX7) the Controller role is read by its role code (Roles.RoleCode 'controller') in the alert insert of a Manager's
new item (spr_AddEditAgendaByManager), in a Manager's approval (spr_UpdateAgendaByAgendaId) and in the AMA mail (spr_GetAlertMailId).
Until step 71 the three read it as RoleId 2, the number the reset seed gives the Controller (Admin 1, Controller 2, Manager 3, User 4,
Management 5); the open point about the number in other databases (WF2e1) is closed by that change.

## Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Where a new item of a User starts | Database | In order: Reporting Person inactive: refused; Reporting Person an active Controller: AMA; department has an active Manager other than the creator: AC; otherwise the setting: refuse or AMA with RouteNote 'N' | fn_AgendaRoute, spr_AddEditAgenda |
| Where an item entered by a Manager or the Controller starts | Database | Manager: AMA, saved as approved by him; Controller: ACA, saved as approved by him; no route check | spr_AddEditAgendaByManager, spr_AddEditAgendaByController |
| In which department a Manager may enter a new item, and which items he may update (step 54) | Database | A new item only in an active department of which he is an active Manager, otherwise Reason 30, nothing saved; an Update only of an item he entered or of one of his departments (fn_ManagerDepartments) | fn_ManagerDepartments, spr_AddEditAgendaByManager |
| Who is alerted and mailed of a Manager's new item (step 59, UD1d) | Database, Page | Alerted: the active Controllers (the role code controller since step 71), the active users whose home department is the item's department, and every other active Manager of the department (fn_DepartmentManagers) with an AMN row; active, not the system account, never the Admin role; the creator is left out. Mailed: To the creator, Bcc his Reporting Person and the active, non-system Controllers, each address once; a refused read of the Controllers (Reason 8 or 4) leaves the item saved and the page says the mail was not sent. The Fix clears the older rows (the creator's own, the other Managers' unmarked rows made AMN on open agendas) | spr_AddEditAgendaByManager (Save branch), spr_GetManagerItemCreationMailId, Agenda.aspx.cs (GenerateMail) |
| What the other Managers' AMN row does (step 59) | Database | It is shown to the Manager while the item's alert is AMA; he opens the item read-only, without Approve or Reject (the item waits for the Controller); an edit makes it unread again, with no Update mail; after the Controller's decision it shows ACA or ACR, unread, with the decision mail; Delete removes it. Agenda Finalisation does not remove it: an item still waiting is rejected (ACR), and the row shows that type, unread, with the mail. The first committed Save minutes of the meeting on Update Minutes hides it (spr_UpdateAlertByMeetingId, which no Database/ script creates; Database/README Known item); an item never decided keeps the row until it is read or removed | fn_DashboardAlerts, fn_AgendaWaitingFor (unchanged), spr_UpdateAgendaByAgendaId (unchanged), MinutesUpdate.aspx.cs, spr_UpdateAlertByMeetingId |
| Who may approve or reject at AC | Database | Every active Manager of the item's department (role Manager, active, not the system account, an open department mapping, or, for a user with no department mapping rows at all, the home department), never the creator; the Reporting Person and the alert rows do not decide | fn_AgendaWaitingFor, fn_DepartmentManagers |
| Which decision stands | Database | The first; the item is locked, a second Manager gets Reason 14 | spr_UpdateAgendaByAgendaId |
| Whether a Manager may decide after the meeting date | Database | No (Reason 28, step 52). The procedure lets the Controller reject after the date, but the Dashboard page refuses an Approve or a Reject of every role after the meeting date (message above); the item is then rejected at finalisation. The row before said "the Controller's reject stays possible": that holds for the procedure, not for the Dashboard | spr_UpdateAgendaByAgendaId, DashBoard.aspx.cs (btnApprove_Click, btnReject_Click) |
| Who decides at AMA | Database | Only a Controller: approve (ACA) or reject (ACR). A Manager, a User or any other role gets Reason 14; the Controller may approve an item he entered | fn_AgendaWaitingFor, spr_UpdateAgendaByAgendaId |
| Whether the Controller may reject at AC | Database | Yes: reject only, not approve; the Manager's step is not skipped by an approval | fn_AgendaWaitingFor |
| What the Controller's approval changes | Database | Status ACA, ControllerApprovedStatus 'Approved', who and when; the page then gives the item the next Subject No of the meeting | spr_UpdateAgendaByAgendaId, spr_GenerateSubjectNoByMeetingId |
| What a Controller's move of an item at AC to another department does | Database | The new department's Managers get rows, the other Managers' rows become 'M'; a move back opens them. A Manager's new item at AMA (step 59): the old department's AMN rows become 'M', the new department's other Managers get AMN rows | spr_AddEditAgendaByController, spr_SetManagerAlertRows |
| Who may open and update an item (page only for a User; checked again for a Manager) | Page, Database | The Controller every item; a Manager the items of his departments and the items he entered; every other role only the items it entered. A User or Manager cannot open an item the Controller has approved or rejected (message "This Agenda was [Approved or Rejected] by Controller", or "by Manager" when the Manager rejected it); a User cannot open an item a Manager has approved or rejected. spr_AddEditAgenda itself checks neither the owner nor the status | Agenda.aspx.cs (CheckItemAccess, grvAgenda_RowCommand), spr_AddEditAgendaByManager (Reason 30) |
| When an item can still be changed or deleted | Database | The agenda of the meeting must be Open (Reason 5 otherwise, for every role in a decision, an Update by a User or a Manager and a Save); the Controller may still add, edit and delete after finalisation when the System Settings option is on (default on); no change once the minutes are finalized or confirmed (Reason 1); the acting user must be active (Reason 8) | fn_AgendaChangeRefusal, spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController, spr_DeleteAgendaByAgendaId |
| Whether the meeting date allows an edit or a delete | Page | Open until the end of the meeting date, closed from the next day, for every role; a meeting without a date stays open (message "The meeting date has passed, so agenda items can no longer be edited or deleted."); a new item is refused after the date as well. The procedures do not check the date | Agenda.aspx.cs, MeetingMgr.IsMeetingOpenForChange |
| Who may delete an item | Page, Database | The Controller only (page); the procedure applies the finalisation rule with the Controller's option | Agenda.aspx.cs (grvAgenda_RowCommand), spr_DeleteAgendaByAgendaId |
| Which items finalisation rejects | Page, Database | Every item of the meeting at AC or AMA. Since step SX3 (A6) the list is read again at the click and compared with the list shown when the meeting was chosen (and the approved count with the confirm's); when either changed, nothing is rejected or finalised and the page says "The items waiting for a decision changed since you chose the meeting. Nothing was rejected and the agenda was not finalized. Check the list, then press Finalize again." Since step SX7 (database step 71) the comparison is made by spr_AgendaFinalizeByMeetingId under its locks (Reason 41), and the rejections and the finalize are one transaction: all or nothing, so the gap and the state "rejections saved, agenda not finalized" (A7) no longer exist. A meeting without items is finalised with the message "Agenda Finalized (no agenda items)." | AgendaFinalization.aspx.cs (LoadAgenda, SetFinalizeConfirm, btnFinalize_Click), spr_AgendaFinalizeByMeetingId, spr_CheckAgendaApprovedByMeetingId |
| Which items go to the minutes | Database | Every item with ControllerApprovedStatus 'Approved' (status ACA); items at AMR and ACR do not | spr_AgendaFinalizeByMeetingId |
| Who may finalise, and when | Page, Database | The Controller (Agenda Finalization is open to the Controller only); only a meeting whose agenda is Open, otherwise Reason 3 (on the page "Nothing was rejected or changed: this agenda was already finalized.", and since step SX7 the meeting list is read again). Since step 65 the procedure also refuses an acting user who is not an active Controller (Reason 8 or 38). Since step SX3 (A8) a NULL Meeting.AgendaStatus counts as Open on the page too (listed and accepted), as the procedure reads it | PageAccess.xml, AgendaFinalization.aspx.cs (PageValidation), spr_AgendaFinalizeByMeetingId |
| What a failed mail does | Page | Nothing is undone: the item, the decision or the rejection stays saved and the page says the mail could not be sent. Since step SX3 (A24), when no active Controller has a valid address, the saved message of a new item meant for the Controllers (a User's item on route C, a Manager's item) and of a Manager's approval on the Dashboard adds "No Controller has a valid e-mail address, so no Controller was sent the mail." | Agenda.aspx.cs, DashBoard.aspx.cs, AgendaFinalization.aspx.cs |
| What happens to an item of a department that loses its last Manager | Database | Rule 12 stops the Manager from leaving while an item waits that no other Manager could decide; the Controller can still reject such items | fn_ManagerReleaseRefusal |

## Change record (WF2g)

- WF2g, based on 553677c: corrected the decision row "What the other Managers' AMN row does". It said Agenda Finalisation removes the row from the list. It does not: the finalisation rejects each pending item (ACR), so the row shows ACR, unread, with the mail. The only thing that hides the agenda alert rows of a meeting is the first committed Save minutes on Update Minutes (spr_UpdateAlertByMeetingId; no Database/ script creates it, see the Known items of Database/README.md).

## Change record (UD1d)

- UD1d, based on 871901c: the two "Differs from the UD1c/UD1b requirement" notes (the line below the decision table and the CONFIRM marks in the alerted-and-mailed table) are removed: since step 59 the creator is left out of his own item's alert, the other Managers get the AMN row and the Controllers are in the Bcc of the Created mail. Added: the move of a Manager's new item, the AMN decision rows.

## Change record (WF2e1)

- Extended, not rewritten: the lanes, the diagram and the table of the UD1b version are kept; the diagram is now top-down and split
  in two, the edit, the delete, the Controller's decision and the finalisation are added, and so are the status table and the
  table of who is alerted and mailed. The five CONFIRM points about them (WF2c4) are closed.
- Corrected: the step 54 decision row said the new item's alert also goes to "the other active Managers"; the insert gives it to
  every active Manager of the department, the creator included, besides the Controllers and the home-department users.
- Corrected: the row on the meeting date said the Controller's reject stays possible; that holds for the procedure, but the
  Dashboard page refuses the Controller's Approve and Reject after the meeting date as well.
- Corrected: the row on who may approve at AC now also names a user with no department mapping rows (the home department counts).
- Notation: the refusal arrow of the first diagram is dashed, as 00-Notation.md says.
- WF2e2 consistency pass: the pointer "See the Alerts workflow" now names the file 04-Alerts.md; the status codes and names (AC, AMA, AMR, ACA, ACR, AF) were checked against the Agenda_Status rows of the reset seed and the other five files, and the Reason numbers against MeetingChangeReason, no other change.

- WF2e4: header only (Commit fc7320a). git diff --name-only 31c81ab fc7320a lists Documents/ files only: no file of BMMS, BMMSBAL, BMMSDAL or Database changed since the text was verified, so the text still matches the code. No text change.

## Drawn from

Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_AgendaRoute, fn_AgendaWaitingFor, fn_ManagerReleaseRefusal, the comment
blocks of spr_AddEditAgenda, spr_UpdateAgendaByAgendaId and spr_AddEditAgendaByController), Database/README.md (section Step UD1b),
System-Manual/04-Database (Agenda entry and routing, Approval); and, for WF2e1, the catalog procedures, pages and classes listed in
the header.
