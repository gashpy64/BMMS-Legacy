# Workflow: Meeting Life Cycle

- Title: Workflow: Meeting Life Cycle
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX7 (database step 71 and code: the Chairman and the attendance may be saved until the minutes are confirmed (Reason 43), the invitees stay locked from Minutes Finalisation; Minutes Confirmation asks for the attendance again (Reason 18); the Dashboard action text refusals 38 and 42: two nodes and one arrow of the second diagram, two rows of its table, four decision rows); SX6 (documents only: the Admin node of the diagram: no Meeting or Meeting Member screen since RA2); RA2 (the decision row "Who may save, update and delete a meeting": the Controller only, checked in the procedures); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); WF2e2 (the whole life cycle: the lanes of the Admin, MD Secretariat and Management, meeting created to Followup, the mails per stage, more decision points; the drift on the counts for MD Secretariat corrected); FU2a (step 48): two decision points on the Action Items card and panel; UN6c2b (step 45): the decision points for the statistics, the summary cards and the Committee filter; UN6b (step 42): the meeting status on the Dashboard
- Commit: 264c608
- Last updated by: SX7, based on 264c608 (the parts named under Applies to); SX6, based on 25bfb66 (one diagram node); RA2, based on 24dfa31 (one table row); RN1, based on 59d93af (the role name and code); WF2e2, based on 8a1f3b7
- Status: Draft
- Verified against: for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_UpdateAttendance, spr_UpdateMeetingChairman, spr_MinutesConfirmByMeetingId, spr_SaveDashboardActionText), git diff against 264c608 of BMMS/Master/Attendance.aspx.cs and BMMSBAL/MeetingMgr.cs, Database/README.md section Step SX7; for SX6: BMMS/XML/PageAccess.xml (Master/Meeting.aspx and MeetingMember.aspx: controller); for RA2: git diff against 24dfa31 of BMMS/XML/PageAccess.xml and the six Master pages (RequireRole), Database/README.md (section Step RA2); for WF2e2: Data-Flow/03-Program-to-Program/07-Meeting.md (as written in WF2e2, from BMMS/Master/Meeting.aspx.cs, MeetingMember.aspx.cs, Attendance.aspx.cs, BMMS/Report/Notice.aspx.cs, BMMSBAL/MeetingMgr.cs), BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, catalog of BMMS_Test at step 57 (spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_AgendaFinalizeByMeetingId, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId, spr_UpdateMinutes, spr_UpdateMeetingChairman, spr_UpdateAttendance, fn_WorkflowState, fn_FunctionalUsers, fn_DashboardAlerts, fn_DashboardActionItemScope, spr_GetMeetingCommitteeMailId, spr_GetDashboardMeetings), BMMS/Master/Agenda.aspx.cs, AgendaFinalization.aspx.cs and DashBoard.aspx.cs (the mail calls, by a search for SendWebEmail), System-Manual/07-Mail.md ("When mail is sent", "Who gets which mail"), Database/README.md (sections Step 23, Step M4, Step D1), Data-Flow/04-Workflows/01-Agenda-Life-Cycle.md;
  for step FU2a: Database/BMMS-Fix-DashboardFollowupFinal-Step48.sql (the Reason lines), BMMS/DashBoard/DashBoard.aspx.cs (diff), Database/README.md (section Step FU2a);
  for step UN6c2b: Database/BMMS-Fix-DashboardSummary-Step45.sql (fn_DashboardCommitteeFilter, spr_GetDashboardSummary, spr_GetDashboardMeetings header), Database/README.md (section Step UN6c2b);
  for the Dashboard status (step UN6b): Database/BMMS-Fix-DashboardMeetings-Step42.sql
  (fn_MeetingDashboardState, spr_GetDashboardMeetings), BMMS/UserControl/MeetingSummary.ascx.cs,
  BMMS/DashBoard/DashBoard.aspx.cs (diff: Reload after Approve and Reject), Database/README.md (section Step UN6b),
  Documents/User-Manuals/Glossary.md (the screens of each role)
- To confirm: (1) editing a meeting date on or after its day is an open owner decision; the code is described in 07-Meeting.md ("Date rules") and is not repeated here as settled (WF2e2)

## Lanes

