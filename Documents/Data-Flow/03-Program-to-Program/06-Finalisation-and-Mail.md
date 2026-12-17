# Program to Program: Agenda Finalisation and Mail

- Title: Program to Program: Agenda Finalisation and Mail
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX7 (database step 71 and code: Agenda Finalisation all or nothing in one call of spr_AgendaFinalizeByMeetingId, Reason 41, the rejection mails after the commit, the messages, the reload after an "already finalized" refusal: the Scope, the program rows, the section "The finalisation", the procedure, the refusal paths, the rule and table rows); SX3 (code only: A6 the pending list read again at Finalize and compared, A7 the message of a refused finalize after saved rejections, A8 a NULL AgendaStatus listed and accepted: the finalisation diagram, the program, refusal, rule and table rows); UI3a (the Finalize row of the program table: the removed onclick of the undefined AgendaFinalizeValidation); WF2e1 (the finalisation flow: checks, rejection loop with the ACR mails, finalize; the refusal paths; spr_AgendaFinalizeByMeetingId; where the subject numbers come from; one correction, see the change record); AF1 (the new section "The meeting list and the confirm of Agenda Finalize (step AF1)"); UD1b (step 53: the recipients of the Controller's rejection mail at finalisation); user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX7, based on 264c608 (the parts named under Applies to); SX3, based on bb500ff (the parts named under Applies to); UI3a, based on 0348409 (one table row); WF2e1, based on 31c81ab (earlier: AF1, based on be23b24; UD1b, based on db1d641)
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX7: git diff against 264c608 of BMMS/Master/AgendaFinalization.aspx.cs, BMMSBAL/AgendaMgr.cs, BMMSDAL/AgendaDB.cs and BMMSBAL/MeetingMgr.cs, Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_AgendaFinalizeByMeetingId read in full), Database/README.md section Step SX7 and the owner's tests of 2026-12-12 on BMMS_Test; for SX3: git diff against bb500ff of BMMS/Master/AgendaFinalization.aspx.cs and BMMSBAL/MeetingMgr.cs (GetMeetingsToActOn, IsAgendaOpen), Database/README.md section Step SX3 and the owner's tests of 2026-12-12 on BMMS_Test; for UI3a: the step's diff (git diff of 0348409 against the working tree), Database/README.md section Step UI3a, the build checks, the reviewer records, the tester run 2026-12-04_164113 and the owner's tests of 2026-12-04 on BMMS_Test; for WF2e1: BMMS/Master/AgendaFinalization.aspx.cs (read in full: btnFinalize_Click, PageValidation, RejectAgenda, GenerateMail, LoadAgenda, SetFinalizeConfirm, ReloadAfterFinalize), BMMSBAL/AgendaMgr.cs and BMMSDAL/AgendaDB.cs (AgendaFinalizeByMeetingId, CheckAgendaFinalizeByMeetingId, CheckAgendaApprovedByMeetingId, CheckAgendaByMeetingId, UpdateAgendaByAgendaId), BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, MeetingChangeReason), BMMSBAL/AlertMgr.cs and BMMSDAL/AlertDB.cs (GetAlertMailId), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_AgendaFinalizeByMeetingId, spr_CheckAgendaFinalizeByMeetingId, spr_CheckAgendaApprovedByMeetingId, spr_CheckAgendaByMeetingId, spr_UpdateAgendaByAgendaId, spr_GetAlertMailId, spr_GenerateSubjectNoByMeetingId, spr_AddEditAgendaByController), System-Manual/08-Security.md (section Procedures that rely on page access only), System-Manual/07-Mail.md (How Mail_Mgr connects and sends); no Test script was read; for AF1: BMMS/Master/AgendaFinalization.aspx.cs and BMMSBAL/MeetingMgr.cs (GetMeetingsToActOn) read in the diff, Database/README.md (section Step AF1); for UD1b: BMMS/Master/AgendaFinalization.aspx.cs (the mail code ACR and the call of AlertMgr.GetAlertMailId), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (spr_GetAlertMailId, the ACA and ACR branch), Database/README.md (section Step UD1b)
- To confirm:
- Change record (WF2e1; WF2e1 security review: wording of the lock and of the Minutes values made neutral): (1) the finalisation flow, the refusal paths and spr_AgendaFinalizeByMeetingId are new; the two open CONFIRM points (the finalisation flow, and "Refusal paths") and the To confirm line for them are closed. (2) Corrected: the table row "AgendaFinalization.aspx to spr_GetAlertMailId" said "Code ACR ... or ACA"; AgendaFinalization.aspx.cs sends only ACR (the ACA mail is sent by the Dashboard, btnApprove_Click); and the Scope sentence that said the finalisation sends ACA is reworded the same way. The rest of the text is unchanged.

