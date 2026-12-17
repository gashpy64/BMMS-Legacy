# Program to Program: Meeting Create, Update and Notice

- Title: Program to Program: Meeting Create, Update and Notice
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX7 (database step 71 and code: the Chairman and the attendance can be saved until the minutes are confirmed (Reason 43; before: until they were finalized), the invitees stay locked from Minutes Finalisation (Reason 1, new text); the sitting fee rule of spr_UpdateAttendance: the locks paragraph, "Members and Chairman", the Attendance section, the diagram label, the rule and limit rows); SX6 (documents only: the notice mail keeps the SMTP Configuration Bcc); SX4 (the notice: the meeting read again at the click, the read-only boxes, the mail failure texts and which failures reach them); SX2 (code only: the delete confirmations naming the row, the form kept open on a refused save); SX1 (code only: the Place and Venue length limits and their messages, the delete success text of Meeting and Meeting Member, the Meeting Color Code no longer checked); AT1 (code only: Attendance shows the meeting date, read with spr_GetMeetingByMeetingId; the Attendance paragraph); MD1 (database step 68 and code: the greyed Delete on Meeting Master ("Delete") and on Meeting Member ("Members and Chairman")); RA2 (database step 67 and code: Meeting, Meeting Member and Attendance for the Controller only (the scope, the actor of every flow, the rule table); the meeting mail list Controller only; the limit "No acting-user check" brought up to date); UI3c (the Delete confirmation "Delete this meeting? This cannot be undone." in the diagram); WF2f (Tables read and written: the Reads of spr_DeleteMeetingByMeetingId); WF2e2 (the whole meeting flow: create, update, delete, the date rules, the locks, members and Chairman, the notice by mail and print, the refusal paths of the save, Attendance as far as the Meeting pages touch it); IU1 (step 55: the Created and Updated mail goes to the same users as the alert rows; one shared rule; no recipients, no mail); UD1b (step 53: no alert row for the Admin role on a meeting save); user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX7, based on 264c608 (the parts named under Applies to); SX6, based on 25bfb66 (one table cell); SX4, based on db44202 (the section "The notice by mail and print"); SX2, based on 06dc583 (the parts named under Applies to); SX1, based on 7f10511 (the parts named under Applies to); AT1, based on cbeae5a (one sentence); MD1, based on a8d8ab4 (the parts named under Applies to); RA2, based on 24dfa31 (the parts named under Applies to); UI3c, based on 26471a2 (the Delete confirmation); WF2f, based on 3cd5e12 (one table row); WF2e2, based on 8a1f3b7
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_UpdateAttendance and spr_UpdateMeetingChairman read in full), git diff against 264c608 of BMMS/Master/Attendance.aspx.cs and BMMSBAL/MeetingMgr.cs (IsMinutesConfirmed, the Reason 1 and Reason 43 texts), Database/README.md section Step SX7 and the owner's tests of 2026-12-12 on BMMS_Test; for SX6: BMMS/Report/Notice.aspx.cs (SendWebEmail without a Bcc of its own), BMMSBAL/Mail_Mgr.cs (step ML2a); for SX4: the step's diff (git diff of db44202 against the working tree: BMMS/Report/Notice.aspx(.cs)), BMMSBAL/Mail_Mgr.cs (SendWebEmail, AddRecipients), BMMS/XML/PageAccess.xml, Database/README.md section Step SX4 and the owner's tests of 2026-12-12 (test 8); for SX2: git diff against 06dc583 of BMMS/Master/Meeting.aspx(.cs), MeetingMember.aspx(.cs) and BMMSBAL/Common.cs (GridDelete); owner tests of 2026-12-12 (M11, M13 passed); for SX1: git diff against 7f10511 of BMMS/Master/Meeting.aspx.cs, MeetingMember.aspx.cs and BMMS/JScript/Validation.js; the Meeting columns read on BMMS_Test (Place varchar(50), Venue varchar(255)); owner tests of 2026-12-11; for AT1: git diff against cbeae5a of BMMS/Master/Attendance.aspx and .aspx.cs, BMMSBAL/MeetingMgr.cs and BMMSDAL/MeetingDB.cs (GetMeetingByMeetingId, unchanged), spr_GetMeetingByMeetingId read on BMMS_Test (SELECT * FROM View_Meeting); for MD1: git diff against a8d8ab4 of BMMS/Master/Meeting.aspx.cs and MeetingMember.aspx.cs, BMMSBAL/Common.cs (GridDelete), Database/BMMS-Fix-MastersInUse-Step68.sql; for RA2: git diff against 24dfa31 of BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, BMMS/Master/Meeting.aspx.cs, MeetingMember.aspx.cs and Attendance.aspx.cs (the RequireRole lines); Database/BMMS-Fix-ControllerMasters-Step67.sql (the role lines); Database/README.md (sections Step SP3b2 and Step RA2); for UI3c: the step's diff (git diff of 26471a2 against the working tree) and Database/README.md section Step UI3c; for WF2f: the module text of spr_DeleteMeetingByMeetingId and spr_GetCommitteeMemberByMeetingId in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12 (the notice recipients in this file, lines 367 and 477, agree with the procedure); for WF2e2: BMMS/Master/Meeting.aspx(.cs) (read in full), BMMS/Master/MeetingMember.aspx.cs, BMMS/Master/Attendance.aspx.cs, BMMS/Report/Notice.aspx.cs, BMMS/Report/SendMail.aspx.cs (read in full), BMMS/JScript/Validation.js (MeetingValidation, MeetingMemberValidation, MeetingMemberEditValidation), BMMS/XML/PageAccess.xml, BMMS/XML/AppSettings.xml (delete_reference), BMMSBAL/MeetingMgr.cs (MeetingChangeReason, MeetingChangeResult, IsMeetingOpenForChange, HasAttendance, IsMinutesFinalized, GetMeetingWorkflowState), BMMSBAL/AttendanceMgr.cs, BMMSBAL/Common.cs (GetCommitteeMemberMailId), BMMSDAL/MeetingDB.cs, MeetingMemberDB.cs, AttendanceDB.cs, MemberDB.cs, CommitteeMemberDB.cs; catalog of BMMS_Test at step 57 (spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_GetNextMeetingNo, spr_GetLastMeetingByCommitteeId, spr_GetMeetingByMeetingId, spr_GetMeetingByCommitteeId, spr_GetMeetingEditLockByMeetingId, spr_GetMeetingWorkflowState, fn_WorkflowState, spr_CheckMeetingHeldByMeetingId, spr_GetMeetingStatusByMeetingId, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_GetMeetingChairman, spr_UpdateAttendance, spr_GetAttendanceByMeetingId, spr_GetCommitteeMemberByMeetingId, spr_GetCommitteeMemberByCommitteeId, spr_GetCompanySecretary, spr_GetMeetingCommitteeMailId, fn_FunctionalUsers, columns.txt, indexes.txt), Database/BMMS-Fix-WorkflowOrder-Step23.sql (WorkflowOrderFrom), Database/README.md (sections Step 16, Step 23, Step 24 table, Step 28, Step M1, Step D1), System-Manual/07-Mail.md (send and address rules), System-Manual/08-Security.md ("Procedures that rely on page access only"); for IU1: the step's diff (BMMS/Master/Meeting.aspx.cs, BMMSBAL/AlertMgr.cs, BMMSDAL/AlertDB.cs), Database/BMMS-Fix-InactiveUsers-Step55.sql, BMMS-Test-InactiveUsers-Step55.sql, Database/README.md (section Step IU1); for UD1b: Database/BMMS-Fix-DepartmentApprovers-Step53.sql (the alert insert of spr_AddEditMeeting, MC branch, and the comment), Database/README.md (section Step UD1b)
- To confirm: (1) editing a meeting date on or after its day: owner decision open (WF2e2; see "Date rules")