The life cycle below runs from the meeting created to the Followup. Seven lanes; the page names are the ones of the menus.

- Controller: saves the meeting (Meeting Master), tags the invitees (Meeting Member), sends or prints the notice (Notice), enters and routes
  agenda items and decides them (Agenda Entry, Dashboard), finalises the agenda (Agenda Finalize), enters the Chairman and the attendance
  (Attendance), and takes the minutes through Update Minutes, Finalize Minutes and Minutes Confirmation, then works on Followup. Agenda
  Finalize, the three minutes pages, Notice and Send Mail are open to the Controller only (PageAccess.xml).
- Admin: opens Meeting Master, Meeting Member and Attendance, the same three pages as the Controller (PageAccess.xml: admin and
  controller), so an Admin can save a meeting, tag invitees and enter attendance. The Admin role is never a recipient of a functional alert
  or mail (fn_FunctionalUsers leaves it out, and fn_DashboardAlerts hides the meeting and agenda alert types from it), but the Admin who saves a
  meeting is the To of its Created or Updated mail. The Dashboard shows the Admin the meetings and their status without counts.
  Agenda Entry, Agenda Finalize, the minutes pages and Followup are not open to the Admin.
- Manager and User: enter agenda items on Agenda Entry (the Manager also approves or rejects the items of his department at the first
  step); see the Meetings card of the Dashboard for their departments; get the Meeting alert and mail; enter the action text of their
  action items after the minutes are finalised. The agenda detail is in 01-Agenda-Life-Cycle.md.
- Executive: lands on the Dashboard, which gives it the meetings with the four counts, read-only, and no Waiting for me column (since
  step 45); opens Followup (Master/Followup.aspx) to read it; has no Agenda, minutes or Attendance page. It is a recipient of the Meeting alert
  and mail and of the action item rows of a minutes finalisation (fn_FunctionalUsers leaves out only the Admin role).
- Management: the Dashboard with the counts, read-only; the Reports menu (Minutes, Followup, Followup Summary; Report/Followup.aspx and the
  minutes report, PageAccess.xml and the menu). It is a recipient of the Meeting alert and mail like Executive, and the Action Items
  card lists every item for Management.
- Dashboard (every role): the meeting status in the Meetings card.
- Database: decides every refusal, writes the alerts, locks the meeting, copies the approved items to the minutes at finalisation.

For the agenda detail (routing, approval, finalisation, status codes, who is alerted) see 01-Agenda-Life-Cycle.md. For the minutes (update,
finalise, confirm, due date, audit rows) see 03-Minutes-Life-Cycle.md. This file shows where they sit in the life of a meeting.

## Life cycle diagram 1: from the meeting to the finalised agenda