## Scope

This file covers Agenda Finalization (Master/AgendaFinalization.aspx): the order of what one press of Finalize does, its refusal paths,
the procedure that closes the agenda, and, since step UD1b (database step 53), who gets the mail when the Controller's finalisation
rejects an item (code ACR). The same recipient rule serves the Dashboard's ACA and ACR mails (05-Approval): the users of the item's
alert, except the rows marked as handled and the Admin role. A Manager whose row another Manager of the department handled ('H'), or
whose row was closed ('N' no longer Manager of the department, 'M' the item was moved to another department), gets no mail of the item.
The finalisation itself sends ACR mails only; an ACA mail is sent when the Controller approves an item on the Dashboard.

The order, as `btnFinalize_Click` does it since step SX7 (database step 71): the checks of the page, then ONE call of
spr_AgendaFinalizeByMeetingId, which rejects every item still at AC or AMA and finalises the agenda in one transaction, or refuses and
writes nothing; then, after the commit, one mail for each item the procedure rejected. Before SX7 the page rejected the items one by
one (a save and a mail each) and finalised afterwards. The Controller's reject on the Dashboard (the rules, the Reasons) is described
in 05-Approval; the meeting list and the confirm text in the AF1 section below.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/AgendaFinalization.aspx(.cs) | Page | `btnFinalize_Click`: the checks, one call of the finalize with the item ids the page showed, then for each item the procedure rejected the mail (`GenerateMail`, code ACR) |
| AgendaMgr.CheckAgendaFinalizeByMeetingId | BAL | Calls spr_CheckAgendaFinalizeByMeetingId: the meeting, only when its AgendaStatus is Open |
| AgendaMgr.CheckAgendaByMeetingId | BAL | Calls spr_CheckAgendaByMeetingId: every agenda item of the meeting |
| AgendaMgr.CheckAgendaApprovedByMeetingId | BAL | Calls spr_CheckAgendaApprovedByMeetingId: the items still at AC or AMA (the pending list; the name says "approved", the list is of the items not yet approved) |
| AgendaMgr.UpdateAgendaByAgendaId | BAL | Not called by this page since step SX7 (the procedure of the finalize rejects the pending items itself); still the Dashboard's decision (05-Approval) |
| AgendaMgr.AgendaFinalizeByMeetingId | BAL | Calls spr_AgendaFinalizeByMeetingId with the meeting, the acting user, the ids of the pending list shown and of the approved items the confirm counted; returns a MeetingChangeResult and the ids rejected |
| AlertMgr.GetAlertMailId | BAL | Calls spr_GetAlertMailId with the mail code, the acting user and the item |
| Mail_Mgr.SendWebEmail | BAL | Sends the mail, the recipients in Bcc |
| spr_AgendaFinalizeByMeetingId | Procedure | Since step 71: rejects the pending items, closes the agenda and creates the Minutes rows, all in one transaction, or refuses and writes nothing |
| spr_GetAlertMailId | Procedure | The addresses by code (AMR, AMA, ACA, ACR) |