## Scope

This file covers the Meeting pages and what they call: Meeting Master (Master/Meeting.aspx: create, update, delete), Meeting Member
(Master/MeetingMember.aspx: the invitees of a meeting), Attendance (Master/Attendance.aspx: the Chairman and the attendance, only as far as
the Meeting pages touch it), and the notice (Report/Notice.aspx and Report/SendMail.aspx). It also covers who gets the alert and who gets
the mail when a meeting is created (MC, Created mail) or updated (MU, Updated mail). Since step IU1 (database step 55) both follow one
rule, fn_FunctionalUsers: every active user other than the person who saved, the protected system account and the users of the Admin role
(since step UD1b the Admin role gets no alert row). The existing Admin rows stay in the table and are not listed.

The three Meeting pages (Meeting, Meeting Member, Attendance) are open to the role controller only in PageAccess.xml since step RA2
(admin and controller before); Notice and Send Mail are open to the Controller only. Each of the three pages checks the role again in
Page_Load and in its save, delete and update handlers (RequireRole controller). The send and address rules of the mails are in System-Manual/07-Mail.md and are not repeated
here. Attendance is described only as it is today.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/Meeting.aspx(.cs) | Page | Lists the meetings of a committee, opens Add and Edit, checks the dates, saves, deletes, then builds and sends the Created or Updated mail |
| MeetingMgr, MeetingDB | BAL, DAL | Call spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_GetNextMeetingNo and the read procedures; turn the answer into MeetingChangeResult (Result, Reason, ReasonDetail) and its message |
| AlertMgr, AlertDB | BAL, DAL | Call spr_GetMeetingCommitteeMailId |
| Mail_Mgr | Mail | Sends the mail (the ML2c address checks) |
| spr_AddEditMeeting | Procedure | Saves the meeting; on Save writes the alert MC and its rows, on Update the alert MU; the rows come from fn_FunctionalUsers |
| spr_DeleteMeetingByMeetingId | Procedure | Deletes a meeting that has no members, agenda items or attendance, with its MC and MU alerts |
| spr_GetNextMeetingNo | Procedure | Gives the next Meeting No of a committee when Add is pressed |
| spr_GetLastMeetingByCommitteeId | Procedure | Gives the latest other meeting of the committee by date, for the page's previous-meeting rule |
| spr_GetMeetingEditLockByMeetingId, spr_GetMeetingStatusByMeetingId, spr_GetMeetingWorkflowState (fn_WorkflowState), spr_CheckMeetingHeldByMeetingId | Procedures | The state the pages read for the locks (see "The locks") |
| fn_FunctionalUsers | Function | The one list of users for the alert rows and the mail (UserId, EmailId) |
| spr_GetMeetingCommitteeMailId | Procedure | Returns the addresses for the Bcc of the mail |
| Master/MeetingMember.aspx.cs; MeetingMemberMgr, MeetingMemberDB | Page, BAL, DAL | Tags and untags the invitees of a meeting: spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId |
| Master/Attendance.aspx.cs; AttendanceMgr, AttendanceDB | Page, BAL, DAL | Sets the Chairman (spr_UpdateMeetingChairman) and the attendance (spr_UpdateAttendance); reads spr_GetAttendanceByMeetingId |
| Report/Notice.aspx.cs | Page | Sends the notice by mail to each committee member with an address, or prints it as PDF |
| Report/SendMail.aspx.cs | Page | A free mail; the To box is filled with the committee members' addresses of the chosen meeting |
| spr_GetCommitteeMemberByMeetingId, spr_GetCompanySecretary | Procedures | The recipients and the signer of the notice |

## Overview