```mermaid
flowchart TB
    subgraph Controller["Controller"]
        c1(["Saves the meeting: committee, place, venue, dates, time"])
        c2(["Tags invitees on Meeting Member"])
        c3(["Sends the notice by mail or prints it"])
        c4(["Decides items, finalises the agenda"])
        c0(["Told: not saved"])
    end
    subgraph Admin["Admin"]
        a1(["No Meeting or Meeting Member screen since step RA2. Gets no alert row and no Bcc mail"])
    end
    subgraph ManagerUser["Manager and User"]
        m1(["Enter agenda items; the Manager approves or rejects at the first step"])
    end
    subgraph MDS["Executive"]
        s1(["Reads the Dashboard: meetings and counts, read-only. Gets the Meeting alert and mail"])
    end
    subgraph Mgmt["Management"]
        g1(["Reads the Dashboard: meetings and counts, read-only. Gets the Meeting alert and mail"])
    end
    subgraph Database["Database"]
        d1{"Dates and locks allow the save?"}
        d2["Meeting saved, alert MC or MU, one row per functional user"]
        d3["Agenda status Close; minutes rows made from the approved items"]
        d4["Agenda order: Open, then Close"]
    end
    subgraph Mail["Mail"]
        f1[/"Meeting Created or Updated: To the saver, Bcc the functional users"/]
        f2[/"Notice of Next Meeting: one mail for each committee member with an address"/]
        f3[/"Agenda mails: Created, Updated, approved, rejected"/]
    end

    c1 -->|"meeting fields"| d1
    a1 -->|"meeting fields"| d1
    d1 -->|"yes"| d2
    d1 -.->|"Reason 4, 6, 10 or 16, or a page rule"| c0
    d2 --> f1
    d2 -->|"MC and MU rows"| s1
    d2 -->|"MC and MU rows"| g1
    c1 --> c2
    c2 --> c3
    c3 --> f2
    c3 --> m1
    m1 -->|"items routed by their department"| f3
    f3 --> c4
    c4 -->|"Finalize"| d4
    d4 --> d3
    d4 -.->|"Reason 3: agenda no longer Open"| c0
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller or Admin | Database | The meeting fields | Meeting Master; the committee must have at least one committee member before Add opens the form. The rules are in 07-Meeting.md |
| Database | Controller or Admin | Refusal | Reason 4, 6, 10, 16 on save; the page rules (previous meeting, closed meeting date) give no Reason; texts in 07-Meeting.md, "Refusal paths of the save" |
| Database | Mail | Created or Updated mail | Sent after Result 1 only; a failed mail never undoes the save |
| Database | Executive, Management, Manager, User, Controller | Alert row MC or MU | Not to the person who saved, not to the Admin role, not to the system account |
| Controller | Meeting Member | Invitees | No alert and no mail; refused once the minutes are finalised (Reason 1) |
| Controller | Mail | Notice | One mail for each committee member with an address; nothing is written to the alert tables |
| Manager and User | Database | Agenda items | Routing, approval and the mails are in 01-Agenda-Life-Cycle.md; a new item is refused after the meeting date has passed (page, step M4) |
| Controller | Database | Finalize the agenda | One rejection and mail for each item still at AC or AMA, then the agenda is set to Close and the minutes rows are made |

## Life cycle diagram 2: from the meeting day to the Followup

```mermaid
flowchart TB
    subgraph Controller["Controller"]
        k1(["Attendance: the Chairman and the members present"])
        k2(["Update Minutes: every minute"])
        k3(["Finalize Minutes"])
        k4(["Minutes Confirmation"])
        k5(["Followup: action text, confirm, reopen"])
        k0(["Told: not done"])
    end
    subgraph Admin["Admin"]
        a1(["May enter the Chairman and the attendance on the same page"])
    end
    subgraph ManagerUser["Manager and User"]
        u1(["Enter the action text of their action items on the Dashboard"])
    end
    subgraph MDS["Executive"]
        s1(["Reads Followup: no Submit, no Reopen"])
    end
    subgraph Mgmt["Management"]
        g1(["Reads Minutes, Followup and Followup Summary in Reports"])
    end
    subgraph Database["Database"]
        d1{"Meeting held, agenda finalised for a new meeting, minutes not confirmed?"}
        d2["Chairman and attendance rows saved"]
        d3{"Agenda finalised, attendance entered, minutes not confirmed?"}
        d4["Minutes saved; Followup minutes get a due date and action items"]
        d5{"Every minute updated, status Open?"}
        d6["Status F; action item rows for the functional users"]
        d7["Status C: nothing can change"]
    end

    k1 --> d1
    a1 --> d1
    d1 -->|"yes"| d2
    d1 -.->|"Reason 17, 43; not yet held"| k0
    d2 --> k2
    k2 --> d3
    d3 -->|"yes"| d4
    d3 -.->|"Reason 17, 18, 7"| k0
    d4 --> k3
    k3 --> d5
    d5 -->|"yes"| d6
    d5 -.->|"Reason 17, 18, 19, 3"| k0
    d6 --> k4
    d6 --> u1
    d6 --> k5
    d6 --> s1
    d6 --> g1
    k4 -->|"from F only"| d7
    k4 -.->|"Reason 3: not finalised"| k0
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller or Admin | Database | Chairman, attendance | Attendance.aspx; allowed for a meeting dated today or earlier (database server date), with the minutes not confirmed (since step 71: still allowed while the minutes are finalised; Reason 43 once they are confirmed); for a new meeting only after the agenda is Close (Reason 17); the Chairman is saved first and a refusal stops the attendance. No mail, no alert |
| Controller | Database | Update Minutes | spr_UpdateMinutes; refused once the minutes are confirmed (Reason 7); for a new meeting the agenda must be finalised (17) and attendance entered (18); a Followup minute takes a due date not before the meeting date (Reason 22). No mail |
| Controller | Database | Finalize Minutes | spr_MinutesFinalizeByMeetingId: status must be Open (Reason 3 otherwise); for a new meeting the agenda finalised (17), attendance entered (18), every minute updated and at least one minute (19). Sets status F, creates the Followup action items and one row for each functional user. No mail |
| Controller | Database | Minutes Confirmation | spr_MinutesConfirmByMeetingId: only from F (Reason 3 with the status otherwise); since step 71, for a new meeting the attendance must still be entered (Reason 18, "Nothing was confirmed. ..."), because it can change until now; sets C. No mail |
| Manager, User, Controller | Database | Action text | On the Dashboard (Action Items card) or, for the Controller, on Followup; see 03-Minutes-Life-Cycle.md and 09-Dashboard-and-Alerts.md |
| Executive, Management | Followup, reports | Read | Executive: Master/Followup.aspx; Management: Report/Followup.aspx and the minutes report; neither can save |