## Main flow

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as AgendaFinalization.aspx.cs
    participant B as AlertMgr
    participant S as spr_GetAlertMailId
    participant T as Alert_User_Map and Users
    participant X as Mail_Mgr

    C->>P: Finalize the agenda
    P->>B: GetAlertMailId(ACR, acting user, item)
    B->>S: code, acting user, item
    S->>T: the users of the item's alert whose row is not marked, active, not the system account, not the Admin role
    T-->>S: the e-mail addresses
    S-->>P: the addresses
    P->>X: SendWebEmail(to, subject, body, Bcc)
    X-->>C: the mail result
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | AgendaFinalization.aspx | Finalize the agenda | Items not yet approved are rejected |
| AgendaFinalization.aspx | spr_GetAlertMailId | Code ACR (rejected by the Controller on finalisation), the item | Through AlertMgr and AlertDB; one call for each rejected item. The finalisation never sends ACA |
| spr_GetAlertMailId | Alert_User_Map, Users | The alert of the item, the rows with HandledReason NULL | Since step 53; the Admin role was already left out in step 43 |
| AgendaFinalization.aspx | Mail_Mgr.SendWebEmail | Addresses in Bcc, subject, body | A failed mail leaves the finalisation as it is |

## The finalisation: checks, one call, the mails

One press of Finalize runs these parts in this order (since step SX7, database step 71).

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as AgendaFinalization.aspx.cs
    participant V as spr_GetMeetingByMeetingId
    participant R as spr_CheckAgendaApprovedByMeetingId
    participant F as spr_AgendaFinalizeByMeetingId
    participant T as Agenda, Alert tables, Audit_Trail_Master, Meeting, Action_Item, Minutes
    participant A as spr_GetAlertMailId
    participant X as Mail_Mgr

    C->>P: Finalize (the confirm accepted)
    P->>V: MeetingId
    V-->>P: the Meeting row (View_Meeting)
    alt no row, or AgendaStatus neither Open nor NULL
        P-->>C: "Nothing was rejected or changed: ..." and the meeting list read again
    else the meeting is Open (or its AgendaStatus is NULL)
        P->>R: MeetingId
        R-->>P: the pending items as they are now (for the mails)
        P->>F: MeetingId, acting user, ids of the pending list shown, ids of the approved items counted
        F->>T: lock the pending items, then the meeting, compare the lists, reject each pending item, delete Action_Item and Minutes, insert Minutes, AgendaStatus Close
        F-->>P: Result, Reason, ReasonDetail, the ids rejected
        alt Result 1
            loop each id rejected
                P->>A: ACR, acting user, item
                A-->>P: the addresses
                P->>X: SendWebEmail
                X-->>P: Success or Error
            end
            P-->>C: "Agenda Finalized ..." (with the items whose mail failed), the meeting list read again
        else refused (nothing written)
            P-->>C: the refusal text, the list and the confirm read again
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | AgendaFinalization.aspx | Finalize | The confirm text comes first (AF1 section); the onclick of the browser function `AgendaFinalizeValidation`, which was never defined, was removed in step UI3a |
| AgendaFinalization.aspx | spr_GetMeetingByMeetingId (MeetingMgr.GetMeetingByMeetingId) | MeetingId | Since step SX3 (A8): the Meeting row from View_Meeting; MeetingMgr.IsAgendaOpen accepts AgendaStatus Open (trimmed, ignoring case) or NULL, as spr_AgendaFinalizeByMeetingId does. No row, or not Open: since step SX7 the page shows its text (see "Refusal paths"), reads the meeting list again (Meeting No "- Select -", the pending list hidden) and stops |
| AgendaFinalization.aspx | spr_CheckAgendaApprovedByMeetingId | MeetingId | The pending items just before the call: the "before" rows of the comment row of the rejection mails. The page no longer compares lists itself (before SX7: `ListChanged`, step SX3); the procedure compares them under its locks |
| AgendaFinalization.aspx | spr_AgendaFinalizeByMeetingId (AgendaMgr.AgendaFinalizeByMeetingId) | MeetingId, the acting user (session), @ShownPendingIds (the ids of the pending list the page showed, view state), @ShownApprovedIds (the ids of the approved items the confirm counted, view state), @RejectedIds OUTPUT | One call. A list is digits and commas; an empty text means the page showed no item. When the view state holds no list the page does not call the procedure: it reads the list and the confirm again and shows the items-changed text |
| spr_AgendaFinalizeByMeetingId | Agenda, Alert_Master, Alert_User_Map, Audit_Trail_Master | Each pending item to ACR, as the Controller's reject of spr_UpdateAgendaByAgendaId writes it: Controller's comment "Agenda rejected by Controller on agenda finalized.", ControllerApprovedStatus Rejected with who and when, the alert to ACR, the creator's row renewed, the read states, two audit rows | Short Text and Proposed Resolution are not touched. The same transaction as the finalize |
| spr_AgendaFinalizeByMeetingId | Meeting, Action_Item, Minutes | See below | The same transaction |
| AgendaFinalization.aspx | spr_GetAlertMailId, Mail_Mgr.SendWebEmail | ACR, acting user, item. Subject "Agenda ([agenda no]) has been rejected by Controller on agenda finalized" | Only after Result 1, so after the commit, for each id of @RejectedIds. A mail that fails (an exception, or the result of SendWebEmail other than Success) is logged and its agenda number is named in the message; nothing is undone. A bad address is skipped by Mail_Mgr: see [System-Manual/07-Mail.md](../../System-Manual/07-Mail.md), "How Mail_Mgr connects and sends" (Addresses, step ML2c) |

