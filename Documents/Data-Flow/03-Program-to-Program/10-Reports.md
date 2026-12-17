# Program to Program: Reports

- Title: Program to Program: Reports
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX12 (code only: the print header paragraph, the Word export sentence); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX9 (database step 73: the new section "Report order and Controller-approved items (step SX9)"; the step 73 rows of the programs, flow, refusal, rule and table lists); SX6 (documents only: RequireRole on Notice, Send Mail and the eight other report pages); SX4 (Agenda Approval: the venue, date and time read-only and read again at the click, the AP2 time rule removed, a left-out agenda text; Agenda Details: a left-out file, Meeting No., dd-MMM-yyyy, Subject No 0 blank; Sitting Fees: the message block, the dates read safely, the Member list read again; Meeting Calendar: the dates read safely); SX1 (Committee Master: every committee read, the filter built from whole numbers); AP2 (Agenda Approval: every item in the PDF in Agenda No order, the Print details boxes printed, the time rule, the refusals); UI3d (Meeting Calendar: the column name Meeting Time, as the page heading reads since step SF3); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); SF2 (the four list pages: the header sort no longer reads the list again; Sitting Fees Applicable: the two Submit messages; Sitting Fees: the refusal of a period of two financial years); WF2e2 (the other report pages of the Reports menu: the new section "The other report pages (step WF2e2)" with Sitting Fees and Sitting Fees Applicable, the Tamil and Hindi PDF rule of ViewReport, the PageAccessModule sentence in "Tables read and written", "Scope", "Refusal paths", "Where each rule lives"); UD1c (step 54: Agenda Summary, Agenda Details, Minutes and Minutes Extract read procedures with the acting user; the new section "Agenda reports and Minutes by the acting user (step UD1c)", "Programs involved", "Refusal paths", "Where each rule lives", "Tables read and written"); FU2b (Followup and Followup Summary, Followup by Department: the procedures with the acting user and the Followup status; "Programs involved", the Management paragraph, "Followup by Department", "Refusal paths", "Where each rule lives", "Tables read and written"); UN6d (one pointer in "Scope" only); RA1c2
- Commit: 7748cbc
- Last updated by: SX12, based on 7748cbc (one paragraph, one sentence); SX10, based on 7dd5b74 (the quoted message texts); SX9, based on af57f45 (one section, two table rows, four table cells, one sentence, one change record); SX6, based on 25bfb66 (three table cells); SX4, based on db44202 (the sections Agenda Approval and Sitting Fees, one paragraph after the report codes, one note after the list-page table); SX1, based on 7f10511 (one table row, one sentence); AP2, based on fb66a9a (the section Agenda Approval and three table rows); UI3d, based on 565e296 (one column name); RN1, based on 59d93af (the role name and code); SF2, based on 1e1495a (three passages of "The other report pages"); WF2e2, based on 8a1f3b7
- Status: Draft
- Verified against: for SX12: the step's diff (git diff of 7748cbc against the working tree) with the new BMMSBAL/ReportHeader.cs, and Database/README.md section Step SX12; for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX9: the step's diff (BMMS/Report/Reports.aspx(.cs, .designer.cs), BMMSBAL/ReportsMgr.cs, BMMSDAL/AgendaDB.cs), Database/BMMS-Fix-ReportSort-Step73.sql (the three procedures); for SX6: a grep of RequireRole in BMMS/Report/*.aspx.cs (every page; step SP3a); for SX4: the step's diff (git diff of db44202 against the working tree: BMMS/Report/AgendaApproval.aspx(.cs), Reports.aspx.cs, SittingFees.aspx(.cs), MeetingCalendar.aspx(.cs), BMMSBAL/PDFUtilities.cs and Common.cs), Database/README.md section Step SX4 and the owner's tests of 2026-12-12; for SX1: git diff against 7f10511 of BMMS/Report/CommitteeMaster.aspx.cs (GetCommitteeList(-1), FilterCondition); for step AP2: the step's diff (git diff of fb66a9a against the working tree: BMMS/Report/AgendaApproval.aspx and .aspx.cs) and Database/README.md section Step AP2; for step UI3d: BMMS/Report/MeetingCalendar.aspx (the column headings); for step SF2: git diff of BMMS/Report/CommitteeMember.aspx.cs, MeetingCalendar.aspx.cs, MeetingMaster.aspx(.cs), SittingFees.aspx.cs, SittingFeesApplicable.aspx(.cs) and BMMSBAL/PDF_Reports.cs, and the owner's tests of 2026-12-02 as given; for step WF2e2: BMMS/Report/AgendaApproval.aspx(.cs), AttendanceDetails.aspx(.cs), CommitteeMaster.aspx(.cs), CommitteeMember.aspx(.cs), MeetingCalendar.aspx(.cs), MeetingMaster.aspx(.cs), SittingFees.aspx(.cs), SittingFeesApplicable.aspx(.cs), Reports.aspx.cs (GenReport, GetReportDetails), ViewReport.aspx.cs (Page_Load, btnExportToPdf_Click, btnExportToWord_Click), Notice.aspx.cs and SendMail.aspx.cs (header and send handlers only), BMMS/PageAccessModule.cs (OnPostAcquireRequestState, RequireRole, ReadDatabaseRole, ReadAccessState), BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, BMMSBAL/PdfFonts.cs (header comment, HasIndicText, IndicTextMessageFor), BMMSBAL/PDF_Reports.cs (the three sitting-fee generators, BindSitFeeTable), BMMSBAL/AttendanceMgr, CommitteeMemberMgr, MeetingMgr, AgendaMgr, MemberMgr, CommitteeMgr, DesignationMgr and their DAL calls, BMMSBAL/Common.cs (LoadDDLwithAll, LoadDDLwithAllNew), BMMSBAL/Utilities.cs (GridViewDataTableSorting), the catalog of BMMS_Test at step 57 (modules of spr_GetSittingFeesApplicable, spr_GetAttendanceMembersByDesignId, spr_GetAttendanceByMeetingId, spr_GetAttendanceByMemberId, spr_GetTotAmtByMemberId, spr_GetMemberByMemberId, spr_GetCommitteeMember, spr_GetCommittee, spr_GetMeeting, spr_GetMeetingByCommitteeId, spr_GetMeetingByMeetingId, spr_GetMeetingByFromToDate, spr_GetAgendaByMeetingId, spr_GetDesignation, spr_UpdateAttendance, spr_GetUserAccessState, View_Attendance, View_Committee_Member; columns.txt), Database/README.md (Step SF1 rows of "Known items for later steps", sections SF1 and AD1), Documents/System-Manual/08-Security.md (section "Procedures that rely on page access only"), View_Meeting, View_Member, View_Agenda and spr_GetSysCodeSetting (read in full); for step UD1c: BMMS/Report/Reports.aspx.cs (diff: LoadDepartment, the subject number lists, GetReportDetails, reportReason), BMMSBAL/ReportsMgr.cs (the wrappers and ReportRefusedMessage), BMMSBAL/DepartmentMgr.cs (diff), Database/BMMS-Fix-ManagerScope-Step54.sql (fn_ManagerDepartments, spr_GetManagerDepartments, spr_GetAgendaReport, spr_GetMinutesReportByUser, spr_GetReportSubjectNos read in full), Database/README.md (section Step UD1c); the old SQL text of ReportsMgr.cs was seen only in the diff stat (138 lines changed), not read; for step FU2b: BMMS/Report/Followup.aspx(.cs) and FollowupActionTaken.aspx(.cs) (diff against c4300b5), BMMS/FollowupStatusText.cs (Word, Line), BMMSBAL/ReportsMgr.cs, ActionItemMgr.cs, BMMSDAL/ActionItemDB.cs (diff), Database/BMMS-Fix-FollowupReports-Step49.sql (read in full for the three new objects and spr_ReopenFollowup), Database/README.md (section Step FU2b); for step UN6d: BMMS/Master/Followup.aspx.cs (it is the Master page, not Report/Followup.aspx), Database/README.md (section Step UN6d); for step RA1c2: BMMS/Report/FollowupActionTaken.aspx(.cs) (git diff against 1db6ac6),
  BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, BMMSDAL/ActionItemDB.cs
  (GetActionItemByMeetingIdDeptId), Database/README.md (section Step RA1c2); for step RA1c1: BMMS/Report/ViewReport.aspx.cs (git diff against 4946500); and before:
  BMMS/Report/Reports.aspx.cs, Followup.aspx.cs, ViewReport.aspx.cs (diff of step RA1b),
  BMMS/PageAccessModule.cs (HasRole, RefuseRequest), BMMSBAL/ReportsMgr.cs, BMMSBAL/HTML_Report.cs,
  BMMSDAL/MinutesDB.cs and ActionItemDB.cs (the three calls), Database/BMMS-Fix-ReportAccess-Step41.sql,
  BMMS-Test-ReportAccess-Step41.sql (header), BMMS/XML/PageAccess.xml, Database/README.md (section RA1b)
- To confirm: the tables the three step 41 procedures read are from the views named in their header
  (View_Minute, View_Meeting, View_Action_Item), not from the view texts; whether the installed site runs
  PageAccess.xml in Enforce mode (the file in the repository says Enforce; the installed copy is not in the
  repository) (WF2e2)
- Change record (WF2e2): corrected the sentence in "Tables read and written" that PageAccessModule reads the user
  through UserMgr.GetUserDataTableByUserId (View_Users): since step 51 the module reads spr_GetUserAccessState once
  per request and that method is only the fallback; settled the Tamil and Hindi PDF point from the code (the check is
  in ViewReport.aspx.cs, not in FollowupActionTaken.aspx.cs, and it covers every report that ViewReport shows); removed
  the two CONFIRM lines (Scope, Followup by Department); the Scope sentence "the other reports are not written yet" is
  now the section "The other report pages (step WF2e2)". WF2e2 consistency pass: the pointer "(Code findings of this
  step)" in "Committee Master, Committee Member, Meeting Master and Meeting Calendar" named a section that does not exist
  and is removed (the sentence states the fact); status codes, Reason numbers and the links to 07-Meeting.md,
  11-Audit-Trail.md, 14-Mail-Sending.md, 15-Governance-Matrix.md, System-Manual/08-Security.md and Database/README.md checked, no other change. WF2e2 security review: the Sitting Fees weakness list no
  longer names a trigger condition; the date conversions are described once as having no error handling (no input given); the row filter is
  described as "the page filters the rows itself"; the sentence on Session["ViewReportKind"] is replaced by a pointer to System-Manual/08-Security.md;
  the acting-user statement is made once (in "Role scope of the eight pages") and the refusal row points to it
- Change record (SX9): new section "Report order and Controller-approved items (step SX9)"; Programs involved: step 73 on
  the five report procedures; the step UD1c table rows of spr_GetAgendaReport and spr_GetMinutesReportByUser; a refusal
  row for Reason 47; the every-status refusal row (the system account); two rows in "Where each rule lives"

## Scope

The report pages that read minutes and follow-up data: Reports.aspx (rc=minutes) for the Controller,
the Manager and Management, and Followup.aspx (fc=followup, fc=summary) for the Controller and Management,
with ViewReport.aspx that shows, prints and exports what they built. Written for step RA1b (step 41). Step
RA1c2 adds Followup by Department (FollowupActionTaken.aspx, Controller only; see "Followup by Department").
The Followup page of the Master menu (Master/Followup.aspx, where the Controller saves the action text and the
Confirmed ticks and the Executive reads) is not a report. It is described in 09-Dashboard-and-Alerts.md, section
"Action Item Details panel and the Followup page saves (step UN6d)", beside the other save of Action_Item.
The other pages of the Reports menu (Agenda Approval, Attendance Details, Committee Master, Committee Member, Meeting
Calendar, Meeting Master, Sitting Fees, Sitting Fees Applicable, Notice, Send Mail, Audit Trail, Governance Matrix) are
in "The other report pages (step WF2e2)" below.

## Programs involved

| Program | Role in this flow |
|---|---|
| Report/Reports.aspx(.cs) | Meeting list, filters, grid, builds the report HTML for rc=minutes |
| Report/Followup.aspx(.cs) | Same for fc=followup and fc=summary |
| Report/FollowupActionTaken.aspx(.cs) | Followup by Department (RA1c2): grid and report HTML of one committee's follow-up items; since FU2b with the Followup status |
| FollowupStatusText (BMMS) | FU2b: Word and Line, the status texts of the Followup page, used by the two report pages |
| Report/ViewReport.aspx(.cs) | Shows the stored report, Print, Export to Pdf, Export to Word |
| PageAccessModule | RequireRole, HasRole, RefuseRequest (role read from the database) |
| ReportsMgr, HTML_Report (BMMSBAL) | The report calls, StatusMarkOf, refusal texts; MinutesStatusLine, DraftNote |
| ActionItemMgr (BMMSBAL) | FU2b: GetFollowupByDepartmentReport; IsBlankReopenReason (not a report) |
| MinutesDB, ActionItemDB (BMMSDAL) | The procedure calls with the OUTPUT parameters |
| spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus | Step 41, read only, check the acting user; spr_GetMinutesReportAllStatus replaced in step 73 (SX9) |
| spr_GetFollowupReport, spr_GetFollowupByDepartmentReport, fn_FollowupStatusLatest | Step 49 (FU2b), read only, check the acting user; the function gives the latest status history row of an item |
| spr_GetAgendaReport, spr_GetMinutesReportByUser, spr_GetReportSubjectNos, spr_GetManagerDepartments, fn_ManagerDepartments | Step 54 (UD1c), read only, check the acting user; see "Agenda reports and Minutes by the acting user (step UD1c)". spr_GetAgendaReport and spr_GetMinutesReportByUser replaced in step 73 (SX9), see "Report order and Controller-approved items (step SX9)" |

## Main flow

The Minutes report in every status (Controller and Management). A Manager or any other allowed role takes
the older path (spr_GetMinutesReportMeetings; since step 54 spr_GetMinutesReportByUser for the rows instead of spr_GetMinutesReport; finalised and confirmed only).

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as Reports.aspx
    participant PM as PageAccessModule
    participant BL as ReportsMgr
    participant DB as MinutesDB
    participant SQ as spr_GetMinutesReport..AllStatus
    participant VR as ViewReport.aspx
    Br->>Pg: Reports.aspx?rc=minutes
    Pg->>PM: RequireRole controller, manager, mgmt
    PM->>Pg: Allowed (role read from the database)
    Pg->>PM: HasRole controller, mgmt
    PM->>Pg: true, so the every-status path
    Pg->>BL: GetMinutesReportMeetingsAllStatus committee, UserId
    BL->>DB: Same call
    DB->>SQ: CommitteeId, ActingUserId
    SQ->>DB: Meetings with MinutesStatusMark, Result, Reason
    DB->>Pg: Meeting list
    Br->>Pg: Generate
    Pg->>BL: GetMinutesReportAllStatus filters, UserId
    BL->>DB: Same call
    DB->>SQ: Nine filters, ActingUserId
    SQ->>DB: Minutes rows with MinutesStatus and mark
    Pg->>Pg: Report HTML with the status line and the draft note
    Pg->>VR: Session holds the report and ViewReportKind minutes
    VR->>Br: Report, Print, Export to Pdf, Export to Word
```

| From | To | Data | Notes |
|---|---|---|---|
| Browser | Reports.aspx | rc=minutes | Any other rc than minutes, minutes_extract, agenda_summary and agenda_details is refused |
| Reports.aspx | PageAccessModule | RequireRole and HasRole | Decided on every request, never from the address or ViewState |
| Reports.aspx | ReportsMgr, MinutesDB | CommitteeId, ActingUserId (the session's UserId) | The meeting list |
| MinutesDB | spr_GetMinutesReportMeetingsAllStatus | @CommitteeId, @ActingUserId | OUTPUT @Result and @Reason |
| spr_GetMinutesReportMeetingsAllStatus | Reports.aspx | Meetings with at least one minutes row, any status, with MinutesStatusMark | By MeetingNo |
| Reports.aspx | spr_GetMinutesReportAllStatus | Nine filters of the Minutes report, ActingUserId | No finalised or confirmed filter |
| Reports.aspx | ViewReport.aspx | Report HTML in the session, Session["ViewReportKind"] | The kind is cleared first and set after the report is stored |

Followup and Followup Summary (step FU2b): Followup.aspx (fc=followup or summary) calls
RequireRole("controller", "mgmt"). For both roles it calls ReportsMgr.GetFollowupReport, which calls
spr_GetFollowupReport (step 49) with the acting user (the session's UserId), the committee, meeting, department
and confirm filters; the From and To meeting dates of the page are not used. The procedure reads the role of the
acting user in the database: Reason 8 (user missing, inactive or the system account) or Reason 4 (a role other than
Controller or Management), then no rows. The rows are those of View_Action_Item with the six status columns of the
latest status history row (fn_FollowupStatusLatest); for Management they also carry MinutesStatus and
MinutesStatusMark (NULL for the Controller). Before step 49 the Controller's rows came from a query built in
ReportsMgr and Management's from spr_GetFollowupReportForManagement (step 41); neither is called any more. The page
decides on the minutes status (column, "Minutes status: [mark]" under each item, the Summary column, the bordered
draft note) by the role read from the database (HasRole("mgmt")), not by the columns of the rows.

The Followup status comes from the status columns with FollowupStatusText: Word gives "Pending", "Confirmed" or
"Confirmed (before history)" (the Summary only "Pending" or "Confirmed"), Line gives the "Confirmed by ..." or
"Reopened by ...: [reason]" line. It is shown in the "Followup status" column of the View grid (word and line; the
Summary the word only), in a FOLLOWUP STATUS block after ACTION TAKEN in the generated Followup report, and in a
"Followup status" column of the printed Summary (the word only). Every text is HTML-encoded.

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as Report/Followup.aspx
    participant BL as ReportsMgr
    participant DB as ActionItemDB
    participant SQ as spr_GetFollowupReport
    participant FN as fn_FollowupStatusLatest
    participant VR as ViewReport.aspx
    Br->>Pg: Followup.aspx?fc=followup or summary
    Pg->>Pg: RequireRole controller, mgmt
    Br->>Pg: View or Generate with the filters
    Pg->>BL: GetFollowupReport UserId, filters
    BL->>DB: Same call
    DB->>SQ: ActingUserId and the filters
    SQ->>SQ: Role from Users and Roles
    SQ->>FN: ActionItemId of each row
    FN->>SQ: Latest status history row
    SQ->>DB: Rows with status columns, Result, Reason
    DB->>Pg: Rows and Reason
    Pg->>Pg: Reason not 0: message and no rows
    Pg->>Pg: Followup status cell or FOLLOWUP STATUS block
    Pg->>VR: Session holds the report (Generate)
    VR->>Br: Report, Print, Export to Pdf, Export to Word
```

| From | To | Data | Notes |
|---|---|---|---|
| Followup.aspx | ReportsMgr, ActionItemDB | ActingUserId, CommitteeId, MeetingNoSearch, MeetingId, FromMeetingId, ToMeetingId, DepartmentId, ConfirmStatus | ConfirmStatus: -1 Both, 1 Confirmed, 0 Pending |
| ActionItemDB | spr_GetFollowupReport | The same, parameters only | OUTPUT @Result and @Reason; no SQL text is built in the code |
| spr_GetFollowupReport | fn_FollowupStatusLatest | ActionItemId | OUTER APPLY: an item with no history row has empty status columns |
| spr_GetFollowupReport | Followup.aspx | View_Action_Item columns, MinutesStatus, MinutesStatusMark, StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin, StatusByActive | Order: CommitteeId, MeetingId, DepartmentId, IsConfirmed, then AgendaNo, ActionItemId |
| Followup.aspx | ViewReport.aspx | Report HTML in the session | Unchanged; the report kind rules of RA1b still apply |

Drawn from: BMMS/Report/Reports.aspx.cs (Page_Load, GetReportMeetings, GetReportDetails, the HTML of the
minutes), BMMS/Report/Followup.aspx.cs (Page_Load, GetReportDetails, StatusCellHtml, StatusBlockHtml and the two HTML
builders), BMMS/FollowupStatusText.cs, Database/BMMS-Fix-FollowupReports-Step49.sql, BMMSBAL/ReportsMgr.cs, BMMSBAL/HTML_Report.cs, BMMSDAL/MinutesDB.cs, BMMSDAL/ActionItemDB.cs,
Database/BMMS-Fix-ReportAccess-Step41.sql (header).

## Followup by Department (steps RA1c2 and FU2b)

Report/FollowupActionTaken.aspx, in the Controller's Reports menu after Followup Summary. The Controller
chooses a committee, a department (all or one), a meeting or a range of meetings and the subjects, then Submit
(View Format View shows the grid; Print shows Generate Report). Since step FU2b the rows come from
spr_GetFollowupByDepartmentReport (step 49), which takes the acting user, the committee and the subject range
(two whole numbers, or none) itself; before, the page read spr_GetActionItemByMeetingIdDeptId, which ignores its
committee parameter, and filtered the committee and the subject range in two row filters on the page. The
procedure is for the Controller only: Management and every other role get Reason 4, a missing, inactive or system
account Reason 8; then no rows. Each row carries the six status columns, and the page shows the Followup status
(the word and the line, as on the Followup page) in a "Followup status" column of the View grid and under the
subject in the report's Subject cell.

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as FollowupActionTaken.aspx
    participant PM as PageAccessModule
    participant AM as ActionItemMgr, ActionItemDB
    participant SQ as spr_GetFollowupByDepartmentReport
    participant VR as ViewReport.aspx
    Br->>Pg: Open the page
    Pg->>PM: RequireRole controller
    PM->>Pg: Allowed (role read from the database)
    Br->>Pg: Submit (committee, meetings, department, subjects)
    Pg->>AM: GetFollowupByDepartmentReport UserId, committee, meeting from and to, department, subject from and to
    AM->>SQ: ActingUserId and the filters
    SQ->>SQ: Role from Users and Roles
    SQ->>AM: Rows with status columns, Result, Reason
    AM->>Pg: Rows and Reason
    Pg->>Pg: Reason not 0: message and no rows
    Br->>Pg: Generate Report
    Pg->>PM: RequireRole controller (again, first)
    Pg->>Pg: Same input checks, same rows, report HTML
    Pg->>VR: Session holds the report, the report name FollowupByDepartment, no report kind
    VR->>Br: Report, Print, Export to Pdf, Export to Word
```

| From | To | Data | Notes |
|---|---|---|---|
| Browser | FollowupActionTaken.aspx | Committee, Department, Meeting No (Particular or Between), Subject No. (All or Between), View Format | The Subject No lists offer the subjects of the same filtered rows |
| FollowupActionTaken.aspx | PageAccessModule | RequireRole("controller") | First in Page_Load and first in the Generate Report handler |
| FollowupActionTaken.aspx | spr_GetFollowupByDepartmentReport | ActingUserId, CommitteeId, MeetingNoFrom, MeetingNoTo, DepartmentId (-1 for all), SubjectNoFrom, SubjectNoTo (NULL: no range) | Step 49; the page parses both subject numbers as whole numbers; OUTPUT @Result and @Reason |
| spr_GetFollowupByDepartmentReport | FollowupActionTaken.aspx | Follow-up rows of that committee with the six status columns | ORDER BY SubjectNo, AgendaNo, ActionItemId |
| FollowupActionTaken.aspx | ViewReport.aspx | Report HTML in the session, report name FollowupByDepartment | The report kind is removed first, so a kind left by an earlier report does not stay |

Report HTML: the table is written with border='1' (it was border='1px', which the PDF converter of the report
window rejected, so Export to Pdf printed its fallback sentence); the stray style block for printing was
removed. Export to Pdf cannot print Tamil or Hindi text; Export to Word and Print can. The reason is in the code:
the PDF font is Noto Serif (BMMSBAL/PdfFonts.cs, step U1b, folder Fonts/Pdf), which has no Tamil or Devanagari
letters, and the PDF library (iTextSharp 4) cannot join those letters even with a font that has them. So the PDF is
not made for such text. FollowupActionTaken.aspx.cs does not call the check itself; ViewReport.aspx.cs does, in
btnExportToPdf_Click, for every report it shows: PdfFonts.HasIndicText looks at the stored report HTML for characters
of the Devanagari blocks (U+0900-097F, U+1CD0-1CFF, U+A8E0-A8FF) and the Tamil blocks (U+0B80-0BFF, U+11FC0-11FFF).
When it finds one, nothing is sent and ViewReport shows "Tamil or Hindi text cannot be printed correctly in a PDF; use
Export to Word or Print." (PdfFonts.IndicTextMessageFor). Export to Word sends the HTML (since step SX12 as a single-file
web page with the logo inside, ReportHeader.WordMhtml) and Print is the browser printing the page, so neither depends on
the font file.

Print header (step SX12): every report HTML starts with ReportHeader.Html() (the logo, the organisation name and address,
a rule line), framed by marker comments; Followup and Followup Summary write it at the start of each department. Export
to Pdf (PDFUtilities.HtmlReportToPdf) puts the PDF form of the same header (ReportHeader.AddToPdf) at each marker. Drawn
from BMMSBAL/ReportHeader.cs and PDFUtilities.cs.

Drawn from: BMMS/Report/FollowupActionTaken.aspx.cs (Page_Load, btnCreatePDF_Click, GetCommitteeFollowupRows,
GetFollowup, StatusCellHtml, CreateReportHTML), BMMS/UserControl/MenuUserControl.ascx, BMMS/XML/PageAccess.xml,
BMMSBAL/ActionItemMgr.cs, BMMSDAL/ActionItemDB.cs, Database/BMMS-Fix-FollowupReports-Step49.sql.

## Agenda reports and Minutes by the acting user (step UD1c)

Since step 54 (UD1c, owner-approved 2026-11-24) Agenda Summary, Agenda Details, Minutes (Manager) and Minutes Extract read
a procedure with the acting user (the session's UserId); ReportsMgr builds no SQL text any more. A Manager's departments
are those of fn_ManagerDepartments (every department of which he is an active Manager, by fn_DepartmentManagers of step
53). The Controller's and Management's reports give the same rows as before (proved by the step 54 Test script, part 1b,
over every committee, department and meeting of BMMS_Test).

```mermaid
sequenceDiagram
    participant M as Manager
    participant Pg as Reports.aspx.cs
    participant BL as ReportsMgr, DepartmentMgr
    participant SD as spr_GetManagerDepartments
    participant SR as spr_GetAgendaReport or spr_GetMinutesReportByUser
    participant V as ViewReport.aspx

    M->>Pg: open Agenda Summary, Agenda Details, Minutes or Minutes Extract
    Pg->>BL: GetManagerDepartments(user id)
    BL->>SD: ActingUserId
    SD-->>Pg: his departments (home first, IsHome, IsActive) or Reason 8 / 4
    Pg-->>M: Department drop-down: All my departments, then his departments
    M->>Pg: View or Generate (department, meeting, subject numbers)
    Pg->>BL: report call with the acting user id
    BL->>SR: acting user, committee, department, meeting and subject filters
    alt acting user missing or inactive (Reason 8), another role or a department that is not his (Reason 4)
        SR-->>Pg: no rows, Reason
        Pg-->>M: "Your session is no longer valid. Please log in again." or "You are not allowed to see this report."
    else allowed
        SR-->>Pg: rows of his departments (the Controller: every department)
        Pg->>V: report HTML or PDF built from these rows (Print, PDF, Word follow them)
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Reports.aspx.cs (LoadDepartment) | DepartmentMgr.GetManagerDepartments, spr_GetManagerDepartments | ActingUserId | Manager only; the other roles keep the department list of step 41. Reason 8 or 4 disables View and Generate and shows the message |
| spr_GetManagerDepartments | Reports.aspx.cs | DepartmentId, DepartmentName, IsHome, IsActive | Home department first, then by name; the page marks " (home)" and " (inactive)" |
| Reports.aspx.cs (GetReportDetails) | ReportsMgr | The acting user id and the nine filters | One call per report code; reportReason keeps the Reason |
| ReportsMgr | spr_GetAgendaReport | @ActingUserId, filters, @OrderBy (1: committee, meeting, subject number; 2: department, meeting, subject number); since step 73 @SortBy and the order of step SX9 | Agenda Summary and Agenda Details; the approved items (AgendaStatusCode ACA) of View_Agenda, since step 73 only those with a Subject No |
| ReportsMgr | spr_GetMinutesReportByUser | @ActingUserId, filters | Minutes for the Manager, and Minutes Extract; the minutes of meetings finalized or confirmed (View_Minute); since step 73 only items approved by the Controller with a Subject No, in Subject No order |
| Reports.aspx.cs (subject number lists) | ReportsMgr.GetReportSubjectNos, spr_GetReportSubjectNos | ActingUserId, MeetingId, DepartmentId (-1 = all) | The From / To lists; a refusal disables the two lists and shows the message |

The department drop-down of a Manager is never trusted: the procedure reads fn_ManagerDepartments again and refuses (Reason 4) a
department that is not his; a value for "All my departments" (0 or less) means every department of his scope.

## Report order and Controller-approved items (step SX9)

Since step 73 (SX9) the three procedures behind Agenda Summary, Agenda Details, Minutes and Minutes Extract list only the
items approved by the Controller that have a Subject No (AgendaStatusCode 'ACA' and SubjectNo greater than 0), and they
give the order; the page keeps the rows in the order they come, for the grid, the PDFs and the Minutes HTML alike. Agenda
Summary and Agenda Details have a "Sort by" drop-down (Agenda No, the default every time the page opens; Subject No;
Department; Subject Type). The grid of Reports.aspx has no heading sort any more.

```mermaid
sequenceDiagram
    participant U as Controller or Manager
    participant Pg as Reports.aspx.cs
    participant BL as ReportsMgr
    participant SR as spr_GetAgendaReport
    participant V as ViewReport.aspx or the PDF

    U->>Pg: change Sort by
    alt a list was shown (SX10)
        Pg-->>U: the list is hidden, "Sort order changed. Press View to list the items." (warning), the focus stays on Sort by
    else no list shown
        Pg-->>U: nothing on the page changes, the focus stays on Sort by
    end
    U->>Pg: View or Generate
    Pg->>BL: TryGetReportSort(posted value)
    alt not in the fixed map
        BL-->>Pg: refused
        Pg-->>U: "This sort order is not available. Choose one from the Sort by list and try again."
    else AgendaNo 1, SubjectNo 2, Department 3, SubjectType 4
        Pg->>BL: report call with the acting user and SortBy
        BL->>SR: acting user, filters, @OrderBy, @SortBy
        alt Reason 8, 4 or 47
            SR-->>Pg: no rows, Reason
            Pg-->>U: the message of the Reason
        else allowed
            SR-->>Pg: approved items with a Subject No, in order
            Pg->>V: grid, or the report built from the rows as they came
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Browser | Reports.aspx | Sort by (AgendaNo, SubjectNo, Department, SubjectType) | Shown on agenda_summary and agenda_details only; not kept between visits; a change hides the Items box and shows "Sort order changed. Press View to list the items." when the box was shown (SX10) |
| Reports.aspx.cs (GetReportDetails) | ReportsMgr.TryGetReportSort | The posted value | Ordinal lookup in a fixed map; a miss sets Reason 47 and returns no rows before any call |
| ReportsMgr | spr_GetAgendaReport (AgendaDB.GetAgendaReport) | @SortBy 1 to 4 with the filters and @OrderBy | Order: the committee, or with @OrderBy 2 the department (Department.OrderNo, name, id); then MeetingId; then the sort (Subject No; Department.OrderNo; Subject_Type.OrderNo); then the number after the last "-" of the Agenda No, the Agenda No, the id |
| ReportsMgr | spr_GetMinutesReportByUser, spr_GetMinutesReportAllStatus | The filters, no sort | Order: CommitteeId, MeetingId, SubjectNo, then the Agenda No as above, then MinutesId |
| Reports.aspx.cs (CreateAgendaSummaryFullPDF) | the PDF | The rows in the procedure's order | One page per department, in the order the departments first appear (Department.OrderNo) |

Drawn from: BMMS/Report/Reports.aspx(.cs), BMMSBAL/ReportsMgr.cs (TryGetReportSort, ReportRefusedMessage),
BMMSDAL/AgendaDB.cs (GetAgendaReport), Database/BMMS-Fix-ReportSort-Step73.sql, Database/README.md (section Step SX9).

## The other report pages (step WF2e2)

The Controller's Reports menu (BMMS/UserControl/MenuUserControl.ascx) holds, besides the pages above: Committee Master,
Meeting Master, Committee Member, Meeting Calendar, Sitting Fees Applicable, Sitting Fees, Attendance Details, Agenda
Approval, Notice, Send Mail, Audit Trail (Admin) and Governance Matrix (Admin and Controller). Reports.aspx has four
report codes, all written above: minutes, minutes_extract, agenda_summary and agenda_details. How their output reaches
the user: Minutes and Minutes Extract build report HTML in Session["ViewReport"] for ViewReport.aspx (Print, Export to
Pdf, Export to Word); Agenda Summary and Agenda Details (Generate) build PDF bytes in Session["ReportPdf"], which
ViewReport.aspx?pdf=1 sends inline (no Print or Word view); both agenda codes first run the Tamil and Hindi check
(Reports.aspx.cs, GenReport) and then show "Tamil or Hindi text cannot be printed correctly in a PDF; use View on this
page." in the page's message area. No other report code exists.

Step SX4: Agenda Details adds each agenda text and attachment PDF through PDFUtilities.TryAddAgendaText. A file that is
missing or is not a readable PDF no longer stops the report: a page in its place reads "[The agenda text / Attachment
n] of agenda [Agenda No] could not be added: the file is missing or is not a readable PDF.", one error-log line names
the file and the exception, and after the PDF opens the page shows PDFUtilities.LeftOutFilesMessage ("The Agenda Details
report was made without [n] files: [list]. ...", HTML-encoded) in its message area. An item without an Agenda No is
named "with Subject No [n]". Agenda Summary prints "Meeting No." (was "Board No."), and both agenda PDFs print dates as
dd-MMM-yyyy. A Subject No stored as 0 or empty is shown blank (AgendaMgr.SubjectNoText) in the grid and in the four
report codes.

### Role scope of the eight pages

PageAccess.xml gives Agenda Approval, Attendance Details, Committee Master, Committee Member, Meeting Calendar, Meeting
Master, Sitting Fees and Sitting Fees Applicable (and Notice and Send Mail) the role controller only; the file is in
Enforce mode in the repository. None of these pages calls RequireRole, and none of the procedures they read takes an
acting user or checks a role (the list of procedures that rely on page access only is in
[System-Manual/08-Security.md](../../System-Manual/08-Security.md), "Procedures that rely on page access only"). A
session of another role is kept away by PageAccessModule and the menu only. The handling of Session["ViewReportKind"] by the pages
that open ViewReport.aspx is recorded in the same System-Manual/08-Security.md.

### Committee Master, Committee Member, Meeting Master and Meeting Calendar

Four list pages with the same pattern: choose a filter, Submit, read a grid with sortable headers. There is no Print,
Word or PDF export on any of them. The grid is the only output.

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as Committee Master, Committee Member, Meeting Master, Meeting Calendar
    participant BL as CommitteeMgr, CommitteeMemberMgr, MeetingMgr
    participant SQ as list procedures
    Br->>Pg: Open the page (Controller)
    Pg->>BL: GetCommitteeList 1 for the Committee drop-down
    BL->>SQ: spr_GetCommittee, active committees only
    SQ->>Pg: Committees with StatusName
    Pg->>BL: The page's list call
    BL->>SQ: spr_GetCommittee, spr_GetCommitteeMember or spr_GetMeeting
    SQ->>Pg: All rows
    Pg->>Pg: Row filter on the page, grid bound
    Br->>Pg: Submit after changing a filter
    Pg->>BL: The same list call again
    SQ->>Pg: All rows, filtered on the page again
```

| From | To | Data | Notes |
|---|---|---|---|
| Committee Master (Page_Load, Submit) | CommitteeMgr.GetCommitteeList, spr_GetCommittee | @StatusId -1: every committee (since step SX1; before: active committees only) | The list is read for every committee, active or not, for both the drop-down and the grid (step SX1; before it the Status InActive could list nothing); the Status drop-down comes from SysCodeMgr.GetSysCodeSetting (spr_GetSysCodeSetting) with the main code Status; the page then filters the rows by Committee and Status on the page. Columns: Committee Code, Committee Name, Incorporation Date, Cessation Date, Status Name |
| Committee Member (Page_Load, Submit) | CommitteeMemberMgr.GetCommitteeMemberList, spr_GetCommitteeMember | none | Reads View_Committee_Member (every tagging row); the page filters by Committee. Columns: Committee Name, Member Type, Member Name, Designation |
| Meeting Master (Page_Load, Submit) | MeetingMgr.GetMeetingList, spr_GetMeeting | none | Reads View_Meeting ordered by Meeting No; the page filters by Committee. Columns: Committee Name, Meeting No, Meeting Date, MeetingTime, Venue, Agenda Submission Date |
| Meeting Calendar (Page_Load, Submit) | MeetingMgr.GetMeetingList, spr_GetMeeting | none | From Date and To Date start as today; the page keeps the meetings between the two dates and sorts by Committee then date, or by date (the Sort Option). Columns: Committee Name, Meeting No, Meeting Date, Meeting Time, Venue |
| the four pages | the grid | Rows | A header link sorts the rows through Utilities.GridViewDataTableSorting. Changing the Committee or Status drop-down hides the grid until Submit |

The page filters the rows itself, from the value of the drop-down (Committee Master, Committee Member,
Meeting Master; since step SX1 Committee Master builds its filter only from whole numbers: a value that is not a number
lists no row) or from the two date boxes (Meeting Calendar); since step SX4 Meeting Calendar reads the dates with
Common.TryReadDate: a box without a valid date hides the grid, keeps no rows and shows "[From Date / To Date] is not a
valid date, so nothing was listed. Pick the date with the calendar button." in the page's message block (before: the
error page). Each of the four pages reads the list when it opens and on Submit and keeps it
in ViewState; a header click sorts and binds the stored table, nothing is read again (Committee Master since step A1b-1;
Committee Member, Meeting Master and Meeting Calendar since step SF2, which also gave the Meeting Master column Agenda
Submission Date its own sort key).

Drawn from: BMMS/Report/CommitteeMaster.aspx(.cs), CommitteeMember.aspx(.cs), MeetingMaster.aspx(.cs),
MeetingCalendar.aspx(.cs), BMMSBAL/CommitteeMgr.cs, CommitteeMemberMgr.cs, MeetingMgr.cs, SysCodeMgr.cs, the catalog
modules of spr_GetCommittee, spr_GetCommitteeMember, spr_GetMeeting, View_Committee_Member.

### Attendance Details

Controller only (PageAccess.xml). The Controller chooses a Committee Name and a Meeting No and presses View (step AD1).

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as AttendanceDetails.aspx
    participant BL as MeetingMgr, AttendanceMgr
    participant SQ as spr_GetMeetingByCommitteeId, spr_GetAttendanceByMeetingId
    Br->>Pg: Choose Committee Name
    Pg->>BL: GetMeetingByCommitteeId committee
    BL->>SQ: CommitteeId
    SQ->>Pg: Meetings ordered by Meeting No
    Br->>Pg: Choose Meeting No, then View
    Pg->>Pg: CheckValidation
    Pg->>BL: GetAttendanceByMeetingId meeting, All
    BL->>SQ: MeetingId, MemberOf All
    SQ->>Pg: Attendance rows of View_Attendance
    Pg->>Br: Grid
```

| From | To | Data | Notes |
|---|---|---|---|
| Browser | AttendanceDetails.aspx | Committee Name, Meeting No, View | A change of Committee Name or Meeting No hides a list already shown (AD1); the list shows on View only |
| AttendanceDetails.aspx | MeetingMgr.GetMeetingByCommitteeId, spr_GetMeetingByCommitteeId | CommitteeId | Fills Meeting No |
| AttendanceDetails.aspx | AttendanceMgr.GetAttendanceByMeetingId, spr_GetAttendanceByMeetingId | MeetingId, the text All | All gives every attendance row of the meeting, whatever the member group |
| spr_GetAttendanceByMeetingId | AttendanceDetails.aspx | View_Attendance columns | Grid: Committee Name, Meeting No, Meeting Date, Member Name, Designation, Attendance |

Refusals (CheckValidation, shown in the page's message area, no procedure called): committee not chosen: "Select
committee name."; meeting not chosen: "Select meeting no." No Print, Word or PDF.

### Agenda Approval

Controller only. Choose a Committee and a Meeting; the meeting's Venue, Meeting Date and Meeting Time are shown read-only,
as saved on Meeting Master (step SX4; step AP2 let them be changed for the print); View Format View shows the grid of
every agenda item of the meeting, Print shows the Print details and Create PDF.

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as AgendaApproval.aspx
    participant BL as MeetingMgr, AgendaMgr
    participant SQ as procedures
    participant VR as ViewReport.aspx
    Br->>Pg: Committee, then Meeting
    Pg->>BL: GetMeetingByCommitteeId, GetMeetingByMeetingId
    BL->>SQ: spr_GetMeetingByCommitteeId, spr_GetMeetingByMeetingId
    SQ->>Pg: Meetings, then venue, date, time
    Br->>Pg: View
    Pg->>BL: GetAgendaByMeetingId
    BL->>SQ: spr_GetAgendaByMeetingId
    SQ->>Pg: Every item of the meeting with EnteredByName
    Br->>Pg: Print, then Create PDF
    Pg->>BL: GetMeetingByMeetingId, read again at the click
    BL->>SQ: spr_GetMeetingByMeetingId
    SQ->>Pg: Venue, date, time as saved
    Pg->>Pg: Tamil and Hindi check, sort by Agenda No
    Pg->>VR: PDF bytes in the session, ViewReport.aspx with pdf=1
    VR->>Br: PDF shown inline
```

| From | To | Data | Notes |
|---|---|---|---|
| AgendaApproval.aspx | MeetingMgr, spr_GetMeetingByCommitteeId and spr_GetMeetingByMeetingId | CommitteeId, MeetingId | Meeting drop-down; venue, date and time boxes (read-only since step SX4) |
| AgendaApproval.aspx | AgendaMgr.GetAgendaByMeetingId, spr_GetAgendaByMeetingId | MeetingId | View_Agenda of the meeting, every item, ordered by agenda status then subject number; the creator's user name with " (inactive)" or "(unknown user)" (Users read) |
| AgendaApproval.aspx (CreatePDF) | in memory | Every row of the meeting, sorted by the number after the last "-" of the Agenda No; the meeting as saved, read again at the click (step SX4; a posted box value is ignored) | Step AP2 (AP1 printed the approved items only): the grid keeps the order of the procedure; one page per item (committee, agenda no, subject no if any, meeting date as dd-MMM-yyyy, time with "Hrs.", venue (a value the meeting does not have leaves its cell blank), meeting no, department, status, short text, agenda text, Proposed Resolution); the time and the venue as saved (step SX4; AP2 wrote the time as HH:MM); an agenda text file that is missing or not a readable PDF gives a page "The agenda text of agenda [no] could not be added: ..." and the PDF is still made (PDFUtilities.TryAddAgendaText, step SX4) |
| AgendaApproval.aspx | ViewReport.aspx | Session["ReportPdf"], Session["ReportPdfName"] | Pop-up of ViewReport.aspx with pdf=1; the last PDF built by the session wins; nothing is written to disk |

Refusals (alerts), in this order: the meeting no longer exists: "This meeting no longer exists, so no PDF was made.
Choose the committee and the meeting again." (step SX4); no item: "This meeting has no agenda items."; Tamil or Hindi
text in the saved venue, date or time, the heading
fields (with the status name), short text, typed agenda text, Proposed Resolution or the organisation details: "Tamil or Hindi text cannot be
printed correctly in a PDF; choose View on this page." (an uploaded agenda text is a PDF file whose pages are copied and
is not checked). An uploaded agenda text file name that is not a plain name is left out of the PDF and written to the
error log (SafeFileName). After a PDF with a left-out agenda text the alert "The agenda notes PDF was made without [n]
files: [list]. ..." (PDFUtilities.LeftOutFilesMessage, JavaScriptStringEncode) follows the pop-up (step SX4). The
Meeting Time rule of step AP2 (TryNormaliseTime and its alert) was removed with the editable boxes. A Subject No stored
as 0 or empty is shown blank in the grid and the PDF (AgendaMgr.SubjectNoText). Session["ViewReportKind"] is removed
when the PDF is stored. No Print view or Word export; the PDF is the only export.

Drawn from: BMMS/Report/AgendaApproval.aspx(.cs) (CreatePDF, ReadMeetingNow, SortByAgendaNo, HasIndicText, btnCreatePDF_Click), BMMSBAL/AgendaMgr.cs, BMMSBAL/PDFUtilities.cs (TryAddAgendaText, LeftOutFilesMessage),
the catalog modules of spr_GetAgendaByMeetingId and spr_GetMeetingByMeetingId.

### Sitting Fees Applicable

Controller only. Choose a Committee and a Meeting No, then Submit.

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as SittingFeesApplicable.aspx
    participant BL as CommitteeMemberMgr, CommitteeMemberDB
    participant SQ as spr_GetSittingFeesApplicable
    Br->>Pg: Committee, then Meeting No
    Pg->>BL: GetMeetingByCommitteeId for the Meeting No list
    Br->>Pg: Submit
    Pg->>BL: GetSittingFeesApplicable meeting, committee
    BL->>SQ: MeetingId, CommitteeId
    SQ->>Pg: Attendance rows of committee members with MemberTypeName
    Pg->>Br: Grid
```

| From | To | Data | Notes |
|---|---|---|---|
| SittingFeesApplicable.aspx | spr_GetSittingFeesApplicable | @MeetingId, @CommitteeId | Nothing is read until both drop-downs have a value: Submit with Committee at "- Select -" shows "Select committee name.", with Meeting No at "- Select -" "Select meeting no." (step SF2, in the page's message box); no acting user |
| spr_GetSittingFeesApplicable | SittingFeesApplicable.aspx | View_Attendance rows of committee members of that meeting and committee, plus the Member Type name from View_Committee_Member | Grid: Committee Name, Meeting No, Meeting Date / Time, Member Type, Member Name, Designation, Attendance, Sitting Fees; the Sitting Fees cell is the SittingFees of the attendance row (the amount copied when the attendance was saved, see "Where the fee amounts live") |

No fixed refusal message: with no rows the grid shows the no-record text of the session (Session["NoRecord"]). No Print,
Word or PDF.

### Sitting Fees

Controller only. The Filter card has From Date and To Date (they start as the financial year from 01-Apr containing today)
and the Report Type Individual, Designation or Consolidated; the Signatory card has Authorized Person Name and Authorized
Person Designation and the Generate Report button. The only output is a PDF; there is no View, Print or Word export on
this page.

```mermaid
sequenceDiagram
    participant Br as Browser
    participant Pg as SittingFees.aspx
    participant BL as AttendanceMgr, MemberMgr, MeetingMgr, CommitteeMemberMgr
    participant SQ as procedures
    participant PR as PDF_Reports
    participant VR as ViewReport.aspx
    Br->>Pg: Open the page, Report Type Individual
    Pg->>BL: GetAttendanceMembersByDesignId minus 1, From, To
    BL->>SQ: spr_GetAttendanceMembersByDesignId
    SQ->>Pg: Members with a total of SittingFees in the period
    Br->>Pg: Generate Report
    alt Individual
        Pg->>BL: GetMemberDTbyMemberId or the All list
        BL->>SQ: spr_GetMemberByMemberId
    else Designation
        Pg->>BL: GetAttendanceMembersByDesignId designation, From, To
    else Consolidated
        Pg->>BL: GetMeetingByFromToDate, GetCommitteeMemberList
        BL->>SQ: spr_GetMeetingByFromToDate, spr_GetCommitteeMember
    end
    Pg->>PR: Tamil and Hindi check
    Pg->>PR: GenerateSittingFee Individual, Designation or Consolidated
    PR->>SQ: spr_GetTotAmtByMemberId, spr_GetAttendanceByMemberId, spr_GetMemberByMemberId or spr_GetAttendanceByMeetingId
    PR->>Pg: PDF bytes
    Pg->>VR: Session holds the PDF, pop-up ViewReport.aspx with pdf=1
    VR->>Br: PDF shown inline
```

| From | To | Data | Notes |
|---|---|---|---|
| SittingFees.aspx (Page_Load, Report Type Individual) | AttendanceMgr.GetAttendanceMembersByDesignId, spr_GetAttendanceMembersByDesignId | DesignationId (minus 1 for all), From Date, To Date | Fills Member ("- All -" has the value minus 1); one row per member with SUM of View_Attendance.SittingFees between the two dates |
| SittingFees.aspx (Individual) | MemberMgr.GetMemberDTbyMemberId, spr_GetMemberByMemberId | MemberId | One member chosen; "- All -" uses the list of the row above |
| SittingFees.aspx (Designation) | DesignationMgr.GetDesignationList, spr_GetDesignation; then spr_GetAttendanceMembersByDesignId | active designations only; DesignationId | The Designation list starts at "- Select -" and the Generate Report button is hidden until a designation is chosen |
| SittingFees.aspx (Consolidated) | CommitteeMgr.GetCommitteeList, spr_GetCommittee; MeetingMgr.GetMeetingByFromToDate, spr_GetMeetingByFromToDate; CommitteeMemberMgr.GetCommitteeMemberList, spr_GetCommitteeMember | active committees only; CommitteeId (minus 1 for all), From, To; none | The meetings of the committee between the two dates; the members are the distinct members of every tagging row, whatever the committee chosen |
| PDF_Reports.GenerateSittingFeeIndividual | spr_GetTotAmtByMemberId, spr_GetMemberByMemberId, spr_GetAttendanceByMemberId | MemberId, From, To | A certificate and a table for each member whose total is not zero; the committee table and the board table come from the attendance rows of committee members in the period, split by the Board flag of the committee; null (no document) when no member has a fee |
| PDF_Reports.GenerateSittingFeeDesignation | none further | The rows read above | One table, one row per member with the TOTAMT, and a TOTAL; a letter to the Chief Manager, Accounts Department |
| PDF_Reports.GenerateSittingFeeConsolidated | spr_GetAttendanceByMeetingId | MeetingId, the committee-member group | One row per meeting, one column per member; the cell is the SittingFees of the member's attendance row for that meeting, or "-" when the member has none; A4 landscape |
| SittingFees.aspx | ViewReport.aspx | Session["ReportPdf"], Session["ReportPdfName"] | Pop-up with pdf=1; the PDF is built in memory; two pop-ups of one session at once: the last built wins |

Refusals (since step SX4 in the page's message block, HTML-encoded, with the same texts; before: JavaScript alerts;
nothing stored): Designation not chosen: "Please select Designation Name."; a period of two
financial years, Individual and Designation only, checked before anything is read (step SF2): "Choose From Date and To
Date within one financial year (1 April to 31 March). Nothing was generated."; no member, no meeting or no fee in the
period: "No such record found"; Tamil or Hindi text in a member, designation, committee, place,
meeting number, signatory or organisation detail that the PDF would print: "Tamil or Hindi text cannot be printed
correctly in a PDF; Sitting Fees has no Word export, so this report cannot be made." (Individual:
PDF_Reports.SittingFeeIndividualHasIndicText, which reads the same members, committees and places as the certificate).
Any other exception goes to the error page. Since step SX4 the two dates are read with Common.TryReadDate: a date that is
not a date gives "[From Date / To Date] is not a valid date, so no report was made. Pick the date with the calendar
button." (for the Member list: "..., so the Member list was not read. ..."). With Individual the Member list is read
again when a date changes (AutoPostBack); a chosen member who is no longer listed gives "[name] has no sitting fee from
[date] to [date], so the Member list shows - All - instead.". Session["ViewReportKind"] is removed when the PDF is stored.

#### Where the fee amounts live

| What | Where | Written by | Read by |
|---|---|---|---|
| Whether a fee applies and the fee of a member on a committee | Committee_Member.IsFeeApplicable (int) and Committee_Member.ApplicableFee (decimal 18,2) | spr_AddEditCommitteeMember (Master/CommitteeMember.aspx.cs, tagging) | View_Committee_Member; spr_UpdateAttendance |
| The fee of a member at one meeting | Attendance.SittingFees (decimal 18,2, default 0) | spr_UpdateAttendance (Master/Attendance.aspx.cs): the fee is Committee_Member.ApplicableFee when the member is marked present, otherwise 0; it is copied when the attendance is saved, not read live | View_Attendance (column SittingFees), through spr_GetSittingFeesApplicable, spr_GetAttendanceMembersByDesignId, spr_GetAttendanceByMemberId, spr_GetAttendanceByMeetingId and spr_GetTotAmtByMemberId |

Every Sitting Fees amount on both pages therefore comes from Attendance.SittingFees; Committee_Member.ApplicableFee
reaches a report only through the copy made at the attendance save. The recorded weaknesses of this path (the fee
copied although the "fee applicable" choice is off, the fee saved as a whole number, the attendance save failing in one
tagging case, the copy not following a later change of the fee, and the differences between the
Individual certificate and its tables) are listed in [Database/README.md](../../../Database/README.md), section "Known
items for later steps", the Step SF1 rows; they are not repeated here.

Drawn from: BMMS/Report/SittingFees.aspx(.cs), SittingFeesApplicable.aspx(.cs), BMMSBAL/PDF_Reports.cs
(SittingFeeIndividualHasIndicText, GenerateSittingFeeIndividual, BindSitFeeTable, GenerateSittingFeeDesignation,
GenerateSittingFeeConsolidated), BMMSBAL/PdfFonts.cs, the catalog modules of the procedures named, columns.txt
(Attendance, Committee_Member), Database/README.md (Step SF1).

### Notice, Send Mail, Audit Trail and Governance Matrix

| Page | Role scope | What it is | Where it is written |
|---|---|---|---|
| Report/Notice.aspx | PageAccess.xml: controller; RequireRole("controller") in Page_Load (SP3a) | The meeting notice: Create PDF (opens ViewReport.aspx with pdf=1; the Tamil and Hindi message there ends "use Send Mail.") and Send Mail to the members of the meeting | The notice and its content: [07-Meeting.md](07-Meeting.md); the send through Mail_Mgr.SendWebEmail: [14-Mail-Sending.md](14-Mail-Sending.md) |
| Report/SendMail.aspx | PageAccess.xml: controller; RequireRole("controller") in Page_Load (SP3a) | A free mail with an optional attachment | [14-Mail-Sending.md](14-Mail-Sending.md) |
| Report/AuditTrail.aspx | PageAccess.xml: admin; RequireRole("admin") in the page | The audit trail | [11-Audit-Trail.md](11-Audit-Trail.md) |
| Report/GovernanceMatrix.aspx | PageAccess.xml: admin and controller; RequireRole("admin", "controller") in the page | The Governance Matrix and its change log | [15-Governance-Matrix.md](15-Governance-Matrix.md) |

## Refusal paths

| Where | When | What happens |
|---|---|---|
| Reports.aspx Page_Load | rc missing or not one of the four codes | PageAccessModule.RefuseRequest("unknown report code"): DENIED-PAGE in the log, "Access denied" |
| Reports.aspx Page_Load | rc=minutes: role not controller, manager or mgmt; another rc: role not controller or manager | RequireRole refuses: "Access denied" |
| Followup.aspx Page_Load | fc not followup or summary; role not controller or mgmt | "Access denied" |
| Followup.aspx Page_Load | Session role mgmt but the database role could not be read | RefuseRequest("role could not be read for the Management path") |
| ViewReport.aspx Page_Load | Database or session role mgmt, and ViewReportKind missing, empty or not minutes, followup or summary, or ?pdf=1 | RefuseRequest("report kind not allowed for the role") |
| ViewReport.aspx Page_Load (after the check above) | No stored report: Session["ViewReport"] null or empty (opened by address, or the session ended), or the Export to Pdf or Export to Word postback with none | Not a refusal: HTTP 200, a page that says "The report is no longer available. Close this window and click Generate again.", no error-log entry, the request ends (step RA1c1). Page_Load answers first; the two export handlers check again |
| FollowupActionTaken.aspx Page_Load and Generate Report handler | Role in the database not controller (a Manager, for example) | RequireRole refuses: "Access denied" (RA1c2) |
| FollowupActionTaken.aspx Generate Report | The same input checks as Submit fail (committee, meeting or ranges), or no rows | The check message or the no-record message; no report is stored |
| spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus | Reason 8: acting user missing, 0 or inactive (spr_GetMinutesReportAllStatus since step 73 also the system account) | No rows; the page shows "Your session is no longer valid. Please log in again." |
| The same procedures | Reason 4: role not controller or mgmt | No rows; "You are not allowed to see this report." |
| spr_GetFollowupReport (Followup.aspx: View, Generate, Export) | Reason 8: acting user missing, 0, inactive or the system account; Reason 4: role not controller or mgmt | No rows, no grid; the same two messages (FU2b; before, only Management's path had them) |
| spr_GetFollowupByDepartmentReport (FollowupActionTaken.aspx: the grid, the subject lists, Generate Report, the check of Submit) | Reason 8 as above; Reason 4: every role but the Controller, Management included | No rows, no grid, the subject lists disabled; the same two messages (FU2b) |
| spr_GetAgendaReport, spr_GetMinutesReportByUser, spr_GetReportSubjectNos (UD1c) | Reason 8: acting user missing, inactive or the system account; Reason 4: another role (spr_GetReportSubjectNos allows controller, mgmt and manager; the other two controller and manager), or a Manager's department that is not one of fn_ManagerDepartments | No rows; "Your session is no longer valid. Please log in again." or "You are not allowed to see this report."; for the subject number lists the two lists are disabled |
| spr_GetManagerDepartments (UD1c) | Reason 8 as above; Reason 4: not a Manager | No rows; the Department drop-down holds "All my departments" only, disabled, View and Generate disabled, the same two messages |
| Reports.aspx.cs (GetReportDetails), spr_GetAgendaReport (SX9) | A Sort by value outside the fixed list (the page's map); in the procedure @SortBy not 1 to 4 or NULL, after Reasons 8 and 4 | Reason 47, no rows, no call when the page refuses it; "This sort order is not available. Choose one from the Sort by list and try again." |
| Agenda Approval, Attendance Details, Committee Master, Committee Member, Meeting Calendar, Meeting Master, Sitting Fees, Sitting Fees Applicable (WF2e2) | A role other than controller | Refused by PageAccessModule only ("Access denied"); the pages and their procedures have no Reason codes (see "Role scope of the eight pages") |
| Attendance Details View (WF2e2) | Committee or meeting not chosen | "Select committee name." or "Select meeting no."; no procedure called |
| Agenda Approval Create PDF (WF2e2, AP2) | Meeting Time not HH:MM; no item; Tamil or Hindi text | Alert "Meeting Time must be HH:MM, for example 10:00. No PDF was made."; alert "This meeting has no agenda items."; alert "Tamil or Hindi text cannot be printed correctly in a PDF; choose View on this page." |
| Sitting Fees Generate Report (WF2e2) | Designation not chosen; nothing to print; Tamil or Hindi text | Alert "Please select Designation Name."; alert "No such record found"; alert "Tamil or Hindi text cannot be printed correctly in a PDF; Sitting Fees has no Word export, so this report cannot be made." |
| ViewReport.aspx Export to Pdf (WF2e2) | Tamil or Hindi text in the stored report HTML | No PDF; the message "Tamil or Hindi text cannot be printed correctly in a PDF; use Export to Word or Print." in the page |

Empty meeting list on the every-status path: "No meetings with minutes for this committee."

## Where each rule lives

| Rule | C# | Procedure |
|---|---|---|
| Who may open each report page | PageAccess.xml; RequireRole in Reports.aspx.cs and Followup.aspx.cs; ViewReport.aspx.cs for Management | none |
| Message when no report is stored | ViewReport.aspx.cs (NoStoredReport, SendNoReportMessage; also in the two export handlers) | none |
| Every-status path for the Controller and Management | Reports.aspx.cs (allStatus from HasRole) | spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus |
| Acting user check, Reasons 8 and 4 | ReportsMgr.ReportRefusedMessage turns them into text | The step 41 minutes procedures, spr_GetFollowupReport and spr_GetFollowupByDepartmentReport (step 49) |
| Followup and Followup Summary: the filters and the order | Followup.aspx.cs passes them; no SQL text is built in the code | spr_GetFollowupReport (ORDER BY CommitteeId, MeetingId, DepartmentId, IsConfirmed, AgendaNo, ActionItemId) |
| Followup status: the latest history row | none | fn_FollowupStatusLatest |
| Followup status: the words and lines | FollowupStatusText.Word and Line; Followup.aspx.cs (StatusCellHtml, StatusBlockHtml, the Summary column); FollowupActionTaken.aspx.cs | none |
| Minutes status on Followup and Followup Summary: by role | Followup.aspx.cs (forManagement from HasRole("mgmt")) | spr_GetFollowupReport fills MinutesStatus and MinutesStatusMark for Management only |
| The mark (F Finalised, C Confirmed, anything else Draft (not finalised)) | ReportsMgr.StatusMarkOf reads it | The three step 41 procedures |
| Status line and draft note | HTML_Report.MinutesStatusLine, DraftNote, IsDraftMark (one-cell table with border 1, because the PDF export draws a table border but not a div border) | none |
| Followup by Department: Controller only | PageAccess.xml; RequireRole in FollowupActionTaken.aspx.cs (Page_Load, Generate Report) | none |
| Followup by Department: Controller only, in the database too | as above | spr_GetFollowupByDepartmentReport (Reason 4 for every other role) |
| Followup by Department: the chosen committee's rows and the subject range | FollowupActionTaken.aspx.cs (GetFollowup parses the two numbers) | spr_GetFollowupByDepartmentReport (@CommitteeId, @SubjectNoFrom, @SubjectNoTo); the two row filters of the page are gone |
| Manager and other roles: finalised and confirmed only | Reports.aspx.cs (older path) | spr_GetMinutesReportByUser (step 54; the rows), spr_GetMinutesReportMeetings (step 22, unchanged); spr_GetMinutesReport is kept but no longer called |
| A Manager's departments for the reports | Reports.aspx.cs (LoadDepartment), DepartmentMgr (GetManagerDepartments, ManagerDepartmentText, AllMyDepartmentsText) | fn_ManagerDepartments, spr_GetManagerDepartments (step 54) |
| The scope and the department check of Agenda Summary, Agenda Details, Minutes (Manager) and Minutes Extract; the subject number lists | ReportsMgr (calls only; no SQL text); Reports.aspx.cs (reportReason) | spr_GetAgendaReport, spr_GetMinutesReportByUser, spr_GetReportSubjectNos (step 54) |
| Only items approved by the Controller with a Subject No, in Agenda Summary, Agenda Details, Minutes and Minutes Extract (SX9) | none in the code (the page hides no row) | spr_GetAgendaReport, spr_GetMinutesReportByUser, spr_GetMinutesReportAllStatus (step 73: AgendaStatusCode 'ACA' and SubjectNo greater than 0) |
| The order of the four reports and the Sort by of Agenda Summary and Agenda Details (SX9) | Reports.aspx (ddlSortBy), Reports.aspx.cs (GetReportDetails), ReportsMgr.TryGetReportSort (the fixed map); the grid has no heading sort | spr_GetAgendaReport (@SortBy, ORDER BY), spr_GetMinutesReportByUser and spr_GetMinutesReportAllStatus (Subject No order) |
| Who may open the eight other report pages (WF2e2) | PageAccess.xml and RequireRole("controller") in each page (SP3a) | none |
| No PDF for Tamil or Hindi text (WF2e2) | PdfFonts.HasIndicText, OrganisationHasIndicText, IndicTextMessageFor; called by ViewReport.aspx.cs (Export to Pdf), Reports.aspx.cs (agenda codes), AgendaApproval.aspx.cs, SittingFees.aspx.cs, Notice.aspx.cs, PDF_Reports.SittingFeeIndividualHasIndicText | none |
| Sitting Fees amounts (WF2e2) | PDF_Reports (the three generators), SittingFees.aspx.cs, SittingFeesApplicable.aspx.cs | spr_UpdateAttendance (copies the fee), spr_GetSittingFeesApplicable, spr_GetAttendanceMembersByDesignId, spr_GetAttendanceByMemberId, spr_GetAttendanceByMeetingId, spr_GetTotAmtByMemberId |
| Every item in the Agenda Approval PDF, in Agenda No order, and the Meeting Time as HH:MM (AP2; AP1 printed the approved items only) | AgendaApproval.aspx.cs (CreatePDF, SortByAgendaNo, TryNormaliseTime); the time mask in AgendaApproval.aspx | none (spr_GetAgendaByMeetingId returns every item) |

## Tables read and written

None written (also by the eight pages of WF2e2). Those pages read: Committee Master, Sitting Fees and Sitting Fees
Applicable the Committee table (and SysCodeSetting for the status name), Committee Member View_Committee_Member (Committee,
Committee_Member, Member, Designation, Member_Type), Meeting Master, Meeting Calendar, Attendance Details and Agenda
Approval View_Meeting (Meeting, Committee, and Member and Designation for the chairman), Sitting Fees View_Attendance
(Attendance, Member, Designation, Meeting, Committee), View_Member (Member, Designation, State_Master), View_Meeting and
View_Committee_Member, Agenda Approval View_Agenda (Agenda, Committee, Meeting, Subject_Type, Agenda_Status, Department)
and Users. The Status drop-down of Committee Master reads the active rows of SysCodeSetting for the main code Status,
ordered by display order (spr_GetSysCodeSetting). Since step 49, Followup, Followup Summary and Followup by Department read View_Action_Item, Meeting
(Followup, for the minutes status), Action_Item_Status_History and Users (the user who acted) through
fn_FollowupStatusLatest, and Users and Roles for the acting user's role; they write nothing. The three step 41
procedures read the views View_Minute (minutes rows), View_Meeting (meetings) and
View_Action_Item (follow-up rows), and Users and Roles for the acting user's role. Since step 54 the agenda and minutes
report procedures read View_Agenda (spr_GetAgendaReport), View_Minute and Meeting (spr_GetMinutesReportByUser,
spr_GetReportSubjectNos), Users and Roles for the acting user, and fn_ManagerDepartments (Users, Department, User_Department
by fn_DepartmentManagers); spr_GetManagerDepartments reads Users, Roles and Department; none writes. PageAccessModule
reads the user once per request through spr_GetUserAccessState (View_Users; step 51, BMMS/PageAccessModule.cs,
ReadAccessState, called from OnPostAcquireRequestState) and RequireRole and HasRole reuse that read (ReadDatabaseRole);
UserMgr.GetUserDataTableByUserId is the fallback only, for a request the module did not check. The tables of the other
report pages are in "The other report pages (step WF2e2)".

## Drawn from

BMMS/Report/Reports.aspx.cs, Followup.aspx.cs, ViewReport.aspx.cs, BMMS/PageAccessModule.cs,
BMMS/XML/PageAccess.xml, BMMSBAL/ReportsMgr.cs, BMMSBAL/HTML_Report.cs, BMMSDAL/MinutesDB.cs,
BMMSDAL/ActionItemDB.cs, Database/BMMS-Fix-ReportAccess-Step41.sql (header and first procedure),
Database/BMMS-Test-ReportAccess-Step41.sql (header), Database/README.md (section RA1b); for step 54: Database/BMMS-Fix-ManagerScope-Step54.sql,
BMMS/Report/Reports.aspx.cs (diff), BMMSBAL/ReportsMgr.cs and DepartmentMgr.cs, BMMSDAL/MinutesDB.cs, Database/README.md (section Step UD1c); for step WF2e2: the
files listed under Verified against (BMMS/Report pages, BMMSBAL/PdfFonts.cs and PDF_Reports.cs, BMMS/PageAccessModule.cs, the catalog of BMMS_Test at step 57).