## Meeting status on the Dashboard

The meeting status the Dashboard shows (step UN6b) follows the stages of the life cycle above. Three lanes: the Controller (who saves
the meeting, finalises the agenda and takes the minutes through their steps), the Manager and the User (who enter and decide agenda items) and the Dashboard (what every
role sees in the Meetings card).

```mermaid
flowchart TB
    subgraph Controller["Controller"]
        c1["Saves the meeting with its meeting date and Submit agenda by date"]
        c2["Agenda Finalize"]
        c3["Update Minutes, then Finalize Minutes"]
        c4["Minutes Confirmation"]
    end
    subgraph ManagerUser["Manager and User"]
        m1["Enter agenda items on Agenda Entry"]
        m2["Items are approved or rejected"]
    end
    subgraph Dash["Dashboard, Meetings card (every role)"]
        s1["Scheduled, Open for submission (blue)"]
        d1{"Submit agenda by date passed?"}
        s2["Scheduled, Submission closed (orange)"]
        s3["Scheduled, Agenda finalised (green)"]
        d2{"Meeting date passed?"}
        s4["Completed, Minutes pending (red)"]
        s5["Completed, Minutes finalised (grey)"]
        s6["Completed, Minutes confirmed (grey)"]
    end

    c1 --> s1
    s1 --> m1
    m1 --> m2
    m2 --> d1
    d1 -->|"no"| s1
    d1 -->|"yes"| s2
    s2 --> c2
    s1 --> c2
    c2 --> s3
    s3 --> d2
    d2 -->|"no"| s3
    d2 -->|"yes"| s4
    s4 --> c3
    c3 --> s5
    s5 --> c4
    c4 --> s6
    m2 -.->|"after Approve or Reject the counts are read again"| s1
```

What the diagram shows. A meeting is Scheduled until the end of its meeting date and Completed after it. The
status label is the first rule that fits: grey when the minutes are finalised or confirmed, red when the meeting
date has passed and the minutes are not finalised or confirmed (also if the agenda was never finalised), green when
the agenda is finalised, orange when the Submit agenda by date has passed, blue otherwise. The arrows between the
Controller and Manager lanes show who does the work, the arrows into the Dashboard lane show which label follows.
The last arrow is dashed: the Meetings card is read again after a successful Approve or Reject, so the four counts
follow the decision (counts are shown to the Controller, Management, Executive (read-only, since step 45), the Manager and the
User; not to the Admin).

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Dashboard | A saved meeting | Blue "Open for submission", also for a meeting with no dates |
| Dashboard | Manager and User | The open meeting | Agenda items are entered on Agenda Entry |
| Manager and User | Dashboard | Items approved or rejected | The counts of Items, Approved, Rejected and In progress (headed Pending for some roles before step 45) change; since step 45 the summary cards Items in progress and Items rejected change too |
| Controller | Dashboard | Agenda finalised | Green "Agenda finalised" until the meeting date passes |
| Dashboard | Controller | Meeting date passed, minutes still open | Red "Minutes pending" |
| Controller | Dashboard | Minutes finalised | Grey "Minutes finalised" |
| Controller | Dashboard | Minutes confirmed | Grey "Minutes confirmed" |