```mermaid
flowchart TB
    aCtl(["Controller"])
    pMeeting("Meeting.aspx")
    pMember("MeetingMember.aspx")
    pAtt("Attendance.aspx")
    bMgr["MeetingMgr, MeetingMemberMgr, AttendanceMgr"]
    sSave{{"spr_AddEditMeeting"}}
    sDel{{"spr_DeleteMeetingByMeetingId"}}
    sMember{{"spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId"}}
    sChair{{"spr_UpdateMeetingChairman"}}
    sAtt{{"spr_UpdateAttendance"}}
    sBcc{{"spr_GetMeetingCommitteeMailId"}}
    tMeeting[("Meeting")]
    tAlert[("Alert_Master, Alert_User_Map")]
    tMM[("Meeting_Member")]
    tAtt[("Attendance")]
    fMail[/"Meeting Created or Updated mail"/]

    aCtl -->|"meeting fields"| pMeeting
    aCtl -->|"invitee, type, status"| pMember
    aCtl -->|"Chairman, present or absent"| pAtt
    pMeeting -->|"parameters"| bMgr
    pMember -->|"parameters"| bMgr
    pAtt -->|"parameters"| bMgr
    bMgr -->|"meeting fields, acting user"| sSave
    bMgr -->|"MeetingId"| sDel
    bMgr -->|"meeting, member, type, status"| sMember
    bMgr -->|"MeetingId, CommitteeId, ChairmanNameId"| sChair
    bMgr -->|"member, present or absent"| sAtt
    sSave -->|"meeting row"| tMeeting
    sSave -->|"alert MC or MU, one row per user"| tAlert
    sDel -->|"meeting row removed"| tMeeting
    sDel -->|"its MC and MU alerts removed"| tAlert
    sMember -->|"invitee row"| tMM
    sChair -->|"ChairmanNameId"| tMeeting
    sAtt -->|"attendance row"| tAtt
    pMeeting -->|"acting user, after Result 1"| sBcc
    sBcc -->|"Bcc addresses"| pMeeting
    pMeeting -->|"To, Bcc, subject, body"| fMail
    sSave -.->|"Reason 4, 6, 10, 16"| pMeeting
    sDel -.->|"Reason 4, 20, 21"| pMeeting
    sMember -.->|"Reason 1, 2, 4, 13"| pMember
    sChair -.->|"Reason 4, 9, 17, 43"| pAtt
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Meeting, Meeting Member, Attendance | The fields of each page | PageAccess.xml: controller for the three pages (since step RA2) |
| The pages | MeetingMgr, MeetingMemberMgr, AttendanceMgr | Parameters | Through the DAL classes MeetingDB, MeetingMemberDB, AttendanceDB |
| MeetingMgr | spr_AddEditMeeting | Meeting fields, the acting user as CreatedBy and UpdatedBy | One call, one result row (Result, Reason, ReasonDetail) |
| MeetingMgr | spr_DeleteMeetingByMeetingId | MeetingId | Same result row |
| MeetingMemberMgr | spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId | The invitee row | Same result row |
| MeetingMgr | spr_UpdateMeetingChairman | MeetingId, CommitteeId, ChairmanNameId | Called by Attendance, before the attendance rows |
| AttendanceMgr | spr_UpdateAttendance | Committee, meeting, committee member or meeting member, member, present or absent, acting user | One call for each member row; answers Result, Reason, ReasonDetail (Reason 8 or 38 for the acting user, 43 once the minutes are confirmed, 0 for every other refusal) |
| spr_AddEditMeeting | Meeting | The meeting row | Insert on Save, update on Update |
| spr_AddEditMeeting | Alert_Master, Alert_User_Map | The alert MC or MU and one unread row per user of fn_FunctionalUsers except the person who saved | The mail is in "Main flow" |
| spr_DeleteMeetingByMeetingId | Alert_User_Map, Alert_Master, Meeting | Rows removed | One transaction |
| The procedures | The pages | Refusal, with Reason | Texts in "Refusal paths of the save" and the sections after it |
| Meeting | spr_GetMeetingCommitteeMailId | The acting user | After Result 1 of a save only |
| Meeting | Mail_Mgr | To, Bcc, subject, body | Failure never undoes the save |

Drawn from: BMMS/Master/Meeting.aspx.cs, MeetingMember.aspx.cs, Attendance.aspx.cs, BMMSBAL/MeetingMgr.cs, BMMSDAL/MeetingDB.cs,
MeetingMemberDB.cs, AttendanceDB.cs, the catalog procedures named in the header.

## Create and update: the save

The Controller picks a committee in the list "Committee" of the Meeting page (active committees only: CommitteeMgr.GetCommitteeList(1)).
The grid shows the meetings of that committee, ordered by Meeting No (spr_GetMeetingByCommitteeId).

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as Meeting.aspx.cs
    participant B as MeetingMgr, MeetingDB
    participant S as spr_AddEditMeeting
    participant T as Meeting, Alert_Master, Alert_User_Map

    C->>P: Add (committee chosen)
    P->>B: members of the committee, next Meeting No
    alt no committee chosen
        P-->>C: "Choose a Committee Name, then press Add."
    else the committee has no committee member
        P-->>C: "Member not tagged for this committee."
    else form opens
        P-->>C: Meeting No filled in, empty form
    end
    C->>P: Save or Update (browser check passed)
    P->>B: the previous meeting of the committee, on Update the saved meeting
    alt date not after the previous meeting
        P-->>C: "The meeting date should be greater than the previous meeting date for the same committee"
    else a date rule breaks
        P-->>C: one of the three Meeting Date messages
    else Update on a meeting dated before today
        P-->>C: "The meeting date has passed, so this meeting can no longer be edited or deleted."
    else Update, date changed, attendance recorded
        P-->>C: "Attendance is recorded for this meeting, so its date and committee cannot be changed. Venue, time and the other details can still be changed."
    else the page lets the save through
        P->>S: Code Save or Update, fields, acting user
        S->>T: locks and date rules, then the meeting row, the alert and its rows
        S-->>P: Result, Reason, ReasonDetail
        P-->>C: "Meeting [Meeting No] was saved." (or "... was updated.") after the mail step, or the refusal message (red)
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Meeting.aspx | Committee, Add | btnAdd_Click reads the committee members with CommitteeMemberMgr.GetCommitteeMemberByCommitteeId(committee, 0) |
| Meeting.aspx | spr_GetNextMeetingNo | CommitteeId | The Meeting No is read when Add is pressed and shown read-only |
| Controller | Meeting.aspx | Place, Venue, Meeting Date, Meeting Time, Agenda Submission Date | The two dates are chosen on a calendar (the boxes do not take typing); the committee box is disabled on an edit |
| Meeting.aspx | spr_GetLastMeetingByCommitteeId, spr_GetMeetingByMeetingId | CommitteeId and MeetingId | For the previous-meeting rule and, on Update, the saved dates |
| Meeting.aspx | spr_GetMeetingEditLockByMeetingId | MeetingId | On Edit and again on Update, to find out whether attendance is recorded |
| Meeting.aspx | spr_AddEditMeeting | The meeting fields, CreatedBy and UpdatedBy = the session user | Through MeetingMgr.AddEditMeeting and MeetingDB |
| spr_AddEditMeeting | Meeting.aspx | Result, Reason, ReasonDetail | Result 1 means saved; the page then runs the mail flow below |

Meeting No. spr_GetNextMeetingNo takes the highest Meeting No of the committee (the first five characters), adds one and pads it to five
digits; a committee with no meeting starts at its Meeting Start No (Committee.MeetingStartNo). The number is read when Add is pressed, not
when the meeting is saved, and Meeting has only its primary key (indexes.txt): no procedure checks a second meeting with the same number.
spr_AddEditMeeting does not write the Meeting No on an Update; the committee of a saved meeting cannot be changed from the page.

Fields. Place (at most 50 characters in the table), Venue (at most 255 in the table, 250 in the procedure), Meeting Date, Meeting Time and
Agenda Submission Date. The browser check before the post (MeetingValidation in Validation.js) names the first of Place, Venue, Meeting
Date, Meeting Time, Agenda Submission Date that is empty, with "[field] is required field", for example "Place is required field". Since
step SX1 the browser box of Place takes at most 50 characters and that of Venue at most 250 (Meeting.aspx.cs InitCtrlAttributes, the
constants PlaceMaxLength and VenueMaxLength), and PageValidation checks both lengths first, on the trimmed text (LengthAllowed). A line
break of Venue reaches the server as two characters (carriage return and line feed), so the server can count more than the browser did.
Before SX1 the boxes had no limit. Since SX1 MeetingValidation no longer checks the hidden Meeting Color Code box (it is not saved).

## Date rules

The rules of database step 24 (Database/README.md, section Step 24, table) with the step M1 rule for Edit and Delete. Today is the web server
date on the page and the database server date in the procedure; dates are compared as dates, the time of day is ignored.

| | Meeting Date | Agenda Submission Date |
|---|---|---|
| Create | required; not before today | required; not before today; on or before the Meeting Date (equal allowed) |
| Update | required; not before today only if it is changed | required; not before today only if it is changed; always on or before the Meeting Date |

Where each check lives:

| Rule | C# (Meeting.aspx.cs) | Procedure |
|---|---|---|
| Both dates required | Browser check; the page converts both date texts before any other check (see "Limits seen in the code") | spr_AddEditMeeting: Reason 16, detail Missing |
| Meeting Date not before today (Update: only when changed) | PageValidation | spr_AddEditMeeting: Reason 16, detail MeetingBeforeToday |
| Agenda Submission Date not before today (Update: only when changed) | PageValidation | Reason 16, detail SubmissionBeforeToday |
| Submission Date on or before the Meeting Date | PageValidation | Reason 16, detail SubmissionAfterMeeting |
| The date after the date of the previous meeting | PageValidation: refused when the Meeting Date is on or before the date of the latest other meeting of the committee (spr_GetLastMeetingByCommitteeId) | none |
| Edit, Update and Delete open until the end of the meeting date, closed from the next day; no date stays open | grvMeeting_RowCommand and btnSave_Click (MeetingMgr.IsMeetingOpenForChange, step M1) | Delete only: Reason 20 (step D1); for Update see "Limits seen in the code" |
| Date and committee locked once attendance is recorded | Edit greys the date box and shows the lock message; Update refuses a changed date | spr_AddEditMeeting: Reason 6 (changed date or committee) |

On an Update the procedure checks in this order: the meeting exists (Reason 4), attendance locks the changed date or committee (6), agenda
items lock a changed committee (10), then the date rules (16). The page shows the Reason 16 texts itself first, so the procedure's check is
a second layer.

What the code does today on and after the meeting day. A meeting is open to Edit and Delete for the whole of its meeting date and closed
from the next day (page, web server date). While it is open, an Update may keep the Meeting Date or move it to a later date; a changed Meeting
Date or Agenda Submission Date may not be before today; once attendance is recorded for the meeting, the Meeting Date can no longer change
(Reason 6). Attendance can be recorded only for a meeting dated today or earlier, so on the meeting day an Update that moves the date is
allowed until the first attendance row is saved. What the procedure does not test on an Update is stated in "Limits seen in the code".

Rule under owner review.

## Main flow

This part is the mail after a successful save (since step IU1).

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as Meeting.aspx.cs
    participant S as spr_AddEditMeeting
    participant F as fn_FunctionalUsers
    participant T as Meeting, Alert_Master, Alert_User_Map
    participant M as spr_GetMeetingCommitteeMailId
    participant X as Mail_Mgr

    C->>P: Save the meeting
    P->>S: meeting fields, acting user
    S->>T: the meeting row
    S->>F: the users for the alert
    S->>T: the alert (MC on Save, MU on Update)
    S->>T: one unread row for each user of the list, except the person who saved
    S-->>P: Result, Reason, ReasonDetail
    P->>M: acting user
    M->>F: the users for the mail
    M-->>P: the addresses of those users, except the person who saved (Reason 0)
    alt no address in the list
        P-->>C: green "The meeting was saved. No mail was sent because there were no recipients."
    else addresses found
        P->>X: To the person who saved, Bcc the list
        X-->>P: Success or an error
        P-->>C: "Meeting [Meeting No] was saved." (or "... was updated."), or the warning "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Meeting.aspx | The meeting fields | Meeting is open to the Controller only (since step RA2) |
| Meeting.aspx | spr_AddEditMeeting | Meeting fields, acting user | Through MeetingMgr and MeetingDB |
| spr_AddEditMeeting | Alert_Master, Alert_User_Map | The alert MC or MU and one unread row per recipient | Since step 53 the Admin role is not a recipient; since step 55 the users come from fn_FunctionalUsers |
| Meeting.aspx | spr_GetMeetingCommitteeMailId | The acting user | After a successful save, through AlertMgr and AlertDB |
| spr_GetMeetingCommitteeMailId | Meeting.aspx | The Bcc addresses, and the Reason | Reason 8: the acting user is missing, 0 or inactive; Reason 4: a role other than Controller (since step 67; Admin and Controller before); then no rows |
| Meeting.aspx | Mail_Mgr | To: the address of the person who saved; Bcc: the list | The To is unchanged by step 55; the ML2c address checks are unchanged |

A user without an address keeps the alert row and gets no mail. The mail is read again after the save; it is not taken from
the alert rows of the event. The mail has the subject "Meeting ([Meeting No]) has been Created" or "Meeting ([Meeting No]) has been Updated" and
a table with Meeting No, Committee Name, Place, Venue, Meeting Date, Meeting Time (followed by "Hrs.") and Agenda Submission Date, each value
encoded for HTML. The send, address and failure rules are in System-Manual/07-Mail.md ("When mail is sent", "Recipients and addresses",
"Mail failure after a save").

## Delete

Since step MD1 (database step 68) Meeting Master lists the meetings with spr_GetMeetingListForMaster (the rows of
spr_GetMeetingByCommitteeId with MeetingMemberUseCount, AgendaUseCount, AttendanceUseCount, IsPastMeeting and CanDelete at
the end; the rules of spr_DeleteMeetingByMeetingId, the meeting date compared with dbo.fn_BusinessToday()). Delete is greyed
on a row with CanDelete 0, with the tooltip "Past meeting: it cannot be deleted" first, otherwise the counts above 0, for
example "In use on 4 meeting member rows and 2 agenda item rows: it cannot be deleted". The flow below is the delete of an
enabled row; its refusals now come only for a meeting that changed after the list was shown.

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as Meeting.aspx.cs
    participant S as spr_DeleteMeetingByMeetingId
    participant T as Meeting, Alert_Master, Alert_User_Map

    C->>P: Delete (browser asks "Delete meeting [no] of [committee]? This cannot be undone.", since step SX2)
    P->>P: meeting still there? date still open?
    alt meeting not found
        P-->>C: "The meeting or member no longer exists. Reload the page."
    else date passed
        P-->>C: "The meeting date has passed, so this meeting can no longer be edited or deleted."
    else
        P->>S: MeetingId
        S->>T: lock the meeting row, check date, members, agenda items, attendance
        alt Reason 4, 20 or 21
            S-->>P: Result 0, Reason, ReasonDetail
            P-->>C: the refusal message
        else allowed
            S->>T: remove the meeting's alert rows, its alerts, the meeting
            S-->>P: Result 1
            P-->>C: green "Meeting [Meeting No] was deleted."
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Meeting.aspx | spr_GetMeetingByMeetingId | MeetingId | The page reads the saved meeting before it decides |
| Meeting.aspx | spr_DeleteMeetingByMeetingId | MeetingId | Through MeetingMgr.DeleteMeetingByMeetingId |
| spr_DeleteMeetingByMeetingId | Alert_User_Map, Alert_Master | Rows of the alerts of SourceType Meeting with this MeetingId (MC and MU) removed first | Step D1; the alerts of other meetings and of agenda items are not touched |
| spr_DeleteMeetingByMeetingId | Meeting | The meeting row removed | One transaction; an error rolls everything back and is raised again, and the page shows "Nothing was deleted. The meeting could not be deleted because of an error. Try again. If it happens again, tell your Admin." |
| spr_DeleteMeetingByMeetingId | Meeting.aspx | Result, Reason, ReasonDetail | Reason 4 meeting missing, 20 date before today (database server date), 21 members, agenda items or attendance exist |

After every delete the grid is read again.

## The locks

| What the page reads | Procedure | Answer | Used by |
|---|---|---|---|
| Is attendance recorded | spr_GetMeetingEditLockByMeetingId (also returns HasAgenda) | HasAttendance | Meeting.aspx.cs (Edit, Update): greys the Meeting Date box and shows the lock message. The page does not read HasAgenda; the procedure checks agenda items itself (Reason 10) |
| Agenda status, minutes status, held, minutes finalized | spr_GetMeetingStatusByMeetingId | AgendaStatus and MinutesStatus (Open when empty), IsHeld (meeting date on or before today, database server date), IsMinutesFinalized (status F or C) | MeetingMember.aspx.cs (IsMinutesFinalized), Attendance.aspx.cs (since step SX7 MeetingMgr.IsMinutesConfirmed: MinutesStatus C), MeetingMgr.IsMeetingHeld, MeetingMgr.IsAgendaOpen |
| Has the meeting taken place | spr_CheckMeetingHeldByMeetingId | 1 when the meeting has a date on or before today | Attendance.aspx.cs (AttendanceMgr.IsMeetingHeld) |
| Workflow order | spr_GetMeetingWorkflowState, from fn_WorkflowState | IsNew, AgendaFinalized, AttendanceRecorded (Chairman set and at least one member present), MinutesTotal, MinutesUpdated | Attendance.aspx.cs: attendance is read-only until the agenda is finalized, for a new meeting |

The workflow order applies only to a meeting that is new: Meeting.CreatedOn on or after the App_Setting row WorkflowOrderFrom, which step 23
wrote once, on its first run, as the date and time of that run (a re-run keeps it; Database/BMMS-Fix-WorkflowOrder-Step23.sql). It is read in
fn_WorkflowState. A meeting without CreatedOn, or an installation without the row, counts as old and keeps the earlier behaviour.

Where each lock is refused: attendance locks the date and committee in spr_AddEditMeeting (Reason 6); agenda items lock the committee in
spr_AddEditMeeting (Reason 10); finalized or confirmed minutes (MinutesStatus F or C) lock the invitees (Reason 1); since step 71
(owner rule of 2026-12-12) the Chairman and the attendance stay open while the minutes are finalized and are locked only by confirmed
minutes (MinutesStatus C, Reason 43; before step 71 they were locked from F, the Chairman with Reason 1); the agenda order locks
Chairman and attendance for a new meeting (Reason 17). The pages also grey the controls, which is visual only: the procedures refuse
anyway.

## Members and Chairman

Meeting Member (Master/MeetingMember.aspx) tags invitees to a meeting. The Controller chooses the committee and the meeting (the
meeting list is spr_GetMeetingByCommitteeId), then Add.

| Step | What happens | Message when it does not |
|---|---|---|
| Browser check on Add | Committee and Meeting No must be chosen | "Choose a Committee Name.", "Choose a Meeting No." |
| Add, no meeting | Checked on the server too | "Choose a Meeting No." |
| Add, minutes finalized or confirmed | MeetingMgr.IsMinutesFinalized | "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed." (the Reason 1 text since step SX7; it is also the refusal of an agenda item change after the minutes are finalized) |
| Add, no member to tag | The list of members not yet tagged (MemberMgr.GetUnTagMemberByMeetingId, spr_GetUnTagMemberByMeetingId) has no row | "No UnTagged Members Available for this Meeting" |
| Save, browser check | Member Name and Member Type chosen | "Member Name is required field", "Member Type is required field" |
| Save | spr_AddEditMeetingMember (Code Save or Update) | "Meeting member [member name] was saved." or "... was updated." (green; was "Successfully Saved") or the refusal message (red) |
| Delete | spr_DeleteMeetingMemberByMeetingMemberId (the browser asks "Remove [member] from meeting [no]?" since step SX2) | "Meeting member [name] was deleted." (green, since SX10; before it the setting delete_msg since step SX1) or the refusal message; a database foreign-key error shows "You cannot delete this record, because it has references." |

spr_AddEditMeetingMember refuses, in this order: the meeting does not exist (Reason 4), minutes finalized or confirmed (Reason 1), a member
type that is not an active type of the meeting scope (Reason 13, except an Update that keeps the row's current type). spr_DeleteMeetingMemberBy
MeetingMemberId refuses: the row or its meeting is missing (Reason 4), minutes finalized or confirmed (1), the member's attendance is recorded
for the meeting (2). Committee members are never offered as invitees (Database/README.md, Step 16, "Not changed"). The Meeting Member page
greys Add, Edit and Delete when the minutes are finalized; the procedures refuse anyway. Since step MD1 (database step 68)
spr_GetMeetingMemberByMeetingId also returns AttendanceUseCount and CanDelete (0 when attendance is recorded, or the minutes
are finalized or confirmed), and the page greys Delete on such a row with the tooltip "In use on 1 attendance row: it cannot
be deleted" (the counts above 0); the minutes lock keeps its own text and comes first.

The Chairman is not set on Meeting Member but on the Attendance page (Chairman Name list), by spr_UpdateMeetingChairman, which refuses in this
order: the acting user (Reason 8 or 38), meeting or committee not matching (Reason 4), minutes confirmed (43, since step 71; before it
finalized or confirmed minutes, Reason 1), a new meeting whose agenda is not finalized (17),
the member does not exist (4), a changed Chairman who was not on the committee on the meeting date (9). spr_GetMeetingChairman reads the
Chairman name, id and designation back from View_Meeting.

## The notice by mail and print

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as Notice.aspx.cs
    participant S as spr_GetCommitteeMemberByMeetingId
    participant G as spr_GetCompanySecretary
    participant X as Mail_Mgr

    C->>P: committee, meeting, Send Mail
    P->>P: the meeting read again (gone, or date passed: ends here)
    P->>S: MeetingId
    S-->>P: committee members on the committee on the meeting date, with address, city, state
    P->>G: MeetingId
    G-->>P: the first In Attendance member of the meeting, as the signer
    alt no member
        P-->>C: browser alert "No Committee-Member or Meeting-Members Available"
    else members
        loop each member with an address
            P->>X: To the member, subject and letter, ToRequired
            X-->>P: Success or an error
        end
        P-->>C: the count message, with the names without address and the failed mails
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Notice.aspx | spr_GetCommitteeMemberByMeetingId | MeetingId | Members appointed on or before the meeting date and not ceased before it, plus a member with an Attendance row; only members of the meeting's committee are returned |
| Notice.aspx | spr_GetCompanySecretary | MeetingId | The members of the meeting with the In Attendance member type in the order tagged; the first is named under the letter, otherwise "Authorized Signatory" |
| Notice.aspx | Mail_Mgr | To: the member's address; subject "Notice of Next Meeting of the [committee name]"; the letter | One mail for each member with an address; no Bcc of its own (the Bcc of SMTP Configuration is added, step ML2a); ToRequired. The letter text is fixed in the page; the organisation header comes from the organisation settings |
| Notice.aspx | Controller | Outcome text | Green when every mail was sent, warning when some failed or some members have no address, red when none was sent. Since step SX4: none sent and some failed: "No notice was sent: [f] mail(s) could not be sent. Ask your BMMS Admin to check SMTP Configuration, or check the members' e-mail addresses in Member Master, then press Send Mail again."; otherwise "Notice sent to [sent] of [members] members." and, when some failed, " [f] mail(s) could not be sent. Check those members' e-mail addresses in Member Master, or ask your BMMS Admin to check SMTP Configuration, then press Send Mail again; every member gets the notice again, including those who already have it."; then " [n] member(s) have no e-mail address: [names]." when it applies |
| Notice.aspx | Controller | Print: Create PDF | The same members and signer, built in memory and opened in a pop-up (ViewReport.aspx?pdf=1); the browser alert above when there is no member; when Tamil or Hindi text is present no PDF is made and the page asks to use Send Mail |
| SendMail.aspx | Controller | A free mail | Choosing a committee and a meeting fills the To box with the addresses of the committee members of the meeting (Common.GetCommitteeMemberMailId); the rules of the page and its messages are in System-Manual/07-Mail.md |

Mail failures (step SX4): Mail_Mgr.SendWebEmail catches every exception of one mail (the SMTP settings read, the
password, a From or member address that is not valid, the server refusing or not reached; BMMSBAL/Mail_Mgr.cs, the try
block of SendWebEmail), writes it to the error log and returns "Error: ..."; the page counts that mail as failed and
shows the outcome text above. SMTP Configuration is the Admin's, Member Master the Controller's (PageAccess.xml).
Nothing records who already has the notice: a new Send Mail mails every member with an address again. Only an exception
outside SendWebEmail (the meeting, member, company secretary or committee read, the letter text; all before the first
mail) reaches the catch of btnSendMail_Click: the error log, and in red "No notice was sent." followed by "Try again. If it happens again, tell your Admin." (since SX10); should such an
exception come after mails went out, the first sentence counts them instead and the message ends "Check with the
members which of them have the notice before you press Send Mail again. If it happens again, tell your Admin."

Since step SX4 the page reads the meeting again (MeetingMgr.GetMeetingByMeetingId) at Create PDF and at Send Mail: the
letter uses the venue, date and time as saved, the date rule of step SP3b2 uses that date, and a meeting that no longer
exists gives "This meeting no longer exists, so no notice was made or sent. Choose the committee and the meeting
again.". The Venue, Date and Time boxes are read-only. The notice sends nothing to the alert tables and does not look
at the status of the meeting.

## Attendance, as far as the Meeting pages touch it

Attendance.aspx (the Controller only, since step RA2) lists the committee members of the meeting (spr_GetCommitteeMemberByCommitteeId with the meeting) and
the invitees (spr_GetMeetingMemberByMeetingId), marks the saved present members (spr_GetAttendanceByMeetingId, for committee members and meeting members) and offers the
Chairman Name list. Since step AT1 it also shows the date of the chosen meeting, read with spr_GetMeetingByMeetingId
(MeetingMgr.GetMeetingByMeetingId; dd-MMM-yyyy, "Not set" when MeetingDate is NULL); no check of the page reads it. On Update the page checks, in this order:

| Check | Where | Message |
|---|---|---|
| A Chairman is chosen | Page | "Please select Chairman Name" |
| Minutes confirmed (since step SX7; finalized minutes no longer stop the save) | MeetingMgr.IsMinutesConfirmed | "The minutes of this meeting are confirmed. Attendance and chairman can no longer be changed. Nothing was saved." The page also opens read-only for such a meeting, with the same text without "Nothing was saved." |
| The meeting has taken place (date on or before today, database server date) | AttendanceMgr.IsMeetingHeld (spr_CheckMeetingHeldByMeetingId) | "Attendance cannot be marked for a meeting that has not yet taken place." |
| The Chairman | spr_UpdateMeetingChairman | The refusal message of Reason 4, 9, 17 or 43 (and 8 or 38 for the acting user); when refused no attendance is saved |
| Attendance of each member | spr_UpdateAttendance, one call for each committee member and each invitee, present when ticked, absent otherwise | "The attendance of [Committee Name] meeting [Meeting No] was updated." (green; was "Attendance Successfully Updated") when every call answered Result 1; otherwise the first applicable of: the acting-user refusal (Reason 8 or 38), the minutes-confirmed message when the minutes were confirmed between the Chairman's save and the rows ("The minutes of this meeting are confirmed. Attendance and chairman can no longer be changed. The chairman and some attendance rows may have been saved before the minutes were confirmed. Reload the meeting to see what is stored."), the agenda message, "Some members are not on the committee on the meeting date, so their attendance was not saved. Reload the meeting to see the current list.", the not-yet-taken-place message |

spr_UpdateAttendance answers Result, Reason and ReasonDetail. It saves a row for a meeting dated today or earlier, with minutes not confirmed
(since step 71; before it: not finalized or confirmed), and for a new meeting only after its agenda is finalized; a new row for a committee
member needs the member to be on the committee on the meeting date; an existing row can be edited until the minutes are confirmed. The stored
row is found by committee, meeting and member, so a member in both lists has one row.

The sitting fee (Attendance.SittingFees), since step 71:

| Stored row | Saved as | Fee stored |
|---|---|---|
| none | Present | the tagging fee (below) |
| none | Absent | 0 |
| Present | Present | the stored fee is kept |
| Absent | Present | the tagging fee, taken now |
| Present or Absent | Absent | 0 |

The tagging fee is Committee_Member.ApplicableFee of one row of the committee and the member, and only when its IsFeeApplicable is 1
(otherwise 0): a row valid on the meeting date first (AppointmentDate and CessationDate, fn_CommitteeMemberDateCheck), of two such rows
the highest CommitteeMemberId; when none is valid, the highest CommitteeMemberId; no row: 0. There is no fee history: a first save as
present, or a save as present after absent, takes the fee the tagging holds then. Before step 71 every save as present took the fee
again, IsFeeApplicable was not read, and two tagging rows failed the save. For a new meeting the
page opens read-only, with "The agenda of this meeting is not finalized yet. Finalize the agenda (Agenda, Agenda Finalize) first.", until the agenda is
finalized. Attendance entered means that the Chairman is set and at least one member is present; Finalize Minutes asks for it for a new meeting.

## Refusal paths of the save

Page checks that give no Reason, then the procedure's Reasons with the exact texts (MeetingMgr.cs, MeetingChangeResult.RefusalMessage and
MeetingChangeReason; the page constants of Meeting.aspx.cs).

Since step SX2 (M13) a refused save keeps the form open with the values typed and the message, on Meeting Master and on Meeting
Member: the handler returns before it closes the panel. On Meeting Master this also holds for the two page texts of a closed
meeting and of a meeting locked by attendance. Only Reason 4 (the meeting or row no longer exists) closes the form and reloads
the list. The delete confirmations name the row (`GridDelete.MeetingDeleteText` and `GridDelete.MeetingMemberRemoveText`,
JavaScript-encoded; 03-Masters, "The master lists").

| Case | Where | Reason | What the page shows (warning, unless stated) |
|---|---|---|---|
| A required box is empty | Browser, MeetingValidation | none | "Place is required field", "Venue is required field", "Meeting Date is required field", "Meeting Time is required field", "Agenda Submission Date is required field" |
| No committee chosen on Add | Meeting.aspx.cs btnAdd_Click | none | "Choose a Committee Name, then press Add." (Save without a committee: "Nothing was saved. Choose a Committee Name.") |
| Place over 50 or Venue over 250 characters, trimmed (step SX1) | PageValidation, LengthAllowed | none | "Place can have at most 50 characters; it has [n]. Shorten it and save again." or "Venue can have at most 250 characters; it has [n]. Shorten it and save again."; when the Venue has a line break, " (each line break counts as 2)" after the number |
| The committee has no committee member | btnAdd_Click | none | "Member not tagged for this committee." |
| Meeting Date on or before the latest other meeting of the committee | PageValidation | none | "The meeting date should be greater than the previous meeting date for the same committee" |
| Meeting Date before today (create, or Update with a changed date) | PageValidation; spr_AddEditMeeting | 16, detail MeetingBeforeToday | "The Meeting Date cannot be before today." |
| Agenda Submission Date before today (create, or Update with a changed date) | PageValidation; spr_AddEditMeeting | 16, detail SubmissionBeforeToday | "The Agenda Submission Date cannot be before today." |
| Submission Date after the Meeting Date | PageValidation; spr_AddEditMeeting | 16, detail SubmissionAfterMeeting | "The Agenda Submission Date must be on or before the Meeting Date." |
| A date missing at the procedure (the page does not reach it with an empty date, see "Limits seen in the code") | spr_AddEditMeeting | 16, detail Missing | "Meeting Date and Agenda Submission Date are required." |
| Edit, Update or Delete on a meeting dated before today | grvMeeting_RowCommand, btnSave_Click; spr_DeleteMeetingByMeetingId (Delete) | 20 on Delete | "The meeting date has passed, so this meeting can no longer be edited or deleted." |
| Date or committee changed while attendance is recorded | btnSave_Click; spr_AddEditMeeting | 6 | "Attendance is recorded for this meeting, so its date and committee cannot be changed. Venue, time and the other details can still be changed." (also shown when Edit opens such a meeting) |
| Committee changed while agenda items exist | spr_AddEditMeeting | 10 | "Agenda items are recorded for this meeting, so its committee cannot be changed." |
| The meeting is gone | grvMeeting_RowCommand; spr_AddEditMeeting, spr_DeleteMeetingByMeetingId | 4 | "The meeting or member no longer exists. Reload the page." |
| Delete: members, agenda items or attendance exist | spr_DeleteMeetingByMeetingId | 21 | "You cannot delete this record, because it has references." (the setting delete_reference in BMMS/XML/AppSettings.xml) |
| Any other Reason | MeetingChangeResult.RefusalMessage | other | "Record Not Saved" |
| Delete fails with an error | Meeting.aspx.cs | none | "Nothing was deleted. The meeting could not be deleted because of an error. Try again. If it happens again, tell your Admin." |

The date rules compare with the web server date on the page and with the database server date in the procedures; around midnight either
side may refuse first, and the message is the same. A refusal of the save sends no mail and writes no alert. The page's messages of the mail
after a successful save are in the table below.

| Case after the save | Where | What the page does |
|---|---|---|
| The Bcc procedure refuses (Reason not 0) | Meeting.aspx.cs GenerateMail | Logs "spr_GetMeetingCommitteeMailId refused the acting user" with the Reason; the meeting stays saved; the page shows the warning "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin." |
| No address in the list | Meeting.aspx.cs GenerateMail | No mail is sent; green "The meeting was saved. No mail was sent because there were no recipients." |
| The mail fails (address check or send) | Mail_Mgr, Meeting.aspx.cs | The meeting stays saved; the warning above; the error is written to the error log |

A message that starts with "Error: " would be shown in red; every other refusal is a warning and a success is green.

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Users of the alert rows and of the mail: active, not the system account, not the Admin role | none | fn_FunctionalUsers, read by spr_AddEditMeeting and spr_GetMeetingCommitteeMailId |
| Not the person who saved | none | spr_AddEditMeeting (rows), spr_GetMeetingCommitteeMailId (Bcc) |
| The To of the mail is the person who saved | Meeting.aspx.cs MailToActingUser | none |
| No recipients: no mail, green message | Meeting.aspx.cs GenerateMail | none |
| A mail failure never undoes the save | Meeting.aspx.cs | none |
| Date rules of a save | Meeting.aspx.cs PageValidation | spr_AddEditMeeting (Reason 16) |
| Previous-meeting rule | Meeting.aspx.cs PageValidation | none (spr_GetLastMeetingByCommitteeId only reads) |
| Edit and Delete closed from the day after the meeting date | MeetingMgr.IsMeetingOpenForChange; grvMeeting_RowCommand; btnSave_Click | spr_DeleteMeetingByMeetingId (Reason 20); for Update see "Limits seen in the code" |
| Attendance locks date and committee; agenda locks committee | Meeting.aspx.cs (message before the call) | spr_AddEditMeeting (Reasons 6, 10) |
| Minutes finalized lock on the invitees | MeetingMember (greyed controls) | spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId (Reason 1) |
| Minutes confirmed lock on Chairman and attendance (step 71; open while the minutes are finalized) | Attendance.aspx.cs (read-only, MeetingMgr.IsMinutesConfirmed) | spr_UpdateMeetingChairman, spr_UpdateAttendance (Reason 43) |
| The sitting fee of an attendance row | none | spr_UpdateAttendance (the table above) |
| Workflow order for Chairman and attendance | Attendance.aspx.cs (read-only, message) | spr_UpdateMeetingChairman (Reason 17), spr_UpdateAttendance (Result 0) |
| Who may open the pages | PageAccess.xml: controller for Meeting, Meeting Member, Attendance (since step RA2), Notice and Send Mail; RequireRole controller in the three Meeting pages | The six procedures check the acting user and the role since step 65; Controller only since step 67 |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_AddEditMeeting | Meeting, Attendance, Agenda, Committee, Users, Roles (through fn_FunctionalUsers) | Meeting, Alert_Master, Alert_User_Map |
| spr_DeleteMeetingByMeetingId | Meeting, Meeting_Member, Agenda, Attendance, Alert_Master and Alert_User_Map (to find the meeting's own alerts) | Alert_User_Map, Alert_Master, Meeting |
| spr_GetNextMeetingNo | Meeting, Committee | none |
| spr_GetLastMeetingByCommitteeId, spr_GetMeetingByMeetingId, spr_GetMeetingByCommitteeId | View_Meeting | none |
| spr_GetMeetingEditLockByMeetingId, spr_GetMeetingStatusByMeetingId, spr_CheckMeetingHeldByMeetingId | Meeting, Attendance, Agenda | none |
| spr_GetMeetingWorkflowState (fn_WorkflowState) | Meeting, Attendance, Minutes, Agenda, App_Setting | none |
| spr_AddEditMeetingMember | Meeting, Meeting_Member, Member_Type | Meeting_Member |
| spr_DeleteMeetingMemberByMeetingMemberId | Meeting_Member, Meeting, Attendance | Meeting_Member |
| spr_UpdateMeetingChairman | Meeting, Member, Committee_Member, fn_WorkflowState | Meeting (ChairmanNameId) |
| spr_UpdateAttendance | Meeting, Attendance, Committee_Member, fn_WorkflowState | Attendance |
| spr_GetAttendanceByMeetingId | View_Attendance | none |
| spr_GetCommitteeMemberByMeetingId, spr_GetCommitteeMemberByCommitteeId | View_Member, View_Committee_Member, Meeting, Attendance | none |
| spr_GetCompanySecretary | View_Meeting_Member | none |
| spr_GetMeetingCommitteeMailId | Users, Roles (through fn_FunctionalUsers) | none |

## Limits seen in the code

These are facts of the code at 8a1f3b7, not requirements. The step 16, 23, 24, M1 and D1 texts of Database/README.md agree with the code.

- Previous-meeting rule: the page compares the Meeting Date with the latest other meeting of the committee by date, not with the meeting before this one. On an Update, a meeting that is not the latest of its committee is refused whatever date it keeps (Meeting.aspx.cs PageValidation; spr_GetLastMeetingByCommitteeId only reads).
- Date conversion: PageValidation converts the Meeting Date and Agenda Submission Date texts before any other check, outside the error handling of the save. The page has no error handling around these conversions; the browser check is the guard on the page. The procedure also refuses a missing date (Reason 16, detail Missing).
- Meeting date on an Update: spr_AddEditMeeting does not test whether the meeting date has passed on an Update; only the page does (see "Date rules").
- No acting-user check (closed by step 65, SP3b2): spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman and spr_UpdateAttendance check the acting user and the role (Reasons 8 and 38); since step 67 (RA2) they allow the Controller only. See [System-Manual/08-Security.md](../../System-Manual/08-Security.md), "Step 65 (SP3b2)" and "Step 67 (RA2)".
- Chairman and attendance: Attendance.aspx.cs saves the Chairman (spr_UpdateMeetingChairman) and then each attendance row (spr_UpdateAttendance) in separate calls, not in one transaction. A refusal part way leaves the rows already saved (since step SX7 the page says so when the minutes were confirmed in between).
- Notice recipients: the notice goes to the committee members of the meeting that spr_GetCommitteeMemberByMeetingId returns; the invitees tagged on Meeting Member are not in that list. For an empty list the page's alert reads "No Committee-Member or Meeting-Members Available".
- Ids: the Meeting and Meeting Member pages convert ids with Convert.ToInt16 (Meeting.aspx.cs btnSave_Click and PageValidation; MeetingMember.aspx.cs), under the same missing error handling as the date conversion above.

## Change record (SX7)

- Chairman and attendance are open until the minutes are confirmed (Reason 43); the invitees stay locked from Minutes Finalisation
  (Reason 1, with its new text): the locks paragraph, "Members and Chairman", the Attendance checks and the rule rows.
- The sitting fee rule of spr_UpdateAttendance (step 71) replaces the sentence "The sitting fee of a present member is taken from
  the committee member's applicable fee."
- spr_UpdateAttendance answers Result, Reason and ReasonDetail (since step 65; the text said "Result only").

## Change record (RA2)

- The three Meeting pages are for the Controller only: the scope, the actor of every diagram and table ("Controller", was
  "Controller or Admin"), the Attendance paragraph, the rule "Who may open the pages".
- spr_GetMeetingCommitteeMailId: Reason 4 for a role other than Controller.
- "Limits seen in the code": the item "No acting-user check" is marked closed by step 65 and names step 67.

## Change record (WF2f)

- Tables read and written: Alert_Master and Alert_User_Map added to the Reads of spr_DeleteMeetingByMeetingId (it finds the meeting's own alerts through them before it deletes them).

## Change record (WF2e2)

- Extended, not rewritten: the scope, the programs table, the main flow of the mail, its refusal table, the rule table and the tables
  read and written of the IU1 version are kept; the overview, the save, the date rules, the delete, the locks, members and Chairman, the notice,
  Attendance, the refusal paths of the save and "Limits seen in the code" are added. The CONFIRM point about the meeting flow (WF2c3) is closed.
- Corrected: the header said the create and update flow, the date rules and the notice were not written; they are now. The "Refusal paths"
  heading of the IU1 version covered only the mail; it is now the section "Refusal paths of the save", and the mail rows keep their text under it.
- Corrected: the Drawn from list now names the pages and procedures read for WF2e2.
- WF2e2 consistency pass: the section "Code findings (WF2e2)" is now "Limits seen in the code" (neutral facts, each stated once, with the
  link to System-Manual/08-Security.md; the points already stated in "Fields", "Date rules" and the Meeting No paragraph are no longer repeated);
  the paragraph on the missing acting-user check moved into it; the refusal row for a missing date now says the page does not reach the
  procedure with an empty date; the pointer "See the mail flow below" now names the section "Main flow".
- WF2e2 security review: reworded the crash inputs of the date and id conversions (one statement, no input given); the missing date test of
  the procedure on an Update is stated once in "Limits seen in the code" and the date rules and the rule table point to it; the rule-table
  row for the missing acting-user check is now a pointer; the literal column values are given as their meanings.

## Drawn from

Database/BMMS-Fix-InactiveUsers-Step55.sql (fn_FunctionalUsers, spr_GetMeetingCommitteeMailId, spr_AddEditMeeting),
BMMS/Master/Meeting.aspx.cs (all methods; GenerateMail, MailToActingUser, the messages), Database/BMMS-Fix-DepartmentApprovers-Step53.sql
(spr_AddEditMeeting, the alert insert and the comment), Database/README.md (sections Step 16, 23, 24, 28, M1, D1, IU1 and UD1b),
BMMS/Master/MeetingMember.aspx.cs, BMMS/Master/Attendance.aspx.cs, BMMS/Report/Notice.aspx.cs, BMMS/Report/SendMail.aspx.cs,
BMMSBAL/MeetingMgr.cs, the catalog of BMMS_Test at step 57 (procedures named in the header), System-Manual/06-Configuration-and-Settings
(the roles of the Meeting page: admin and controller until step RA2), System-Manual/07-Mail.md, System-Manual/08-Security.md, Database/README.md (section Step RA2).