A meeting without agenda items goes the same way: the lists are empty, nothing is rejected, the agenda is closed, so its attendance
can be entered. A deadlock (error 1205) rolls the transaction back; the page reads the list and the confirm again and shows "Nothing
was rejected and the agenda was not finalized. Press Finalize again."

Since step 71 there is no gap between the rejections and the finalize, and no state in which some items are rejected and the agenda is
still Open (before: the loop of single rejections, each its own transaction, then the finalize; the Known item of step SX3 is closed).

### The procedure spr_AgendaFinalizeByMeetingId

Parameters: @MeetingId, @ActingUserId (since step 65: refused unless an active Controller, Reason 8 or 38), and since step 71 the
optional @ShownPendingIds and @ShownApprovedIds (NULL = not passed, '' = none shown) and @RejectedIds OUTPUT. In its own words:

1. It reads the two lists into a table (no dynamic SQL): only digits and commas, no empty entry, at most nine digits each, no id twice.
2. It starts a transaction, or a savepoint when the caller already has one.
3. It locks the pending items of the meeting (Agenda rows at AC or AMA, update locks, no range lock), then reads the Meeting row under
   an update lock held to the end of the transaction: the lock order of the approval, the Agenda Entry update and delete and the Short
   Text save. A second Finalize of the same meeting waits and then finds the agenda closed. A NULL AgendaStatus counts as Open.
4. The acting user (fn_ActingUserRefusal, role controller): Reason 8 or 38. Meeting not found: Reason 4. AgendaStatus not Open:
   Reason 3, ReasonDetail the AgendaStatus found. Nothing is written for any of them.
5. It reads the pending items (View_Agenda at AC or AMA, the list of spr_CheckAgendaApprovedByMeetingId) and the approved items
   (ControllerApprovedStatus Approved) again. Reason 41, nothing written, when a list is not valid (ReasonDetail List), when no
   pending list was passed while items are pending (NoList), or when a list passed differs from the items now, compared as sets
   (Pending, Approved). A list that was not passed is not compared, so the old two-parameter call still finalises a meeting with
   nothing pending.
6. Otherwise it rejects every pending item, in the order of the ids (see the table above), and adds the id to @RejectedIds.
7. It deletes the Action_Item rows of the Minutes of the meeting's agenda items, deletes those Minutes rows, and inserts a new
   Minutes row for every item of the meeting whose ControllerApprovedStatus is Approved, with ActualResolution the item's ProposedResolution and CreatedOn and UpdatedOn now; the Minutes rows are written with a fixed
   user id, not the acting user. An item that is not Approved (rejected by the Manager or the Controller, or just rejected in step 6) has no Minutes row.
8. It sets Meeting.AgendaStatus to 'Close' and returns Result 1.
9. A database error rolls the transaction back (or to the savepoint), empties @RejectedIds and is raised again, so the page's catch sends the user to the error page (a deadlock: see above).

It returns one row: Result, Reason, ReasonDetail. The finalize itself writes no Audit_Trail_Master row; each rejection writes two
(ControllerApprovedStatus and ControllerComments, by the acting user).

Subject numbers do not come from this procedure. It copies the items that are Approved and does not read or write Agenda.SubjectNo. The
numbers are given when the Controller approves an item on the Dashboard (spr_GenerateSubjectNoByMeetingId) and when the Controller saves
a new item (spr_AddEditAgendaByController); see 05-Approval, "Subject numbers".