## Mails and alerts per stage

Every mail is sent after the database accepted the change; a refusal sends none, and a failed mail never undoes the change. The send,
address and failure rules are in System-Manual/07-Mail.md. The Admin role is in no Bcc list.

| Stage | Page | Mail (subject) | To | Bcc | Alert rows | Source |
|---|---|---|---|---|---|---|
| Meeting created or updated | Meeting Master | "Meeting ([Meeting No]) has been Created" or "Updated" | The person who saved | Active users, not the system account, not the Admin role, not the person who saved, with an address | MC or MU, same users | Meeting.aspx.cs GenerateMail; spr_GetMeetingCommitteeMailId; fn_FunctionalUsers; spr_AddEditMeeting |
| Meeting deleted | Meeting Master | none | none | none | The meeting's MC and MU alerts are removed | spr_DeleteMeetingByMeetingId |
| Invitees tagged | Meeting Member | none | none | none | none | MeetingMember.aspx.cs |
| Notice sent | Notice | "Notice of Next Meeting of the [committee name]" | Each committee member with an address, one mail each | none | none | Notice.aspx.cs CreateBodyText; spr_GetCommitteeMemberByMeetingId |
| A free mail | Send Mail | The subject typed | The addresses typed | none | none | SendMail.aspx.cs |
| Agenda entered | Agenda Entry | "Agenda ([agenda no]) has been Created" and "Updated" | The person who saved | By route and role: see 01-Agenda-Life-Cycle.md, "Who is alerted and who is mailed" | By route and role, same document | Agenda.aspx.cs GenerateMail, GenerateUpdateMail |
| Agenda approved or rejected | Dashboard | "Agenda ([agenda no]) has been approved by Manager" and the three like it (rejected by Manager; approved or rejected by Controller) | The person who decided | The users of the item's alert and the Managers, as 01-Agenda-Life-Cycle.md | As 01-Agenda-Life-Cycle.md | DashBoard.aspx.cs GenerateMail; spr_GetAlertMailId |
| Agenda finalised | Agenda Finalize | "Agenda ([agenda no]) has been rejected by Controller on agenda finalized", one for each item rejected; none for the finalisation itself | The Controller who finalised | The users of the item's open alert rows | none of its own | AgendaFinalization.aspx.cs GenerateMail; spr_GetAlertMailId |
| Attendance entered | Attendance | none | none | none | none | Attendance.aspx.cs |
| Minutes updated | Update Minutes | none | none | none | none | no call of Mail_Mgr (System-Manual/07-Mail.md) |
| Minutes finalised | Finalize Minutes | none | none | none | Action item rows for the functional users (the Action Items card) | spr_MinutesFinalizeByMeetingId; fn_FunctionalUsers |
| Minutes confirmed | Minutes Confirmation | none | none | none | none | spr_MinutesConfirmByMeetingId |
| Followup | Followup | none (the method that would mail the Followup report has no button) | none | none | none | System-Manual/07-Mail.md |

## Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Who may save, update and delete a meeting, tag invitees and enter attendance? | The page and the procedures | The Controller only since step RA2 (admin and controller before); the procedures check the acting user and the role since step 65, Controller only since step 67 | PageAccess.xml and RequireRole; 07-Meeting.md, "Where each rule lives"; System-Manual/08-Security.md ("Step 65 (SP3b2)", "Step 67 (RA2)") |
| May a meeting be created for a committee without a committee member? | The page | No: Add shows "Member not tagged for this committee." | Meeting.aspx.cs btnAdd_Click |
| Which dates may be saved? | The page and the database | Both dates required; on create neither before today; on Update a changed date not before today; the Submission Date on or before the Meeting Date; the Meeting Date after the date of the latest other meeting of the committee (page only). Refusal: Reason 16 and its three texts | Meeting.aspx.cs PageValidation; spr_AddEditMeeting; 07-Meeting.md, "Date rules" |
| Until when may a meeting be edited or deleted? | The page; the database on Delete | The rule and its open status are in 07-Meeting.md, "Date rules". Delete is refused after the meeting date by the procedure too (Reason 20) | Meeting.aspx.cs; MeetingMgr.IsMeetingOpenForChange; spr_DeleteMeetingByMeetingId |
| What stops the date or committee of a meeting from changing? | The database | Attendance recorded: date and committee (Reason 6); agenda items: committee (Reason 10) | spr_AddEditMeeting |
| What stops a meeting from being deleted? | The database | Members, agenda items or attendance (Reason 21); a deleted meeting takes its MC and MU alerts with it | spr_DeleteMeetingByMeetingId |
| Who is alerted and mailed when a meeting is saved? | The database | Every active user except the person who saved, the system account and the Admin role, so the Controller, Manager, User, Management and Executive; a user without an address keeps the alert and gets no mail | fn_FunctionalUsers; spr_AddEditMeeting; spr_GetMeetingCommitteeMailId |
| Who gets the notice? | The page | Each committee member of the meeting with an address (on the committee on the meeting date, or with an attendance row); members without an address are named in the message | Notice.aspx.cs; spr_GetCommitteeMemberByMeetingId |
| When may the Chairman and the attendance be entered? | The page and the database | The meeting is dated today or earlier (database server date); the minutes are not confirmed (Reason 43; since step 71 the save stays open while the minutes are finalised, before it Reason 1 from Finalisation on); for a new meeting the agenda is finalised (Reason 17); a changed Chairman was on the committee on the meeting date (Reason 9) | Attendance.aspx.cs; spr_UpdateMeetingChairman; spr_UpdateAttendance; spr_CheckMeetingHeldByMeetingId |
| Which meetings are new, so that the order applies? | The database | Created on or after the setting WorkflowOrderFrom (written once by step 23 as the date and time of its first run, read in fn_WorkflowState); an older meeting, or one without a creation date, keeps the earlier checks | fn_WorkflowState; Database/BMMS-Fix-WorkflowOrder-Step23.sql |
| When may the minutes be updated? | The database | Not once confirmed (Reason 7); for a new meeting only after the agenda is finalised (17) and attendance is entered (18, the Chairman set and at least one member present) | spr_UpdateMinutes |
| When may the minutes be finalised? | The database | Only from Open (Reason 3 otherwise); for a new meeting the agenda finalised (17), attendance entered (18), every minute updated and at least one minute (19) | spr_MinutesFinalizeByMeetingId |
| When may the minutes be confirmed? | The database | Only from F (Reason 3 with the status otherwise); since step 71, for a new meeting only while attendance is entered (Reason 18, the Chairman set and at least one member present) | spr_MinutesConfirmByMeetingId |
| What may change after the minutes are finalised? | The database | Invitees: nothing (Reason 1). Chairman and attendance: since step 71 still allowed at F and refused at C (Reason 43). Update Minutes stays allowed at F and is refused at C (Reason 7) | spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_UpdateAttendance, spr_UpdateMinutes |
| Which meetings does a page offer? | The page | Agenda Finalize: agenda still Open; Finalize Minutes: minutes not F or C; Minutes Confirmation: minutes F. The procedures still decide | MeetingMgr.GetMeetingsToActOn; spr_CheckAgendaFinalizeByMeetingId, spr_CheckMinutesFinalizeByMeetingId, spr_CheckMinutesConfirmByMeetingId |
| What do the Admin, Executive and Management do in the life cycle? | The page access and the database | Admin: the three Meeting pages, no alerts or Bcc mail, no counts. Executive: Dashboard with read-only counts, Followup read-only, alerts and mail of a meeting. Management: Dashboard with read-only counts, the reports, alerts and mail of a meeting | PageAccess.xml; MenuUserControl.ascx; fn_FunctionalUsers; spr_GetDashboardMeetings |
| What does a failed mail do? | The page | Nothing is undone; the page says the mail could not be sent | Meeting.aspx.cs, Notice.aspx.cs, the agenda pages |
| Is the meeting in the Scheduled or the Completed list? | The database, for every role | The meeting date is today or later (or there is no date): Scheduled; before today: Completed. Today is the database server's date, so a meeting dated today is Scheduled until the end of that day | fn_MeetingDashboardState (IsScheduled) |
| Which label does the meeting carry? | The database, for every role | The first rule that fits: grey (minutes F or C), red (date before today), green (agenda not Open), orange (submission date before today; the submission date itself is still open), blue | fn_MeetingDashboardState (StateCode, StateLabel); MeetingSummary.StateCssClass for the chip |
| How many completed meetings are listed? | The database | The last 10, newest first, for every role | spr_GetDashboardMeetings (TOP 10) |
| Does a Manager or a User see a completed meeting? | The database, from the acting user id | Only when the meeting has at least one item of one of their departments | spr_GetDashboardMeetings with fn_UserDepartmentScope |
| Are the counts shown? | The database | Controller, Management, Manager, User: yes; Executive: yes since step 45, read-only; Admin: no | spr_GetDashboardMeetings (@StatisticsShown) |
| Which items does a count cover? | The database | Controller, Management and Executive: every item; Manager and User: the items of their department(s). Approved is ACA, Rejected is AMR and ACR, In progress (column Pending) is AC and AMA | fn_AgendaStatusGroup; spr_GetDashboardMeetings |
| Who has the summary cards, and what do they count? (step 45) | The database | Controller, Management, Manager, User: the items of Scheduled meetings in progress (AC, AMA) and rejected (AMR, ACR), for the committee and department chosen; Executive and Admin: no cards. Each equals the total of its column in the Scheduled list | spr_GetDashboardSummary; fn_AgendaStatusGroup |
| Which committee may be chosen? (step 45) | The database | All committees (0), or an active committee; an inactive or unknown one is refused (Reason 4) by the meeting list, the summary, My approvals and the Action Items card | fn_DashboardCommitteeFilter |
| When are the counts read again? | The Dashboard | After a successful Approve or Reject on the Dashboard | DashBoard.aspx.cs (MeetingSummary1.Reload) |
| May the action text of a followup be changed on the Dashboard? (step FU2a) | The database, for every role | Not when the followup is confirmed: Reason 26, nothing saved; the role checks (Reason 8, then 38), the item exists (Reason 4) and the scope (Reason 42) come first (since step 71; before it the role and the scope were Reason 4). A confirmed followup is final until the Controller reopens it on the Followup page | spr_SaveDashboardActionText |
| Does the Action Items card list a confirmed followup? (step FU2a) | The database | No, for every role; a confirmed item of the person's scope can still be opened (a stale row, or a panel opened before the confirm), read-only. A Pending item whose latest history row is a Reopen carries the chip "Reopened" | fn_DashboardActionItems, spr_OpenDashboardActionItem, fn_DashboardActionItemScope (IsReopened) |

