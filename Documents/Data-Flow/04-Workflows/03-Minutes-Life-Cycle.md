# Workflow: Minutes Life Cycle

- Title: Workflow: Minutes Life Cycle
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: WF2e2 (the whole workflow: lanes, update, finalised, confirmed with the locks, the Followup, the audit rows, the status table, the decision points); user-ud1a
- Commit: 8a1f3b7
- Last updated by: WF2e2, based on 8a1f3b7
- Status: Draft
- Verified against: for WF2e2: BMMS/XML/PageAccess.xml, BMMS/Master/MinutesUpdate.aspx.cs, MinutesFinalization.aspx.cs, MinutesConfirmation.aspx.cs, Followup.aspx.cs (CanSave, BindFollowup, btnSubmit_Click, btnActionTextSave_Click, btnReopenSave_Click, the messages), BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, MeetingChangeReason), BMMSBAL/ActionItemMgr.cs (signatures), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_UpdateMinutes, spr_UpdateAgendaShortText, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId, spr_SaveFollowupActionText, spr_SaveFollowupConfirmed, spr_ReopenFollowup, spr_GetFollowupList, fn_WorkflowState, fn_FunctionalUsers, fn_AgendaChangeRefusal, fn_MeetingDashboardState, fn_DashboardActionItemScope, spr_UpdateAttendance, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, columns.txt, constraints.txt, foreign-keys.txt), Database/README.md (sections Step 15, 16, 22, 23, UN6a, FU1, IU1), 03-Program-to-Program/08-Minutes.md
- To confirm: (1) the FU1 point after diagram 2 (see 08-Minutes.md, section "The minutes update"): owner decision pending (WF2e2); (2) a Directions or Actual Resolution save counts a minute as updated (08-Minutes.md, "Refusal paths", the Differs line): owner decision pending (WF2e2)
- Change record (WF2e2): the skeleton is written in full; nothing earlier was wrong. The CONFIRM lines of Lanes, Workflow diagram, Decision points and Drawn from, and the old To confirm text, are closed. WF2e2 consistency pass: the To confirm point on a Directions or Actual Resolution save now reads "owner decision pending" and points to the Differs line in 08-Minutes.md (this file has no CONFIRM line for it); status names, Reason numbers and cross-references checked against 08-Minutes.md and the code, no other change. WF2e2 security review: the FU1 paragraph and its Differs line are replaced by a pointer to 08-Minutes.md; the status table, diagram labels and decision rows no longer give column values (StatusId, IsConfirmed, ActionStatus) and state their meanings; the decision row for the missing acting-user check points to "Lanes", which has the one statement with the link.

## Lanes

Who takes part, from BMMS/XML/PageAccess.xml and the checks of the pages:

- Controller: the only role that opens Update Minutes, Finalize Minutes and Minutes Confirmation (and Agenda Finalization, which makes the Minutes
  rows). Also opens the Followup page and changes there: Submit (Confirm), the Action Text, Reopen. Reads the minutes reports.
- Manager and User: open none of the three minutes pages. They get an action item row at finalisation when active and not of the Admin
  role (a User of a department, a Manager). On the Dashboard they see the action items of their departments only once the meeting is
  finalized or confirmed. A Manager opens the minutes reports for his departments (finalized and confirmed meetings only).
- Management: opens no minutes page and not the Followup page; reads the minutes report in every minutes status and the Followup reports
  (Report/Followup.aspx); on the Dashboard sees every action item and cannot change it (09-Dashboard-and-Alerts, 10-Reports).
- MD Secretariat: opens the Followup page and reads it (the list, the Action Text as View); every save is refused for this role.
- Admin: takes no part. No minutes page, no action item row, no Followup page.
- Database: decides every refusal, sets the meeting status, writes the action items and their rows.