## The meeting list and the confirm of Agenda Finalize (step AF1)

Code only; no procedure changed and nothing is written. When the Controller chooses a committee, AgendaFinalization.aspx lists
only the meetings whose agenda is still Open. When a meeting is chosen, the page builds the text of the Finalize confirm
on the server, with counts.

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as AgendaFinalization.aspx.cs
    participant M as MeetingMgr.GetMeetingsToActOn
    participant S as spr_GetMeetingByCommitteeId
    participant A as AgendaMgr.CheckAgendaByMeetingId
    participant R as spr_CheckAgendaApprovedByMeetingId

    C->>P: Choose Committee Name
    P->>M: CommitteeId, AgendaFinalize
    M->>S: CommitteeId
    S-->>M: every meeting with AgendaStatus and MinutesStatus
    M-->>P: the meetings whose AgendaStatus is Open
    P-->>C: Meeting No list, or the message when it is empty
    C->>P: Choose Meeting No
    P->>A: MeetingId
    A-->>P: the agenda items with ControllerApprovedStatus
    P->>R: MeetingId (the pending list, already read for the page)
    R-->>P: the items not yet approved (AgendaStatusCode AC or AMA)
    P-->>C: Finalize with the confirm text and the counts
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | AgendaFinalization.aspx | Committee Name | The meeting list is read again |
| AgendaFinalization.aspx | MeetingMgr.GetMeetingsToActOn | CommitteeId, MeetingAction.AgendaFinalize | Filter in code on the rows of spr_GetMeetingByCommitteeId, same order |
| MeetingMgr.GetMeetingsToActOn | AgendaFinalization.aspx | The meetings whose AgendaStatus is Open or NULL | MeetingMgr.IsAgendaOpen: trimmed, ignoring case; since step SX3 (A8) a NULL AgendaStatus is listed, as the procedure finalizes it (before SX3 it was not listed). A blank value is not NULL and is not listed |
| AgendaFinalization.aspx | AgendaMgr.CheckAgendaByMeetingId | MeetingId | The meeting's agenda items, as btnFinalize_Click reads them |
| AgendaFinalization.aspx | Controller | Confirm text with [A] and [R] | [A] = items with ControllerApprovedStatus Approved (the items spr_AgendaFinalizeByMeetingId copies to the minutes); [R] = rows of the pending list from spr_CheckAgendaApprovedByMeetingId (the items the finalize rejects, a mail each). Since step SX7 the ids of both are kept in the view state and passed to the procedure |

The confirm is `return confirm('...')` on the button, the text passed through HttpUtility.JavaScriptStringEncode. Five cases: all
approved ([R] = 0); some to be rejected; none approved with items to reject; none approved and nothing to reject; no items. With
Committee Name or Meeting No at "- Select -" the markup's text "Do you want to Finalize this Meeting Agenda?" is used. The counts
are read when the meeting is chosen; since step SX7 the procedure compares the ids behind them with the items it reads under its
locks and, when they differ, rejects and finalizes nothing (Reason 41; step SX3 made that comparison in the page).

After a successful Finalize (also the no-items branch and a finalize with rejection mails) the page reads the meeting list again
(the meeting is no longer Open and drops out), Meeting No is "- Select -", the pending list is hidden and the success message
stays. Since step SX7 the same happens after the refusal "already finalized" or "meeting no longer exists" (the page's own check, or
Reason 3 or 4 of the procedure), so a finalised meeting is not left chosen with an old pending list. After any other refusal the meeting
stays chosen and the pending list and the confirm are read again. A committee with no Open meeting shows "- Select -" only
and the message "This committee has no meeting with its agenda still to finalize." (not shown after a success).

The other pages that read spr_GetMeetingByCommitteeId keep every meeting.