## Change record (WF2e2)

- Extended, not rewritten: the Dashboard status diagram, its explanation and table, and every decision row of the FU2a, UN6c2b and UN6b
  version are kept. Added: the lanes of the Admin, MD Secretariat and Management, the two life cycle diagrams (meeting created to finalised
  agenda; meeting day to Followup), the table of mails and alerts per stage, and 17 new decision rows (the first 17 of the table).
  The CONFIRM point about the lanes, the routing and the mails (WF2c4) is closed.
- Corrected (drift, audit DA-20261119-5f8c4fe, line 77-78 of the version before): the text said the counts are not shown to MD Secretariat.
  Since step 45 spr_GetDashboardMeetings gives the statistics to MD Secretariat (read-only); only the Admin has none. The decision row "Are the
  counts shown?", which already said so, is unchanged.
- Notation: the Dashboard status diagram runs top-down now (it was left to right), so that the three diagrams read the same way.
- Corrected: the heading "Lanes" described three lanes; it now describes the seven lanes of the diagrams.

## Drawn from

Database/BMMS-Fix-DashboardMeetings-Step42.sql (fn_MeetingDashboardState, fn_AgendaStatusGroup,
fn_UserDepartmentScope, spr_GetDashboardMeetings); BMMS/UserControl/MeetingSummary.ascx.cs (StateCssClass, RoleViews);
BMMS/DashBoard/DashBoard.aspx.cs (Reload calls); Documents/User-Manuals/Glossary.md (which role uses Agenda Entry,
Agenda Finalize, Update Minutes, Finalize Minutes and Minutes Confirmation); Database/README.md (section Step UN6b);
for WF2e2: Data-Flow/03-Program-to-Program/07-Meeting.md, the catalog procedures and the pages named in the header.