The three minutes procedures check no role and no acting user (08-Minutes, "Refusal paths"; [System-Manual/08-Security.md](../../System-Manual/08-Security.md), section "Procedures
that rely on page access only"); the page access keeps the other roles away. The three Followup procedures decide from the acting user: an
active Controller that is not the system account.

## Status table

| Value | Where | Meaning | Set by |
|---|---|---|---|
| Minute not yet saved on Update Minutes | Each minute | The minute is as Agenda Finalize made it (Decision Sanctioned, the Proposed Resolution as Actual Resolution); the Minutes Items list shows "Not yet recorded" | spr_AgendaFinalizeByMeetingId (06-Finalisation-and-Mail) |
| Minute saved on Update Minutes | Each minute | The minute was saved on Update Minutes: Save minutes, or a Directions or Actual Resolution save | spr_UpdateMinutes (the Controller) |
| MinutesStatus Open (NULL counts as Open) | Meeting | Minutes may be updated and finalized | The column default |
| MinutesStatus F | Meeting | Finalized: members, attendance, chairman and agenda items locked; Update Minutes still allowed | spr_MinutesFinalizeByMeetingId (the Controller, Finalize) |
| MinutesStatus C | Meeting | Confirmed: Update Minutes and the Short Text save also locked | spr_MinutesConfirmByMeetingId (the Controller, Confirm) |
| Action status not yet set | Action_Item | An item made by Update Minutes for a Followup decision, before finalisation | spr_UpdateMinutes |
| Action status Pending | Action_Item | An item made at finalisation. The procedures read for this document do not change it later | spr_MinutesFinalizeByMeetingId |
| Pending (not confirmed) | Followup page | Not confirmed; the Controller's drop-down is on Pending. A reopened item is Pending with a line "Reopened by [Name (login)] on [date]: [reason]" | The default; spr_ReopenFollowup |
| Confirmed (confirmed) | Followup page | Confirmed, final: "Confirmed by [Name (login)] on [dd-MMM-yyyy HH:mm]"; "Confirmed (before history)" for an item confirmed before step 47. The user rows are marked read | spr_SaveFollowupConfirmed (the Controller, Submit) |

A Followup has no status beyond Pending and Confirmed; "Reopened" is a Pending item whose latest history row is a Reopen.

## Workflow diagram 1: update, finalised, confirmed

```mermaid
flowchart TB
    subgraph Controller
        c1(["Update Minutes: Save minutes, Directions, Short Text, Actual Resolution"])
        c2(["Finalize Minutes"])
        c3(["Minutes Confirmation"])
        c4(["Told why not done"])
    end
    subgraph Database
        d1["Minutes saved: decision, due date, saved state, Followup action item made, updated or removed"]
        d2["MinutesStatus F: members, attendance, chairman and agenda items locked. Action items made, user rows written"]
        d3["MinutesStatus C: Update Minutes and Short Text also locked"]
    end
    subgraph Users["Manager, User, Management"]
        u1(["Action item shows on the Dashboard: Manager and User from F, Management always"])
    end

    c1 --> d1
    c1 -.->|"Reason 7: confirmed. Reason 17 or 18: agenda not finalized or attendance not entered. Reason 22: due date before the meeting date"| c4
    d1 --> c2
    c2 --> d2
    c2 -.->|"Reason 3: not Open. Reason 17, 18: order. Reason 19: a minute not saved or no minutes"| c4
    d2 --> c3
    d2 -->|"user rows for the functional users"| u1
    d2 -->|"Update Minutes still allowed"| c1
    c3 --> d3
    c3 -.->|"Reason 3: not finalized"| c4
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Database | Each row's Decision, Due Date, Short Text; Directions; Actual Resolution | spr_UpdateMinutes (and spr_UpdateAgendaShortText for the Short Text panel). A meeting created after step 23 needs the agenda finalized and attendance entered first. The audit row is written only when the due date changes (or, from the Short Text panel, when the text changes) |
| Database | Controller | Refusal Reason 7, 17, 18, 22 | Texts in 08-Minutes, "Refusal paths"; the page's own checks (confirmed, older meetings) come first |
| Controller | Database | Finalize | spr_MinutesFinalizeByMeetingId from Open only; for a meeting created after step 23 every minute must be saved (Reason 19) |
| Database | Database | Status F, action items, user rows | Followup minutes without an item get one; every item of the meeting is mapped to the active users who are not the system account and not of the Admin role |
| Database | Manager, User, Management | Action item visible | fn_DashboardActionItemScope: Manager and User need the meeting F or C and a department of theirs; the Controller and Management see every item |
| Controller | Database | Confirm | spr_MinutesConfirmByMeetingId from F only |
| Database | Controller | Reason 3, 4 | Texts in 08-Minutes; a second tab gets Reason 3 after the first has acted, and the page's own "already finalized" or "already confirmed" first |

Drawn from: BMMS/Master/MinutesUpdate.aspx.cs, MinutesFinalization.aspx.cs, MinutesConfirmation.aspx.cs; catalog spr_UpdateMinutes,
spr_UpdateAgendaShortText, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId, fn_WorkflowState, fn_DashboardActionItemScope.

## The locks at each status

| Status | Refused | Rule lives in |
|---|---|---|
| Open | Confirm (Reason 3, detail Open) | spr_MinutesConfirmByMeetingId |
| F | Meeting member add, edit, delete and the chairman (Reason 1); attendance (no change); agenda add, edit, delete and approve (Reason 1, the Controller included); Finalize again (Reason 3) | spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_UpdateAttendance, fn_AgendaChangeRefusal, spr_MinutesFinalizeByMeetingId |
| C | All of F; Update Minutes and the Short Text save (Reason 7); Confirm again (Reason 3) | spr_UpdateMinutes, spr_UpdateAgendaShortText, spr_MinutesConfirmByMeetingId |

There is no procedure that sets F or C back. A confirmed Followup is final until the Controller reopens it (below).

## Workflow diagram 2: the Followup

The Followup page, the Dashboard's Action Items card and the reports are in 09-Dashboard-and-Alerts and 10-Reports; this diagram is the part
that moves an item between Pending and Confirmed.

```mermaid
flowchart TB
    subgraph Controller
        k1(["View: committee, meeting, department, status"])
        k2(["Edit the Action Text, Save"])
        k3(["Set rows to Confirmed, Submit"])
        k4(["Reopen a confirmed row with a reason"])
        k5(["Told why not done"])
    end
    subgraph MDS["MD Secretariat"]
        m1(["View the list and the Action Text, cannot change"])
    end
    subgraph Database
        d1["spr_GetFollowupList: the items, with the latest history row"]
        d2["ActionText saved on a Pending item"]
        d3["Confirmed: item confirmed, user rows marked read, one history row each. Rows already confirmed are skipped"]
        d4["Pending again: one history row with the reason. Rows and Complied left as they are"]
    end

    k1 --> d1
    m1 --> d1
    d1 -.->|"Reason 12, 8, 4: no rows"| k5
    k2 --> d2
    d2 -.->|"Reason 26: confirmed"| k5
    k3 --> d3
    d3 -.->|"Reason 4: list not readable or an item missing, nothing saved"| k5
    d3 -->|"Controller reopens"| k4
    k4 --> d4
    d4 -.->|"Reason 27: no longer confirmed"| k5
    d4 -->|"set to Confirmed again"| k3
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller, MD Secretariat | spr_GetFollowupList | The filters kept at View | Both roles read; any other role, an inactive user or the system account gets no rows (Reason 4, 8, 12) and the page says so |
| Controller | spr_SaveFollowupActionText | Item, Action Text | Only the text is written; a confirmed item is refused (Reason 26) |
| Controller | spr_SaveFollowupConfirmed | The rows changed from Pending to Confirmed, in one list | One transaction, all or nothing; a list that cannot be read or an unknown item refuses the whole call (Reason 4); a row already confirmed is skipped and counted |
| Controller | spr_ReopenFollowup | Item, reason | The reason must not be blank (at most 500 characters, checked by the page first); a not confirmed item gives Reason 27 |
| Database | Controller | Messages of the page | "[n] followups were confirmed.", "1 followup was confirmed.", "No followup was confirmed.", with " [m] had already been confirmed."; "No followup was changed to Confirmed. Nothing was saved."; "The action text was saved."; "The followup was reopened."; refusals as the page words them (Followup.aspx.cs) |

Followup rows are made before the Followup page can show them: by Update Minutes (a Followup decision) and by Finalize Minutes; the page lists every
item of the chosen filters whatever the meeting's status is. An item is removed when its decision is changed away from Followup in Update Minutes.

See 08-Minutes.md, section "The minutes update", for the FU1 owner decision.

Drawn from: BMMS/Master/Followup.aspx.cs; catalog spr_GetFollowupList, spr_SaveFollowupActionText, spr_SaveFollowupConfirmed,
spr_ReopenFollowup, foreign-keys.txt; Database/README.md (step FU1).

## The audit rows

| Event | Audit_Trail_Master |
|---|---|
| Save minutes, the stored due date changed | One row (the agenda item's AgendaNo, field DueDate, old and new date) |
| Short Text saved from the panel, text changed | One row (field ShortText) |
| Decision, Directions, Actual Resolution, Short Text through Save minutes | None |
| Finalize Minutes, Minutes Confirmation | None |
| Followup Submit, Action Text, Reopen | None; Confirm and Reopen are in Action_Item_Status_History with who, when and the reopen reason |

## Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Who may open the minutes pages | Page access | The Controller only; for the procedures see "Lanes" | PageAccess.xml; spr_UpdateMinutes, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId |
| Whether the order of the workflow applies | Database | Only a meeting created on or after the setting WorkflowOrderFrom; an older meeting keeps the page's checks (agenda finalized, chairman set, minutes exist) | fn_WorkflowState, MeetingMgr.GetMeetingWorkflowState |
| Whether Update Minutes opens | Page, Database | Not when the minutes are confirmed ("Minutes already confirmed"); a new meeting needs the agenda finalized (Reason 17) and attendance (Reason 18) | MinutesUpdate.aspx.cs, spr_UpdateMinutes |
| What a due date may be | Page, Database | Only a Followup row; empty is allowed; not before the meeting date (the page stops the whole Save, the procedure refuses the row with Reason 22) | MinutesUpdate.CheckDueDates, spr_UpdateMinutes |
| What happens to the Followup item on Save minutes | Database | Followup: the item is made or updated; any other decision: the item is deleted | spr_UpdateMinutes |
| Whether a minute counts as updated | Database | The minute is marked saved, by every save of the minute, including a Directions or Actual Resolution save | spr_UpdateMinutes, fn_WorkflowState |
| Whether Finalize runs | Page, Database | Only from Open (Reason 3); a new meeting: agenda finalized, attendance entered, every minute saved and at least one minute (17, 18, 19); an older meeting: Minutes rows and chairman (page) | spr_MinutesFinalizeByMeetingId, MinutesFinalization.aspx.cs |
| Who gets an action item row | Database | The active users who are not the system account and not of the Admin role, for every item of the meeting that they have no row for; none for a user made active later | fn_FunctionalUsers, spr_MinutesFinalizeByMeetingId |
| Whether Confirm runs | Page, Database | Only from F (Reason 3, detail Open when the minutes are not finalized); Minutes rows must exist (page) | spr_MinutesConfirmByMeetingId, MinutesConfirmation.aspx.cs |
| What F and C lock | Database | See "The locks at each status" | the procedures named there |
| Which meetings a Finalize or Confirm page offers | Page | Finalize: MinutesStatus other than F and C; Confirm: F | MeetingMgr.GetMeetingsToActOn |
| Who may Confirm, Reopen or save the Action Text of a Followup | Database | An active Controller that is not the system account (Reason 12, 8, 4); an item that is confirmed cannot have its text saved (26); only a confirmed item can be reopened (27); the MD Secretariat reads only | spr_SaveFollowupConfirmed, spr_SaveFollowupActionText, spr_ReopenFollowup, Followup.aspx.cs (CanSave shows or hides the buttons only) |
| Who sees an action item on the Dashboard | Database | Controller and Management: every item; Manager and User: items of their departments once the meeting is F or C; MD Secretariat and Admin: none | fn_DashboardActionItemScope |

## Drawn from

BMMS/XML/PageAccess.xml; BMMS/Master/MinutesUpdate.aspx.cs, MinutesFinalization.aspx.cs, MinutesConfirmation.aspx.cs, Followup.aspx.cs;
BMMSBAL/MeetingMgr.cs; the catalog procedures and functions named in the header; Database/README.md (steps 15, 16, 22, 23, UN6a, FU1, IU1);
03-Program-to-Program/08-Minutes.md.