| Rule | C# | Procedure |
|---|---|---|
| Only an Open (or NULL) agenda is listed | MeetingMgr.GetMeetingsToActOn, MeetingMgr.IsAgendaOpen | none (the page's check, PageValidation with spr_GetMeetingByMeetingId, and spr_AgendaFinalizeByMeetingId still decide) |
| Confirm text and counts | AgendaFinalization.SetFinalizeConfirm | none (counts from AgendaMgr.CheckAgendaByMeetingId and the pending list of spr_CheckAgendaApprovedByMeetingId) |
| Drop-out after a success, and after an "already finalized" or "meeting no longer exists" refusal (step SX7) | AgendaFinalization.ReloadAfterFinalize, ShowAlreadyFinalized | none |

Tables read: View_Meeting (through spr_GetMeetingByCommitteeId), the Agenda rows (through AgendaMgr.CheckAgendaByMeetingId and
spr_CheckAgendaApprovedByMeetingId). Tables written: none.

Drawn from: BMMS/Master/AgendaFinalization.aspx.cs (LoadMeetings, SetFinalizeConfirm, ReloadAfterFinalize), BMMSBAL/MeetingMgr.cs
(MeetingAction, GetMeetingsToActOn), Database/README.md (section Step AF1).

## Refusal paths

The page checks first, then the procedure decides. Messages are shown in the page's message box (warning unless noted). Since step 71 a
refusal of the procedure writes nothing: no item is rejected and no mail is sent.

| Where | Reason | Meaning | What the page shows |
|---|---|---|---|
| PageValidation | (none) | Committee Name at "- Select -" | "Nothing was finalized. Choose a Committee Name." |
| PageValidation | (none) | Meeting No at "- Select -" | "Nothing was finalized. Choose a Meeting No." |
| PageValidation (spr_GetMeetingByMeetingId, MeetingMgr.IsAgendaOpen) | (none) | The meeting's AgendaStatus is neither Open nor NULL (its agenda is finalised, for example in another tab) | "Nothing was rejected or changed: this agenda was already finalized." The meeting list is read again (Meeting No "- Select -", the pending list hidden) |
| PageValidation (spr_GetMeetingByMeetingId) | (none) | The meeting is gone (no row) | "Nothing was rejected or changed: this meeting no longer exists." The meeting list is read again |
| btnFinalize_Click | (none) | The view state holds no pending list or no approved ids | The items-changed text of Reason 41 below; the list and the confirm are read again; the procedure is not called |
| spr_AgendaFinalizeByMeetingId | 41 | The pending or the approved items differ from the lists the page showed, a list is not valid, or no pending list was passed while items are pending | "The items waiting for a decision changed since you chose the meeting. Nothing was rejected and the agenda was not finalized. Check the list, then press Finalize again." The list and the confirm are read again |
| spr_AgendaFinalizeByMeetingId | 3 | The meeting's agenda is not Open (another tab finalised it between the page's check and the procedure's lock) | "Nothing was rejected or changed: this agenda was already finalized." and the meeting list read again, as the page's own check |
| spr_AgendaFinalizeByMeetingId | 4 | The meeting is not found | "Nothing was rejected or changed: this meeting no longer exists." and the meeting list read again |
| spr_AgendaFinalizeByMeetingId | 8 | The acting user is missing or not active | "Nothing was rejected and the agenda was not finalized. Your session is no longer valid. Please log in again." |
| spr_AgendaFinalizeByMeetingId | 38 | The acting user is not a Controller | "Nothing was rejected and the agenda was not finalized. Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." |
| The page (SqlException 1205) | (none) | The call was chosen as the deadlock victim; the transaction was rolled back | "Nothing was rejected and the agenda was not finalized. Press Finalize again." The list and the confirm are read again |
| After the commit (the mail) | (none) | The mail of a rejected item failed: an exception in the page's GenerateMail, or a SendWebEmail result other than Success | The agenda stays finalized and the item rejected. A warning: the success text, then " The agenda and the rejections are saved. The rejection mail could not be sent for: [agenda numbers]. Tell the people concerned, or ask your BMMS Admin to check SMTP Configuration." Each agenda number is kept on one line |
| The page | (none) | A database error (also the error raised again by the procedure) | The error page (Utilities.GoToErrPage). An error in the finalize rolled its transaction back, so nothing was rejected or finalized; an error in a read after the commit leaves the agenda finalized |

The messages when the finalize succeeds (green): "Agenda Finalized"; for a meeting without items "Agenda Finalized (no agenda items).";
when items were rejected "Agenda Finalized. 1 item not yet approved was rejected." or "Agenda Finalized. [n] items not yet approved were
rejected." Every other refusal of the procedure would be shown as "Nothing was rejected and the agenda was not finalized. " followed by
the refusal text. Before step SX7 the rejections and their mails were made before the finalize, in separate transactions, and a refused
finalize could leave saved rejections ("[n] items were rejected and the rejections are saved. The agenda was not finalized.", step SX3);
that state and its texts no longer exist.

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Recipients of ACA and ACR: the users of the item's alert, rows not marked, never the Admin role, active, not the system account | `GenerateMail` of the page | spr_GetAlertMailId |
| A handled Manager gets no later mail of the item | none | spr_GetAlertMailId, spr_GetAgendaUpdateMailId |
| The order: checks, one call that rejects and finalises, then the ACR mails | `btnFinalize_Click` | spr_AgendaFinalizeByMeetingId (one transaction) |
| Which items are rejected: those at AC or AMA under the procedure's locks, and only when they are the items the page showed (step 71; step SX3 compared in the page) | `LoadAgenda`, `SetFinalizeConfirm` (the ids in the view state), `btnFinalize_Click` | spr_AgendaFinalizeByMeetingId (Reason 41), spr_CheckAgendaApprovedByMeetingId (the list shown) |
| All or nothing: a refusal writes nothing | `btnFinalize_Click` (the mails only after Result 1) | spr_AgendaFinalizeByMeetingId |
| A meeting that is Open (or NULL) is required; the first Finalize wins | `PageValidation`, MeetingMgr.IsAgendaOpen, `ShowAlreadyFinalized` | spr_GetMeetingByMeetingId (the page's check, since step SX3), spr_AgendaFinalizeByMeetingId (Reasons 4 and 3, the lock on the Meeting row) |
| The Minutes of the approved items; Action_Item rows of the old Minutes deleted | none | spr_AgendaFinalizeByMeetingId |
| The acting user: an active Controller (since step 65); the Minutes rows are written with a fixed user id, not the acting user | AgendaMgr.AgendaFinalizeByMeetingId (the session user) | spr_AgendaFinalizeByMeetingId, fn_ActingUserRefusal (Reasons 8 and 38) |
| Subject numbers | none | spr_GenerateSubjectNoByMeetingId, spr_AddEditAgendaByController (05-Approval) |
| The finalize writes no Audit_Trail_Master row of its own; each rejection writes two | none | spr_AgendaFinalizeByMeetingId |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_GetMeetingByMeetingId (since step SX3; before it spr_CheckAgendaFinalizeByMeetingId, Meeting) | View_Meeting | none |
| spr_CheckAgendaByMeetingId | Agenda | none |
| spr_CheckAgendaApprovedByMeetingId | View_Agenda | none |
| spr_AgendaFinalizeByMeetingId (since step 71 also the rejections) | Users, Roles (fn_ActingUserRefusal and the creator's check), Meeting, Agenda, View_Agenda, Minutes, Alert_Master, Alert_User_Map | Agenda, Alert_Master (type), Alert_User_Map, Audit_Trail_Master, Action_Item (delete), Minutes (delete, insert), Meeting (AgendaStatus) |
| spr_GetAlertMailId | Users, Roles, Agenda, Alert_Master, Alert_User_Map (HandledReason), and fn_DepartmentManagers (the AMA and AMR branches) | none |

## Drawn from

BMMS/Master/AgendaFinalization.aspx.cs (btnFinalize_Click, PageValidation, ShowAlreadyFinalized, GenerateMail, LoadAgenda, SetFinalizeConfirm), BMMSBAL/AgendaMgr.cs and
BMMSDAL/AgendaDB.cs, BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage), Database/BMMS-Fix-ProcedureFixes-Step71.sql
(spr_AgendaFinalizeByMeetingId, spr_GetAlertMailId), the catalog of BMMS_Test at step 57 (spr_CheckAgendaApprovedByMeetingId, spr_CheckAgendaByMeetingId),
Database/BMMS-Fix-DepartmentApprovers-Step53.sql, Database/README.md (sections Step UD1b and Step SX7), System-Manual/08-Security.md,
System-Manual/07-Mail.md.
