# Program to Program: Minutes Update and Confirmation

- Title: Program to Program: Minutes Update and Confirmation
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX7 (database step 71 and code: the Actual Resolution save no longer writes the Proposed Resolution of the agenda item; Save minutes writes an audit row when the Short Text changed; @CreatedBy of spr_UpdateMinutes is ignored and no longer sent; Minutes Confirmation checks the attendance again (Reason 18, new text); the locks of F and C for attendance and Chairman: the save rows, the confirmation diagram and its table, the status table, the audit table, the Reason 18 row, the rule and table rows); SX3 (code only: A17 and A18 Save minutes checks every row in one pass and reads the list again after a refusal: the minutes update diagram, three table rows, one paragraph of Refusal paths); PS1 (database step 69: spr_UpdateAlertByMeetingId with the acting user, Controller only; its refusal after a saved Submit and the page text; the Programs and Tables rows; the change record); UI3a (the Finalize row of MinutesFinalization.aspx: the removed onclick of the undefined MinutesFinalizeValidation); SF3 (the Update Minutes text for an older meeting whose agenda is Open); WF2g (the two notes that spr_UpdateAlertByMeetingId is in no Database/ script: Programs table and Tables table); WF2f (Tables read and written: the new row of spr_UpdateActionItem); FU3 (step 58: Update Minutes, section "The minutes update": Reason 35, the whole-Submit transaction, the greyed Decision, the confirmed item untouched by a Followup save, the read of the confirmed minutes; the Programs, Tables, refusal and rule tables; the FU1 Differs line removed); WF2e2 (the minutes update, finalisation and confirmation flows; the locks; the Followup rows; the audit rows; the refusal paths with Reason codes and messages; the missing acting-user checks stated as fact; one correction to the IU1 section, see the change record); AF1 (the new section "The meeting lists of Finalize Minutes and Minutes Confirmation (step AF1)"; the Programs table row); MF1 (the new section "The Minutes Items list (step MF1)"; the Programs table and the Tables table: Finalize Minutes and Minutes Confirmation read spr_GetMinutesByMeetingId); IU1 (step 55: the action item rows at minutes finalisation); user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX7, based on 264c608 (the parts named under Applies to); SX3, based on bb500ff (the parts named under Applies to); PS1, based on c3a45bb (the parts named under Applies to); UI3a, based on 0348409 (one table row); SF3, based on 7aff295 (the Update Minutes text for an older meeting whose agenda is Open); WF2g, based on 553677c (two notes); WF2f, based on 3cd5e12 (one table row); FU3, based on ae9fbb8 (earlier: WF2e2, based on 8a1f3b7; AF1, based on be23b24; MF1, based on 00b6062; IU1, based on 79f50ea)
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_UpdateMinutes, spr_MinutesConfirmByMeetingId, spr_UpdateAttendance, spr_UpdateMeetingChairman), git diff against 264c608 of BMMS/Master/MinutesConfirmation.aspx.cs, BMMS/Master/MinutesUpdate.aspx, BMMSDAL/MinutesDB.cs and BMMSBAL/MeetingMgr.cs, Database/README.md section Step SX7 and the owner's tests of 2026-12-12 on BMMS_Test; for SX3: git diff against bb500ff of BMMS/Master/MinutesUpdate.aspx(.cs) and BMMSBAL/MeetingMgr.cs (ConfirmedFollowupDecisionProblem), Database/README.md section Step SX3 and the owner's tests of 2026-12-12 on BMMS_Test; for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (spr_UpdateAlertByMeetingId), BMMS/Master/MinutesUpdate.aspx.cs, BMMSBAL/AlertMgr.cs and BMMSDAL/AlertDB.cs (git diff against c3a45bb), Database/README.md (section Step PS1); for UI3a: the step's diff (git diff of 0348409 against the working tree), Database/README.md section Step UI3a, the build checks, the reviewer records, the tester run 2026-12-04_164113 and the owner's tests of 2026-12-04 on BMMS_Test; for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2g: BMMS/Master/MinutesUpdate.aspx.cs (lines 655 to 661, the only caller of AlertMgr.UpdateAlertByMeetingId), Database/README.md (Known items: spr_UpdateAlertByMeetingId is created by no script); for WF2f: the module text of spr_UpdateActionItem and spr_MinutesFinalizeByMeetingId in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12 (the map rows of the finalisation in this file, lines 221 and 346, agree with it); for FU3: the step's diff (BMMS/Master/MinutesUpdate.aspx and .aspx.cs, BMMSBAL/MinutesMgr.cs and MeetingMgr.cs, BMMSDAL/MinutesDB.cs and CommonDB.cs), Database/BMMS-Fix-ConfirmedDecision-Step58.sql (spr_UpdateMinutes read in full; spr_GetConfirmedFollowupMinutes), BMMS-Check-InstalledSteps.sql (diff), BMMS-Test-FollowupFinal-Step47.sql (diff), Database/README.md (section Step FU3 and its Known items), the test result as given by the owner; for WF2e2: BMMS/Master/MinutesUpdate.aspx(.cs) (read in full), MinutesFinalization.aspx.cs and MinutesConfirmation.aspx.cs (read in full), BMMS/XML/PageAccess.xml, BMMSBAL/MinutesMgr.cs, BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, MeetingChangeReason, MeetingWorkflowState, GetMeetingsToActOn), BMMSBAL/AgendaMgr.cs and BMMSDAL/AgendaDB.cs (the minutes calls), BMMSDAL/MinutesDB.cs (UpdateMinutes, HasDueDateParameter), BMMSBAL/ActionItemMgr.cs (signatures), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_UpdateMinutes, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId, spr_CheckMinutesByMeetingId, spr_CheckMinutesFinalizeByMeetingId, spr_CheckMinutesConfirmByMeetingId, spr_UpdateAgendaShortText, spr_UpdateAlertByMeetingId, spr_GetMinutesByMeetingId, spr_GetMinutesByMeetingIdAgendaId, spr_SaveFollowupActionText, spr_SaveFollowupConfirmed, spr_ReopenFollowup, spr_GetFollowupList, fn_WorkflowState, fn_FunctionalUsers, fn_FollowupStatusLatest, fn_AgendaChangeRefusal, fn_DashboardActionItemScope, fn_MeetingDashboardState, spr_UpdateAttendance, View_Minute, View_Action_Item, columns.txt, constraints.txt, foreign-keys.txt, parameters.txt), Database/README.md (sections Step 15, 16, 22, 23, UN6a (step 38), FU1, IU1, MF1, AF1), System-Manual/08-Security.md (section Procedures that rely on page access only); no Test script was read; for AF1: BMMS/Master/MinutesFinalization.aspx.cs and MinutesConfirmation.aspx.cs and BMMSBAL/MeetingMgr.cs (GetMeetingsToActOn) read in the diff, Database/README.md (section Step AF1); for MF1: BMMS/Master/MinutesFinalization.aspx.cs and MinutesConfirmation.aspx.cs (the new code read in full), BMMSBAL/MinutesMgr.cs (GetMinutesItemList), BMMSBAL/HtmlCleaner.cs (ToPlainText), BMMSDAL/MinutesDB.cs and MeetingDB.cs (the two calls), Database/README.md (section Step MF1); for IU1: Database/BMMS-Fix-InactiveUsers-Step55.sql (spr_MinutesFinalizeByMeetingId, fn_FunctionalUsers), BMMS-Test-InactiveUsers-Step55.sql (part 2, R2 and R3), Database/README.md (section Step IU1)
- To confirm: (1) the Differs line in "Refusal paths" (a Directions or Actual Resolution save marks a minute as saved) is open: owner decision pending (WF2e2)
- Change record (FU3): the FU1 "Differs from the FU1 requirement" line is removed (the requirement is now met). Added: Reason 35 and its rule (order 6 of the rules of spr_UpdateMinutes); Save minutes of every row in one transaction (any refusal saves nothing; the "Saved: ... Not saved: ..." text is gone; the alerts once, after the commit); the Decision drop-down of a confirmed minute greyed with the hint and the tooltip; a Followup save of a confirmed minute writes nothing to the action item or its user rows; the new read procedure spr_GetConfirmedFollowupMinutes with its acting-user check; the sequence diagram, the Programs, refusal, rule and Tables tables follow. The earlier text is otherwise unchanged.
- Change record (WF2e2): (1) the missing parts of the file are written: the minutes update, finalisation and confirmation flows, the locks, the Followup rows, the audit rows, the refusal paths; the open CONFIRM lines in Scope and in "Refusal paths" and the old To confirm text are closed. (2) Corrected: the IU1 section said the finalisation writes the action item rows "for each new action item"; spr_MinutesFinalizeByMeetingId maps the users of fn_FunctionalUsers to every action item of the meeting's minutes (also an item that spr_UpdateMinutes made earlier) that the user has no row for. The Programs row, the sequence diagram, the table row and the Tables row are corrected the same way. (3) Corrected: the Programs row of spr_MinutesFinalizeByMeetingId said it only writes rows of the new action items; it also writes the new action items. The rest of the text is unchanged. (4) WF2e2 consistency pass: the CONFIRM after the step 23 Differs line in "Refusal paths" is removed (the Differs line keeps "owner decision pending" and the point stays in To confirm); the internal plan codes "C7, C8" in the Minutes Items diagram are replaced by "step MF1" (C7 also names a security item, see "Scope"); status names, Reason numbers and texts and the cross-references checked against 07-Meeting.md, 03-Minutes-Life-Cycle.md and the code, no other change. (5) WF2e2 security review: the missing acting-user statement is now made once (in "Refusal paths", with the link) and the Scope and the rule table point to it; the FU1 Differs line is now one neutral line after the rules of spr_UpdateMinutes and the other statements of it are removed; the StatusId values in the Programs table, the Minutes Items table and the rule table are reworded to their meanings.

## Scope

This file covers the minutes flow of a meeting, in the order the pages take it: Update Minutes (Master/MinutesUpdate.aspx: the
decisions, the due date, Directions, Short Text, Actual Resolution), Finalize Minutes (Master/MinutesFinalization.aspx) and
Minutes Confirmation (Master/MinutesConfirmation.aspx); the locks the minutes status sets; the action items (the Followup
rows) the update and the finalisation write; the audit rows; the refusal paths. Since step IU1 (database step 55) it says which users
get an action item row (ActionItem_User_Map) when the minutes are finalised, and since step MF1 the Minutes Items list that Finalize
Minutes and Minutes Confirmation show. All three pages are open to the Controller only (BMMS/XML/PageAccess.xml). The Followup page
(Master/Followup.aspx) is described in 04-Workflows/03-Minutes-Life-Cycle, 09-Dashboard-and-Alerts and 10-Reports.

The procedures that write take an acting user value and check nothing about it; the statement is in "Refusal paths", under "Missing
checks, as facts".

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/MinutesUpdate.aspx(.cs) | Page | `btnUpdateMinutes_Click` opens the minutes of a meeting; `btnSubmit_Click` (Save minutes); the Directions, Short Text and Actual Resolution panels save one item each |
| Master/MinutesFinalization.aspx(.cs) | Page | `btnFinalize_Click` |
| Master/MinutesConfirmation.aspx(.cs) | Page | `btnConfirm_Click` |
| MinutesMgr.UpdateMinutes, MinutesDB.UpdateMinutes | BAL, DAL | One minute: clean the two rich-text values with HtmlCleaner.Clean, send @DueDate only when the procedure has it (`HasDueDateParameter`), return a MeetingChangeResult. Used by the single-item saves (Directions, Actual Resolution) |
| MinutesMgr.UpdateMinutesAll, MinutesDB.UpdateMinutesAll, CommonDB.GetDataTable (transaction overload), CommonDB.OpenConnection | BAL, DAL | Since step FU3: Save minutes of every row in one transaction on one connection; commit only when every row was saved, otherwise roll back; return a MinutesSaveAllResult (saved or not, the first other refusal, the agenda numbers refused with Reason 35) |
| MinutesMgr.SaveAllRefusalMessage | BAL | The message of a Submit that saved nothing |
| MinutesMgr.GetConfirmedFollowupMinutes, MinutesDB.GetConfirmedFollowupMinutes, MinutesMgr.ConfirmedFollowupRefusedMessage | BAL, DAL | Since step FU3: the minutes of the meeting whose followup is confirmed, read with the acting user; the text of Reason 8 and 4 |
| spr_GetConfirmedFollowupMinutes | Procedure | Since step 58 (FU3), read only: MinutesId and AgendaNo of the minutes of the meeting whose action item is confirmed; Reason 8 (acting user missing, inactive or the system account), Reason 4 (role other than Controller); no rows when refused |
| AgendaMgr.MinutesFinalizeByMeetingId, MinutesConfirmByMeetingId, CheckMinutesByMeetingId, CheckMinutesFinalizeByMeetingId, CheckMinutesConfirmByMeetingId, UpdateAgendaShortText | BAL | One call each to the procedure of the same name (AgendaDB) |
| MeetingMgr.GetMeetingWorkflowState | BAL | Reads fn_WorkflowState: IsNew, AgendaFinalized, AttendanceRecorded, MinutesTotal, MinutesUpdated |
| MeetingChangeResult.RefusalMessage | BAL | Turns Result and Reason into the message the page shows |
| AlertMgr.UpdateAlertByMeetingId | BAL | Once after a Save minutes that was committed (before step FU3: after each saved row): makes the user rows of the agenda alerts of the meeting no longer shown (spr_UpdateAlertByMeetingId, with the session user as acting user; held by step 69 since PS1, before in no Database/ script) |
| spr_UpdateMinutes | Procedure | Saves one minute (Code All, Directions or ActualResolution); the Followup action item; the due date and its audit row; since step 58 refuses a decision change of a minute whose followup is confirmed (Reason 35) |
| spr_UpdateAgendaShortText | Procedure | Saves the Short Text of an agenda item from the panel; one audit row when it changed |
| spr_MinutesFinalizeByMeetingId | Procedure | Finalises the minutes; sets the meeting status; writes the action items of the Followup minutes that have none and the action item rows of every action item of the meeting |
| spr_MinutesConfirmByMeetingId | Procedure | Confirms the minutes; sets the meeting status |
| spr_CheckMinutesByMeetingId | Procedure | The Minutes rows of the meeting (the pages' "No Minutes" check) |
| spr_CheckMinutesFinalizeByMeetingId, spr_CheckMinutesConfirmByMeetingId | Procedures | The Meeting row when its MinutesStatus is F, or C (the pages' "already finalized" and "already confirmed" checks) |
| fn_FunctionalUsers | Function | The users who get a row: active, not the protected system account, not the Admin role |
| fn_WorkflowState | Function | The meeting's place in the workflow order (see step 23 in Database/README.md) |
| spr_GetMinutesByMeetingId | Procedure | Read by Update Minutes (all rows of the meeting) and, since step MF1, by Finalize Minutes and Minutes Confirmation for the Minutes Items list (see below) |
| MeetingMgr.GetMeetingsToActOn | BAL | Since step AF1 filters the meetings of a committee for Finalize Minutes and Minutes Confirmation (see below) |

## The minutes update

Update Minutes: Committee Name and Meeting No, then the button Update Minutes opens the minutes of the meeting. Each row has
Decision, Due Date (Followup only), Short Text, and the buttons Add (Directions, shown for a Followup decision only), View (Short Text), View
(Proposed Resolution) and Edit (Actual Resolution). The page saves in four ways: Save minutes (every row, Code All), Save in the Directions
panel (Code Directions), Save resolution in the Actual Resolution panel (Code ActualResolution) and Save in the Short Text panel (another
procedure). The Proposed Resolution panel has Cancel only: nothing is saved from it. The grid column of View (Proposed Resolution) is
not shown (Visible="false" in MinutesUpdate.aspx), so that panel cannot be opened from the page (owner's test of step SX7).

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as MinutesUpdate.aspx.cs
    participant W as MeetingMgr.GetMeetingWorkflowState
    participant G as MinutesMgr.GetConfirmedFollowupMinutes
    participant M as MinutesMgr.UpdateMinutesAll
    participant S as spr_UpdateMinutes
    participant T as Minutes, Agenda, Action_Item, ActionItem_User_Map, Audit_Trail_Master

    C->>P: Update Minutes (committee, meeting)
    P->>P: PageValidation: committee, meeting, already confirmed
    P->>W: MeetingId
    W-->>P: IsNew, AgendaFinalized, AttendanceRecorded
    alt meeting created after step 23, agenda not finalized or attendance not recorded
        P-->>C: the Reason 17 or 18 text, no rows shown
    else
        P->>G: the session user, MeetingId
        alt Reason 8 or 4
            P-->>C: the refusal text, no rows shown
        else
            G-->>P: the minutes whose followup is confirmed
            P-->>C: the minutes of the meeting (spr_GetMinutesByMeetingId, all departments), the Decision of a confirmed minute greyed
        end
    end
    C->>P: Save minutes
    P->>P: the typed values read first (ReadTypedRows)
    P->>G: the session user, MeetingId (the confirmed followups now)
    P->>P: one pass over every row: due dates (as Reason 22) and confirmed rows whose Decision is not Followup (as Reason 35)
    opt any problem found by the page (then UpdateMinutesAll is not called)
        P-->>C: "Nothing was saved." and one line per problem, then the list read again (below)
    end
    P->>M: every row: Code All, MinutesId, DecisionTypeId, ShortText, DueDate, UpdatedBy
    Note over M,S: one connection, one transaction for the whole Submit
    loop each row, in grid order
        M->>S: the row, Directions and ActualResolution empty
        S->>T: lock, read status and workflow state, read the action item
        alt Reason 4, 7, 17, 18, 22 or 35
            S-->>M: Result 0, Reason, ReasonDetail
            Note over M: Reason 35: the rows after it are still tried so that every such row is named, any other refusal stops the loop
        else
            S->>T: due date, decision, StatusId, Agenda ShortText, action item, audit row when the due date changed
            S-->>M: Result 1
        end
    end
    alt every row saved
        M->>T: commit
        P->>P: UpdateAlertByMeetingId for the meeting, once, as the session user
        alt alerts cleared (Result 1)
            P-->>C: The minutes of [Committee Name] meeting [Meeting No] were saved.
        else refused (Reason 8 or 38)
            P-->>C: minutes saved, alerts not cleared - sign in again and submit again
        end
    else any refusal
        M->>T: rollback: nothing of the Submit is written
        P-->>C: the refusal text and "Nothing was saved.", then the list read again (below)
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | MinutesUpdate.aspx | Committee Name, Meeting No, Update Minutes | Meeting No lists every meeting of the committee (MeetingMgr.GetMeetingByCommitteeId; the AF1 filter does not apply here) |
| MinutesUpdate.aspx | AgendaMgr.CheckMinutesConfirmByMeetingId | MeetingId | Page check: the meeting row when MinutesStatus is C; then "Minutes already confirmed" and nothing opens |
| MinutesUpdate.aspx | MeetingMgr.GetMeetingWorkflowState | MeetingId | A meeting created after step 23 (IsNew): the database's workflow state decides and the page shows the texts of Reason 17 and 18; any other meeting keeps the page's own checks (below) |
| MinutesUpdate.aspx | AgendaMgr.CheckAgendaFinalizeByMeetingId and MeetingMgr.GetMeetingChairman | MeetingId | Older meetings only: the agenda must not be Open ("The agenda for this meeting is not finalized, so you cannot update the minutes."; only for a meeting created before step 23 whose AgendaStatus is 'Open') and the chairman must be set ("Attendance details not entered for this meeting."). The older meeting is not checked for a member present |
| MinutesUpdate.aspx | MinutesMgr.GetConfirmedFollowupMinutes | The session user, MeetingId | Before the grid is bound, in both ways the page opens the minutes (new and older meetings). Reason 8: "Your session is no longer valid. Please log in again."; Reason 4: "You are not allowed to update the minutes."; the list is not shown. Otherwise the MinutesId of each minute whose action item is confirmed is kept for the grid |
| MinutesUpdate.aspx | MinutesMgr.GetMinutesByMeetingId | MeetingId, -1, -1 | spr_GetMinutesByMeetingId; all departments; the grid rows. A row whose minute is in the confirmed list has its Decision drop-down disabled (greyed), the hint "Followup confirmed" under it and the tooltip "Followup confirmed. Reopen it on the Followup page to change the decision." on the drop-down and its cell; a disabled drop-down keeps its value, so Submit sends Followup. The server rule below applies in any case |
| MinutesUpdate.aspx | MinutesUpdate.aspx | Every Followup row's Due Date | `CheckDueDates`, only when the database has the @DueDate parameter. Since step SX3 (A17) every row is checked in one pass and each problem is a line: "Agenda [no]: the due date is not a valid date (dd-MMM-yyyy)." or "Agenda [no]: the due date cannot be before the meeting date ([date])." (before SX3 the first problem stopped the Save) |
| MinutesUpdate.aspx | MinutesMgr.GetConfirmedFollowupMinutes | The session user, MeetingId | Since step SX3 (A18): read again at Submit; a row whose followup is confirmed now and whose Decision is no longer Followup is a line from MeetingChangeReason.ConfirmedFollowupDecisionProblem ("The followup of agenda [no] is confirmed. Reopen it on the Followup page first, then change the decision.", or the form for several items). Any line from the page: one message "Nothing was saved." followed by the lines, and UpdateMinutesAll is not called; no row is written. spr_UpdateMinutes still decides (Reasons 22 and 35) |
| MinutesUpdate.aspx | spr_GetMinutesByMeetingId, MinutesMgr.GetConfirmedFollowupMinutes | MeetingId, the session user | Since step SX3 (A17): after any refusal of Save minutes (the page's or the procedure's) the list is read again (BindMinutes). The typed Decision, Due Date and Short Text go back on a row only when its Decision is still editable, the typed Decision is still in the drop-down and its saved state (decision, due date, Short Text, confirmed) is the same as when the list was read (kept in view state, MinutesLoadedState). Any other row shows its saved state; when what was typed there differs, the message adds "Reset to the saved state, because someone else changed them or they are now locked: agenda [nos]. Your changes on these rows were not kept." (one row: "... changed it or it is now locked ... on this row were not kept."). Before SX3 the grid was not bound again |
| MinutesUpdate.aspx | MinutesMgr.UpdateMinutesAll | Every grid row: Code All, MinutesId, DecisionTypeId, DueDate, ShortText, UpdatedBy (the session user) | One call for the whole Submit (before step FU3: one call per row); Directions and ActualResolution are sent empty and are not used by Code All |
| MinutesMgr.UpdateMinutesAll | spr_UpdateMinutes | The rows, in order, through MinutesDB.UpdateMinutesAll | One connection and one transaction. The result of each row tried is kept. A row refused with Reason 35 does not stop the loop; any other refusal does. Commit only when every row has Result 1, otherwise rollback. An error rolls back and is thrown on (logged as before). @DueDate is added only when the page asks for it; @CreatedBy is sent and not read |
| MinutesUpdate.aspx | MinutesMgr.SaveAllRefusalMessage | The MinutesSaveAllResult | A refused Submit shows one message (see "Refusal paths"); nothing was saved |
| spr_UpdateMinutes | Minutes | DueDate, DecisionTypeId, StatusId, UpdatedOn, UpdatedBy | Code All: StatusId is set to the saved value for every row it saves; the due date is NULL for any decision other than Followup; a Followup stores a given date without its time, an explicit empty date clears it, and a date not passed keeps the stored one |
| spr_UpdateMinutes | Agenda, Audit_Trail_Master | ShortText | Code All writes the row's Short Text to the agenda item; since step 71 one audit row when the text changed (update type, Agenda, AgendaNo, field ShortText, old and new text, the acting user), as the Short Text panel writes it. The agenda row is locked with the minute, before the meeting row |
| spr_UpdateMinutes | Action_Item, ActionItem_User_Map | The Followup action item | A decision other than Followup deletes the minute's action item when the item is not confirmed (Pending or reopened); when it is confirmed the row is refused (Reason 35) and nothing is written. A Followup with a Pending item updates its Directions and UpdatedOn and marks its user rows read; a Followup with a confirmed item writes nothing to the item or its user rows (since step 58; the Minutes row and the Short Text save as before); a Followup without an item inserts an item (ActionStatus empty) and maps it to the agenda's creator when the creator is active and not the system account, or to the active Controllers when the creator is inactive or the system account; a creator who no longer exists gets no row |
| spr_UpdateMinutes | Audit_Trail_Master | One row | Only when the stored due date changed (see "The audit rows") |
| spr_UpdateMinutes | MinutesUpdate.aspx | Result, Reason, ReasonDetail | One row |
| MinutesUpdate.aspx | AlertMgr.UpdateAlertByMeetingId | MeetingId, the session user | Once, after the commit of a Submit (before step FU3: after every saved row); not called when the Submit was refused; makes the user rows of the meeting's agenda alerts no longer shown. Since step 69 the procedure allows an active Controller only and returns Result, Reason, ReasonDetail; a refusal (Reason 8 or 38) leaves the minutes saved and the page shows "The minutes were saved, but the meeting's alerts were not cleared because your session or role changed. Sign in again and submit the minutes again to clear them." (a warning) |

The single-item saves:

| Save | Code and procedure | What it writes | Notes |
|---|---|---|---|
| Add, Save (Directions panel) | MinutesMgr.UpdateMinutes with Code Directions, spr_UpdateMinutes | Minutes.Directions, StatusId, UpdatedOn, UpdatedBy | The editor opens with the stored Directions, or with the Actual Resolution when Directions is empty. The due date and the action item are not touched; Action_Item.Directions is copied from Minutes.Directions at the next Save minutes (Code All, a Followup with an item that is not confirmed; a confirmed item is not touched) |
| Edit, Save resolution (Actual Resolution panel) | Code ActualResolution, spr_UpdateMinutes | Minutes.ActualResolution, StatusId, UpdatedOn, UpdatedBy | Since step 71 the minute only: the Proposed Resolution of the agenda item (Agenda.ProposedResolution) is no longer written and stays as approved; the panel says "The Proposed Resolution of this item stays as approved." Before step 71 it was overwritten with the same text; rows overwritten then are not repaired |
| View, Save (Short Text panel) | AgendaMgr.UpdateAgendaShortText, spr_UpdateAgendaShortText | Agenda.ShortText | One audit row when the text changed. Refused as spr_UpdateMinutes is (Reason 4, 7, 17, 18); the due date check does not apply |

The two rich-text saves stop first when the text is over the limit of Web.config ("nothing is saved, the editor stays open", step A2a).
Every refusal of a single-item save is shown through MeetingChangeResult.RefusalMessage and the window scrolls to the top; a success of these
three saves shows no message.

Rules of spr_UpdateMinutes, in the order the procedure applies them:

| Order | Rule | Result |
|---|---|---|
| 1 | The meeting of the minute is found | Reason 4 when not |
| 2 | MinutesStatus is not C | Reason 7 when C |
| 3 | A meeting created after step 23: the agenda is finalized | Reason 17 when not |
| 4 | A meeting created after step 23: attendance entered (chairman set and one member present) | Reason 18 when not |
| 5 | Code All, a decision other than Followup (also no decision) and the minute's action item is confirmed (step 58) | Reason 35, ReasonDetail the agenda number; nothing of that row is written |
| 6 | Code All, a Followup date given, not before the meeting date (a meeting without a date has no limit; a kept date is not checked) | Reason 22, ReasonDetail the meeting date; nothing of that row is saved |
| 7 | Otherwise the save is made, in one transaction that rolls back on an error (inside the transaction of the Submit when the caller has opened one) | Result 1 |

A minute of a meeting whose minutes are finalized (F) can still be updated; only C locks it.

The Reason 35 check reads the minute's action item inside the save's own transaction, after the page was loaded, so a Confirm made between the page load and the save is caught; the read keeps the item's state until the transaction ends, so a Confirm made at the same time waits for the save. A Reopen makes the item Pending, so a later Save minutes treats the minute as one with a Pending item (decision changes allowed, a change away from Followup deletes the item). Codes Directions and ActualResolution do not read the item. The acting user is still not checked by this procedure (owner decision D3: a later step); the page access keeps other roles away.

Step FU3 closes the earlier difference from the FU1 requirement (a confirmed followup is final): a confirmed followup can no longer lose its action item and its history through Update Minutes. It must be reopened on the Followup page first.

A Directions or Actual Resolution save also sets the minute's StatusId to the saved value, and that value is what
fn_WorkflowState.MinutesUpdated and the Reason 19 check count, so a minute whose Decision was never saved with Save minutes can count as
updated (see "Refusal paths", the Differs line).

Drawn from: BMMS/Master/MinutesUpdate.aspx(.cs) (btnUpdateMinutes_Click, PageValidation, LoadConfirmedFollowups, the grid's RowDataBound,
btnSubmit_Click, CheckDueDates, grvMinutes_RowCommand, btnDirectionsSave_Click, btnActualResolutionSave_Click, btnShortTextSave_Click,
ShowRefusal), BMMSBAL/MinutesMgr.cs (UpdateMinutes, UpdateMinutesAll, MinutesSaveAllResult, SaveAllRefusalMessage,
GetConfirmedFollowupMinutes, ConfirmedFollowupRefusedMessage), BMMSBAL/MeetingMgr.cs (ConfirmedFollowupDecision, its message and tooltip),
BMMSDAL/MinutesDB.cs (UpdateMinutes, UpdateMinutesAll, GetConfirmedFollowupMinutes, HasDueDateParameter), BMMSDAL/CommonDB.cs (the transaction
overload of GetDataTable, OpenConnection), BMMSBAL/AgendaMgr.cs (UpdateAgendaShortText), Database/BMMS-Fix-ConfirmedDecision-Step58.sql
(spr_UpdateMinutes, spr_GetConfirmedFollowupMinutes), catalog spr_UpdateAgendaShortText, spr_UpdateAlertByMeetingId, fn_WorkflowState,
foreign-keys.txt (Action_Item cascades), Database/README.md (steps 16, 23, UN6a and FU3).

## Finalisation

Finalize Minutes: Committee Name, Meeting No (the meetings still to finalize, step AF1), the Minutes Items list (step MF1), then Finalize.

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as MinutesFinalization.aspx.cs
    participant K as spr_CheckMinutesConfirmByMeetingId, spr_CheckMinutesFinalizeByMeetingId
    participant W as MeetingMgr.GetMeetingWorkflowState
    participant S as spr_MinutesFinalizeByMeetingId
    participant T as Meeting, Action_Item, ActionItem_User_Map

    C->>P: Finalize
    P->>K: MeetingId
    K-->>P: the meeting row if C, then if F
    alt page refusal
        P-->>C: Nothing was finalized. Choose a Committee Name (or a Meeting No), Minutes already confirmed, Minutes already finalized
    else
        P->>W: MeetingId
        W-->>P: IsNew
        Note over P: an older meeting first needs Minutes rows and a chairman, else the page's own text
        P->>S: MeetingId, UserId (the session user)
        S->>T: lock the meeting row, read status and workflow state
        alt Reason 4, 3, 17, 18 or 19
            S-->>P: Result 0, Reason, ReasonDetail
            P-->>C: the refusal text, the Minutes Items list is read again
        else
            S->>T: MinutesStatus F, UpdatedOn, UpdatedBy
            S->>T: an action item for each Followup minute without one
            S->>T: a user row for each user of fn_FunctionalUsers and action item of the meeting without one
            S-->>P: Result 1
            P-->>C: Minutes Finalized (the meeting drops out of Meeting No)
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | MinutesFinalization.aspx | Committee Name, Meeting No, Finalize | The button first asks the confirm text of step MF1 (T1 to T4); the onclick of the browser script MinutesFinalizeValidation, which was never defined, was removed in step UI3a |
| MinutesFinalization.aspx | AgendaMgr.CheckMinutesConfirmByMeetingId, then CheckMinutesFinalizeByMeetingId | MeetingId | PageValidation: a meeting row back means "Minutes already confirmed", then "Minutes already finalized"; Committee Name or Meeting No on -Select-: "Nothing was finalized. Choose a Committee Name.", "Nothing was finalized. Choose a Meeting No." |
| MinutesFinalization.aspx | MeetingMgr.GetMeetingWorkflowState | MeetingId | IsNew decides which checks run |
| MinutesFinalization.aspx | AgendaMgr.MinutesFinalizeByMeetingId | MeetingId, UserId | A meeting created after step 23: straight to the procedure, whose Reason 17, 18 and 19 texts are shown |
| MinutesFinalization.aspx | AgendaMgr.CheckMinutesByMeetingId, MeetingMgr.GetMeetingChairman | MeetingId | Any other meeting: no Minutes row gives "No Minutes For the selected Committee/Meeting"; no chairman gives "Attendance details not entered for this meeting. So you cannot finalize minutes."; otherwise the procedure is called. The procedure does not check the workflow order for such a meeting |
| spr_MinutesFinalizeByMeetingId | Meeting | MinutesStatus F, UpdatedOn, UpdatedBy | The only write to the meeting; the meeting row is locked first, so a second tab waits and then gets Reason 3 |
| spr_MinutesFinalizeByMeetingId | Action_Item | One row for each minute of the meeting with decision Followup that has no action item | Written with ActionStatus Pending, empty Directions and Action Text, UpdatedBy the given user; IsConfirmed and IsComplied take their default (not confirmed, not complied) |
| spr_MinutesFinalizeByMeetingId | ActionItem_User_Map | One unread row for each user of fn_FunctionalUsers and each action item of the meeting that the user has no row for | Existing rows are kept, none is repeated. So an item made earlier by spr_UpdateMinutes (one row for its creator, or for the Controllers) gets the other users added; a user made active later gets no row |
| spr_MinutesFinalizeByMeetingId | MinutesFinalization.aspx | Result, Reason, ReasonDetail | Success: "Minutes Finalized", the list of Meeting No is read again without the meeting |

What finalisation does not do: it writes no Audit_Trail_Master row, sends no mail, creates no alert row and does not change the Minutes rows.

Drawn from: BMMS/Master/MinutesFinalization.aspx.cs (btnFinalize_Click, PageValidation, ReloadAfterFinalize), BMMSBAL/AgendaMgr.cs and
BMMSDAL/AgendaDB.cs, catalog spr_MinutesFinalizeByMeetingId, spr_CheckMinutesByMeetingId, spr_CheckMinutesFinalizeByMeetingId,
spr_CheckMinutesConfirmByMeetingId, fn_WorkflowState, fn_FunctionalUsers, constraints.txt (defaults of Action_Item), Database/README.md (steps 8, 15, 23, IU1).

## Confirmation

Minutes Confirmation: Committee Name, Meeting No (the meetings with finalized minutes, step AF1), the Minutes Items list, then Confirm.

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as MinutesConfirmation.aspx.cs
    participant K as spr_CheckMinutesConfirmByMeetingId, spr_CheckMinutesFinalizeByMeetingId
    participant S as spr_MinutesConfirmByMeetingId
    participant T as Meeting

    C->>P: Confirm
    P->>K: MeetingId
    K-->>P: the meeting row if C, then if F
    alt page refusal
        P-->>C: Nothing was confirmed. Choose a Committee Name (or a Meeting No), Minutes already confirmed, or the not finalized text
    else
        P->>P: spr_CheckMinutesByMeetingId: Minutes rows must exist
        P->>S: MeetingId, UserId (the session user)
        S->>T: lock the meeting row, read the status and the workflow state
        alt Reason 8, 38, 4, 3 or 18
            S-->>P: Result 0, Reason, ReasonDetail
            P-->>C: the refusal text (Reason 18 after "Nothing was confirmed. "), the Minutes Items list is read again
        else
            S->>T: MinutesStatus C, UpdatedOn, UpdatedBy
            S-->>P: Result 1
            P-->>C: Minutes confirmed. (the meeting drops out of Meeting No)
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | MinutesConfirmation.aspx | Committee Name, Meeting No, Confirm | The confirm text of step MF1 (with the count) is asked first |
| MinutesConfirmation.aspx | AgendaMgr.CheckMinutesConfirmByMeetingId, then CheckMinutesFinalizeByMeetingId | MeetingId | A row from the first: "Minutes already confirmed". No row from the second (the meeting is not F): the text of Reason 3 with detail Open, "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) first." |
| MinutesConfirmation.aspx | AgendaMgr.CheckMinutesByMeetingId | MeetingId | No Minutes row: "No Minutes For the selected Committee/Meeting"; the procedure does not check this |
| MinutesConfirmation.aspx | AgendaMgr.MinutesConfirmByMeetingId | MeetingId, UserId | |
| spr_MinutesConfirmByMeetingId | Meeting, fn_WorkflowState | MinutesStatus C, UpdatedOn, UpdatedBy | Only from F and, since step 71, for a meeting created after step 23 only when the attendance is entered (a Chairman set and one member present; Reason 18 otherwise, nothing written); the only write |
| spr_MinutesConfirmByMeetingId | MinutesConfirmation.aspx | Result, Reason, ReasonDetail | Success: "Minutes confirmed." Reason 18: "Nothing was confirmed. Attendance has not been entered for this meeting. Enter the attendance (at least one member present) and the chairman (Master, Attendance) first." |

Confirmation writes no Audit_Trail_Master row, no action item and no user row, and sends no mail. Since step 71 (owner rule of
2026-12-12) attendance and the Chairman can change until the minutes are confirmed, so the procedure applies the attendance rule of
Minutes Finalisation again (Reason 18, after the acting user, Reason 4 and Reason 3); an older meeting is not checked, as at
Finalisation. The agenda order and the saved minutes are not checked again.

Drawn from: BMMS/Master/MinutesConfirmation.aspx.cs (btnConfirm_Click, PageValidation), BMMSBAL/AgendaMgr.cs, catalog
spr_MinutesConfirmByMeetingId, spr_CheckMinutesConfirmByMeetingId, spr_CheckMinutesFinalizeByMeetingId, spr_CheckMinutesByMeetingId.

## The locks the minutes status sets

Meeting.MinutesStatus is Open (a NULL counts as Open; the column default is Open), F (finalized) or C (confirmed). The procedures read
the status with the meeting row locked, so two requests for one meeting run one after the other.

| Status | Set by | Refused or changed (the rule and where it lives) |
|---|---|---|
| Open | The column default | Finalize allowed (workflow order for a meeting created after step 23); Confirm refused: Reason 3, detail Open (spr_MinutesConfirmByMeetingId) |
| F | spr_MinutesFinalizeByMeetingId | Meeting member add, edit and delete: Reason 1 (spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId). Since step 71 the Chairman and the attendance can still be saved at F (spr_UpdateMeetingChairman, spr_UpdateAttendance; before it the Chairman was refused with Reason 1 and the attendance with Result 0). Agenda add, edit, delete and approve changes: Reason 1, for every role the Controller included (fn_AgendaChangeRefusal). Finalize again: Reason 3, detail F. Update Minutes and the Short Text save stay allowed. The Dashboard meeting list shows the meeting grey (fn_MeetingDashboardState), and a Manager or User sees the action items of the meeting's departments (fn_DashboardActionItemScope). The Minutes and Minutes Extract reports list the meeting (step 22) |
| C | spr_MinutesConfirmByMeetingId | All of F, and Update Minutes (every save) and the Short Text save are refused: Reason 7 (spr_UpdateMinutes, spr_UpdateAgendaShortText); the pages refuse first with "Minutes already confirmed". The Chairman and the attendance are refused: Reason 43, nothing written (spr_UpdateMeetingChairman, spr_UpdateAttendance, step 71). Confirm again: Reason 3, detail C |

There is no way back from F or C in these procedures. Followup rows have a lock of their own (Confirmed, Reopen); see the next section.

Drawn from: catalog spr_UpdateMinutes, spr_UpdateAgendaShortText, spr_UpdateAttendance, spr_AddEditMeetingMember,
spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, fn_AgendaChangeRefusal, fn_MeetingDashboardState,
fn_DashboardActionItemScope, constraints.txt (DF_Meeting_MinutesStatus), Database/README.md (steps 15, 16, 22).

## The Followup rows and the audit rows

An action item (Action_Item) is the Followup row of a minute with decision Followup. Where it is written and removed:

| Event | Procedure | Effect |
|---|---|---|
| Save minutes, decision Followup | spr_UpdateMinutes | Inserts the item when none exists (ActionStatus empty, mapped to the creator or to the Controllers as above); updates Directions and UpdatedOn and marks the user rows read when a Pending (not confirmed) one exists; when the item is confirmed writes nothing to the item or its user rows |
| Save minutes, any other decision | spr_UpdateMinutes | Deletes the minute's item when it is not confirmed (Pending or reopened), with its user rows and its Confirm and Reopen history rows. When the item is confirmed the row is refused (Reason 35) and the whole Submit is rolled back, so the item and its history stay |
| Finalize | spr_MinutesFinalizeByMeetingId | Inserts an item (ActionStatus Pending) for each Followup minute without one; maps the users of fn_FunctionalUsers to every item of the meeting |
| Followup page: Submit, Save of the Action Text, Reopen | spr_SaveFollowupConfirmed, spr_SaveFollowupActionText, spr_ReopenFollowup | After the minutes are finalized or before: Confirm sets the item confirmed (not complied, its user rows marked read) and writes one history row; Reopen sets it not confirmed and writes one history row with the reason; the Action Text save writes only the text (refused for a confirmed item, Reason 26). Each decides from the acting user: an active Controller that is not the system account (Reason 12, 8, 4). See 04-Workflows/03-Minutes-Life-Cycle, 09-Dashboard-and-Alerts, 10-Reports |

The Followup list (spr_GetFollowupList) and the Dashboard read the items whatever the meeting's MinutesStatus is; a Manager or User sees an
item on the Dashboard only when the meeting is F or C. The latest history row of an item is read by fn_FollowupStatusLatest and by the list.

The audit rows (Audit_Trail_Master), as the procedure texts write them:

| Action | Rows written |
|---|---|
| Save minutes (Code All) | One update-type row for the agenda item when the stored due date changed: key AgendaNo, field DueDate, old and new as dd-Mon-yyyy (empty for none), Update_By the given user. None when the date is the same. Since step 71 also one update-type row for the agenda item when the Short Text changed: key AgendaNo, field ShortText, old and new text, Update_By the acting user. The change of Decision and of the action item is not audited |
| Add (Directions), Save resolution (Actual Resolution) | None |
| Short Text panel Save (spr_UpdateAgendaShortText) | One update-type row for the agenda item when the text changed: field ShortText, old and new text |
| Finalize Minutes | None |
| Minutes Confirmation | None |
| Followup Submit, Action Text save, Reopen | None in Audit_Trail_Master; the Confirm and Reopen history rows are in Action_Item_Status_History (who, when, the reopen reason) |

The catalog of BMMS_Test lists no trigger, so no row comes from a trigger.

Drawn from: catalog spr_UpdateMinutes, spr_UpdateAgendaShortText, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId,
spr_SaveFollowupConfirmed, spr_SaveFollowupActionText, spr_ReopenFollowup, spr_GetFollowupList, fn_FollowupStatusLatest, foreign-keys.txt,
constraints.txt, columns.txt; Database/README.md (steps UN6a and FU1).

## Main flow

This section is the part of the finalisation that step IU1 changed: which users get an action item row.

```mermaid
sequenceDiagram
    participant C as Controller
    participant S as spr_MinutesFinalizeByMeetingId
    participant F as fn_FunctionalUsers
    participant T as Action_Item, ActionItem_User_Map

    C->>S: Finalize the minutes of a meeting
    S->>T: the action items of the meeting's minutes (new ones for the Followup minutes without one)
    S->>F: the users who get a row
    S->>T: one unread row for each user of the list and each action item of the meeting that the user has no row for
    S-->>C: Result, Reason, ReasonDetail
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | spr_MinutesFinalizeByMeetingId | The meeting | Through the Minutes finalisation page |
| spr_MinutesFinalizeByMeetingId | ActionItem_User_Map | One row per user of fn_FunctionalUsers and action item of the meeting, where the user has none | Since step 55 no row for the Admin role; before: every active user other than the system account. An action item made earlier by spr_UpdateMinutes is included |
| fn_FunctionalUsers | spr_MinutesFinalizeByMeetingId | UserId, EmailId | The same rule as the alert rows and the Meeting and Committee mails |

No row is added later for a user who is made active after the finalisation. Existing rows of the Admin role and of users who
are now inactive are kept; no page or count shows them: the Action Items card reads fn_DashboardActionItemScope, and the
mapping gives only the read state.

## The Minutes Items list (step MF1)

Finalize Minutes (MinutesFinalization.aspx) and Minutes Confirmation (MinutesConfirmation.aspx) show the items of the chosen
meeting before the Controller presses Finalize or Confirm. Code only: both pages read the existing
spr_GetMinutesByMeetingId (@MeetingId, -1, -1); no procedure changed and nothing is written.

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as MinutesFinalization.aspx or MinutesConfirmation.aspx
    participant M as MinutesMgr.GetMinutesItemList
    participant H as HtmlCleaner.ToPlainText
    participant S as spr_GetMinutesByMeetingId
    participant W as spr_GetMeetingWorkflowState

    C->>P: Choose Committee Name and Meeting No
    P->>M: MeetingId
    M->>S: MeetingId, StatusId -1, DepartmentId -1
    S-->>M: AgendaNo, SubjectNo, ShortText, DecisionTypeName, ActualResolution, StatusId
    M->>H: ActualResolution of each saved minute
    H-->>M: plain text
    M-->>P: MinutesItemList (Items, Total, NotSaved)
    opt Finalize Minutes only
        P->>W: MeetingId
        W-->>P: IsNew, AgendaFinalized, AttendanceRecorded
        Note over P: confirm text T1 to T4 and the advance warning when refused (step MF1)
    end
    P-->>C: Minutes Items list, confirm text on the button
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Finalize Minutes, Minutes Confirmation | Committee Name, Meeting No | Meeting No has the new handler ddlMeeting_SelectedIndexChanged; the list is read again after a refused Finalize or Confirm; since step AF1 a successful one hides it (the meeting drops out of Meeting No) |
| Finalize Minutes, Minutes Confirmation | MinutesMgr.GetMinutesItemList | MeetingId | Not called while Committee Name or Meeting No is -Select-: the list is hidden |
| MinutesMgr.GetMinutesItemList | spr_GetMinutesByMeetingId | MeetingId, StatusId -1, DepartmentId -1 | Through MinutesDB.GetMinutesByMeetingId; all departments, as Update Minutes reads them |
| spr_GetMinutesByMeetingId | MinutesMgr.GetMinutesItemList | One row per minute | Columns AgendaNo, SubjectNo, ShortText, DecisionTypeName, ActualResolution, StatusId |
| MinutesMgr.GetMinutesItemList | HtmlCleaner.ToPlainText | ActualResolution | Only for a saved minute; tags removed, entities decoded, white space collapsed |
| MinutesMgr.GetMinutesItemList | Finalize Minutes, Minutes Confirmation | Items, Total, NotSaved | Sorted by AgendaNo; a minute not saved shows "Not yet recorded" in Decision and Actual Resolution |
| Finalize Minutes | spr_GetMeetingWorkflowState | MeetingId | Through MeetingMgr.GetMeetingWorkflowState; IsNew, AgendaFinalized and AttendanceRecorded decide the confirm text and the advance warning |

The page encodes every cell once with HttpUtility.HtmlEncode. The confirm text holds fixed words and the counts only and is
passed through HttpUtility.JavaScriptStringEncode.

Confirm texts of Finalize Minutes (n items, m not saved): T1 n > 0 and m = 0; T2 m > 0 and the meeting is older (created
before step 23): finalized anyway; T3 m > 0 and the meeting is new (created after step 23): refused; T4 n = 0: refused. Minutes
Confirmation has one text, with the count. The texts are in System-Manual/05-Application-Code, "The Minutes Items list on
Finalize Minutes and Minutes Confirmation (step MF1)".

Drawn from: BMMS/Master/MinutesFinalization.aspx.cs and MinutesConfirmation.aspx.cs (LoadMinutesItems, HideMinutesItems,
ddlMeeting_SelectedIndexChanged), BMMSBAL/MinutesMgr.cs (GetMinutesItemList), BMMSBAL/HtmlCleaner.cs (ToPlainText),
BMMSDAL/MinutesDB.cs (GetMinutesByMeetingId), BMMSDAL/MeetingDB.cs (GetMeetingWorkflowState), Database/README.md (section
Step MF1).

## The meeting lists of Finalize Minutes and Minutes Confirmation (step AF1)

Code only; no procedure changed. When Committee Name is chosen, both pages call MeetingMgr.GetMeetingsToActOn(CommitteeId,
action). It reads the rows of the existing spr_GetMeetingByCommitteeId (View_Meeting, with AgendaStatus and MinutesStatus) and
keeps, in the same order, the meetings the page can act on. The values are those of the pages' own checks, trimmed and ignoring case.

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as MinutesFinalization.aspx or MinutesConfirmation.aspx
    participant M as MeetingMgr.GetMeetingsToActOn
    participant S as spr_GetMeetingByCommitteeId

    C->>P: Choose Committee Name
    P->>M: CommitteeId, MinutesFinalize or MinutesConfirm
    M->>S: CommitteeId
    S-->>M: every meeting of the committee
    M-->>P: the meetings to act on
    P-->>C: Meeting No list, or the message when it is empty
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Finalize Minutes, Minutes Confirmation | Committee Name | The meeting list is read again; the Minutes Items list is hidden |
| Finalize Minutes | MeetingMgr.GetMeetingsToActOn | CommitteeId, MeetingAction.MinutesFinalize | Keeps MinutesStatus other than 'F' and 'C' (status only: a meeting not ready stays, the MF1 messages say why); NULL is listed |
| Minutes Confirmation | MeetingMgr.GetMeetingsToActOn | CommitteeId, MeetingAction.MinutesConfirm | Keeps MinutesStatus 'F' |
| MeetingMgr.GetMeetingsToActOn | Finalize Minutes, Minutes Confirmation | The kept rows | An empty list: "- Select -" only and a message (below) |

Messages of an empty list (shown when a committee is chosen, not after a success): Finalize Minutes "This committee has no meeting
with minutes still to finalize."; Minutes Confirmation "This committee has no meeting with finalized minutes waiting for
confirmation." After a successful Finalize or Confirm the page reads the list again (the meeting drops out), Meeting No is "- Select -", the
Minutes Items list is hidden and the success message stays. After a refusal the meeting stays chosen and the Minutes Items list is
read again (MF1). The procedures, refusals, Reasons, locks, audit rows and mails are unchanged; the procedures still decide. The
other pages that read spr_GetMeetingByCommitteeId keep every meeting.

| Rule | C# | Procedure |
|---|---|---|
| Finalize Minutes lists meetings not 'F' and not 'C' | MeetingMgr.GetMeetingsToActOn | none (the checks are spr_CheckMinutesFinalizeByMeetingId and spr_CheckMinutesConfirmByMeetingId, unchanged) |
| Minutes Confirmation lists meetings 'F' | MeetingMgr.GetMeetingsToActOn | none (the check is spr_CheckMinutesConfirmByMeetingId, unchanged) |
| Drop-out after a success | LoadMeetings(false) and HideMinutesItems in the Finalize and Confirm handlers | none |

Tables read: View_Meeting (through spr_GetMeetingByCommitteeId). Tables written: none.

Drawn from: BMMS/Master/MinutesFinalization.aspx.cs and MinutesConfirmation.aspx.cs (LoadMeetings, ReloadAfterFinalize, the Finalize
and Confirm handlers), BMMSBAL/MeetingMgr.cs (MeetingAction, GetMeetingsToActOn), Database/README.md (section Step AF1).

## Refusal paths

Every procedure answers one row: Result, Reason, ReasonDetail. A Result other than 1 is a refusal and nothing of the call is written. The
text is made by MeetingChangeResult.RefusalMessage (a Reason it does not know gives "Record Not Saved"). The page checks listed in the flow
tables come first and have their own texts.

| Reason | Procedure | Refused when | Message shown |
|---|---|---|---|
| 3 | spr_MinutesFinalizeByMeetingId | MinutesStatus is not Open (ReasonDetail the status) | "This step has already been done for this meeting (status: [status]). Reload the page to see the current state." |
| 3 | spr_MinutesConfirmByMeetingId | MinutesStatus is not F (ReasonDetail the status) | The same text; with detail Open: "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) first." |
| 4 | the three procedures, spr_UpdateAgendaShortText | The meeting (or minute, agenda item) is not found | "The meeting or member no longer exists. Reload the page." |
| 7 | spr_UpdateMinutes, spr_UpdateAgendaShortText | MinutesStatus is C | "The minutes of this meeting are confirmed and can no longer be changed." |
| 17 | spr_UpdateMinutes, spr_UpdateAgendaShortText, spr_MinutesFinalizeByMeetingId | A meeting created after step 23: the agenda is not finalized | "The agenda of this meeting is not finalized yet. Finalize the agenda (Agenda, Agenda Finalize) first." |
| 18 | the same three, and since step 71 spr_MinutesConfirmByMeetingId | A meeting created after step 23: attendance not entered (chairman set and one member present) | "Attendance has not been entered for this meeting. Enter the attendance (at least one member present) and the chairman (Master, Attendance) first." On Minutes Confirmation after "Nothing was confirmed. " |
| 19 | spr_MinutesFinalizeByMeetingId | A meeting created after step 23: no minutes, or a minute not saved (ReasonDetail "not saved/total") | "[n] of the [m] minutes have not been updated yet. Update every item (Minutes, Update Minutes) before finalizing the minutes."; with a total of 0: "This meeting has no minutes to finalize (no agenda item was approved)." |
| 22 | spr_UpdateMinutes (Code All) | A Followup due date before the meeting date (ReasonDetail the meeting date) | "The due date cannot be before the meeting date ([date])." (without a date: "The due date cannot be before the meeting date.") |
| 35 | spr_UpdateMinutes (Code All) | The decision is other than Followup (or none) and the minute's action item is confirmed (ReasonDetail the agenda number) | One agenda number: "Nothing was saved: the followup of agenda [no] is confirmed. Reopen it on the Followup page first, then change the decision."; several: "Nothing was saved: the followups of agenda [no], [no] are confirmed. Reopen them on the Followup page first, then change the decision." (agenda numbers HTML-encoded) |

Order inside spr_MinutesFinalizeByMeetingId: 4, 3, 17, 18, 19. Order inside spr_MinutesConfirmByMeetingId (step 71): the acting user (8, 38), 4, 3, 18. Order inside spr_UpdateMinutes and spr_UpdateAgendaShortText: 4, 7, 17, 18 (35, then 22 for
spr_UpdateMinutes). Reasons 17, 18 and 19 apply only to a meeting created on or after the setting WorkflowOrderFrom (App_Setting; written by the
step 23 script, read by fn_WorkflowState); an older meeting keeps the page's own checks.

Save minutes (step FU3): the whole Submit is one transaction, so any refusal saves nothing, whichever row it comes from. The "Saved: agenda [nos]. Not
saved: agenda [no] and the rows after it." text is gone. The message of a refusal other than Reason 35 (Reason 4, 7, 17, 18, 22) is its refusal text followed by
" Nothing was saved."; when only Reason 35 refusals came, the Reason 35 text above (one message naming every such agenda number). When a Reason 35 row and another
refusal both occur, the loop stops at the first other refusal and only that message is shown (the Reason 35 rows before it are not named). Since step SX3
(A17, A18) the page checks every row first for the due-date and confirmed-followup problems and names all of them in one message ("Nothing was saved."
and one line per problem), so the procedure's refusals above come only when something changed between that check and the save. After any
refusal the list is read again: the typed values go back only on the rows still editable and unchanged since the list was read, the other
rows show their saved state and are named in the message (see "The minutes update"); before SX3 the grid was not bound again. The alerts
are not refreshed. The single-item saves
(Directions, Actual Resolution, Short Text) still show the refusal text only.

Reason 35 does not come from the single-item saves, which never change the decision.

Page-only refusals (no procedure behind them, or checked again by the procedure):

| Page | Text | When |
|---|---|---|
| all three | Finalize: "Nothing was finalized. Choose a Committee Name." / "... Choose a Meeting No."; Confirm: "Nothing was confirmed. ..."; Update Minutes (open the list): "Choose a Committee Name." / "Choose a Meeting No.", Submit "Nothing was saved. Choose a Meeting No." | the drop-down is on -Select- |
| Update Minutes, Finalize Minutes | "Minutes already confirmed" | the meeting is C (spr_CheckMinutesConfirmByMeetingId) |
| Finalize Minutes | "Minutes already finalized" | the meeting is F |
| Minutes Confirmation | the Reason 3 text with detail Open | the meeting is not F |
| Update Minutes (older meeting) | "The agenda for this meeting is not finalized, so you cannot update the minutes."; "Attendance details not entered for this meeting." | agenda still Open; no chairman |
| Finalize Minutes, Minutes Confirmation (older meeting) | "No Minutes For the selected Committee/Meeting" | no Minutes row. Confirmation runs this check for every meeting |
| Finalize Minutes (older meeting) | "Attendance details not entered for this meeting. So you cannot finalize minutes." | no chairman |
| Update Minutes | the two due date texts of Save minutes (above) | before any row is saved |
| Update Minutes | "Your session is no longer valid. Please log in again." (Reason 8); "You are not allowed to update the minutes." (Reason 4) | the read of the confirmed minutes (spr_GetConfirmedFollowupMinutes) refuses the session user: missing, inactive or the system account; a role other than Controller. The minutes list is not shown |

Missing checks, as facts: spr_UpdateMinutes (@UpdatedBy; @CreatedBy was never read, and since step 71 it is optional, ignored and no longer sent by MinutesDB), spr_MinutesFinalizeByMeetingId and
spr_MinutesConfirmByMeetingId (@UserId), and spr_UpdateAgendaShortText (@UpdatedBy) take the acting user as a value to record and check
neither that the user exists and is active nor the role; no Reason 8 or role Reason comes from them (spr_GetConfirmedFollowupMinutes, the read of step 58, does check the acting user; spr_UpdateMinutes is to get the check in a later step, owner decision D3). The pages are open to the Controller
only (PageAccess.xml). See [System-Manual/08-Security.md](../../System-Manual/08-Security.md), "Procedures that rely on page access only".

Differs from the step 23 requirement: step 23 says a minute is updated once it was saved on Update Minutes and that Submit saves every row; the code
also sets the saved value for a minute whose Directions or Actual Resolution alone was saved (spr_UpdateMinutes, Codes Directions and ActualResolution), so Finalize Minutes counts it as updated while its
Decision is still the one Agenda Finalize gave; owner decision pending.

The advance warning of Finalize Minutes (step MF1) is shown when the meeting is chosen, with the counts of the list; the
server still decides at Finalize. Reason 19 (a meeting created after step 23 with no minutes, or a minute not saved) is
forecast only when the agenda is finalized and the attendance recorded: otherwise spr_MinutesFinalizeByMeetingId
refuses first with Reason 17 or 18, which the page does not forecast. An older meeting without minutes is refused by the
page itself ("No Minutes For the selected Committee/Meeting").

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Only the Controller opens the three pages | PageAccessModule (BMMS/XML/PageAccess.xml) | none (see "Refusal paths", "Missing checks, as facts") |
| Minutes locked once confirmed (Reason 7) | MeetingChangeReason.MinutesConfirmedMessage; page "Minutes already confirmed" | spr_UpdateMinutes, spr_UpdateAgendaShortText |
| Finalize only from Open, Confirm only from F (Reason 3) | page checks; RefusalMessage | spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId |
| Workflow order (17, 18, 19) | MeetingMgr.GetMeetingWorkflowState (page forecast); RefusalMessage | fn_WorkflowState, read by the update, short text and finalize procedures, and since step 71 by spr_MinutesConfirmByMeetingId (18 only) |
| Due date: Followup only, not before the meeting date (22) | MinutesMgr.UpdateMinutesAll, MinutesUpdate.CheckDueDates (page check first) | spr_UpdateMinutes |
| A confirmed followup keeps its decision and its action item (35) | MinutesDB.UpdateMinutesAll (one transaction; Reason 35 rows named, rollback), MinutesMgr.SaveAllRefusalMessage, MeetingMgr message; the page greys the Decision of a confirmed minute (MinutesUpdate RowDataBound) | spr_UpdateMinutes (the refusal, read inside the save's transaction), spr_GetConfirmedFollowupMinutes (which minutes are greyed) |
| A confirmed item is not written by a Followup save | none | spr_UpdateMinutes |
| Any refusal of Save minutes saves nothing | MinutesDB.UpdateMinutesAll (commit only when every row has Result 1); the grid is not bound again | spr_UpdateMinutes (each row's result) |
| Who may read the confirmed minutes (8, 4) | MinutesMgr.ConfirmedFollowupRefusedMessage | spr_GetConfirmedFollowupMinutes |
| Action item of a Followup minute | none | spr_UpdateMinutes (at Update), spr_MinutesFinalizeByMeetingId (at Finalize) |
| A minute counts as saved when its status says it was saved | MinutesMgr.GetMinutesItemList | The rule of fn_WorkflowState.MinutesUpdated (View_Minute.StatusId, read by spr_GetMinutesByMeetingId); set by every save of spr_UpdateMinutes |
| Actual Resolution as plain text | HtmlCleaner.ToPlainText | none |
| Confirm texts T1 to T4 and the advance warning | MinutesFinalization.LoadMinutesItems | none (counts from the list; IsNew, AgendaFinalized, AttendanceRecorded from spr_GetMeetingWorkflowState) |
| Refusal of Finalize for a meeting created after step 23 (Reason 19) | none (the page shows the server's text) | spr_MinutesFinalizeByMeetingId |
| Users who get an action item row at finalisation | none | fn_FunctionalUsers, read by spr_MinutesFinalizeByMeetingId |
| The late action item of an inactive creator goes to the active Controllers | none | spr_UpdateMinutes (unchanged) |
| Who sees an action item on the Dashboard | none | fn_DashboardActionItemScope (unchanged) |
| Audit row for a due date change, and for a Short Text change (in the panel; since step 71 also by Save minutes) | none | spr_UpdateMinutes, spr_UpdateAgendaShortText |
| The Actual Resolution save leaves the Proposed Resolution of the agenda item as approved (step 71) | MinutesUpdate.aspx (the hint of the panel) | spr_UpdateMinutes (Code ActualResolution) |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_UpdateMinutes | Minutes, Agenda, Meeting, View_Minute, Action_Item (also its confirmed state, since step 58), Users, Roles (through fn_WorkflowState: Meeting, Attendance, Minutes, App_Setting) | Minutes, Agenda (ShortText; since step 71 no longer ProposedResolution for Code ActualResolution), Action_Item (insert, update, delete; none for a confirmed item), ActionItem_User_Map (none for a confirmed item), Audit_Trail_Master |
| spr_GetConfirmedFollowupMinutes (Update Minutes, step FU3) | Users, Roles (the acting user), Minutes, Agenda, Action_Item | none |
| spr_UpdateAgendaShortText | Agenda, Meeting, fn_WorkflowState | Agenda (ShortText), Audit_Trail_Master |
| spr_UpdateAlertByMeetingId (step 69; before, in no Database/ script) | Meeting (locked), Users and Roles (fn_ActingUserRefusal), Alert_Master, Agenda | Alert_User_Map |
| spr_MinutesFinalizeByMeetingId | Meeting, fn_WorkflowState, Minutes, Agenda, Users and Roles (through fn_FunctionalUsers), Action_Item, ActionItem_User_Map | Meeting (MinutesStatus, UpdatedOn, UpdatedBy), Action_Item, ActionItem_User_Map |
| spr_MinutesConfirmByMeetingId | Meeting, Users, Roles (fn_ActingUserRefusal), and since step 71 fn_WorkflowState (Meeting, Attendance, Minutes, Agenda, App_Setting) | Meeting (MinutesStatus, UpdatedOn, UpdatedBy) |
| spr_CheckMinutesByMeetingId, spr_CheckMinutesFinalizeByMeetingId, spr_CheckMinutesConfirmByMeetingId | Minutes and Agenda; Meeting | none |
| spr_GetMinutesByMeetingId (Update Minutes; Minutes Items list, step MF1) | View_Minute | none |
| spr_GetMeetingWorkflowState (Update Minutes, Finalize Minutes) | Meeting state of the workflow (fn_WorkflowState) | none |
| spr_UpdateActionItem | Action_Item | Action_Item, ActionItem_User_Map, Minutes. It has no caller since step UN6d |

## Change record (PS1)

- PS1, based on c3a45bb: spr_UpdateAlertByMeetingId takes the session user and allows the Controller only (step 69): the Programs
  row, the Save minutes diagram (the refusal branch), the Programs-to-programs row with the page text, and the Tables row.

## Change record (WF2g)

- WF2g, based on 553677c: the Programs table row of AlertMgr.UpdateAlertByMeetingId and the Tables row of spr_UpdateAlertByMeetingId say that the procedure is in no Database/ script (Known item of Database/README.md). No other text changed.

## Change record (WF2f)

- Tables read and written: a row for spr_UpdateActionItem is added, saying plainly that it has no caller since step UN6d (the same row is in 09-Dashboard-and-Alerts).

## Drawn from

BMMS/Master/MinutesUpdate.aspx(.cs), MinutesFinalization.aspx.cs, MinutesConfirmation.aspx.cs, BMMS/XML/PageAccess.xml, BMMSBAL/MinutesMgr.cs,
MeetingMgr.cs, AgendaMgr.cs, BMMSDAL/MinutesDB.cs, CommonDB.cs, AgendaDB.cs, Database/BMMS-Fix-ConfirmedDecision-Step58.sql (FU3), the catalog of BMMS_Test at step 57 (the procedures, functions and views named in
the header), Database/README.md (steps 15, 16, 22, 23, UN6a, FU1, IU1, MF1, AF1), System-Manual/08-Security.md. For IU1:
Database/BMMS-Fix-InactiveUsers-Step55.sql (spr_MinutesFinalizeByMeetingId, fn_FunctionalUsers), BMMS-Test-InactiveUsers-Step55.sql
(R2 and R3), Database/README.md (section Step IU1).
