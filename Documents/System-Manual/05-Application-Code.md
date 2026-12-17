# Application Code

- Title: Application Code
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX12 (code only: the new section "The print header (step SX12)"; the Governance Matrix PDF, the report window's Word export, the PDFUtilities, ReportHeader and OrganisationDetails rows); SX11 (database step 74 and code: the new section "Inactive department or designation in User Master (step SX11)"); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX8 (database step 72 and code: the new section "Master order, Member Type Code and the backup folder (step SX8)"; the Sql_Backup_Mgr row); SX7 (database step 71 and code: the new section "Procedure fixes on the pages (step SX7)"; the Dashboard action item texts; the mail-failure row of Agenda Finalize; the SX3 Agenda Finalisation bullet annotated); SX5 (code only: the section "Code and test tidy (step SX5)"; the CommonDB errors bullet; three rows of "Known limitations in the code" closed or changed; the AppSettings.xml sentence); SX4 (code only: the section "Report pages (step SX4)"; the paragraph on the page titles); SX3 (code only: the section "Agenda, minutes and followup pages (step SX3)"); SX2 (code only: the section "Forms, confirmations and admin pages (step SX2)"; one sentence in the UI3b section); SX1 (code only: the Validation.js stamp, GridDelete.FailedMessage and the Member Type tooltip, the delete_msg readers); AP2 (the purpose of AgendaApproval.aspx); PS1 (the Dashboard alerts: the opened alert and Remove from my list with the step 69 results; the change record); MD1 (the new section "Delete greyed on a row in use (MD1)"; the GridDelete bullet of Common.cs); RA2 (the page table: Member, Committee, CommitteeMember, Meeting, MeetingMember and Attendance for the controller only); SP3b1 (PageAccessModule: the requests for a file under Files; the table row on files under ~/Files); SP3a (PageAccessModule: one mode, fail closed when the policy cannot be read, RequireRole on every page with a role list; the Error/TestPage.aspx bullet without LogOnly); SP2 (code: the version stamp on AsyncPostBackError.js (AssetVersion.StampScript); Common.cs (EncryptVal removed); Mail_Mgr (EnableSsl); Sql_Backup_Mgr (folder, engine edition); the error-handling table and diagram (the request-validation answer, the Release customErrors fallback); the encoded labels; the class wb-field-check); SP1 (the sign-in: the AppSettings keys read through Common, the failure text, the session keys set at login); UI3d (code only: the new section "The report grids in the list card and the readonly report date boxes (step UI3d)", the two bullets on `.wb-page-fit` and the inline grids of the UI2b section); TM1 (code only: the Main.Master and MenuUserControl.ascx rows, the section "Stylesheet version stamp (step UN6e)", now the stylesheets and the menu script); UI3c (code only: the new section "Update Minutes at 125 % zoom, the Dashboard panels, the Delete confirmations and the tab titles (step UI3c)", the tab-title paragraph of "Pages and master pages" and the InitSetup cell of System Settings); UI3b (code only: the new section "The old-look pages in the Workbench look and the Backup messages (step UI3b)"); UI3a (code only: the new section "Followup in the Workbench look and the calendar pop-ups (step UI3a)": the list card, the Status column, the panels with wb-dialog and wb-actions-flush, wb-hint, the date boxes, the message focus, the removed onclick lines, the CAL1 rule; notes in the UN6d, FU3 and MF1 sections on the removed classes wb-followup-row and wb-followup-popup, the class wb-followup-reopen-hint renamed wb-hint, and the removed MinutesFinalizeValidation); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); LR1 (the LogRetention row of the BMMSBAL table, Utilities.cs, the page access log file name and its clean-up in "PageAccessModule", "Utilities.WriteErrorLog and the log file", the file name in "Pages in no menu and the unlisted page"); SF2 (the PDF_Reports row of the BMMSBAL table: the financial-year label and the one-year rule); WF2f (documents only: the reason Export to Pdf is refused for Tamil or Hindi text, in the Report folder paragraph on the PDF border and in the To confirm list; BMMSBAL/PdfFonts.cs and BMMS/Report/ViewReport.aspx.cs read); FU3 (the new section "Update Minutes: one transaction and a confirmed followup (step FU3)" before the MF1 section; the CommonDB table: the transaction overload of GetDataTable and OpenConnection; the MinutesMgr and MinutesDB mentions); WF2c (documents only: the roles of Report/Followup.aspx and Report/Reports.aspx; the MeetingSummary.ascx row; the RequireRole bullet; the GoToErrPage call-site count; the Session_End line of the known limitations; the new paragraph on the step 52 (MR1) changes in MeetingMgr.cs and UserMgr.cs after "Area classes"); AF1 (the new section "The meeting lists and the Agenda Finalize confirm (step AF1)"; the MF1 paragraph on the list read again after Finalize or Confirm); AD1 (the UI2b report-pages paragraph in the Report folder section: one paragraph on the Attendance Details View button); UI2b (the Report folder paragraph and table notes, the new section "The report filter pages in the Workbench look (step UI2b)": the PageSettings.xml entries, the rule on XML comments, the classes wb-page-fit and wb-filter-meetno; the page title paragraph); MF1 (the new section "The Minutes Items list on Finalize Minutes and Minutes Confirmation (step MF1)"; the Master folder paragraph on the three pages: the confirm texts); AZ1 (the WordUtilities row; the DocToString row removed); UI2a (the Master folder: the Followup page paragraph, the new paragraph on Agenda Finalize, Finalize Minutes and Minutes Confirmation, the page title paragraph); GM1a (the Report folder now has 16 pages with GovernanceMatrix.aspx; the Department row of the area classes and the new GovernanceMgr row; the new bullets "RolesForPage" in "PageAccessModule" and the new section "The Governance Matrix page (step GM1a)"); IU1 (the table of mail failure messages: the Meeting, Committee and ResetPassword rows); RA1d (the Default.aspx row, "Set at login", "Cleared at logout", the keys table row DepartmentSet and the bullets of "PageAccessModule": the session check, the log, the cleaning of logged values); UN6e (the new sections "Lists are not kept in ViewState (step UN6e)" and "Stylesheet version stamp (step UN6e)", the Action Items paragraph of "The Dashboard Alerts and Action Items cards (step UN6c1)" and the Ctrl+F5 sentence and the list sentence of "The Action Item Details panel and the Followup page saves (step UN6d)"); FU2b (the new section "The Followup reports (step FU2b)" and the Followup by Department note in "Pages in no menu and the unlisted page"); FU2a ("The Action Item Details panel and the Followup page saves (step UN6d)": the new FU2a paragraph on FollowupStatusText, the panel mode, the status line, the Reopened chip); FU1 ("The Action Item Details panel and the Followup page saves (step UN6d)": the Followup page bullets, the FU1 bullets for the list, Submit and Reopen); UN6d ("The Action Item Details panel and the Followup page saves (step UN6d)", the Followup.aspx row, the Dashboard Action Items paragraph note); UN6c2b ("The Dashboard summary cards and the Committee filter (step UN6c2b)"); UN6c2a ("The Dashboard My approvals panel, Waiting for me and the approval buttons (step UN6c2a)" and the layout line of "The Dashboard Meetings card (step UN6b)"); UN6c1 (the Main.Master row and paragraph, "The Dashboard Alerts and Action Items cards (step UN6c1)"); UN6b (the Dashboard rows, the user control row, "The Dashboard Meetings card (step UN6b)" and the code with no caller); the rest RA1c2
- Commit: 7748cbc
- Last updated by: SX12, based on 7748cbc (one section, two sentences, three table rows); SX11, based on 469651e (one section); SX10, based on 7dd5b74 (the quoted message texts); SX8, based on 304cf8b (one section, one table row); SX7, based on 264c608 (one section, two sentences, one table row); SX5, based on 6d3f579 (one section, two bullets, three table rows); SX4, based on db44202 (one section, one paragraph); SX3, based on bb500ff (one section); SX2, based on 06dc583 (the parts named under Applies to); SX1, based on 7f10511 (the parts named under Applies to); AP2, based on fb66a9a (one table row); PS1, based on c3a45bb (two bullets); MD1, based on a8d8ab4 (the parts named under Applies to); RA2, based on 24dfa31 (six table rows); SP3b1, based on 9c05a7a (one bullet of PageAccessModule, one table row); SP3a, based on 7a0999a (the parts named under Applies to); SP2, based on a18336e (the parts named under Applies to); SP1, based on 86bdaf8 (three sentences on the sign-in and one table cell); UI3d, based on 565e296 (the parts named under Applies to); TM1, based on 9f99ebf (the parts named under Applies to); UI3c, based on 26471a2 (the parts named under Applies to); UI3b, based on f8c38e5 (the new section); UI3a, based on 0348409 (the new section and the four notes); RN1, based on 59d93af (the role name and code); LR1, based on 32a068b (the parts named under Applies to); SF2, based on 1e1495a (the PDF_Reports row); WF2f, based on 3cd5e12 (the Tamil and Hindi PDF reason; the rest of the chapter keeps the verification of the steps named below); FU3, based on ae9fbb8 (the new FU3 section, the CommonDB table rows and the MinutesDB and MinutesMgr mentions; the rest of the chapter keeps the verification of the steps named below); WF2c, based on 3172059 (the items named in Applies to; the rest of the chapter keeps the verification of the steps named below); AF1, based on be23b24 (the new AF1 section and one MF1 sentence; the rest of the chapter keeps the verification of the steps named below); AD1, based on 4f9aae0 (the Attendance Details sentence after the UI2b report-pages paragraph; the rest of the chapter keeps the verification of the steps named below); UI2b, based on 29c6de3 (the Report folder paragraph and notes, the new UI2b section, the page title paragraph); MF1, based on 00b6062 (the new MF1 section and the note in the UI2a paragraph; the rest of the chapter keeps the verification of the steps named below); AZ1, based on 00838ed (the WordUtilities row, the DocToString row removed; the Commit field above still names the commit of UI2a for the rest of the chapter); UI2a, based on 3744571 (the Followup page paragraph, the paragraph on the three other pages, the page title paragraph); GM1a, based on 32c619d (the Report folder table, the area classes, the PageAccessModule bullet and the new GovernanceMatrix section; the rest of the chapter was last updated by IU1 and RA1d)
- Status: Draft
- Verified against: for SX12: the step's diff (git diff of 7748cbc against the working tree) with the new BMMSBAL/ReportHeader.cs, and Database/README.md section Step SX12; for SX11: the step's diff (git diff of 469651e against the working tree: BMMS/Master/User.aspx.cs, Designation.aspx.cs, BMMSBAL/MeetingMgr.cs, DepartmentMgr.cs, UserMgr.cs, BMMSDAL/DepartmentDB.cs) and Database/README.md section Step SX11; for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX8: the step's diff (git diff of 304cf8b against the working tree: BMMS/Master/Department, SubjectType, MemberType, SystemSettings (.aspx, .aspx.cs, .designer.cs) and BackupDatabase.aspx.cs, BMMS/Global.asax.cs, BMMS/JScript/Validation.js, BMMS/CSS/bmms-workbench.css, BMMSBAL/Common.cs (GridMove), MeetingMgr.cs, DepartmentMgr.cs, SubjectTypeMgr.cs, MemberTypeMgr.cs, Sql_Backup_Mgr.cs, Utilities.cs, BMMSDAL/DepartmentDB.cs, SubjectTypeDB.cs, MemberTypeDB.cs, UtilitiesDB.cs), Database/README.md section Step SX8; for SX7: git diff against 264c608 of BMMS/DashBoard/DashBoard.aspx.cs, BMMS/Master (AgendaFinalization.aspx.cs, Attendance.aspx.cs, CommitteeMember.aspx.cs, MinutesConfirmation.aspx.cs, MinutesUpdate.aspx), BMMS/Report/Followup.aspx.cs, BMMSBAL (AgendaMgr.cs, MeetingMgr.cs) and BMMSDAL (AgendaDB.cs, MinutesDB.cs), Database/README.md section Step SX7; for SX5: git diff against 6d3f579 of the 17 Master and 3 Report code-behinds, BMMS/Global.asax.cs, BMMSBAL (Common, Sql_Backup_Mgr and the four Mgr classes), BMMSDAL; the path cases run against the built BMMSBAL.dll; for SX4: git diff against db44202 of BMMS/Report/AgendaApproval, Notice, SittingFees, SittingFeesApplicable, Reports, Followup, FollowupActionTaken, AuditTrail, MeetingCalendar and CommitteeMember pages, the title-only report pages, BMMS/XML/PageSettings.xml, BMMS/CSS/bmms-workbench.css, BMMSBAL/Common.cs and PDFUtilities.cs; BMMSBAL/Mail_Mgr.cs and the sort helper Utilities.GridViewDataTableSorting read; Database/README.md section Step SX4; for SX3: git diff against bb500ff of BMMS/Master/Agenda, AgendaFinalization, MinutesUpdate, MinutesConfirmation, MinutesFinalization, Followup and User pages, BMMS/DashBoard/DashBoard.aspx(.cs), BMMSBAL/AgendaMgr.cs, AgendaMail.cs and MeetingMgr.cs, Database/README.md section Step SX3 and the owner's tests of 2026-12-12 on BMMS_Test; for SX2: git diff against 06dc583 of the eleven Master pages, BMMS/Master/ResetPassword, BackupDatabase, SystemSettings, Member, BMMS/Report/AuditTrail, BMMS/DashBoard/DashBoard.aspx.cs, BMMS/Master/Agenda.aspx.cs, BMMS/RichTextEditor.cs, BMMS/CSS/bmms-workbench.css and BMMSBAL/Common.cs; for SX1: git diff against 7f10511 of BMMS/MasterPage/Main.Master.cs, MainNoMenu.Master.cs, BMMS/Default.aspx.cs, BMMS/JScript/Validation.js, BMMSBAL/Common.cs and the Master pages; the tester run 2026-12-11_232804 (page-assets); for AP2: BMMS/Report/AgendaApproval.aspx.cs (git diff against fb66a9a); for PS1: BMMS/DashBoard/DashBoard.aspx.cs (git diff against c3a45bb); for MD1: git diff against a8d8ab4 of BMMSBAL/Common.cs (GridDelete), CommitteeMemberMgr.cs, MeetingMgr.cs, BMMSDAL/CommitteeMemberDB.cs, MeetingDB.cs and the nine Master pages (RowDataBound, help line); for RA2: git diff against 24dfa31 of BMMS/XML/PageAccess.xml and the six Master pages (RequireRole), Database/README.md (section Step RA2); for SP3b1: git diff against 9c05a7a of BMMS/PageAccessModule.cs (IsFilesRequest, CheckFileRequest) and BMMS/Web.config; for SP3a: git diff against 7a0999a of BMMS/PageAccessModule.cs (class comment, fail-closed branches, GetPolicy, LoadPolicy) and BMMS/XML/PageAccess.xml (header comment); the first RequireRole call of each page (Grep of BMMS/*.cs); for SP2: git diff against a18336e of BMMS/AssetVersion.cs, BMMS/MasterPage/Main.Master.cs, MainNoMenu.Master.cs, BMMS/Default.aspx.cs, BMMS/Global.asax.cs, BMMS/JScript/AsyncPostBackError.js, BMMSBAL/Common.cs, Mail_Mgr.cs, Sql_Backup_Mgr.cs, Utilities.cs, BMMS/CSS/bmms-workbench.css, BMMS/Master/SMTPServerConfig.aspx and Committee.aspx; Database/README.md (section Step SP2);
  for SP1: git diff against 86bdaf8 of BMMS/Default.aspx.cs and BMMSBAL/Common.cs; for TM2: the step's diff (git diff of f7cf5bb against the working tree: BMMS/JScript/bmms-menu-touch.js, the isTouch() change and the header comment), Database/README.md section Step TM2, the build checks, the reviewer records, the tester runs 2026-12-08_110644, 2026-12-08_110729 and 2026-12-08_111023 and the owner's tests of 2026-12-08 (the MenuUserControl.ascx row and the version stamp section still hold); for UI3d: the step's diff (git diff of 565e296 against the working tree), Database/README.md section Step UI3d, the build checks, the reviewer records, the UI3d proofs, the tester runs 2026-12-07_151608 and 2026-12-07_174624 (the re-run) and the owner's tests of 2026-12-07 on BMMS_Test; for TM1: the step's diff (git diff of 9f99ebf against the working tree, with the new BMMS/JScript/bmms-menu-touch.js read in full), Database/README.md section Step TM1, the build checks, the reviewer records, the tester runs 2026-12-05_134917 and 2026-12-05_143432 and the owner's tests of 2026-12-07; for UI3c: the step's diff (git diff of 26471a2 against the working tree), Database/README.md section Step UI3c, the build checks, the reviewer records, the tester run 2026-12-05_120504 and the owner's tests of 2026-12-05 on BMMS_Test; for UI3b: the step's diff (git diff of f8c38e5 against the working tree), Database/README.md section Step UI3b, the build checks, the reviewer records, the tester runs 2026-12-04_180651 and 2026-12-04_182039 and the owner's tests of 2026-12-04 on BMMS_Test; for UI3a: the step's diff (git diff of 0348409 against the working tree), Database/README.md section Step UI3a, the build checks, the reviewer records, the tester run 2026-12-04_164113 and the owner's tests of 2026-12-04 on BMMS_Test; for LR1: BMMSBAL/LogRetention.cs (read in full), git diff of BMMSBAL/Utilities.cs, BMMSDAL/UtilitiesDB.cs, BMMS/PageAccessModule.cs, BMMS/Global.asax.cs and BMMS/Master/SystemSettings.aspx.cs; for SF2: git diff of BMMSBAL/PDF_Reports.cs (region FinancialYear) and BMMS/Report/SittingFees.aspx.cs (RefusedTwoFinancialYears); for WF2f: BMMSBAL/PdfFonts.cs (header comment, IndicTextMessage, IndicTextMessageFor, HasIndicText) and BMMS/Report/ViewReport.aspx.cs (the export handler); for step FU3: git diff of BMMS/Master/MinutesUpdate.aspx and .aspx.cs, BMMSBAL/MinutesMgr.cs, MeetingMgr.cs, BMMSDAL/MinutesDB.cs and CommonDB.cs (read in full), Database/README.md (section Step FU3), the build, tester and owner results as given; the MinutesDB count of the table "The *DB classes" recounted by Grep of BMMSDAL/MinutesDB.cs (12); for WF2c at 3172059: BMMS/XML/PageAccess.xml (the Report/ entries), BMMS/Report/Reports.aspx.cs and ViewReport.aspx.cs (the mgmt lines), BMMS/UserControl/MeetingSummary.ascx and .ascx.cs (divSummaryCards), BMMS/PageAccessModule.cs (ReadDatabaseRole and its comment), BMMS/Global.asax.cs (Session_End), a Grep of .cs files for GoToErrPage( and for Convert.ToInt16, BMMSBAL/MeetingMgr.cs (DecisionAfterMeetingDate, its message, RefusalMessage) and BMMSBAL/UserMgr.cs (LastManagerMessage, DepartmentCounts, Items), Documents/Audit/DA-20261119-5f8c4fe/Drift-Register.md and Gap-Register.md (DA-G-038, DA-G-043); for step AF1: git diff HEAD (be23b24) of BMMSBAL/MeetingMgr.cs, BMMS/Master/AgendaFinalization.aspx.cs, MinutesFinalization.aspx.cs and MinutesConfirmation.aspx.cs (read), Database/README.md (section Step AF1 and Known items), the owner's tests and the tester run 2026-11-27_234318 as given; for step AD1: git diff HEAD (4f9aae0) of BMMS/Report/AttendanceDetails.aspx and .aspx.cs (read), the owner's tests and the tester run 2026-11-27_222326 as given; for step UI2b: git diff HEAD (29c6de3) of the 13 pages in BMMS/Report and BMMS/Master/Followup.aspx (markup read), BMMS/Report/Reports.aspx.cs and Followup.aspx.cs (diff), BMMS/XML/PageSettings.xml and BMMS/CSS/bmms-workbench.css (diff), BMMSBAL/Common.cs (InitSetup read), Database/README.md (Known items of UI2b), the build, tester and owner results as given; for step MF1: git diff HEAD (00b6062) of BMMS/Master/MinutesFinalization.aspx, .aspx.cs and .aspx.designer.cs, MinutesConfirmation.aspx, .aspx.cs and .aspx.designer.cs (the new code read in full), BMMSBAL/HtmlCleaner.cs and MinutesMgr.cs (the new code read in full), BMMS/CSS/bmms-workbench.css, BMMSBAL/MeetingMgr.cs (MinutesNotUpdatedMessage), Database/README.md (section Step MF1 and Known items), the tester and owner results as given; for step AZ1: git diff HEAD of BMMSBAL/WordUtilities.cs and the deleted BMMSBAL/DocToString.cs, Database/README.md (section Step AZ1); for step UI2a: git diff HEAD (3744571) of BMMS/Master/AgendaFinalization.aspx, MinutesFinalization.aspx, MinutesConfirmation.aspx (button and title lines), Followup.aspx and BMMS/XML/PageSettings.xml, Database/README.md (Known items of UI2a), the test results as given; for step GM1a: BMMS/Report/GovernanceMatrix.aspx and .aspx.cs, BMMSBAL/GovernanceMgr.cs (read in full), BMMS/PageAccessModule.cs (diff: RolesForPage), BMMS/UserControl/MenuUserControl.ascx, BMMS/XML/PageAccess.xml and PageSettings.xml (diff), BMMS/Master/Department.aspx.cs, BMMSBAL/DepartmentMgr.cs and BMMSDAL/DepartmentDB.cs (diff), Database/README.md (section Step GM1a); BMMSDAL/GovernanceDB.cs and BMMS/CSS/bmms-workbench.css only listed by the diff stat; for step IU1: BMMS/Master/Meeting.aspx.cs, Committee.aspx.cs and ResetPassword.aspx.cs (diff: the message constants only); for step RA1d: BMMS/PageAccessModule.cs, BMMS/Default.aspx.cs and BMMS/Global.asax.cs (diff), BMMSBAL/UserMgr.cs and BMMSDAL/UserDB.cs (diff), Database/README.md (section Step RA1d), Tests/packs/session-check/README.md;
  for step UN6e: BMMS/AssetVersion.cs (read in full), BMMS/DashBoard/DashBoard.aspx.cs, BMMS/MasterPage/Main.Master.cs, MainNoMenu.Master.cs, BMMS/Default.aspx.cs, BMMS/Master/Committee.aspx and BMMS.csproj (diff), Database/README.md (section Step UN6e and its Known items), Tests/packs/page-assets/README.md, the owner's tests and the tester run 2026-11-18_123549 as given; the .aspx changes of Agenda, MinutesUpdate and Meeting were taken from Database/README.md, not read in the diff; for step FU2b: git diff c4300b5 of BMMS/Report/Followup.aspx(.cs), BMMS/Report/FollowupActionTaken.aspx(.cs), BMMS/Master/Followup.aspx(.cs), BMMS/FollowupStatusText.cs, BMMSBAL/ReportsMgr.cs, BMMSBAL/ActionItemMgr.cs, BMMSDAL/ActionItemDB.cs, Database/README.md (section Step FU2b and its Known items), the owner's tests as given; for step FU2a: git diff 9336d29 of BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs, BMMS/Master/Followup.aspx.cs, BMMS/BMMS.csproj and BMMS/CSS/bmms-workbench.css, BMMS/FollowupStatusText.cs (read in full), Database/README.md (section Step FU2a and its Known items), the owner's tests as given; for step FU1: BMMS/Master/Followup.aspx and Followup.aspx.cs (read in full: CanSave, Page_Load, BindFollowup, grvFollowup_RowDataBound, grvFollowup_RowCommand, the save, Submit and Reopen handlers, the script), Database/README.md (section Step FU1); and before: for step UN6d: git diff ce7358a 276e402 of BMMS/DashBoard/DashBoard.aspx and .aspx.cs, BMMS/Master/Followup.aspx and .aspx.cs, BMMSBAL/ActionItemMgr.cs, BMMSDAL/ActionItemDB.cs, BMMS/CSS/CommonHTML.css and bmms-workbench.css; Database/README.md (section Step UN6d and its Known items), the tester runs of 2026-11-15 as given; for step UN6c2b: git diff f3cbd7e~1 f3cbd7e of BMMS/DashBoard/DashBoard.aspx and .aspx.cs, BMMS/UserControl/MeetingSummary.ascx and .ascx.cs, BMMS/CSS/bmms-workbench.css, BMMSBAL/AgendaMgr.cs and ActionItemMgr.cs, BMMSDAL/AgendaDB.cs; Database/README.md (section Step UN6c2b, Known items), the tester run of 2026-11-15 as given; for step UN6c2a: BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs (diff, and BindAgendaDetails read in full), BMMS/UserControl/MeetingSummary.ascx and .ascx.cs (diff), BMMS/CSS/bmms-workbench.css (diff),
  BMMSBAL/AgendaMgr.cs and MeetingMgr.cs (diff), BMMSDAL/AgendaDB.cs and MeetingDB.cs (diff), Database/README.md (section Step UN6c2a, Known items), Tests/packs/dashboard/README.md, the tester run of 2026-11-14 as given; for step UN6c1: BMMS/DashBoard/DashBoard.aspx and DashBoard.aspx.cs (read: the Alerts and Action Items regions, the message constants, lnkSource_Click),
  BMMS/MasterPage/Main.Master.cs (alert count region), BMMSBAL/AlertMgr.cs, ActionItemMgr.cs and Common.cs (diff),
  BMMSDAL/AlertDB.cs and ActionItemDB.cs (diff), Database/README.md (section Step UN6c1); for step UN6b: BMMS/UserControl/MeetingSummary.ascx and .ascx.cs, BMMS/DashBoard/DashBoard.aspx
  (headings and column headers by Grep), DashBoard.aspx.cs (diff), BMMSBAL/MeetingMgr.cs and DepartmentMgr.cs (diff),
  BMMSDAL/MeetingDB.cs and DepartmentDB.cs (diff), Grep of .cs files for GetScheduleMeet, Database/README.md (section
  Step UN6b); and: BMMS/**/*.aspx, BMMS/MasterPage/*.Master(.cs), BMMS/UserControl/*.ascx(.cs),
  BMMS/XML/PageAccess.xml, PageSettings.xml, AppSettings.xml, ReportSettings.xml,
  BMMS/PageAccessModule.cs, BMMS/Global.asax.cs, BMMS/Default.aspx.cs, BMMS/Logout.aspx.cs,
  BMMS/Error/ErrorPage.aspx(.cs), BMMS/Report/ViewReport.aspx.cs,
  BMMS/RichTextEditor.cs, BMMS/JScript/AsyncPostBackError.js,
  BMMS/Web.config, BMMSBAL/*.cs (Common, Utilities, Mail_Mgr, AgendaMail, WordUtilities,
  Sql_Backup_Mgr, PDFUtilities, PdfFonts, HtmlCleaner, RichTextPost, RichTextLimits, SafeFileName,
  OrganisationDetails and the class lists of the other files), BMMSDAL/CommonDB.cs, ConnectDB.cs,
  UtilitiesDB.cs, MinutesDB.cs, AgendaDB.cs, Grep results over BMMS, BMMSBAL and BMMSDAL (Session
  keys, GetAppSetting, GoToErrPage, WriteErrorLog, mail messages), chapters 01 and 04 of this
  manual, and, as leads only, Documentation/Architecture/BMMS-Architecture.md section 9 and the
  "Known items for later steps" list of Database/README.md; for step RA1a: BMMS/PageAccessModule.cs
  (RequireRole), BMMS/UserControl/MenuUserControl.ascx, BMMS/XML/PageAccess.xml and the Page_Load
  of the nine pages (git diff against ea268e5); for step RA1c1: git diff against 4946500 (BMMS/Report/ViewReport.aspx.cs,
  BMMS/XML/PageAccess.xml, BMMS/BMMS.csproj, BMMS/PageAccessModule.cs), the file list of BMMS/Report
  and the Grep count of MasterPageFile in BMMS/**/*.aspx; for step RA1c2: git diff against 1db6ac6
  (BMMS/Report/FollowupActionTaken.aspx(.cs, .designer.cs), BMMS/UserControl/MenuUserControl.ascx,
  BMMS/XML/PageAccess.xml, PageSettings.xml, BMMS/BMMS.csproj, the deleted BMMS/Error/TestPage.aspx(.cs)), the Grep
  results for PDFUtilities.GenerateHTMLPdf and btnSendMail_Click in BMMS/Report and BMMSBAL
- To confirm: whether the installed site runs PageAccess.xml in Enforce mode;
  what an old address of Error/TestPage.aspx now answers;
  the size limit for uploads (no maxRequestLength is set in Web.config)

This chapter describes the code of the three projects. The layers and the request flow are in
chapter 01 and are not repeated; every procedure, its data-layer class and the Reason codes with their
messages are in chapter 04. The pages are in BMMS, the business layer in BMMSBAL and the data layer in
BMMSDAL. A Grep count is given where a number is stated, so that it can be checked again.

## Pages and master pages

BMMS holds 44 `.aspx` pages (47 before step RA1c1 removed Event Calendar and Report Print, 45 before step RA1c2 removed Error/TestPage), two master pages and two user controls. Two master pages are in
BMMS/MasterPage:

| Master page | Used by | Contents |
|---|---|---|
| Main.Master | 40 pages (every page that names a master except ChangePasswordFirst) | Header with the logo, the menu (MenuUserControl), "Alerts ([n])" link to the Dashboard (the number in its own UpdatePanel, step UN6c1; "Alerts" without a number when it cannot be read), the user's name and role (the login ID as tooltip), Change Password and Logout; the ScriptManager; the menu script JScript/bmms-menu-touch.js after the menu, with `?v=` (step TM1); the message bar for a failed UpdatePanel postback; the footer with the product line and, for Admin and Controller, "Database: [name]" |
| MainNoMenu.Master | ChangePasswordFirst.aspx | The same header without the menu and without the Alerts link |

Both masters set the page title from `Session["PageTitle"]` or, when it is not set, from the
`PageTitle` setting of AppSettings.xml, build the footer with `Common.ProductFooter`, and handle
`OnAsyncPostBackError` (see "Error handling"). Since step UN6c1 Main.Master computes the number in "Alerts ([n])"
with `AlertMgr.GetAlertCount` (spr_GetAlertCount: the unread alerts by the rule of the Dashboard's Alerts card,
the role read from the database). The number sits in its own conditional UpdatePanel; it is read in `OnPreRender`
on every full page load and not during an UpdatePanel postback, unless the page calls the public
`RefreshAlertCount()`, which reads it again and redraws it. A count that cannot be read (an error, or a Reason
other than 0) shows "Alerts" without a number and writes the error to the error log. Three pages have no master page
(Default, Logout, ViewReport). The login page has its own footer and its own
ScriptManager.

Most pages carry `Title="Untitled Page"` in the markup. The title the user sees is set at run time
by `Common.InitSetup` from XML/PageSettings.xml (title) and the `PageTitle` setting of AppSettings.xml
(prefix). `InitSetup` replaces `Session["PageTitle"]` only when it finds an entry for the page's class name, so a page
without an entry shows the title that the last page with an entry left in the
session (Attendance Details was such a page until step UI2b). Since step UI2a PageSettings.xml names Agenda Finalize ("Agenda Finalize"), Finalize Minutes ("Finalize
Minutes") and has new entries for Minutes Confirmation and Followup, so the tab title of these four pages follows the
menu names (the entries held "Agenda Finalization" and "MinutesFinalization" before). Since step UI3c `InitSetup` joins the
two parts with " - " ("BMMS - Board Minutes and Meeting Software - Followup"; before, with no separator), and
PageSettings.xml has entries for System Settings and Reset Database. The Dashboard entry keeps the key `DashBoard`
(the class name) and holds the title "Dashboard". Since step SX4 the report pages Reports, Followup, Send Mail,
Committee Master, Meeting Master and Notice carry their name in `Title=` (they held "Untitled Page"), Sitting Fees holds
"Sitting Fees" (it held "Sitting Fees Applicable"), the PageSettings titles of Meeting Member, Member Type, Update
Minutes and Subject Type have a space, and Report/CommitteeMember.aspx calls `InitSetup("CommitteeMemberReport")`, its
own entry ("Committee Member"); before, it used the entry `CommitteeMember` of the Master page. PageSettings.xml must
hold no XML comment: `InitSetup` reads `Attributes["Name"]` of every child node, and a comment node has none. The
Master pages still carry "Untitled Page" in the markup (Database/README.md, Known items).

How the tables are read:

- Roles are the `roles` attribute of the page in BMMS/XML/PageAccess.xml (`*` is every logged-in user;
  the file in the repository has mode `Enforce`). The Admin, Controller, Manager, User, Executive and
  Management roles are the codes admin, controller, manager, user, executive and mgmt.
- Purpose is taken from the menu entry in MenuUserControl.ascx, the heading of the page or its code.
- "No call" under InitSetup means that the code-behind does not call `Common.InitSetup`; such a page is still
  protected by PageAccessModule (see "Session and role handling").

### Root folder, Error and DashBoard

| Page | Purpose | Roles | Notes |
|---|---|---|---|
| Default.aspx | Login. Checks the login ID and password, opens the session, sends the user to the Dashboard, or to ChangePasswordFirst after a first sign-in with the default password | Public | No master page; `?status=inactive` shows "Your account is inactive. Contact your Admin."; `?status=changed` (step RA1d) shows "Your access has changed. Please sign in again."; any other value shows nothing |
| Logout.aspx | Records the end of the login in the access log, clears the session and returns to Default.aspx | Public | No master page; reached by the Logout button of the masters (PostBackUrl) |
| ChangePasswordFirst.aspx | "Change Password" for the first sign-in (MainNoMenu.Master) | `*` | Reached from Default.aspx only |
| DashBoard/DashBoard.aspx | Alerts, action items, committee, meeting and agenda alerts, approval of agenda items; the landing page of every role; menu entry "Home" for every role except Admin and Executive | `*` | Hosts the MeetingSummary user control; the code-behind has more than 1,000 lines. Since step UN6b the layout is cards in the grid `.wb-dash` (since step UN6c2a: Meetings three parts of four of the content width beside Alerts, the My approvals panel above them for a Controller and a Manager, Action Items below; one column at 1240 px and below); the Alerts card has two columns, "Alert" (the Source link with the alert type, committee and department below it, separated by a vertical bar with a space on each side) and "Date" (dd-MMM-yyyy with HH:mm below it; "Created on" until step UN6c1); the list behaviour, the links and the control IDs are unchanged. After a successful Approve or Reject the page calls `MeetingSummary1.Reload()` and loads the My approvals panel again (see "The Dashboard My approvals panel, Waiting for me and the approval buttons (step UN6c2a)") |
| Error/ErrorPage.aspx | The error page shown after `Utilities.GoToErrPage`: a fixed text and an Exit button | Public | OnPreInit sends a visitor with no session to Default.aspx |

### Master folder (BMMS/Master, 24 pages)

| Page | Purpose (menu entry) | Roles | InitSetup |
|---|---|---|---|
| Agenda.aspx | Agenda Entry: Controller under "Agenda", User and Manager as top-level "Agenda Entry" | controller, manager, user | Yes |
| AgendaFinalization.aspx | Agenda Finalize (menu "Agenda") | controller | Yes |
| Attendance.aspx | Attendance (menu "Master") | controller (since RA2; admin, controller before; page check RequireRole) | Yes |
| BackupDatabase.aspx | Backup Database (menu "Admin") | admin (since RA1a; page check RequireRole) | No call |
| ChangePassword.aspx | Change Password (link in the header, not in the menu) | `*` | Yes |
| Committee.aspx | Committee Master | controller (since RA2; admin, controller before; page check RequireRole) | Yes |
| CommitteeMember.aspx | Committee Member Tag / UnTag | controller (since RA2; admin, controller before; page check RequireRole) | Yes |
| DecisionType.aspx | Decision Type | admin (since RA1a; page check RequireRole) | Yes |
| Department.aspx | Department Master | admin (since RA1a; page check RequireRole) | Yes |
| Designation.aspx | Designation Master | admin (since RA1a; page check RequireRole) | Yes |
| Followup.aspx | Followup (menu "Minutes"); since step UN6d only the Controller saves, executive reads | controller, executive | Yes (ActionItemMgr.SaveFollowupActionText and SaveFollowupConfirmed, since step UN6d) |
| Meeting.aspx | Meeting Master | controller (since RA2; admin, controller before; page check RequireRole) | Yes |
| MeetingMember.aspx | Meeting - Member Tag / UnTag | controller (since RA2; admin, controller before; page check RequireRole) | Yes |
| Member.aspx | Member Master | controller (since RA2; admin, controller before; page check RequireRole) | Yes |
| MemberType.aspx | Member Type | admin (since RA1a; page check RequireRole) | Yes |
| MinutesConfirmation.aspx | Minutes Confirmation (menu "Minutes") | controller | Yes |
| MinutesFinalization.aspx | Finalize Minutes (menu "Minutes") | controller | Yes |
| MinutesUpdate.aspx | Update Minutes (menu "Minutes") | controller | Yes |
| ResetDatabase.aspx | Reset Database (menu "Admin", Admin only) | admin | Yes |
| ResetPassword.aspx | Reset Password (menu "Admin") | admin (since RA1a; page check RequireRole, also in the Reset Password button) | No call |
| SMTPServerConfig.aspx | SMTP Configuration (menu "Admin", Admin only) | admin | No call |
| SubjectType.aspx | Subject Type | admin (since RA1a; page check RequireRole) | Yes |
| SystemSettings.aspx | System Settings (menu "Admin", Admin only) | admin | Yes (since step UI3c) |
| User.aspx | User Master | admin (since RA1a; page check RequireRole) | Yes |

### Report folder (BMMS/Report, 16 pages)

All entries except Reports.aspx, Followup.aspx, AuditTrail.aspx and ViewReport.aspx are in the "Reports" menu of the Controller (FollowupActionTaken.aspx, "Followup by Department", since RA1c2; GovernanceMatrix.aspx, "Governance Matrix", since GM1a, which is also in the "Admin" menu).
Since RA1a, Audit Trail is in the "Admin" menu (Admin only), after System Settings and before Reset Database,
and the Controller's "Reports" menu no longer has it. The Manager's "Reports" menu holds the four Reports.aspx
entries only.

Since step UI2b the 13 filter pages (Reports, Followup, FollowupActionTaken, SendMail, CommitteeMaster, MeetingMaster,
CommitteeMember, MeetingCalendar, SittingFeesApplicable, SittingFees, AttendanceDetails, AgendaApproval, Notice) have the
Masters' form look: a `wb-page` with a breadcrumb "Reports / [menu name]", an `h1`, cards (Filter; Mail on Send Mail;
Signatory on Sitting Fees; Print details on Followup by Department and Agenda Approval; Notice details on Notice) and the
`wb-btn` buttons. Control IDs, events and handlers are unchanged. The result grids stay in their old frame
(`formContent` / `formPanel`) outside `.wb-page`; on Reports, Followup, Followup by Department, Agenda Approval and
Attendance Details the frame is now inside the grid's panel. See "The report filter pages in the Workbench look (step UI2b)".
Since step AD1 the Attendance Details list shows on the View button (`btnView`) only: Committee Name still loads the
meetings, and a change of Committee Name or Meeting No only hides a list already shown. View with either not chosen shows
"Select committee name." or "Select meeting no." in the message block.

| Page | Purpose (menu entry) | Roles | InitSetup |
|---|---|---|---|
| AgendaApproval.aspx | Agenda Approval (PDF of every agenda item of a meeting) | controller | Yes |
| AttendanceDetails.aspx | Attendance Details | controller | Yes |
| AuditTrail.aspx | Audit Trail (menu "Admin" since RA1a) | admin (since RA1a; page check RequireRole) | Yes |
| CommitteeMaster.aspx | Committee Master report | controller | Yes |
| CommitteeMember.aspx | Committee Member report | controller | Yes |
| Followup.aspx | Followup (`?fc=followup`) and Followup Summary (`?fc=summary`) | controller, mgmt | Yes (name `followup_report`; since step UI2b the entry `followup_summary` when `fc=summary`) |
| FollowupActionTaken.aspx | Followup by Department (menu "Reports" of the Controller, after Followup Summary; the heading and the page title are "Followup by Department"): the follow-up items of one committee, one meeting or a range of meetings, all departments or one, all subjects or a range; View shows the grid, Generate Report opens the report in ViewReport.aspx | controller (since RA1c2; `RequireRole("controller")` first in Page_Load and again first in the Generate Report handler); the Manager gets "Access denied" | Yes |
| GovernanceMatrix.aspx | Governance Matrix (menu "Admin" for the Admin, "Reports" for the Controller; step GM1a): the Matrix view and the Change log view, read only; see "The Governance Matrix page (step GM1a)" | admin, controller (PageAccess.xml; `RequireRole("admin", "controller")` first in Page_Load) | Yes (name GovernanceMatrix) |
| MeetingCalendar.aspx | Meeting Calendar | controller | Yes |
| MeetingMaster.aspx | Meeting Master report | controller | Yes |
| Notice.aspx | Notice (report and Send Mail of the notice) | controller | Yes |
| Reports.aspx | One page for four reports chosen by `?rc=`: `agenda_summary` (Agenda Summary), `agenda_details` (Agenda Details), `minutes` (Minutes), `minutes_extract` (Minutes Extract) | controller, manager, mgmt | Yes (name is the report code) |
| SendMail.aspx | Send Mail (free-form mail with an attachment) | controller | Yes |
| SittingFees.aspx | Sitting Fees (reports and PDF certificates) | controller | Yes |
| SittingFeesApplicable.aspx | Sitting Fees Applicable | controller | Yes |
| ViewReport.aspx | The report window: shows `Session["ViewReport"]`, sends a stored PDF (`?pdf=1`), Export to PDF, Export to Word. With no stored report it shows "The report is no longer available. Close this window and click Generate again." (see "Pages in no menu and the unlisted page") | controller, manager, mgmt (Management for its own report kinds only) | No call |

### User controls and master pages

| File | Purpose | Notes |
|---|---|---|
| UserControl/MenuUserControl.ascx | The top menu and its drop-down lists; the links shown depend on `Session["RoleCode"]` | Hides links only; PageAccessModule is the server-side check. Since RA1a the Master menu shows Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master to Admin only (the Controller keeps Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag and Attendance), and the "Admin" heading and menu are for Admin only (Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Reset Database, in that order). The code-behind is empty. The markup calls `Session["RoleCode"].ToString()`, so it needs a logged-in session; only Main.Master uses it (MainNoMenu.Master has it commented out). Behaviour: JScript/ddlevelsmenu.js (Dynamic Drive, hover; not changed) and, since TM1, JScript/bmms-menu-touch.js beside it: a tap opens and closes a drop-down, a tap outside or turning the phone closes it, a long list scrolls inside the window; Enter, Space, Esc, Up, Down and Tab on the keyboard; aria-haspopup, aria-controls and aria-expanded on the top items. The markup and the items a role sees are unchanged (Database/README.md, section Step TM1) |
| UserControl/MeetingSummary.ascx | Since step UN6b (rewritten): the Dashboard heading "Dashboard" with the Committee and Department drop-downs and the subtitle, the container for the summary cards (`divSummaryCards`, filled in step 45, UN6c2b; see "The Dashboard summary cards and the Committee filter (step UN6c2b)"), and the Meetings card with the Scheduled and Completed (last 10) lists (columns Meeting, Meeting date, Submit agenda by, Status, Items, Approved, Rejected and the last column; since step UN6c2a a ninth column, "Waiting for me", in the Scheduled list for a Controller and a Manager, and the properties `CommitteeId` and `DepartmentId` and the event `FiltersChanged` for the page). It reads `MeetingMgr.GetDashboardMeetings` and `DepartmentMgr.GetDashboardDepartments` (see "The Dashboard Meetings card (step UN6b)" below) | Used by DashBoard.aspx only. It renders no wrapper: its blocks are cells of the Dashboard grid (`.wb-dash`) |
| MasterPage/Main.Master, MainNoMenu.Master | See above | |

### The Dashboard Meetings card (step UN6b)

UserControl/MeetingSummary.ascx(.cs) was rewritten in step UN6b. What it does, from the code:

- Page_Load (first load only), `Filter_Changed` (both drop-downs post back on every change) and the public
  `Reload()` (called by DashBoard.aspx.cs after a successful Approve or Reject) all call `LoadMeetings`.
- `LoadMeetings` reads the acting user id from `Session["UserId"]` (none or not a number: the "not active"
  message and no filters). It calls `DepartmentMgr.GetDashboardDepartments` on every load, then
  `MeetingMgr.GetDashboardMeetings(actingUserId, committeeId, departmentId, out reason, out statisticsShown, out
  roleCode)`. The two filter values come from the drop-downs; a chosen department that is no longer in the
  department list falls back to 0 ("All my departments"). The role and the departments are read by the
  procedures from the acting user id; nothing comes from ViewState, the query string or the session role. The
  procedures check both filter values again (Reason 4).
- The role table `RoleViews` (one place in MeetingSummary.ascx.cs) holds, per role code returned by the
  procedure: whether the Committee drop-down is shown, whether the Department drop-down may be shown (only for a
  Manager with two or more departments), whether the titles carry the department, and the header of the last
  statistics column ("In progress" for the User, "Pending" for the others). controller, manager, mgmt, executive
  and admin show the Committee drop-down; user does not. controller, mgmt, executive and admin have the plain
  title "Meetings"; the last three are provisional until their mock-up screens are decided (Database/README.md).
  A role code the table does not know gets no filter and no title change.
- `ShowTitles`: Manager with two or more departments: subtitle "Departments: [a, b]", title "Meetings, items of
  my departments", or "Meetings, [department] items" when one is chosen; one department (Manager or User):
  subtitle "Department: [name]" and title "Meetings, [department] items". The department names come from the
  database and are encoded on output (`InnerText`, a Literal in encode mode).
- The statistics columns (Items, Approved, Rejected and the last one) are shown or hidden by the value of
  `StatisticsShown` returned by the procedure, not by the role table. The table is split into the Scheduled and
  Completed grids by `ListCode` (S or C), in the procedure's order.
- `StateCssClass` turns the colour name of the procedure (grey, red, green, orange, blue) into the chip classes
  `wb-chip wb-chip-[colour]`; an unknown name gives the plain `wb-chip`. The label text is always shown.
- Dates are formatted dd-MMM-yyyy (`FormatDate`, the same format as DashBoard.aspx.cs); the meeting time is shown
  under the date as "[time] Hrs.".
- Failure handling: any exception is written to the error log (`Utilities.WriteErrorLog`, class MeetingSummary,
  method LoadMeetings) and `ShowFailure` hides the filters and the subtitle, sets the title to "Meetings" and
  shows "The meeting list could not be loaded. Reload the page to try again." A SqlException with number -2, 8645
  or 701, an InvalidOperationException whose message starts with "Timeout expired" (no free connection in the
  pool in time) or an OutOfMemoryException (`IsServerBusy`) gives "The server is busy and the meeting list could
  not be loaded. Wait a moment, then reload the page." instead. The filters are also hidden in the markup until a
  load succeeds. The Alerts and Action Items lists load on their own.
- Messages for a refusal: Reason 8 "The meeting list is not available: your account is not active. Sign in
  again."; Reason 4 "The meeting list is not shown for this choice." plus "Choose All committees or All my
  departments." (both filters shown), "Choose All committees." or "Choose All my departments.", or, with no
  filter shown, "The meeting list is not shown for your role." Empty lists: "No scheduled meetings." and "No
  completed meetings."
- Markup and styles: the heading with the filters, the container `divSummaryCards` for the summary cards (built in
  step UN6c2b, see "The Dashboard summary cards and the Committee filter (step UN6c2b)"), and the Meetings card in the Workbench card style. DashBoard.aspx puts the control and
  the Alerts and Action Items cards in the grid `.wb-dash` (CSS/bmms-workbench.css, Dashboard section: grid, heading
  and filters, chips with the palette's tints, number columns, the panel widths, the 1240 px and 720 px rules;
  since step UN6c2a the Meetings card is three parts of four of the content width beside the Alerts card, one
  column at 1240 px and below and two columns from 1241 px).
  The Agenda Alert and Action Item Details panels have a 165 px label column and fields up to 550 px, with the
  labels above the fields at 720 px and below.
- DashBoard.aspx.cs (Alerts card): `FormatDate` is now protected, and `FormatTimeOfDay` (HH:mm) and `AlertDetails`
  (alert type, committee and department, empty ones left out, joined by a vertical bar with a space on each side)
  are new. The unused hidden Read column of the Alerts grid is gone; the read and unread rows, paging, hidden values
  and every control ID that `lnkSource_Click` reads are unchanged.
- BAL and DAL: `MeetingMgr.GetDashboardMeetings` and `MeetingDB.GetDashboardMeetings` (seven parameters, four of
  them OUTPUT, until step UN6c2a, which added the OUTPUT `WaitingShown`: eight parameters, five of them OUTPUT;
  `StatisticsShown` is true only when the Reason is 0 and the procedure returned 1);
  `DepartmentMgr.GetDashboardDepartments` and `DepartmentDB.GetDashboardDepartments` (the Reason turned into one
  number by `MinutesDB.RefusalReason`).

Drawn from: BMMS/UserControl/MeetingSummary.ascx and .ascx.cs, BMMS/DashBoard/DashBoard.aspx (headings) and
DashBoard.aspx.cs (diff), BMMSBAL/MeetingMgr.cs and DepartmentMgr.cs (diff), BMMSDAL/MeetingDB.cs and
DepartmentDB.cs (diff), Database/README.md (section Step UN6b). The CSS file and DashBoard.aspx were not read in
full for this section: the CSS and layout statements are from Database/README.md.

### The Dashboard Alerts and Action Items cards (step UN6c1)

DashBoard.aspx(.cs) changed in step UN6c1; the rules are on the server (database step 43) and the page sends the
acting user id from `Session["UserId"]`, never a role.

- Alerts card (`LoadAlertGRV`): `AlertMgr.GetDashboardAlerts(userId, mode, page, out reason, out totalRows, out
  unreadCount, out pageShown)`. The three links Recent, Unread and All (`lnkRecent`, `lnkUnread`, `lnkAll`, all
  `AlertMode_Click` with the CommandArgument R, U or A) set `AlertMode` (ViewState, R by default) and go to page 1.
  The grid uses custom paging of 10 (`AllowCustomPaging`, `VirtualItemCount` from `totalRows`); only the page shown
  is read and the list is no longer kept in ViewState. `MarkCurrent` sets the class `bmms-filter-current` (bold in
  bmms-workbench.css) and `aria-current` on the link of the mode shown. Reason 8 gives "The alerts are not
  available: your account is not active. Sign in again."; any other Reason or an exception gives "The alerts could
  not be loaded. Reload the page to try again." (the exception is written to the error log; `Common.IsServerBusy`
  gives "The server is busy and the alerts could not be loaded. Wait a moment, then reload the page."); the grid and
  its pager are hidden then. The empty text is "No alerts.".
- The muted line of an alert ends with "by [name]" (`ActorName`, a dash when empty; the login ID, `ActorLogin`, is
  the tooltip); the second column is headed "Date" and shows `EventOn`, not the entry date.
- Opening an alert (`lnkSource_Click`) still marks it read with `AlertMgr.UpdateAlertByUserId` (since step 69, PS1, with the session
  user and a result row: Reason 4, no row of the user, shows nothing; Reasons 8 and 38 show the refusal text) and, in a finally
  block, reloads the list in the mode chosen, so the header count follows.
- "Remove from my list": the two buttons (`btnDeleteAlert`, `btnDeleteAgendaAlert`, text "Remove from my list") call
  `AlertMgr.RemoveAlertForUser`; the row id comes from the hidden field `hdnAlertUserId`. Reason 4 gives "This item
  no longer exists." (since step 69, PS1; until then "This alert is not in your list."); Reasons 8 and 38 give the
  refusal text (a warning); an error gives "The alert could not be removed from your list. Try again."
- Header count: after the list is reloaded on a postback (Approve, Reject, Remove, the three links, paging)
  `RefreshHeaderCount` calls `Main.RefreshAlertCount()`.
- Action Items card (`LoadActionItemGRV`): `ActionItemMgr.GetDashboardActionItems(userId, out reason)`. Reason 4
  (Executive, Admin) hides the card (`cardActionItems`); Reason 8 and failures show a message in the card
  ("The action items are not available: your account is not active. Sign in again." and the two "could not be
  loaded" texts). The whole list comes back on every load and the three links Show All, Read and Unread filter it in the
  page by `ActionMode` (A, R, U; ViewState); since step UN6e the list itself is not kept in ViewState (see "Lists are not
  kept in ViewState (step UN6e)"); `LoadActionItemGRV` sets the mark from `ActionMode`, so the link
  chosen stays chosen when an item is opened or the page is changed. New column "Due date" with a red "Overdue"
  chip when `IsOverdue` is true; "Meeting Date" is shown as dd-MMM-yyyy.
- Opening an item calls `ActionItemMgr.OpenDashboardActionItem` and Submit calls
  `ActionItemMgr.SaveDashboardActionText`; the answer decides, whatever the page sent. Reason 4 gives "You cannot
  change this action item: your role can only read it, or it is not an item of your department. Nothing was
  saved." (until SX7; since SX7 one text per refusal, see "Procedure fixes on the pages (step SX7)"); Reason 8 "Your account is not active. Nothing was saved. Sign in again."; a failure "The action text
  could not be saved. Nothing was saved. Try again." (busy: "The server is busy and the action text could not be
  saved. Nothing was saved. Wait a moment, then try again."). Until step UN6d the Submit button was still shown to
  Management; see "The Action Item Details panel and the Followup page saves (step UN6d)".
- `Common.IsServerBusy` (BMMSBAL/Common.cs) moved there from MeetingSummary.ascx.cs, which now calls it.
- BAL and DAL: `AlertMgr` / `AlertDB` (`GetDashboardAlerts`, `GetAlertCount`, `RemoveAlertForUser`) and
  `ActionItemMgr` / `ActionItemDB` (`GetDashboardActionItems`, `OpenDashboardActionItem`,
  `SaveDashboardActionText`). The older `AlertMgr.GetAlertByUserId`, `UpdateAlertByAlertUserId` and
  `ActionItemMgr.GetActionItemByUserId` have no caller any more.

Drawn from: BMMS/DashBoard/DashBoard.aspx and .aspx.cs, BMMS/MasterPage/Main.Master.cs, BMMSBAL/AlertMgr.cs,
ActionItemMgr.cs and Common.cs (diff), BMMSDAL/AlertDB.cs and ActionItemDB.cs (diff), Database/README.md (section
Step UN6c1).

### The Dashboard My approvals panel, Waiting for me and the approval buttons (step UN6c2a)

DashBoard.aspx(.cs), MeetingSummary.ascx(.cs) and the Agenda and Meeting BAL and DAL classes changed in step
UN6c2a; the rule is one database function, fn_AgendaWaitingFor (database step 44), and the page sends the acting
user id and the filters, never a role.

- My approvals panel (`cardApprovals`, `grvApprovals`, `LoadApprovals`): `AgendaMgr.GetDashboardApprovals(userId,
  committeeId, departmentId, page, out reason, out totalRows, out pageShown)`. The committee and department are
  those the Meetings card last used (`MeetingSummary1.CommitteeId` and `DepartmentId`, kept in the control's
  ViewState); the control raises `FiltersChanged` when a drop-down changes and the page then loads the panel again
  from page 1. Reason 0 shows the panel with the title "My approvals ([n])" and the grid (10 to a page, custom
  paging, the page number in ViewState `ApprovalPage`; the server returns the page it shows). Reason 4 hides
  the card when the server has not yet said that this person has the panel (a role without it: Management, Executive,
  Admin, User); Reason 12 (the system account) hides it; Reason 4 once the server has said that the
  person has the panel (`HasApprovalsPanel`, ViewState) shows "The
  approvals cannot be shown for this choice. Choose All committees or All my departments."; Reason 8 shows "The
  approvals are not available: your account is not active. Sign in again."; an exception is written to the error
  log and shows "The approvals could not be loaded. Reload the page to try again." or, when `Common.IsServerBusy`,
  "The server is busy and the approvals could not be loaded. Wait a moment, then reload the page."; the count is
  not shown after a failure. The empty text is "Nothing is waiting for your approval.". The columns are Item (the
  agenda number as a link, the short text under it), Committee, Meeting (the meeting number and its date) and
  Department; every value is HTML encoded.
- Opening a row (`lnkApproval_Click`): the Agenda Alert panel opens through `BindAgendaDetails`; the person's own
  alert of the item, when the row has one (`AlertId`), is marked read with `AlertMgr.UpdateAlertByUserId` (that
  procedure marks the acting user's row only), the Alerts card is loaded again (so the header count follows) and
  the panel is loaded again. An item that is gone shows the "item is gone" text.
- The buttons: `BindAgendaDetails` asks `AgendaMgr.GetAgendaApprovalState` (`TryGetApprovalState`) and shows
  Approve and Reject only when CanApprove is 1 and AgendaOpen is 1, for a Controller and for a Manager; before
  step UN6c2a it showed them to every Controller at AMA and to every Manager at AC. A Controller at AC (where he
  may reject by the rule) is therefore shown no buttons: Approve and Reject always appear together, from "may
  approve". When the person could decide but DateOpen is 0 the item is shown read-only, `ShowAgendaPanelMessage`
  puts "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when
  the agenda is finalized." in the paragraph `pAgendaPanelMessage` inside the Agenda Alert panel, just above the
  buttons (above Close and "Remove from my list"), and "Remove from my list" is shown. When the answer cannot be
  read (Reason other than 0, or an exception, written to the error log) a Controller or a Manager who is not the
  system account sees the item read-only with "Whether you may approve this item could not be checked, so it is
  shown read-only. Close it and open it again."
- Approve and Reject (`btnApprove_Click`, `btnReject_Click`): after the existing checks the page asks
  `GetAgendaApprovalState` again for the date. An answer that cannot be read gives "The item could not be checked,
  so nothing was changed. Try again." (nothing is saved); DateOpen 0 gives the meeting-date message in the page's
  message box (`MsgDisplay`), as before step UN6c2a, now by the database server's date (before: `MeetingMgr.
  IsMeetingOpenForChange` with the web server's date). Who may decide is checked by `spr_UpdateAgendaByAgendaId`
  (Reason 14). After every outcome of a decision `LoadApprovals` runs with `LoadAlertGRV` and the meeting list is
  reloaded (`MeetingSummary1.Reload()`), so the panel, the Waiting for me counts and the Alerts card follow.
- Waiting for me (MeetingSummary.ascx, a ninth column of the Scheduled grid, `WaitingColumn` 8): visible when the
  OUTPUT `WaitingShown` is 1 (Controller and Manager); `WaitingText` shows the count and nothing where it is 0 or
  NULL; the cell is bold (`wb-dash-waiting`). The heading has the tooltip "Items of this meeting waiting for your
  approval".
- Layout (CSS/bmms-workbench.css, Dashboard section): the grid `.wb-dash` has the columns 3fr and 1fr (the
  Meetings card three parts of four of the content width beside the Alerts card); the panel has the grid area
  `approvals` over the full width above the lists; the single column starts at `max-width: 1240px` (was 1100 px).
  The Scheduled table has nine columns for the Controller and the Manager and fits its card from 1241 px; the
  number cells and the Status cell (the fourth column, `nth-child(4)`) have 4 px padding; a narrower card scrolls
  inside `.wb-table-scroll`. Measured by the dashboard pack: the Meetings card 864 px wide; its table needs 793
  px with the widest realistic cells in an 830 px box (37 px spare).
- BAL and DAL: `AgendaMgr` / `AgendaDB` (`GetAgendaApprovalState`, `GetDashboardApprovals`; the flags come back as
  INT output values that are 1 only when the Reason is 0) and `MeetingMgr` / `MeetingDB` (`GetDashboardMeetings`
  with `WaitingShown`).
- Known items (Database/README.md): the page still chooses the editable fields and the action word by the role in
  the session; a blank agenda number would give a row without link text; the Status cell padding is set by column
  position; the Short Text box may look editable while the buttons are hidden.

Drawn from: BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs (diff), BMMS/UserControl/MeetingSummary.ascx
and .ascx.cs (diff), BMMS/CSS/bmms-workbench.css (diff), BMMSBAL/AgendaMgr.cs and MeetingMgr.cs (diff),
BMMSDAL/AgendaDB.cs and MeetingDB.cs (diff), Database/BMMS-Fix-AgendaWaitingFor-Step44.sql, Database/README.md
(section Step UN6c2a, Known items), Tests/packs/dashboard/README.md, the tester run of 2026-11-14 as given.

### The Dashboard summary cards and the Committee filter (step UN6c2b)

MeetingSummary.ascx(.cs), DashBoard.aspx(.cs), the Agenda and Action Item BAL and DAL classes and the CSS changed in
step UN6c2b; the rules are on the server (database step 45) and the page sends the acting user id and the filters,
never a role.

- Summary cards (MeetingSummary.ascx, `divSummaryCards`, three `.wb-card.wb-dash-stat` tiles): `LoadSummary` runs in
  `LoadMeetings` after the titles, with the committee id and department id of the meeting list, and calls
  `AgendaMgr.GetDashboardSummary(userId, committeeId, departmentId, out inProgress, out rejected)` (BAL, then
  `AgendaDB.GetDashboardSummary`; the two counts are `int?` and null unless the Reason is 0). Reason 0 shows the
  cards and sets `HasSummaryCards` (ViewState); Reason 4 once the cards were shown (`HasSummaryCards`) shows dashes and
  `SummaryChoiceMessage` plus `ChoiceHint`; Reason 4 before that (Executive, Admin), 8 and 12 hide the cards;
  an exception is written to the error log and, for a person who has the cards or a role in `SummaryRoles`, shows
  dashes with "The counts could not be loaded. Reload the page to try again." (busy: "The server is busy and the
  counts could not be loaded. Wait a moment, then reload the page."). When the meeting list itself fails
  (`ShowFailure`) cards that were shown keep their place with dashes. `SetCount` writes the number or the dash (an
  en dash, `NoCount`) and shows the hidden span "count not available" (`wb-visually-hidden`); a count is never 0 by
  default.
- Labels: `ItemsOf` builds "Items", "[department] items" or "Items of my departments" from the role table and the
  department list, then " in progress" or " rejected"; the scope line is "Scheduled meetings, " plus the committee name
  or "all committees". The Unread alerts card has fixed texts ("Unread alerts", "Your alerts, not filtered").
- Unread alerts: `DashBoard.LoadAlertGRV` calls `MeetingSummary1.SetUnreadAlerts(unreadCount)` with the unread count
  of its own load (null when the load failed or was refused), so the card and the header use the rule of the Alerts
  card; it follows no filter. The Alerts card carries a note (`wb-dash-note`) "Your own alerts, for every committee.
  The filters at the top do not apply."
- "In progress": `RoleViews` has "In progress" as the last column heading of every role, and the User now has the
  Committee drop-down. `InProgressMeaningFor(roleCode)` (the role code the server returned) gives the sentence: the
  two-part sentence for `controller` and `manager`, "Items not yet approved or rejected." for every other role. It is
  the header tooltip (`SetInProgressTip`), the note on the In progress card and, where statistics are shown and no
  card is (Executive), the visible line `pInProgressNote` "In progress: ...".
- The hint: `MeetingSummary.ChoiceHint` is " Choose All committees." or, when the Department drop-down is shown
  (`divDepartmentFilter.Visible`: a Manager with two or more departments), " Choose All committees or All my
  departments."; the page adds it to the refusal text of My approvals (`ApprovalsFilterMessage`, now without the
  hint) and of the Action Items card.
- Action Items card: `LoadActionItemGRV` calls the new overload `ActionItemMgr.GetDashboardActionItems(userId,
  committeeId, departmentId, out reason)` (`ActionItemDB`, procedure parameters @CommitteeId and @DepartmentId). Reason
  4 once the server has said the person has the card (`HasActionItemsCard`, ViewState) shows
  "The action items cannot be shown for this choice." plus the hint inside the card; Reason 4 before that hides the
  card as before. `MeetingSummary1_FiltersChanged` loads My approvals from page 1 and the Action Items card from its
  first page.
- My approvals heading: `litApprovalCount` no longer has `EnableViewState="false"`, so the count survives the
  postbacks that do not reload the panel (the Alerts and Action Items links, opening and closing an alert or an
  item). `ShowApprovalsMessage` (failed or refused load) writes " (" and an en dash and ")" and shows the hidden
  span `spanApprovalCountUnknown`; a successful load hides the span.
- Layout (CSS/bmms-workbench.css): `.wb-dash-summary` is a wrapping flex row, `.wb-dash-stat` tiles at least 200 px
  wide; at `max-width: 1240px` the Meetings cells have 6 px by 3 px padding, 13 px headings, a committee minimum of 6em
  and a smaller wrapping chip; at `max-width: 959px` the first column is sticky (`position: sticky; left: 0`) while a
  list wider than its card scrolls inside `.wb-table-scroll`. The page never scrolls sideways.
- Known items (Database/README.md): the page sends the department chosen last even when the Department drop-down is
  not shown (the server checks it); the visible "In progress" line sits under both lists; the sticky column and the
  3 px padding are owner checks by eye.

Drawn from: BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs (diff), BMMS/UserControl/MeetingSummary.ascx,
.ascx.cs and .ascx.designer.cs (diff), BMMS/CSS/bmms-workbench.css (diff), BMMSBAL/AgendaMgr.cs and ActionItemMgr.cs (diff),
BMMSDAL/AgendaDB.cs and ActionItemDB.cs (diff), Database/README.md (section Step UN6c2b, Known items).

### The Action Item Details panel and the Followup page saves (step UN6d)

Database step 46 and the code of step UN6d. Both pages send the acting user id (`Session["UserId"]`); the server decides
every save (chapter 08). What the pages show follows `Session["RoleCode"]` and is for display only.

DashBoard.aspx(.cs), the Action Item Details panel:

- The open-item handler sets `canSave` for the roles controller, manager and user: Submit (`btnActionItemApprove`)
  and Cancel are visible and the Action Text editor is writable; for every other role (in practice Management; Executive
  and Admin have no card) Close is visible, the editor is read-only and the line "You can read this
  action item. Your role cannot change it." is shown. The Controller no longer has Close. The X in the header stays
  for everyone.
- The new line `pActionItemPanelMessage` (inside the panel, above the buttons, plain text) shows the read-only line, and
  for the roles that save the failed-save, server-busy and text-too-long messages (the page's message box lies under
  the open panel). It is cleared when the panel opens and when it closes (Cancel, Close, the page's close-all).
- After Submit: a failure, a busy server or a text that is too long keeps the panel open with the text typed and the
  message on the line. A done or refused save closes the panel, calls `LoadActionItemGRV` (the link chosen, the page
  and the Committee and Department filters are kept) and shows "The action text was saved." as a success (Reason 0),
  or the Reason 8 or Reason 4 text of step 43 unchanged. The server rule (spr_SaveDashboardActionText) is not
  changed.

Master/Followup.aspx(.cs), the Followup page:

- Step UI2a (code only; markup only, the code-behind is unchanged): the title, the message box and the filter are in
  the Masters' form look (Committee Master is the reference), inside `div.wb-page`: the breadcrumb "Minutes / Followup",
  `h1.wb-h1` "Followup", the message box (`divErrLogin`, `spanErrLogin`) in a polite live region, and the filter in a
  `wb-card` headed "Find followups", one `wb-row` per line in this order: Meeting Date From (from date, "to", to date; the
  `wb-req` * is in this label, it stood after the to date before), Committee Name, Department, Meeting No. Search,
  Meeting No., Confirmed Status. The labels have no colon. View (`btnViewFollowup`) has the class `wb-btn` and Cancel
  (`btnCancel`) `wb-btn wb-btn-secondary`. The list (`pnlViewFollowup` with its old frame `formContent` / `formPanel`),
  Submit and the three panels stay outside `.wb-page`, on purpose (decision D6: the rules of `.wb-page` for box sizing,
  select and textarea size must not reach the grid, the Status column or the editors). Submit has `wb-btn` inside a
  `wb-actions` row. Control IDs, events, validation, messages and role checks are unchanged. The date boxes keep
  `onfocus="this.blur()"` and `TabIndex="-1"`. The list as a Workbench list is for a later step (candidate UI3, Database/README.md).
  The frame is now inside `pnlViewFollowup`, so no empty frame shows before View.
- The same step moved Agenda Finalize (AgendaFinalization.aspx), Finalize Minutes (MinutesFinalization.aspx) and Minutes
  Confirmation (MinutesConfirmation.aspx) to the same look: breadcrumb "Agenda / Agenda Finalize", "Minutes / Finalize
  Minutes", "Minutes / Minutes Confirmation"; a card headed "Meeting" with the rows Committee Name * and Meeting No * (the
  * in the label); Finalize (or Confirm) as `wb-btn`, Cancel as `wb-btn wb-btn-secondary`; the `confirm(...)` texts are
  unchanged (step MF1 then sets them from the code-behind once a meeting is chosen, see "The Minutes Items list on Finalize
  Minutes and Minutes Confirmation (step MF1)"). On Agenda Finalize the pending agenda items (`pnlPendingAgenda`, `grvAgenda`) are a Masters list (`wb-card`
  headed "Pending Agenda Details", `wb-table` in `wb-table-scroll`) with the columns S.No., Agenda No, Subject Type Name,
  Short Text, Agenda Status; the Committee Name and Meeting No columns are removed because they repeat the choice above
  the list (the mail code still reads those fields from the data, not from the grid). Sorting (`OnSorting`) and the
  Visible rule of the panel (code-behind) are unchanged.

- Step FU1 (database step 47) changed this page; the points below that say "step 46" describe what FU1 replaced and
  the FU1 bullets that follow them say what holds now. `CanSave` is true when the session role is controller. In
  Page_Load, on every request, Submit (`btnSubmit`) is visible only for `CanSave` and while the list shown has a Pending
  row (`ViewState["HasPending"]`, set by `BindFollowup`), and the line `pFollowupReadOnly` ("You can read the followups.
  Your role cannot change them.") above the list is visible when `CanSave` is false. The Action Text panel opened by
  `grvFollowup_RowCommand` has the editor read-only, no Save, Cancel renamed Close, the title ":: View Action Text"
  (`litActionTextTitle`; ":: Edit Action Text" for an editable item) and a line inside it (`pActionTextPanelMessage`).
- FU1, the list: `BindFollowup` reads `ActionItemMgr.GetFollowupList` (spr_GetFollowupList) with the filters kept at
  View in `ViewState["FollowupFilter"]` (the old ViewState copy of the whole list is gone); a refused list is empty and
  says "You cannot read the followups: your role has no access to them." (Reason 8: "Your account is not active. Sign in
  again."). The Status column replaces the Is Confirmed tick. `grvFollowup_RowDataBound` builds the cell: a Pending row
  gets the drop-down `ddlStatus` (Pending, Confirmed) for the Controller and the word "Pending" for a reader, and, when its
  latest history row is a Reopen, the line "Reopened by [Name (login)] on [dd-MMM-yyyy HH:mm]: [reason]"; a confirmed row
  has no drop-down, "Confirmed" and "Confirmed by [Name (login)] on [date]" ("Confirmed (before history)" when it has
  no history row), and the Reopen button for the Controller. A confirmed row's Action Text button reads "View" for every
  role, and its panel carries the line "This followup is confirmed and can no longer be changed. Reopen it to change the
  action text." for the Controller. Every text from the database goes through `HttpUtility.HtmlEncode` and a Literal.
- FU1, Submit: `btnSubmit_Click` collects only the ids of Pending rows whose drop-down is Confirmed and sends them in one
  call, `ActionItemMgr.SaveFollowupConfirmed(userId, ids, out saved, out skipped)`; no row changed: nothing is sent and
  the page says "No followup was changed to Confirmed. Nothing was saved." Reason 0: "[n] followups were confirmed." /
  "1 followup was confirmed." (success) with " [m] had already been confirmed." when rows were skipped, or "No followup
  was confirmed. [m] had already been confirmed." (warning); the list is read again with `RebindAfterSave`.
- FU1, Reopen: the Reopen button (`CommandName` Reopen) opens the panel `pnlReopen` (":: Reopen Followup"); Save
  (`btnReopenSave_Click`) trims the reason, refuses a blank one ("Enter the reason for reopening.") or one over 500
  characters (`ActionItemMgr.ReopenReasonMaxLength`; "The reason can be at most 500 characters.") inside the panel, then
  calls `ActionItemMgr.ReopenFollowup`. The browser check `FollowupReopenCheck` (the Reopen Save button's
  OnClientClick) stops a "<" followed by a letter, "!", "/" or "?", or "&#", with `Remove the "<" or "&#" from the
  reason, then save again.`, and nothing is posted. Reason 0: "The followup was reopened." and the list is read again,
  the not yet submitted Confirmed choices on other rows kept (`ChosenConfirmed`, `ApplyChosenConfirmed`); Reason 27:
  "This followup is no longer confirmed. Nothing was saved. Click View to read the list again."; Reason 8 and 4 or 12 as
  below; a failure or a busy server keeps the panel open with "The followup could not be reopened. Nothing was saved.
  Try again." (busy: "The server is busy and the followup could not be reopened. Nothing was saved. Wait a moment, then
  try again.") and writes the error log.
- `btnActionTextSave_Click` (Save): a text over the limit shows the too-long message inside the panel and the panel
  stays open; the item id is read with `int.TryParse` (before: `Convert.ToInt16`, which failed above 32,767); the
  call is `ActionItemMgr.SaveFollowupActionText(userId, itemId, text)`. Reason 0 closes the panel and shows "The action
  text was saved."; Reason 8 shows "Your account is not active. Nothing was saved. Sign in again."; Reason 4 or 12
  shows "You cannot change the followups: your role can only read them, or an item on the list no longer exists.
  Nothing was saved. Click View to read the list again." and the panel closes; since step 47 Reason 26 (the item is
  confirmed) shows "This followup is confirmed and can no longer be changed. Nothing was saved. Click View to read the
  list again." An exception is written to the error
  log (`Utilities.WriteErrorLog`) and the panel stays open with "The action text could not be saved. Nothing was
  saved. Try again." (busy: "The server is busy and the action text could not be saved. Nothing was saved. Wait a
  moment, then try again."). There is no error page.
- `btnSubmit_Click` (Submit), step 46 text, replaced in step 47 (see the FU1 Submit bullet above): every row of the
  list was sent with its tick and Reason 0 said "The confirmations were saved." (was "Successfully Saved"). Still
  true: a row whose id cannot be read refuses the Submit with the Reason 4 text before anything is sent; Reason 8 and 4
  or 12 as above; an exception: "The confirmations could not be saved. Nothing was saved. Try again." (busy: "The
  server is busy and the confirmations could not be saved. Nothing was saved. Wait a moment, then try again."),
  written to the error log.
- `HasSessionUser`: a session without a usable user id redirects to the sign-in page, as the Dashboard does.
- Markup: the new lines sit in wrappers of the class `wb-followup-row`, the two popup panels carry `wb-followup-popup`.
  (Removed in step UI3a: the page has the Masters' cards; see "Followup in the Workbench look and the calendar pop-ups".)

BMMSBAL/ActionItemMgr.cs and BMMSDAL/ActionItemDB.cs: `SaveFollowupActionText` (the text is cleaned with
`HtmlCleaner.Clean` first, as before) and `SaveFollowupConfirmed` (the list written with `XmlWriter` as
`<items><i id=".." c=".."/>...</items>`, so nothing of it is read as markup) are new; both return the Reason through
`MinutesDB.RefusalReason`, `SaveFollowupConfirmed` also the number of rows written. The wrappers
`ActionItemMgr.UpdateActionItem` and `ActionItemDB.UpdateActionItem` are removed; nothing calls spr_UpdateActionItem
any more (it stays in the database and goes on the drop list).

Styles: CSS/bmms-workbench.css has `.wb-followup-row` (floated, full width, so a message line stands below the
floated `.divRow` rows of CommonHTML.css instead of under them) and `.wb-followup-popup` (the editor centred with auto
margins and the message line 600 px wide, as wide as the editor; the same width is `Width="600px"` of `ftxtActionText`
in Followup.aspx, change both together; both classes were removed in step UI3a, where `.wb-dialog .wb-dash-message` is
600 px wide). CSS/CommonHTML.css: the rule for `#contentArea` with a popup
(`:has(.MyPopupOuter)`) now has `display: flow-root`; it took away the containment of floats that `overflow: visible`
had removed in step H1 (commit ba361c3), so on Followup a list taller than 70 percent of the window no longer left the
footer as a narrow column beside the floats (an old fault, not caused by UN6d; the Dashboard and Update Minutes
measure the same). The stylesheets have no Cache-Control header; before step UN6e a stylesheet change needed Ctrl+F5.
Since step UN6e every local stylesheet link carries a version stamp (see "Stylesheet version stamp (step UN6e)"), and
Ctrl+F5 is a fallback only.

Step FU2a (database step 48) changed the Dashboard panel and added a shared class; this is what holds now, in
addition to the bullets above:

- `BMMS/FollowupStatusText.cs` (`public static class FollowupStatusText`, namespace BMMS, added to BMMS.csproj) holds the
  status texts in one place for the two pages: `Caption` (the one line of the Dashboard's panel: for a confirmed item
  the Confirm line, "Confirmed (before history)" or "Confirmed"; for an item not confirmed the Reopen line when its latest
  row is a Reopen, else empty), `ConfirmedLine` ("Confirmed by Name (login) on dd-MMM-yyyy HH:mm"), `ReopenedLine`
  ("Reopened by Name (login) on dd-MMM-yyyy HH:mm: reason"), `ActedByName` (`Common.UserDisplayName`, " (inactive)",
  "an unknown user"), `ActedOnText` ("an unknown date" when none), `IsSet` (a flag as IsConfirmed is read: NULL and
  blank are 0) and the constants `DateTimeFormat`, `ConfirmedWord`, `ConfirmedBeforeHistory`. The texts are plain; the
  page encodes them. Master/Followup.aspx.cs uses it for the Status cell (its own copies of `ActedByName`, `ActedOnText`
  and `DateTimeFormat` are removed); the output is the same as in step 47.
- DashBoard.aspx.cs: `lnkActionItem_Click` now reads `canSave` with `CanSaveActionText(RoleCode)` (controller, manager
  or user) and, after the item is read, calls `SetActionItemPanelMode(canSave, confirmed, message)`: the editor is
  writable and Submit and Cancel are shown only when the role may save and the item is not confirmed; otherwise the
  editor is read-only and only Close is shown, with one line: the message given (the Reason 26 refusal), else for a
  confirmed item "This followup is confirmed and can no longer be changed." (for every role, in place of the line of a
  role that only reads), else for a role that only reads "You can read this action item. Your role cannot change it."
  The status line is the paragraph `pActionItemStatus` (class `bmms-comment-by wb-dash-status-line`, set with
  `InnerText`, hidden when empty), under the Action Text editor in the value column; `BindActionItemDetails` fills it
  with `ActionItemStatusCaption`, which reads the seven status columns only when all are present in the row (a
  database where step 43 or 45 was run again after step 48 has none: no line, no error). It is cleared with the
  editors and when the panel closes.
- After Submit with Reason 26 (`ShowConfirmedAfterSave`): the item is read again with
  `ActionItemMgr.OpenDashboardActionItem` so that the editor shows the saved text and the line shows who confirmed it,
  the panel stays open in the read-only mode with "This followup is confirmed and can no longer be changed. Nothing was
  saved." (`ActionItemConfirmedNotSavedMessage`) and the card is read again (`LoadActionItemGRV`). When the read fails
  (an exception goes to the error log) the panel stays open, read-only, with the message and no status line.
- The card's Due date column has a second placeholder `phReopened` with the chip `wb-chip wb-chip-orange
  wb-dash-reopened` ("Reopened"), shown by `IsReopened(Container.DataItem)` when the row has IsReopened 1 (false when the
  column is not there). It stands after `phOverdue`; both can show. There is no "Confirmed" chip.
- CSS/bmms-workbench.css: `.wb-dash-reopened` (left margin) and `body.wb .wb-dash-status-line` (block, full width of the
  value column, wraps also a reason without a space, 500 characters). The orange chip is #8A5300 on #FDF3E1, 5.75:1.
- The list came back with the seven more columns (the reason of a reopened item, at most 500 characters). Until step UN6e
  it travelled in ViewState; it no longer does.
- ActionItemMgr and ActionItemDB are not changed.

Known items (Database/README.md): the Submit writes every listed row with the ticks read at View (a lost update); the
saves set no UpdatedOn or UpdatedBy and write no audit row; opening a panel for an item that no longer exists, View
and the drop-down handlers still go to the error page; nothing sets IsComplied to 1; the View button calls a script
function that does not exist; the meeting date boxes are not used by the list's query.

Drawn from: BMMS/DashBoard/DashBoard.aspx, .aspx.cs and .aspx.designer.cs (diff), BMMS/Master/Followup.aspx, .aspx.cs
and .aspx.designer.cs (diff), BMMSBAL/ActionItemMgr.cs and BMMSDAL/ActionItemDB.cs (diff), BMMS/CSS/CommonHTML.css and
bmms-workbench.css (diff), Database/README.md (section Step UN6d and its Known items).

### Update Minutes: one transaction and a confirmed followup (step FU3)

Code and database step 58 (BMMS-Fix-ConfirmedDecision-Step58.sql; install them together). Controller only (page access unchanged).
Master/MinutesUpdate.aspx(.cs), BMMSBAL/MinutesMgr.cs and MeetingMgr.cs, BMMSDAL/MinutesDB.cs and CommonDB.cs.

- Show (`btnUpdateMinutes_Click`, both ways the page opens the minutes): `LoadConfirmedFollowups(MeetingId)` calls
  `MinutesMgr.GetConfirmedFollowupMinutes(session user, MeetingId, out reason)` before the grid is bound. On Reason 8 or 4 the list panel is
  hidden and `MinutesMgr.ConfirmedFollowupRefusedMessage` is shown ("Your session is no longer valid. Please log in again." for 8,
  "You are not allowed to update the minutes." for 4). Otherwise the MinutesId values are kept in a set for the grid.
- RowDataBound: for a row whose MinutesId is in the set the Decision drop-down is disabled (greyed by the rule `select[disabled]` of
  bmms-workbench.css), with the tooltip `MeetingChangeReason.ConfirmedFollowupDecisionTooltip` ("Followup confirmed. Reopen it on the Followup
  page to change the decision.") on the drop-down and on its cell (a disabled select may show no tooltip), and the label `lblConfirmedHint`
  ("Followup confirmed", class `wb-followup-reopen-hint`, since step UI3a `wb-hint`, hidden for the other rows) is shown under it; the drop-down's `aria-describedby`
  points at the label. A disabled drop-down keeps its value through ViewState, so Submit sends Followup; the server rule applies in any case.
- Submit (`btnSubmit_Click`): the due dates are checked first, as before; then the rows are collected and sent in ONE call,
  `MinutesMgr.UpdateMinutesAll(rows)`, which returns a `MinutesSaveAllResult` (`Saved`, `OtherRefusal`, `ConfirmedAgendaNos`). On success the alerts
  are refreshed once (`AlertMgr.UpdateAlertByMeetingId`) and "The minutes of [Committee Name] meeting [Meeting No] were
  saved." is shown (since SX10; was "Successfully Saved"). On a refusal `MinutesMgr.SaveAllRefusalMessage` gives the
  message: the first refusal other than Reason 35 with " Nothing was saved." added, otherwise the Reason 35 message with every agenda number
  (`MeetingChangeReason.ConfirmedFollowupDecisionMessage`, numbers HTML-encoded). The grid is not bound again, so the values typed stay on screen.
  The old `SavedRowsText` ("Saved: agenda ... Not saved: ...") is removed.
- `MinutesDB.UpdateMinutesAll(rows, ContinueAfterReason 35)`: opens a connection with `CommonDB.OpenConnection`, begins a transaction and calls
  spr_UpdateMinutes for each row through `CommonDB.GetDataTable(transaction, ...)`. A row refused with Reason 35 does not stop the loop (so that
  every such row is named); any other refusal stops it. The transaction is committed only when every row returned Result 1, otherwise it is
  rolled back, so nothing of the Submit is written. An error rolls back (a second rollback error is swallowed) and is thrown on, so it is logged
  as before; a refusal is a normal result and writes no error-log line.
- `MinutesMgr.UpdateMinutes` (one row; the Directions and Actual Resolution saves) is unchanged in behaviour; both paths share the parameter
  list (`MinutesDB.UpdateMinutesParameters`, `MinutesMgr.ToDal`).
- Reason 35 is `MeetingChangeReason.ConfirmedFollowupDecision`; `MeetingChangeResult.RefusalMessage` maps it to the one-agenda text.
- Without step 58 the FU3 build shows an error page when Update Minutes opens the minutes (the read procedure is missing); an older build
  with step 58 keeps saving row by row and shows Reason 35 as "Record Not Saved" (Database/README.md, step FU3).

Drawn from: BMMS/Master/MinutesUpdate.aspx and .aspx.cs, BMMSBAL/MinutesMgr.cs, MeetingMgr.cs, BMMSDAL/MinutesDB.cs, CommonDB.cs (diff, read in
full), Database/README.md (section Step FU3).

### The Minutes Items list on Finalize Minutes and Minutes Confirmation (step MF1)

Code only; no database step, no procedure changed. Controller only (the pages' access is unchanged: PageAccess.xml and
PageSettings.xml are not touched). Master/MinutesFinalization.aspx(.cs) and Master/MinutesConfirmation.aspx(.cs).

Data, in the business layer (BMMSBAL/MinutesMgr.cs):

- `MinutesMgr.GetMinutesItemList(int MeetingId)` reads `MinutesDB.GetMinutesByMeetingId(MeetingId, -1, -1)`, that is the
  existing spr_GetMinutesByMeetingId (View_Minute, all departments, as Update Minutes reads it), and returns a
  `MinutesItemList`: `Items` (a DataTable with the text columns AgendaNo, SubjectNo, ShortText, Decision,
  ActualResolution), `Total` (rows) and `NotSaved` (minutes not saved in Update Minutes). The rows are sorted by AgendaNo
  ascending, as text (View_Minute.AgendaNo is varchar(50)).
- A minute counts as saved when StatusId is 1 (the rule of fn_WorkflowState.MinutesUpdated); every other StatusId
  (or NULL) counts in `NotSaved`. For a minute not saved, Decision and Actual Resolution are the constant
  `MinutesMgr.NotYetRecorded` ("Not yet recorded"): the stored values are the defaults Agenda Finalize wrote. For a saved
  minute an empty Decision, or an Actual Resolution that is empty after `HtmlCleaner.ToPlainText`, is
  `MinutesMgr.NotRecorded` ("Not recorded"). SubjectNo NULL or 0 is "-".
- `HtmlCleaner.ToPlainText(string html)` (BMMSBAL/HtmlCleaner.cs): null or empty gives an empty string. It replaces
  tags with the existing `TagPattern`: br and the start or end of p, div, li, ul, ol, tr, td, th, table and h1 to h6 give
  a space, any other (inline) tag gives nothing, so a word with a bold part stays one word. Then `HttpUtility.HtmlDecode`
  (so `&amp;` becomes `&`, `&nbsp;` a space), control characters are dropped and every run of white space becomes one
  space. The result is plain text, not HTML: it is encoded once, on the page. Text typed as `<b>x</b>` is stored by
  `HtmlCleaner.Clean` as `&lt;b&gt;x&lt;/b&gt;`, is not a tag here and comes back as the literal text. The existing
  methods of HtmlCleaner are unchanged.

The list on the page (both pages, the same markup):

- `pnlMinutesItems` (Visible false until a meeting is chosen) holds a second `wb-card` headed "Minutes Items" with
  `div.wb-table-scroll` and the GridView `grvMinutesItems` (`wb-table`, SkinID grvSkinNoPaging, no paging, no sorting,
  `EnableViewState="false"`), the same pattern as the pending list of Agenda Finalize. The five columns are TemplateFields
  headed Agenda No, Subject No, Short Text, Decision, Actual Resolution; each cell is `HttpUtility.HtmlEncode(Eval(...))`,
  once. Agenda No and Subject No have the cell class `wb-col-action`; Short Text and Actual Resolution `wb-col-text`.
  `EmptyDataTemplate`: "No items in this meeting." (class `divNoRecord`).
- bmms-workbench.css, new shared rule `.wb-table > tbody > tr > td.wb-col-text` (white-space normal, overflow-wrap and
  word-wrap break-word). The rule is element plus class so that it outranks the single-class `wb-col-action` style of the
  grid. Owner decision (Q3): in the grid's auto layout one unbroken string longer than the column widens it and the list
  scrolls sideways inside `wb-table-scroll` (Known items in Database/README.md).
- `ddlMeeting_SelectedIndexChanged` is new on both pages (an owner-approved exception to "no new events": `ddlMeeting`
  already had `AutoPostBack="true"` and no handler). It calls `MsgHide()` and then `LoadMinutesItems`. The committee
  handler (`ddlCommittee_SelectedIndexChanged`) reloads the meeting drop-down and now ends with `HideMinutesItems()`.
- `LoadMinutesItems`: with Committee Name or Meeting No at -Select-, it calls `HideMinutesItems()` and stops; otherwise it
  reads `GetMinutesItemList`, binds the grid, shows the panel and sets the text of the button's confirm.
  `HideMinutesItems()` hides the panel, empties the grid and puts back the default confirm text of the markup (constant
  `DefaultConfirmText` in each code-behind: it must be kept equal to the OnClientClick of the markup).
  After a refused `btnFinalize_Click` or `btnConfirm_Click` and after a failed `PageValidation` the page calls
  `LoadMinutesItems` again, so the list is current and the page's message stays (Committee and Meeting stay selected
  after a postback, as before). Since step AF1 a successful Finalize or Confirm does not do this: the meeting drops out of
  the Meeting No list (see "The meeting lists and the Agenda Finalize confirm (step AF1)"). `btnCancel_Click` calls `HideMinutesItems()` and then redirects to the Dashboard, as before.

The confirm texts (built on the server when the list loads, from the same rows as the list, D3):

- The confirm is `return confirm('...');` set on `OnClientClick` of the button through `ConfirmScript`, which passes the
  text through `HttpUtility.JavaScriptStringEncode`. The text holds fixed words and counts only, never text of the
  data.
- Finalize Minutes (`n` = `Total`, `m` = `NotSaved`; `IsNew` from `MeetingMgr.GetMeetingWorkflowState(MeetingId)`, the
  meeting created after step 23):

| Case | Confirm text | Server refuses |
|---|---|---|
| T1: n > 0, m = 0 | "Do you want to Finalize this Meeting Minutes? Items: [n]." | No |
| T2: n > 0, m > 0, not IsNew | "Do you want to Finalize this Meeting Minutes? Items: [n]. Not yet saved in Update Minutes: [m]." | No (an older meeting is finalized with unsaved minutes) |
| T3: n > 0, m > 0, IsNew | "Items: [n]. Not yet saved in Update Minutes: [m]. These minutes cannot be finalized until every item is saved in Update Minutes. Nothing will be finalized." | Yes, Reason 19 (or an earlier Reason) |
| T4: n = 0 | "This meeting has no minutes to finalize. Nothing will be finalized." | Yes (Reason 19 for IsNew; "No Minutes For the selected Committee/Meeting" for an older meeting) |

- Minutes Confirmation: "Do you want to Confirm this Meeting Minutes? Items: [n]." (counts only; no hint for n = 0, a
  Known item).
- Finalize stays clickable in every case (the confirm does not block it): OK posts back and the server's refusal shows
  as before. Spr_MinutesFinalizeByMeetingId refuses (Reason 19) a meeting created after step 23 with MinutesTotal = 0 or
  MinutesUpdated < MinutesTotal; an older meeting is not refused for unsaved minutes, and an older meeting without minutes
  is refused by the page itself before the procedure is called.

The advance warning on Finalize Minutes (C7, narrowed by C8). `LoadMinutesItems(bool showWarning)`: the handler
`ddlMeeting_SelectedIndexChanged` passes true; the calls after a Finalize or a failed validation pass false (the
message of that action stays). When `showWarning` is true and the case is T3 or T4, the page's message block shows the
refusal in advance, with the warning look (`MessageKind.Warning`):

- not `IsNew` (an older meeting) and no minutes: `NoMinutesMessage` ("No Minutes For the selected Committee/Meeting"), the
  constant `btnFinalize_Click` also uses;
- `IsNew` and `AgendaFinalized` and `AttendanceRecorded` (the three values from the same `GetMeetingWorkflowState` call):
  `MeetingChangeReason.MinutesNotUpdatedMessage(NotSaved + "/" + Total)`, the same text and counts the server gives for
  Reason 19;
- `IsNew` without a finalized agenda or without recorded attendance: no warning, because spr_MinutesFinalizeByMeetingId
  refuses first with Reason 17 or 18, which the page does not forecast (the T3 or T4 confirm still says nothing will be
  finalized; the reason shows after OK).

The message is cleared by `MsgHide()` when the committee or the meeting changes, and on Cancel; the message of a Finalize
replaces it. No other refusal is forecast.

Not changed: Finalize and Confirm behaviour, procedures, mails, alerts, audit rows, control ids, validators,
UpdatePanels, the other onclick handler (`MinutesFinalizeValidation`; removed in step UI3a, it was never defined), the acting-user check of the minutes procedures
(not added; a separate step).

### The meeting lists and the Agenda Finalize confirm (step AF1)

Code only; no database step, no procedure changed. Master/AgendaFinalization.aspx(.cs), MinutesFinalization.aspx(.cs),
MinutesConfirmation.aspx(.cs) and BMMSBAL/MeetingMgr.cs. Markup, control ids, look and page access are unchanged.

The list (BMMSBAL/MeetingMgr.cs):

- `enum MeetingAction` (AgendaFinalize, MinutesFinalize, MinutesConfirm) and
  `MeetingMgr.GetMeetingsToActOn(int CommitteeId, MeetingAction Action)`. It reads `MeetingDB.GetMeetingByCommitteeId`, the
  existing spr_GetMeetingByCommitteeId (View_Meeting, all meetings of the committee), and copies the rows to keep into a clone
  of the table, in the same order. The status columns are compared trimmed, in upper case, "" for NULL.
- AgendaFinalize: AgendaStatus equals OPEN (spr_CheckAgendaFinalizeByMeetingId); NULL is not kept. MinutesFinalize:
  MinutesStatus is neither F nor C (spr_CheckMinutesFinalizeByMeetingId, spr_CheckMinutesConfirmByMeetingId); status only, so
  a meeting not ready yet stays and the MF1 messages explain; NULL is kept. MinutesConfirm: MinutesStatus is F.
- The procedures still decide. The other pages that read spr_GetMeetingByCommitteeId (Master Attendance, Committee, Followup,
  Meeting, MeetingMember, MinutesUpdate; Report AgendaApproval, AttendanceDetails, Followup, FollowupActionTaken, Notice, Reports,
  SendMail, SittingFeesApplicable) keep every meeting.

On each of the three pages:

- `LoadMeetings(bool showEmpty)` replaces the old reading in `ddlCommittee_SelectedIndexChanged` (which passes true): it keeps the
  rows in `ViewState["dtMeeting"]` and fills Meeting No. With showEmpty, a chosen committee and no row, `MsgDisplay` shows the
  page's constant `NoMeetingMessage`: "This committee has no meeting with its agenda still to finalize." (Agenda Finalize),
  "This committee has no meeting with minutes still to finalize." (Finalize Minutes), "This committee has no meeting with
  finalized minutes waiting for confirmation." (Minutes Confirmation).
- After a success (Result 1) the page calls `LoadMeetings(false)`, so the meeting drops out, Meeting No is "- Select -" and no
  empty-list message replaces the success message. Agenda Finalize: `ReloadAfterFinalize` also calls `LoadAgenda`,
  `BindGridView` and `SetFinalizeConfirm`; it is called on both success branches (with agenda items, and "Agenda Finalized (no
  agenda items)."). Finalize Minutes: `ReloadAfterFinalize` calls `LoadMeetings(false)` and `HideMinutesItems`. Minutes
  Confirmation does the same inline and returns before `LoadMinutesItems`. After a refusal nothing is reloaded for the list and the meeting stays
  chosen (Finalize Minutes and Minutes Confirmation read the Minutes Items list again, as in MF1).

The Agenda Finalize confirm (`SetFinalizeConfirm`, called after the committee and the meeting handlers and in `ReloadAfterFinalize`):

- It sets `OnClientClick` of `btnFinalize` to `return confirm('...');` through `ConfirmScript`, the text passed through
  `HttpUtility.JavaScriptStringEncode`. With Committee Name or Meeting No at "- Select -" it is `DefaultConfirmText`, "Do you want
  to Finalize this Meeting Agenda?", which must be kept equal to the markup's OnClientClick.
- Counts: approved = the rows of `AgendaMgr.CheckAgendaByMeetingId(MeetingId)` whose ControllerApprovedStatus is "Approved"
  (the rows spr_AgendaFinalizeByMeetingId copies to the minutes); to be rejected = the rows of `ViewState["dtAgenda"]`, the pending
  list `LoadAgenda` reads with spr_CheckAgendaApprovedByMeetingId (AgendaStatusCode AC or AMA), the items `btnFinalize_Click` rejects with a mail each.
- Text: "Finalize the agenda of [committee], Meeting No [no]?" (the selected texts of the two drop-downs), then for no rows: " This
  meeting has no agenda items, so it will have no minutes."; otherwise " Approved items that go to the minutes: [A]." or " No item
  is approved, so no item goes to the minutes.", then " Items not yet approved that will be rejected, with a mail for each: [R]."
  or " No item will be rejected."
- The counts are read when the meeting is chosen, not when Finalize is pressed (a Known item in Database/README.md).

Not changed: the procedures, refusals, Reasons, locks, audit rows and mails; the MF1 confirm texts and warnings; PageAccess.xml.

### The Followup reports (step FU2b)

Step FU2b (database step 49) changed Report/Followup.aspx (Followup and Followup Summary), Report/FollowupActionTaken.aspx
(Followup by Department), the data and business layers behind them, and the reopen reason check of Master/Followup.aspx.

- Data layer. `ActionItemDB.GetFollowupReport(ActingUserId, CommitteeId, MeetingNoSearch, MeetingId, FromMeetingId,
  ToMeetingId, DepartmentId, ConfirmStatus, out Reason)` calls `spr_GetFollowupReport`;
  `ActionItemDB.GetFollowupByDepartmentReport(ActingUserId, CommitteeId, MeetingNoFrom, MeetingNoTo, DepartmentId,
  int? SubjectNoFrom, int? SubjectNoTo, out Reason)` calls `spr_GetFollowupByDepartmentReport` (a null subject number is sent as
  DBNull). Both use stored procedures and parameters only; `Reason` comes from `MinutesDB.RefusalReason`. Removed:
  `ActionItemDB.GetFollowup(string)` (the one path that ran a text it was given, the string SQL of the reports),
  `ActionItemDB.GetFollowupReportForManagement` and `ActionItemDB.GetActionItemByMeetingIdDeptId`.
- Business layer. `ReportsMgr.GetFollowupReport` has the acting user and `out Reason` and no longer builds SQL text;
  `ReportsMgr.GetFollowupReportForManagement` is removed. `ActionItemMgr.GetFollowupByDepartmentReport` replaces
  `ActionItemMgr.GetActionItemByMeetingIdDeptId`. `ActionItemMgr.ReopenBlankCharacters` (27 characters written as code points)
  and `ActionItemMgr.IsBlankReopenReason(string)` are the one list of blank characters for a reopen reason; `ReopenFollowup`
  and the Reopen Save of Master/Followup.aspx.cs both use it, and `spr_ReopenFollowup` has the same list.
- `FollowupStatusText`: new `PendingWord`, `Word(confirmed, action, WordOnly)` ("Pending", "Confirmed", "Confirmed (before
  history)"; with WordOnly only "Pending" or "Confirmed") and `Line(confirmed, action, reason, on, name, login, active)` (the
  Confirm line for a confirmed item whose latest row is a Confirm, the Reopen line for an item not confirmed whose latest row is
  a Reopen, else empty).
- Report/Followup.aspx(.cs). Both roles call `ReportsMgr.GetFollowupReport(UserId, ...)`; `reportReason` (was
  `managementReason`) not 0 shows `ReportsMgr.ReportRefusedMessage(reportReason)` and no grid, in View, Generate and the other
  handler. The Confirmed Status choice "Not Confirmed" is "Pending" (value 0). The grid has a TemplateField headed "Followup
  status" (a Literal filled by `StatusCellHtml`: the word and the line, each HtmlEncoded, in the classes `wb-followup-status` and
  `wb-followup-status-line`; the Summary has the word only; the cell is 220 px wide). The generated Followup report adds
  `StatusBlockHtml` (FOLLOWUP STATUS, the word in bold, the line under it, wrapping) after ACTION TAKEN; the printed Summary has a
  "Followup status" column with the word (`StatusWordOf(row, true)`). The minutes status (grid column, "Minutes status" lines,
  Summary column) follows `forManagement`, which is read from the database in Page_Load (`HasRole("mgmt")`), no longer whether the
  rows hold the mark column. The From and To meeting dates are still not used.
- Report/FollowupActionTaken.aspx(.cs). `GetCommitteeFollowupRows(DepartmentId, SubjectNoFrom, SubjectNoTo)` calls
  `ActionItemMgr.GetFollowupByDepartmentReport` with the session's UserId (0 when there is none: the procedure answers Reason
  8); the two RowFilters (committee, subject range) are gone, and `GetFollowup` parses both subject numbers with `int.TryParse`
  before it sends them. `reportReason` not 0 shows the refusal message in the grid, the subject lists (disabled), Generate Report
  and the check of Submit. The grid has the same "Followup status" column; the report's Subject cell holds the word in bold and the
  line (10 pt) under the subject, HtmlEncoded.
- Master/Followup.aspx: the script that checks the reopen reason ("<" followed by a letter, "!", "/" or "?", or "&#") first
  clears and hides the server's message line (`pReopenPanelMessage`), so one message shows. Its Reopen Save uses
  `ActionItemMgr.IsBlankReopenReason`.

Known items (Database/README.md): the From and To dates; `btnSendMail_Click` and `CreateBodyText` of Report/Followup.aspx are
still in the page and unreachable; a 500-character reason without spaces in the Word export is an owner check.

Drawn from: BMMS/Report/Followup.aspx(.cs) and FollowupActionTaken.aspx(.cs) (diff), BMMS/Master/Followup.aspx(.cs) (diff),
BMMS/FollowupStatusText.cs (diff), BMMSBAL/ReportsMgr.cs and ActionItemMgr.cs (diff), BMMSDAL/ActionItemDB.cs (diff),
Database/README.md (section Step FU2b).

### Lists are not kept in ViewState (step UN6e)

Rule (owner decision R29, Dashboard and Followup only): a list is not kept in ViewState. Stage A is built, stage B is not.

- Stage A, Dashboard.aspx.cs. `LoadActionItemGRV` no longer writes `ViewState["dtActionItem"]`, and the places that cleared
  it (a refused filter choice, Reason 4, Reason 8, a failure, an exception) no longer have to. `OnPagingAction` sets the page
  index and calls `LoadActionItemGRV()`, which reads the list again through `ActionItemMgr.GetDashboardActionItems` (so
  spr_GetDashboardActionItems) with the acting user id and the Committee and Department filters. The Show All, Read and Unread
  links and every save already read it again. `BindActionItemGRV` shows the last page there is when the list changed so that
  the page asked for no longer exists. ViewState keeps `ActionMode`, the page number, the filters and the panel flags; the
  grids keep only their own row state. There is no message between pages, and rows, order, paging, bold unread, the due date
  and the status lines are as before. When the read at a paging step fails, the card shows the failure message of
  `LoadActionItemGRV` ("The action items could not be loaded. Reload the page to try again.").
- Stage B, not built (owner decision): display-only row controls without ViewState, with every list read again before the
  page is drawn. The Followup page is unchanged: it keeps every row of its grid.
- Users see no change.
- Size of the `__VIEWSTATE` field in characters, as measured for the step (a scratch copy of the site against two throwaway
  database copies; Database/README.md, section Step UN6e): the Controller's Dashboard on a copy of BMMS_Test 23,316 before and
  7,788 after; on a copy filled to about one year of use 899,196 before and 21,908 after (Manager 61,496 and 22,992, User
  59,680 and 21,176); Followup of a Controller with a committee of about 110 followups 85,016, unchanged. After stage A the
  filled-copy Dashboard is still over the proposed 20 KB (20,480), what is left being the grids' row state; whether to build
  stage B waits for the owner (Known items).
- The tester guards the rule: the pack page-assets fails when the Controller's Dashboard `__VIEWSTATE` is over 12,900
  characters (see chapter 10, "The page-assets pack (step UN6e)").

### Stylesheet version stamp (step UN6e)

BMMS/AssetVersion.cs (new; listed in BMMS.csproj) is the shared helper. `AssetVersion.Register(page, containers)` is called
from the Page_Load of Main.Master and MainNoMenu.Master (the page header and the ContentPlaceHolder1 content) and of
Default.aspx (the header). It adds a `PreRenderComplete` handler that goes through the direct children of the header and of
each container: every `<link rel="stylesheet">` with a local `.css` address (no query, no fragment, no colon, no leading
double slash, no backslash) gets `?v=` and the first 8 hex characters (lower case) of the SHA-256 of the file.

- The address is resolved from the control that holds the link (`ResolveUrl`, `Server.MapPath`), so a path in a content page is
  relative to that page.
- The stamp is computed once per file and kept for the life of the application (a static, case-insensitive dictionary). A
  changed file gets its new stamp when the application restarts, which a deployment does; a stylesheet changed or added
  without a restart keeps the old stamp until the application recycles.
- A missing or unreadable file, or an address that cannot be mapped, keeps its link without `?v=`: no error and no line in
  the error log (the missing result is cached too).
- Content links need `runat="server"` to be controls: the link of bmms-forms.css in Master/Agenda.aspx and MinutesUpdate.aspx
  and of ColorPicker/js_color_picker_v2.css in Master/Committee.aspx and Meeting.aspx got it for this step. The two master
  pages carry the other links; the pages with their own links are Default.aspx and these four.
- Local `.js` links (BrowserSecurity.js, ColorPicker/color_functions.js and js_color_picker_v2.js) are not stamped (an option
  only; Known items). The menu script is the exception (step TM1, below).
- Since step TM1 the helper covers the stylesheets and the menu script. `AssetVersion.Url(owner, path)` returns the address of a
  local file with `?v=` and the same stamp, for an address written in markup: Main.Master writes
  `<script src="<%: BMMS.AssetVersion.Url(this, "~/JScript/bmms-menu-touch.js") %>">`. A path that is not local, or a file that is
  missing or cannot be read, gets its resolved address without `?v=`. The path rule is shared (`IsLocalPath`; `IsLocalCss` adds
  the `.css` ending, unchanged). The page-assets pack checks the stamp on the Controller's Dashboard (chapter 10).
- Since step SP2 `AssetVersion.StampScript(manager, path)` gives a script of the ScriptManager the same stamp: it sets
  `ScriptReference.Path` to `AssetVersion.Url(...)` for the reference whose path is exactly the one given. Main.Master,
  MainNoMenu.Master and Default.aspx call it in Page_Load for `~/JScript/AsyncPostBackError.js`, so a changed message-bar
  script reaches the browser without Ctrl+F5 (`/JScript/AsyncPostBackError.js?v=<stamp>`). Since step SX1 they call it for
  `~/JScript/Validation.js` too (changed in SX1: the hidden Meeting Color Code box is no longer checked), and the page-assets
  pack checks that stamp on the sign-in page, the Controller's Dashboard and "Change Password" at the first sign-in. The other
  ScriptManager scripts (ddlevelsmenu.js, RichTextEditor.js) are not stamped; the AsyncPostBackError.js stamp is not checked
  by the pack.
- Effect: the browser fetches a stylesheet again when it changed and keeps it otherwise, so nobody has to clear the browser
  cache after a CSS change; Ctrl+F5 is a fallback only. MainMaster.css is linked twice by both master pages (the second link
  does nothing; Known items).

Drawn from: BMMS/AssetVersion.cs (read in full), BMMS/MasterPage/Main.Master.cs, MainNoMenu.Master.cs and BMMS/Default.aspx.cs
(diff), for TM1 BMMS/MasterPage/Main.Master and BMMS/AssetVersion.cs (diff), BMMS/DashBoard/DashBoard.aspx.cs (diff), BMMS/Master/Agenda.aspx, MinutesUpdate.aspx, Committee.aspx and Meeting.aspx
(diff), BMMS/BMMS.csproj (diff), Database/README.md (section Step UN6e and its Known items), Tests/packs/page-assets/README.md.

### The Governance Matrix page (step GM1a)

BMMS/Report/GovernanceMatrix.aspx(.cs, .designer.cs) is read only: no control saves anything. It is listed in
PageAccess.xml for `admin,controller`, has an entry in PageSettings.xml (title "Governance Matrix") and one link in each of
two menus in MenuUserControl.ascx (the Admin menu, between Audit Trail and Reset Database, and the Controller's Reports
menu, after Followup by Department). `Page_Load` calls `RequireRole("admin", "controller")` first (the role is read from the
database on every request), then `Common.InitSetup`.

- Two views in two panels, switched by the buttons "Matrix" and "Change log" (`aria-pressed` and the button style show the
  active one). The matrix view opens with As on today, All departments and All transactions; the change log filters are
  loaded when the Change log button is first clicked (last 30 days, "- All -", "All departments", "All change types"; the
  users from spr_GetGovernanceLogUsers, the departments of today). A refused or failed read of the filters leaves them
  unloaded, so the next click tries again.
- Every fresh visit starts from the defaults: the response is no-cache and no-store, and the fields carry
  `autocomplete="off"`. The choices are kept within the page by the postback. A reload after a postback re-sends the form.
- The breadcrumb names the menu: "Admin" when the user has the Admin role, else "Reports".
- The matrix is read by three procedures in this order: `GetSettings`, `GetDepartments`, `GetMatrix` (each takes the
  acting user from `Session["UserId"]`; a Reason other than 0 becomes the text of `GovernanceMgr.RefusalMessage`, and a failure
  writes the error log and shows "The governance matrix could not be loaded. Reload the page to try again."). The date is parsed
  as dd-MMM-yyyy or d-MMM-yyyy; a text that does not parse gives "Enter a valid date (dd-MMM-yyyy)." before any call. The
  Department filter is filled with the departments of the day, a department not active on that date marked "(inactive)".
- `GovernanceMgr.BuildMatrix` makes one row per transaction and department. A transaction is a rule of the database
  (agenda entry, Manager and Controller approval, action items: people from the procedure; the notes are written in the
  class) or a page rule (agenda finalisation, minutes update, finalisation and confirmation, Followup, meeting, committee,
  attendance, User Master, Department Master, System Settings): the roles come from `PageAccessModule.RolesForPage` and
  the people of those roles from the "H" rows of the procedure. Executive is left out of the Followup row as "can open the page
  to read only" (a list in `GovernanceMgr`, because PageAccess.xml lets it open the page and only the procedures refuse its
  saves).
- The Settings block shows `DeptNoManagerAction` and `AgendaControllerBypass` as on the date, as words. The Read-only access
  block is built from the menu and the page rules: `GovernanceMgr.ReadMenu` reads MenuUserControl.ascx itself (the role
  blocks and the drop-downs, with comments left out; a text with no link gives null and the block says "The menu or the page
  rules could not be read.") and `BuildReadOnly` keeps, for Management and Executive, the entries the menu shows and
  PageAccess.xml allows, named "Dashboard", "Dashboard (read only)" (Management), "[title] report" for a page under Report/ and
  "[title] page" (with "(read only)" for Executive on Followup). The "read only" mark of the Management Dashboard comes
  from a one-line list in `GovernanceMgr` (Known items in Database/README.md).
- People are "Name (login)" through `Common.UserDisplayName`; "(system account)" and, for an earlier date, "(inactive now)"
  are added by `GovernanceMgr`. The notes of an earlier date are added by the page (the four texts of the requirement).
- Exports: both views have Print (a client script, `window.print()`; the page adds a print-only `@page { size: landscape; }`
  style to its head, and the filters, buttons and breadcrumb carry the class `wb-noprint`), Export to Excel (CSV) and
  Export to PDF. The CSV and the PDF are built by the page from the same reads as the grids (the page reads again at the click):
  `GovernanceMgr.Csv` (every cell quoted; a cell that begins with = + - @, a tab or a carriage return gets a leading '; UTF-8
  with a byte order mark; the file name GovernanceMatrix-yyyymmdd.csv or GovernanceChangeLog-yyyymmdd-yyyymmdd.csv) and
  `GovernanceMgr.HtmlTable` through `PDFUtilities.HtmlReportToPdf` with `ReportHeader.Html()` (every value
  HTML-encoded; since step SX12, see "The print header (step SX12)"). The download is sent with `X-Content-Type-Options: nosniff` and ends the request with `Response.End()`.
- The change log rows are shown as "Changed on" (dd-MMM-yyyy HH:mm), "Changed by" ("(user no longer exists)" when the key is
  empty), the change type name, the user, the department or the setting name, the old and new value (a setting value as
  words) and the source ("Recorded", "From history", "From audit trail"). A deleted user in the user filter is marked
  "(deleted)", an inactive one "(inactive)".
- Every value on the page is plain text, encoded by the `BoundField` columns, the literals (`HtmlEncode`) and the exports.

Drawn from: BMMS/Report/GovernanceMatrix.aspx and .aspx.cs (read in full), BMMSBAL/GovernanceMgr.cs (read in full), BMMS/PageAccessModule.cs (diff), BMMS/UserControl/MenuUserControl.ascx (diff), BMMS/XML/PageAccess.xml and PageSettings.xml (diff), Database/README.md (section Step GM1a).

### The report filter pages in the Workbench look (step UI2b)

Step UI2b (code only, no database step) gave the 13 report filter pages the form look of Committee Master. No behaviour
changed: control IDs, events, handlers, messages, role checks and the URLs sent to ViewReport.aspx are the same as before.

- Titles. The breadcrumb and the h1 follow the menu names. On Reports.aspx and Followup.aspx the text is `lblPageHeader.Text`,
  set in Page_Load from the query string (the leading ":: " and the word "Report" were dropped: "Minutes", "Minutes Extract",
  "Agenda Summary", "Agenda Details"; "Followup", "Followup Summary"); the breadcrumb prints it with `<%: lblPageHeader.Text %>`.
- Tab titles (PageSettings.xml). New entries: `followup_summary` ("Followup Summary", `~/Report/Followup.aspx?fc=summary`),
  `MeetingCalendar`, `SittingFeesApplicable`, `SittingFees`, `AttendanceDetails` and `AgendaApproval`. `CommitteeMaster` and
  `MeetingMaster` now read "Committee Master" and "Meeting Master" (they held the class names). Report/Followup.aspx.cs calls
  `Common.InitSetup("followup_summary")` when `fc=summary` and `Common.InitSetup(className)` otherwise; the class name stays the
  name the error log uses for both.
- No XML comments in PageSettings.xml. `Common.InitSetup` loops over every child node of `pageSettings` and reads
  `childNode.Attributes["Name"].Value`; a comment node has no attributes, so one comment in the file would make every
  `InitSetup` call fail with a null reference. Keep the file to `page` elements only.
- Required marker. The red `*` (`span.wb-req`) is inside the label. It was added only where the server already refuses an
  empty value: Committee Name on Reports and Report/Followup (Generate refuses; View does not check, a known item), Committee
  and Meeting No on Followup by Department, To on Send Mail. Markers that existed moved into the label.
- Buttons. Reports and Report/Followup keep today's order, View as `wb-btn` and Generate (and Cancel) as
  `wb-btn wb-btn-secondary`. Followup by Department has Submit as the primary button of the Filter card and Generate Report as
  the primary button of the Print details card. Notice has Create PDF primary and Send Mail secondary. The other pages have one
  primary button (Submit, Send Mail, Generate Report, Create PDF).
- `.wb-page.wb-page-fit` (bmms-workbench.css; owner's test G1). `.wb-page` has `min-height: 420px` (room for the calendar
  pop-ups below short forms); a page whose grid follows `.wb-page` in its old frame would start 78 to 180 px under the filter
  card. The modifier sets `min-height: 0` and was on Committee Master, Meeting Master, Committee Member, Meeting Calendar,
  Sitting Fees Applicable and Attendance Details; since step UI3d those grids are inside `.wb-page` and the six pages no
  longer have it (see "The report grids in the list card and the readonly report date boxes (step UI3d)"). `.wb-page`
  itself is unchanged.
- `.wb-filter-meetno` (bmms-workbench.css; owner's test G2). `body.wb select.wb-filter-select.wb-filter-meetno` is 112 px wide
  (min-width 0), so a five-digit meeting number and "- Select -" show whole with the arrow. It is on the 11 meeting number
  pickers of Report/Reports.aspx (ddlMeetingNo, ddlMeetingNoFrom, ddlMeetingNoTo), Report/Followup.aspx (the same three),
  Report/FollowupActionTaken.aspx (ddlMeetingNoFrom, ddlMeetingNoTo) and Master/Followup.aspx (the same three, from step UI2a).
  The Subject No pickers keep `wb-filter-short` (80 px). Use `wb-filter-meetno` on any new meeting number picker.
- Inline grids. UI2b kept the old grid look (`formContent`, `formPanel`, `divRow`, `contentTable1`) outside `.wb-page` (rule R12
  of the requirement), and where the code-behind did not hide the grid's panel the frame showed as an empty 14 px strip. Step
  UI3a reversed R12 for Minutes > Followup and step UI3d for the ten report grids: each is now a list card inside `.wb-page`
  (see the UI3d section below); no report grid sits outside `.wb-page` any more.

Known items of the step are in Database/README.md, "Known items for later steps". Drawn from: the markup and code-behind diff of
the 13 pages, BMMS/XML/PageSettings.xml and BMMS/CSS/bmms-workbench.css (diff), BMMSBAL/Common.cs (InitSetup).

### Followup in the Workbench look and the calendar pop-ups (step UI3a)

Step UI3a (code only, no database step) gave the rest of Master/Followup.aspx the look of the Masters, removed an onclick
of a browser function that never existed from five buttons, and brought every calendar pop-up in front. Control IDs,
events, validators, UpdatePanels, confirmations, messages, role checks and the FU1 / UN6d / FU2 rules are unchanged.

- List. The grid is in a second card "Followups" inside `.wb-page`: `wb-toolbar` (the read-only line `pFollowupReadOnly`),
  `wb-table-scroll`, the GridView with `CssClass="wb-table wb-table-wrap-head"` (headings may take two lines, as the User
  Master grid of step G1) and the column classes `wb-col-action`, `wb-col-text` and `wb-col-status`. Row buttons are
  `wb-link-btn wb-link-edit`; Submit (`wb-btn`) is in a `wb-toolbar` under the grid. The old frame (`formContent`,
  `formPanel`, `divRow`), the inline font, colour and height of the grid and the column widths of the markup are gone.
- `.wb-toolbar:not(:has(*))` takes no room, so the toolbars of a list without Submit (Executive, or no Pending row) and
  without the read-only line leave no empty strip. It needs `:has()` (current Chrome and Edge).
- Status column. `.wb-table > tbody > tr > td.wb-col-status` is 260 px wide, at least 200 px, and wraps
  (`overflow-wrap: anywhere`). The status word and lines keep `wb-followup-status`, `wb-followup-status-line` and
  `wb-followup-status-ddl` (the followup and followup-reports packs read them); `wb-followup-status-cell` stays for the
  grids of Report/Followup.aspx and Report/FollowupActionTaken.aspx. `.wb-col-status .wb-link-btn` (Reopen) has 4 px
  above it.
- Panels. The three panels keep the shared popup frame (`MyPopupOuter`, `MyPopupContent`, `MyPopupContentInner` of
  CommonHTML.css, also used by the Dashboard). The inner div carries `wb-dialog` (`.MyPopupContentInner.wb-dialog`: no
  background and no border of its own) and holds `.wb-page.wb-page-fit` > `.wb-card` > `.wb-card-header` (the title, no
  "::") > `.wb-card-body`. `.wb-dialog .wb-dash-message` is 600 px wide at most, as the editor. The editor panels put
  their buttons in `wb-actions wb-actions-flush` (`.wb-actions.wb-actions-flush`: no left padding, the buttons start
  under the editor); Save is `wb-btn`, Cancel / Close `wb-btn wb-btn-secondary`. The Reopen panel names the item in
  `p.wb-dialog-text` and has a label and field row (`lblReopenReason`, `AssociatedControlID="txtReopenReason"`) with the
  hint "At most 500 characters." and, under it, `div.wb-field-full` (`aria-live="polite"`) with the panel messages.
- `wb-hint` (`.wb-hint`: a block line in the muted colour, 4 px under its field; in a `.wb-field` it takes the full
  width) is the neutral hint class. It replaced `wb-followup-reopen-hint` and is used by the Reopen reason, the date
  boxes of Followup and `lblConfirmedHint` ("Followup confirmed") of Master/MinutesUpdate.aspx.
- Date boxes. `txtFromDate` and `txtToDate` carry `wb-date-picker` and the HTML attribute `readonly`
  (`Attributes["readonly"]` in `InitCtrlAttributes`), not the TextBox `ReadOnly` property: ASP.NET drops the posted value
  of a ReadOnly TextBox, so the date the calendar writes would be lost. The attribute is kept in ViewState and is on
  the boxes after every postback. The old `onfocus="this.blur();"` and `TabIndex="-1"` are gone, so the boxes take the
  focus. `.wb-page input.wb-date-picker[readonly]` keeps the look of a date box (not the grey of a read-only field). The
  hint `span#hintFollowupDates` ("Pick the dates with the calendar buttons.") is referenced by `aria-describedby` on
  both boxes; the To box has `aria-label="Meeting Date To"`; the calendar buttons have AlternateText and a ToolTip. The
  toolkit's calendar (AjaxControlToolkit 1.0.20229) cannot pick a day by keyboard (known item). The list does not use
  the two dates (BindFollowup, as before).
- Radio lists. `rdoMeatingNoSearch` and `rdoConfirmStatus` have `role="radiogroup"` and `aria-labelledby` on the plain
  ids `lblMeetingNoSearchGroup` and `lblConfirmStatusGroup`; the Meeting No. field has `role="group"` with
  `aria-labelledby="lblMeetingNoGroup"`.
- Message focus. `btnSubmit_Click` and `btnReopenSave_Click` set `focusMessage`; `MsgDisplay` then registers the
  startup script `FollowupFocusMessage()`, which waits for the end of the partial postback (`endRequest`) and focuses
  `divErrLogin` (`tabindex="-1"`). Focusing earlier is undone by the scroll restore of
  `MaintainScrollPositionOnPostback`. The two `SetFocus(ddlCommittee)` calls are removed. Messages shown inside the
  Reopen panel keep the focus in the panel.
- Removed onclick lines. `Attributes.Add("onclick", "return MinutesFinalizeValidation();")` (or
  `AgendaFinalizeValidation`) is removed from Master/Followup.aspx.cs (View), Report/Followup.aspx.cs (View),
  Master/MinutesUpdate.aspx.cs (Update Minutes), Master/AgendaFinalization.aspx.cs and Master/MinutesFinalization.aspx.cs
  (Finalize). Neither function was defined anywhere: View and Update Minutes threw a ReferenceError in the browser and
  posted anyway; on Finalize the `return confirm(...)` of OnClientClick is written before the attribute and returns
  first, so the call was never reached. The confirm of Finalize stays. Each place has a "Step UI3a" comment.
- Calendar pop-ups (CAL1). The toolkit's PopupBehavior sets `element.zIndex = 1000`, a script property and not the
  style, so `.ajax__calendar_container` (position absolute) had no z-index, and a field drawn in its own layer after it
  covered it: the disabled Status drop-down of Committee Master (the browser draws a disabled select at opacity 0.7)
  over the Cessation Date calendar, and the sticky `.bmms-actionbar` (z-index 5) of Update Minutes over the Due Date
  calendar. `body.wb .ajax__calendar_container { z-index: 1000; }` (bmms-workbench.css, after `.wb-page.wb-page-fit`)
  brings all 23 calendars of the 11 pages in front. It is below the popups and the Loading box (10000 and more); the
  hovered top menu still draws over an open calendar (owner's test).

Known items of the step are in Database/README.md, "Known items for later steps". Drawn from: the diff of
Master/Followup.aspx and .aspx.cs, Master/MinutesUpdate.aspx and .aspx.cs, Master/AgendaFinalization.aspx.cs,
Master/MinutesFinalization.aspx.cs, Report/Followup.aspx.cs and CSS/bmms-workbench.css, and Database/README.md (section
Step UI3a).

### The old-look pages in the Workbench look and the Backup messages (step UI3b)

Step UI3b (code only, no database step) gave the last old-look pages the look of the Masters: Master/Attendance.aspx,
Master/ChangePassword.aspx, ChangePasswordFirst.aspx (MainNoMenu.Master), Master/ResetPassword.aspx,
Master/BackupDatabase.aspx, Master/SMTPServerConfig.aspx, Report/AuditTrail.aspx and Error/ErrorPage.aspx.
Report/ViewReport.aspx and Logout are unchanged. Control IDs, events, validators, UpdatePanels, confirmations, messages
and role checks are unchanged, except on Backup Database (below).

- Markup. Each page is `.wb-page` with `wb-breadcrumb` ("Master / Attendance", "Admin / Reset Password", "Admin / Backup
  Database", "Admin / SMTP Configuration", "Admin / Audit Trail"; none on the two Change Password pages and the error
  page), `h1.wb-h1`, the message box `divErrLogin` / `spanErrLogin` in a `div` with `aria-live="polite"`, and cards
  with `wb-card-header`. Forms use `wb-row`, `label.wb-label for=` the rendered client id, `wb-field` and `wb-req`;
  buttons `wb-btn`, then `wb-btn wb-btn-secondary`. The grids (Backup, Audit Trail, Attendance) are `wb-table` in
  `wb-table-scroll` and grow with the page; the old fixed heights and the inline widths and styles are gone.
- Tab titles. Seven entries were added to XML/PageSettings.xml (ChangePassword, ChangePasswordFirst, ResetPassword,
  BackupDatabase, SMTPServerConfig "SMTP Configuration", AuditTrail, ErrorPage "Error"; 44 pages). `Common.InitSetup`
  was added to ResetPassword (after `RequireRole`), BackupDatabase (after `RequireRole`) and SMTPServerConfig (first in
  Page_Load). On the error page it is inside `try` / `catch (ThreadAbortException) { throw; }` / `catch (Exception) { }`,
  so the error page itself cannot fail on a missing entry. Before, these pages kept the previous page's title.
- Backup Database. `btnBackupDatabase_Click` calls `RequireRole("admin")` first, outside any `try`; only
  `Sql_Backup_Mgr.BackupDatabase` is in the `try`. `catch (ThreadAbortException) { throw; }` comes before
  `catch (Exception ex)`, which calls `Utilities.LogUnhandledError(Context, "BackupDatabase", "btnBackupDatabase_Click",
  ex)`, shows `BackupFailedMessage` and returns before the audit row. On success the page shows `BackupSavedMessage`
  with the HTML-encoded file name (not the folder). The confirm is "Do you want to back up the database now? This can
  take a few minutes.". The note (`ltrlNote`, a `p.wb-help` in the card) reads "Note : Backup files are stored in
  [folder]." and still names the folder (Known item WF2g). The file prefix `SqlBakup-` is unchanged. (Since step SP2 the
  note names no folder; since step SX2 the prefix is `SqlBackup-` and the failure texts name no error log: see "Forms,
  confirmations and admin pages (step SX2)".)
- Change Password pages: markup only; `btnChangePwd_Click` and `PageValidation` are untouched (left for the
  security pass). The two password rules are `ul.wb-help.wb-help-list` (new rule in bmms-workbench.css: the bullets
  inside the card's padding).
- Reset Password: the user details (`ltrlUserDetails`) are in `div.wb-field-full` under the drop-down; `pnlResetPassword`
  carries `wb-actions`. The UpdateProgress is inside `.wb-page`.
- SMTP Configuration: the Password row's label is `div.wb-label#lblSmtpPassword`, named by `aria-labelledby` on
  `txtPassword` and `txtPasswordDisplay` (only one of them is visible at a time). The page has no `RequireRole`, as
  before; PageAccess.xml limits it to admin.
- Audit Trail: the date boxes keep `onfocus="this.blur();"` and `TabIndex="-1"`; the readonly pattern of step UI3a for
  all report date boxes is a later step (Known item, UI3d). The sort LinkButtons keep their automatic ids.
- Attendance: the cards "Meeting", "Committee Members" and "Meeting Members"; the check box cells are unchanged, because
  `SelectAllCommitteeMember` and `SelectAllMeetingMember` walk `cell.childNodes`. Each grid has an EmptyDataTemplate
  (`div.divNoRecord`): "This committee has no members on the meeting date." and "No members are tagged to this
  meeting.". An empty grid now renders its table (the id `grvMeetingMember` / `grvCommitteeMember` appears with one
  empty row); the code loops only over `grid.Rows` (data rows), so no code path changes. Update and Cancel are in
  `div.wb-actions.wb-actions-flush` directly in `pnlAttendance`, below both cards.
- Error page: the heading, the fixed text (step E2) and Exit in one card.

Known items of the step are in Database/README.md, "Known items for later steps". Drawn from: the diff of the eight
pages and their code-behind, BMMS/XML/PageSettings.xml and CSS/bmms-workbench.css, and Database/README.md (section
Step UI3b).

### Update Minutes at 125 % zoom, the Dashboard panels, the Delete confirmations and the tab titles (step UI3c)

Step UI3c (code only, no database step) changed layout and wording only. Control IDs, events, validators,
UpdatePanels, messages, role checks and save logic are unchanged.

- Update Minutes (Master/MinutesUpdate.aspx, CSS/bmms-forms.css). The grid `grvMinutes` has the classes `wb-table
  wb-table-wide wb-table-wrap-head` (the headings wrap). The Short Text box is at least 220 px wide (was 260 px), the
  Due Date box `txtDueDate` is 120 px (was 110 px) and Clear (`btnClearDueDate`) is a block under it. The last column
  (Actual Resolution, the Edit button) is `position: sticky; right: 0; z-index: 1` with a solid background (the row
  hover colour on hover) and an inset left border, so it stays at the right edge when the grid scrolls sideways inside
  `.wb-table-scroll` (at 1366 and 1280 px, also at 125 %, and at 1024 px the grid fits; at 1024 px with 125 % zoom it
  scrolls). The page script `MinutesKeepFieldInView`, one `focusin` and one `input` listener on the document (so it
  survives a partial postback), scrolls a field of a row that takes the focus or is typed in clear of that column:
  browsers ignore `scroll-padding` and `scroll-margin` for a sticky column when they bring a focused field into view.
  The calendar pop-ups (z-index 1000) stay in front of the column. The three panels of the page that no screen opens
  (`pnlDirections`, `pnlShortText`, `pnlProposedResolution`) are unchanged (a known item).
- Dashboard panels (DashBoard/DashBoard.aspx). Committee Alert and Meeting Alert (`pnlAlert`, `pnlCommittee`,
  `pnlMeeting`), Agenda Alert (`pnlAgenda`) and Action Item Details (`pnlActionItemDetails`) follow the UI3a pattern:
  `div.wb-dialog > div.wb-page.wb-page-fit > div.wb-card`, a `wb-card-header` without "::", one `wb-row` per field
  (`asp:Label` with `AssociatedControlID` and `wb-label`, `wb-field`), on Agenda Alert and Action Item Details the
  message in a `div.wb-actions` with `aria-live="polite"`, and the buttons in `div.wb-actions`: `wb-btn` (Approve, Submit) then `wb-btn wb-btn-secondary`
  (Reject, Close, Cancel, Remove from my list). The fixed widths and heights (`pnlAlert` 500 px, the 200 px boxes, the
  50 px Close) are gone. Agenda Alert and Action Item Details keep the shared `MyPopupOuter` / `MyPopupContent` frame
  (CommonHTML.css, unchanged) and their X buttons (`Button1`, `Button2`) in the header, with `aria-label="Close"`.
- CSS/bmms-workbench.css. New shared rules: `.wb-dialog-header` (the card header as a flex row: title left, X right),
  `.wb-page .wb-dialog-header .wb-dialog-close` (the X button size) and `.wb-dialog-foot` (no top padding for the
  button row of Committee Alert and Meeting Alert). The old `.wb-dash-pane`, `.wb-dash-plabel` and `.wb-dash-pfield`
  rules and their 720 px media block are removed; nothing uses them.
- Masters. Only the Delete confirmation (`OnClientClick`) changed: "Delete this <department, designation, member type,
  subject type, decision type, user, member, committee or meeting>? This cannot be undone." on the nine masters,
  "Remove this member from the committee?" on Committee Member Tag / UnTag and "Remove this member from the meeting?"
  on Meeting - Member Tag / UnTag. Agenda Entry is unchanged.
- System Settings and Reset Database: the breadcrumb "Admin / ..." (was "Utilities / ..."); SystemSettings.aspx.cs
  calls `Common.InitSetup(className)` first in `Page_Load`; the tab titles come from their new PageSettings.xml
  entries. Tab titles: see "Pages and master pages" above.

Known items of the step are in Database/README.md, "Known items for later steps". Drawn from: the diff of the step
(git diff of 26471a2 against the working tree), Database/README.md (section Step UI3c) and the UI3c proofs.

### The report grids in the list card and the readonly report date boxes (step UI3d)

Step UI3d (code only, no database step) reverses rule R12 of step UI2b for the result grids of ten report pages, as
step UI3a did for Minutes > Followup. Control IDs, events, handlers, validators, UpdatePanels, messages, role checks,
sorting and the report windows (the URLs, query strings, window names and sizes sent to ViewReport.aspx) are unchanged.

- The ten pages: Report/AgendaApproval, AttendanceDetails, CommitteeMaster, CommitteeMember, Followup (fc=followup and
  fc=summary), FollowupActionTaken (Followup by Department), MeetingCalendar, MeetingMaster, Reports (the four kinds) and
  SittingFeesApplicable. The grid is the second card of `.wb-page`: `div.wb-card.wb-card-list > div.wb-card-header` (the
  card header) `+ div.wb-table-scroll > GridView`. The headers are "Agenda items", "Attendance", "Committees",
  "Committee members", "Followups" (Followup and Followup by Department), "Meetings" (Meeting Calendar and Meeting
  Master), "Items" (Reports: all four kinds bind the one grid `grvMinutes`, one row per agenda or minutes item) and
  "Sitting fees". Where the grid sits in an `asp:Panel` (the panel pages), the card is inside the panel and the closing
  tag of `.wb-page` follows the panel; `asp:Panel` and `div` are not naming containers, so the client IDs are the same.
  The old frame (`formContent`, `formPanel`, `divRow`) is gone.
- The grids: `CssClass="wb-table wb-table-wrap-head"` (was `contentTable1`; the headings may wrap), `GridLines="None"`;
  `CellPadding`, `Font-Names`, `Font-Size`, `ForeColor`, `Height`, `Width`, the `HeaderStyle` class `contentTableHeader`
  and the inline `Style="color: White"` of the sort links are removed. The sort links take their colour from the shared
  rule `.wb-table > tbody > tr > th a` (`--bmms-table-head-text` on `--wb-table-head`); the sort arrows come from the
  `ascending` / `descending` class that `Utilities.GridViewDataTableSorting` sets on the sorted column's `HeaderStyle`.
  The `ItemStyle` alignments and widths are removed; what stays: S.No. `wb-col-action wb-col-center`, Short Text
  `wb-col-text`, the two Followup status columns `wb-col-status wb-followup-status-cell`, the Sitting Fees column of
  Sitting Fees Applicable `wb-col-num`.
- The hide rule (bmms-workbench.css, CSS only, no code-behind): `.wb-card.wb-card-list:not(:has(> .wb-table-scroll
  table)) { display: none; }`. The list card takes no room while the grid is hidden (`Visible="false"` on the grid or
  its panel) or not yet bound; a bound empty grid still renders its table (the EmptyDataTemplate row), so the card shows
  with "No such records found". The GridView renders its table inside a `div` of its own, so the selector looks for the
  table anywhere in `.wb-table-scroll`, not as its child. `wb-card-list` is used only by these ten grids.
- `.wb-page.wb-page-fit` is now used only by the Dashboard panels (three) and the Minutes > Followup panels (three);
  the six report pages that had it lost it with their old frame. The rule is unchanged.
- New shared classes (bmms-workbench.css; neutral names, for any `wb-table`): `.wb-table > tbody > tr >
  td.wb-col-center` (text-align center) and `.wb-table > tbody > tr > td.wb-col-num` (text-align right,
  `font-variant-numeric: tabular-nums`). The headings stay left, as every `wb-table` heading.
- The radio-row rule (bmms-workbench.css): `.wb-field:has(> .wb-radio-list) { min-height: var(--wb-input-height); }`.
  A `wb-field` that holds a horizontal radio list is as high as a text box (40 px), so its label (padding-top 10 px,
  made for a 40 px field) lines up with the radios on every page with a `.wb-radio-list` in a `.wb-field`. A vertical
  list taller than 40 px is not moved; a list outside a `.wb-field` (the Agenda Type fieldset of Agenda Entry) is not
  matched. On the report pages each radio list and meeting or subject number picker is named by its label: `role` /
  `aria-labelledby` on plain HTML ids (`lblMeetingNoSearchGroup`, `lblMeetingNoGroup`, `lblSubjectNoSearchGroup`,
  `lblSubjectNoGroup`, `lblConfirmStatusGroup`, `lblViewFormatGroup`, `lblSortOptionGroup`).
- The readonly date boxes (Report/AuditTrail, Report/Followup, Report/MeetingCalendar, Report/SittingFees): the pattern
  of step UI3a. `Page_Load` sets `txtFromDate.Attributes["readonly"] = "readonly"` and the same for `txtToDate` right
  after `Common.InitSetup`, outside `!IsPostBack`, so on every request: the HTML attribute, not the `TextBox.ReadOnly`
  property (with `ReadOnly` ASP.NET ignores the posted value, so the date the calendar writes into the box would be
  lost; and `readonly` written in the markup is mapped to that property). The boxes have `CssClass="wb-date-picker"`
  (the normal look of a date box, not the grey of a read-only field), `onfocus="this.blur();"` and `TabIndex="-1"` are
  removed (the Tab key reaches them), one hint in the To row (`span.wb-hint`, "Pick the dates with the calendar
  buttons.", ids `hintAuditTrailDates`, `hintFollowupReportDates`, `hintMeetingCalendarDates`, `hintSittingFeesDates`,
  `aria-describedby` on both boxes), and the calendar `ImageButton`s have `AlternateText="Open the calendar for
  <label>"` and `ToolTip="Open the calendar"`. On Report/Followup the label reads "Meeting Date From / To *" and the To
  box has `aria-label="Meeting Date To"` (the other three pages' To box has its own label). The server still parses the
  posted text as before.
- Agenda Approval: the download notice `pnlAgendaDetailsDownload` has `CssClass="wb-hint"` (was `wb-dash-message`).

Known items of the step are in Database/README.md, "Known items for later steps" (among them the Followup report grid,
which scrolls inside its card at 1024 px with 125 % zoom, and the pre-existing sort error of the Sitting Fees column of
Sitting Fees Applicable). Drawn from: the diff of the step (git diff of 565e296 against the working tree), Database/README.md
(section Step UI3d) and the UI3d proofs.

### Delete greyed on a row in use (MD1)

Step MD1 (database step 68) makes nine master grids grey out Delete the way Member Type does since step 21: Department,
Designation, Subject Type and Decision Type (Admin); Member, Committee, Committee Member Tag / UnTag, Meeting and
Meeting - Member Tag / UnTag (Controller). Member Type, User Master (its own CanDelete since UD1a) and Agenda Entry are
not changed.

- The list procedure gives the use counts and CanDelete at the end of each row (chapter 04, "Step 68 (MD1)"). Committee
  Member Tag / UnTag reads `CommitteeMemberMgr.GetCommitteeMemberForUnTag` and Meeting Master reads
  `MeetingMgr.GetMeetingListForMaster` (new methods, each with its DB method); the other callers of
  `GetCommitteeMemberByCommitteeId` and `GetMeetingByCommitteeId` are unchanged.
- In each page's RowDataBound, `GridDelete.InUse(row)` is true when the row has CanDelete and it is not 1; then
  `GridDelete.Disable(btnDelete, reason)` sets the button disabled with the reason as its tooltip. The look is the existing
  rule `.wb-page .wb-link-btn[disabled]` (no CSS change). A list without CanDelete (step 68 not installed) leaves Delete
  as before.
- The reason is `GridDelete.Reason(row, column, noun, ...)`: only the counts above 0, "row" for 1 and "rows" otherwise,
  joined with ", " and " and ", for example "In use on 2 committee member rows and 1 meeting member row: it cannot be
  deleted"; with no count above 0, "In use: it cannot be deleted". Meeting shows "Past meeting: it cannot be deleted"
  first (IsPastMeeting). Meeting - Member Tag / UnTag keeps the whole-grid minutes lock first
  (`MeetingChangeReason.MinutesFinalizedMessage`), and uses that text also for a row with CanDelete 0 and no attendance.
- Visual only: the delete handlers and procedures are unchanged and still refuse a row that became in use after the list
  was shown, with the existing messages. The help line under each grid says that Delete is greyed on a row in use and the
  tooltip gives the reason.

### Forms, confirmations and admin pages (step SX2)

Code only; no database step. Drawn from the step's diff against 06dc583.

- Delete confirmations (M11). The fixed `OnClientClick` of the Delete buttons of the eleven master pages was taken out of
  the markup. Each RowDataBound handler sets it with `GridDelete.SetConfirm(button, text)` (BMMSBAL Common.cs), which
  writes `return confirm('...')` with the text passed through `HttpUtility.JavaScriptStringEncode`; ASP.NET then
  attribute-encodes the whole value. The texts come from `GridDelete.DeleteText(noun, name)` ("Delete the [noun] [name]?
  This cannot be undone.", or "Delete this [noun]? ..." when the name is empty), `UserRowName` ("Name (login)"),
  `MeetingDeleteText`, `CommitteeMemberRemoveText` and `MeetingMemberRemoveText`. Reset Password builds its confirm the
  same way in `ddlLoginUser_SelectedIndexChanged` (markup fallback "Reset this user's password to the default password?").
- A refused save keeps the form open (M13): the save handlers of the ten masters and User Master return after the message
  and before they close the edit panel and reload the list, except for the not-found Reason (Data-Flow 03-Masters).
- Member uploads (M14). `Member.aspx.cs` writes a chosen photo or resume first to a temporary file beside its place,
  `[code]-Photo.jpg.upload-[32 hex digits].tmp` (`StageUpload`, `FileUpload.SaveAs`), before `spr_AddEditMember`; a write
  that fails saves nothing (`UploadNotStoredMessage`). After Result 1 `CommitUpload` copies it over the member's file
  (`File.Copy` with overwrite) and deletes it; on a refusal, or in the `catch` of the save, `DiscardUpload` deletes it. A
  delete that fails is written to the error log and leaves the `.tmp` file in Files/MemberPhoto or Files/MemberResume (no
  row points to it). The member code used in the names is the page's own: on Add it comes from `MemberMgr.GetNextMemberCode`
  when Add is pressed, into a read-only box.
- Backup Database (U8, U9). The file prefix is `SqlBackup-` (was `SqlBakup-`; older files and rows keep their names). One
  backup at a time: `btnBackupDatabase_Click` takes `Monitor.TryEnter` on a static object (released in `finally`) and
  refuses with `BackupRunningMessage` while another backup runs. A static `volatile int BackupSequence` counts the backups
  made by the application (raised after a successful BACKUP, with `LastBackupFile`); `OnPreRender` stores it in
  ViewState, and a press from a page shown before a later backup is refused with `BackupMadeSinceMessage` and the list
  read again. A refused press writes no file and no audit row. The button has `UseSubmitBehavior="false"` and its
  `OnClientClick` disables it and sets "Backing up..." after the confirm; the server renders it again with its own text.
  The lock and the count are per application: a web farm or web garden, or a pool recycle during a backup, is not covered.
  `BackupFailedMessage` and `BackupNotRecordedErrorMessage` no longer name the error log (the error is still logged).
- Dashboard (D1 to D3). Remove from my list shows "Removed from your list." on success. For the Controller who may not
  decide the open item, `SetControllerLock` sets the class `wb-locked` and the reason as `ToolTip` on Short Text, Proposed
  Resolution and Controller's comment, and Short Text and Proposed Resolution are read-only; `RichTextEditor` writes a
  non-empty `ToolTip` as the `title` attribute. `bmms-workbench.css` greys `textarea.wb-locked[readonly]` and
  `.rte-readonly.wb-locked .rte-box` with the `--bmms-disabled-*` tokens. Opening an alert or a My approvals row writes one
  message once (the refusal, else the not-found text).
- System Settings (LR1). Five card message boxes (`divMsg...`, `spanMsg...`, `role="status"`); `UseCardMessage` chooses the
  box for the handler and `MsgDisplay` writes to it (the bar above the cards otherwise); `MaintainScrollPositionOnPostBack`;
  14 labels are `asp:Label` with `AssociatedControlID`. `RetentionNotValidMessage` repeats the typed value (at most 20
  characters, HTML-encoded).
- Audit Trail (R12). Change Type (`AuditTypeText`), Old Value and New Value (`AuditValueText`, HTML-encoded, in
  `div.wb-cell-text`: `white-space: pre-wrap; overflow-wrap: break-word; min-width: 14em`). `MaskSecretValues` replaces
  the two values of a field whose name contains password, pwd, hash, token or secret with "(hidden)" in the DataTable
  before it goes into ViewState.
- Agenda Entry (U16). When the route read returns no row, `RouteRefusalReason` reads the user again and gives Reason 38
  (role not allowed) for an active user whose role is not controller, manager or user, otherwise Reason 8.

### Agenda, minutes and followup pages (step SX3)

Code only; no database step. Drawn from the step's diff against bb500ff.

- Subject No (A1). `AgendaMgr.SubjectNoText(object)` gives the Subject No as shown: NULL, DBNull, blank and an int 0 give
  an empty string, any other value trimmed (plain text; the caller encodes it). Used by Agenda Entry (the list, the edit
  box, the Update mail line), `AgendaMail.DetailRows` (every agenda mail leaves the row out when it is empty), Update
  Minutes, Minutes Finalization, Minutes Confirmation, Followup and the Dashboard. The stored value is not changed. On
  Agenda Entry the Controller's box on Edit is editable by the stored value (`dtAgendaEdit` SubjectNo not blank and not
  Controller-approved), not by the text shown. The report pages are left for step SX4.
- Agenda Entry notes (A2, A3, A5). `divPageNote`/`spanPageNote` hold a note about the user ("Your departments could not
  be read ...", `NoActiveDepartmentNote`), kept on every postback. `MsgDisplayChoice` marks a message about the earlier
  choice in ViewState; `ClearChoiceMessage` clears only that one when the committee, the meeting or the Department
  filter changes. `SetCardNote` (Page_PreRender) writes `pCardNote` with InnerText on every request.
- User Master (A4). `spanManagerCleared` (`wb-hint`, `role="status"`, `enableviewstate="false"`) is shown by
  `ddlDepartment_SelectedIndexChanged` when a Reporting Person had been chosen, and the drop-down gets
  `aria-describedby`; Page_Load removes the attribute on every request.
- Agenda Finalisation (A6, A7, A8). `SetFinalizeConfirm` keeps the approved count in ViewState (`ConfirmApproved`);
  `btnFinalize_Click` reads the pending list again (`CheckAgendaApprovedByMeetingId`) and `ListChanged` compares it by
  AgendaId with the list in ViewState, and the approved count; on a difference it binds the list and the confirm again
  and shows `ListChangedMessage`, and nothing is written. The loop rejects the list read at Finalize. A refused finalize
  after saved rejections puts "[n] items were rejected and the rejections are saved. The agenda was not finalized."
  before the refusal text. (Since SX7 the page no longer rejects item by item: one call, all or nothing; see "Procedure
  fixes on the pages (step SX7)".) `PageValidation` reads `MeetingMgr.GetMeetingByMeetingId` and `MeetingMgr.IsAgendaOpen(DataRow)`
  (Open, trimmed and ignoring case, or NULL); `GetMeetingsToActOn` uses the same test for the Agenda Finalize list.
- Update Minutes (A17, A18). `BindMinutes` reads the confirmed followups and the minutes and keeps each row's saved state
  (decision, due date, Short Text, confirmed) in ViewState (`MinutesLoadedState`, a Hashtable by MinutesId).
  `btnSubmit_Click` reads the typed rows first (`ReadTypedRows`, `TypedRow`), then checks every row in one pass
  (`CheckDueDates` collecting into a list, and `ConfirmedDecisionsChanged` after `GetConfirmedFollowupMinutes` is read
  again; the line comes from `MeetingChangeReason.ConfirmedFollowupDecisionProblem`, the sentence of
  `ConfirmedFollowupDecisionMessage` without "Nothing was saved: "). Any problem: "Nothing was saved." and one line
  each, `UpdateMinutesAll` is not called. After any refusal `RebindAfterRefusal` reads the list again and puts the typed
  values back only on a row that is editable, whose typed Decision is in the drop-down and whose saved state is unchanged;
  `ResetRowsSentence` names the other rows whose typed values differed.
- Followup (A1). The Status drop-down's `aria-label` and the Reopen panel line leave out "subject no." when the number
  is empty.
- No Controller with a valid address (A24). `AgendaMail.AnyControllerHasValidMail()` reads `UserMgr` active users
  (`spr_GetActiveUserList`), keeps RoleCode controller, splits EmailId on "," and ";" and returns true at the first
  address `System.Net.Mail.MailAddress` accepts. `AgendaMail.NoControllerMailNote` is the text. Agenda Entry's
  `GenerateMail(int, bool, out bool ToControllers)` sets the flag for route C and, for a Manager's item, only after
  `GetManagerItemCreationMailId` returned Reason 0; the page adds the note and the warning look. The Dashboard adds it
  after a Manager's approval (`ApprovedNoControllerMailMessage` "The item was approved.", or after
  `ApprovedMailNotSentMessage`).

### Report pages (step SX4)

Code only; no database step. Drawn from the step's diff against db44202.

- Notice and Agenda Approval read the meeting at the click (R3, R4). `ReadMeetingNow()` reads
  `MeetingMgr.GetMeetingByMeetingId` for the chosen meeting, fills the Venue, Date and Time boxes (`ShowMeeting`; a NULL
  date shows blank) and returns the table, or null when no meeting is chosen or it no longer exists (`MeetingGoneMessage`).
  Create PDF and Send Mail (Notice) and CreatePDF (Agenda Approval) use only that table; the boxes are `ReadOnly`, the
  Venue box has `wb-locked`, each has a ToolTip and `aria-describedby` pointing at the `wb-hint` line, and no posted box
  value is read. `ViewState["dtMeeting"]` is gone from both pages. The Notice date rule (step SP3b2,
  `MeetingDatePassedText(DataTable, Format)`) takes the same table. Agenda Approval lost the step AP2 time rule
  (`TryNormaliseTime` and its alert) and the MaskedEditExtender; it prints the saved date as dd-MMM-yyyy (`FormatDate`)
  and the saved time and venue trimmed.
- Notice mail failures (R1). `CreateBodyText` counts the members with an address before the first mail
  (`noticeMembersWithMail`) and each mail sent (`noticeSent`). `Mail_Mgr.SendWebEmail` catches every exception of a mail
  and returns "Error: ...", so a mail failure is a count: all failed gives "No notice was sent: [f] mail(s) could not be
  sent. ..." (Error look), some failed "Notice sent to [s] of [m] members. [f] mail(s) could not be sent. ..." (Warning
  look); both send the Controller to Member Master or the Admin's SMTP Configuration and the partial text warns that a new
  Send Mail mails every member again (nothing records who has the notice). An exception outside `SendWebEmail` reaches the
  catch of `btnSendMail_Click`: `SentBeforeFailureText()` ("No notice was sent.", or the count of members already mailed)
  followed by the unchanged SP2 text `NoticeFailedMessage`.
- Missing agenda files (R11). `PDFUtilities.TryAddAgendaText(Document, PdfWriter, fileName, What, AgendaNo, ClassName,
  MethodName)` checks `File.Exists`, opens a `PdfReader` and imports each page (the reader is not closed: the writer copies
  the imported pages when the document closes). On any exception it writes one error-log line (What, agenda, file name,
  exception type and message), adds an A4 page "[What] of agenda [AgendaNo] could not be added: the file is missing or is
  not a readable PDF." and returns false. `PDFUtilities.LeftOutFilesMessage(ReportName, List<string>)` gives the user
  text. Agenda Details (`Reports.aspx.cs`, `CreateAgendaDetailsPDF`; `AgendaName(DataRow)` gives the Agenda No or "with
  Subject No [n]") shows it in the message block, HTML-encoded; Agenda Approval shows it as an alert after the PDF pop-up,
  through `JavaScriptStringEncode`. `SafeFileName.IsPlainName` still comes first. The old `AddAgendaText` is kept.
- Dates typed into a report date box (R17). `Common.TryReadDate(string, out DateTime)` trims, reads dd-MMM-yyyy or
  d-MMM-yyyy (invariant culture) and then `DateTime.TryParse`, and is false for an empty box;
  `Common.DateNotValidMessage(FieldName, Outcome)` gives "[FieldName] is not a valid date, so [Outcome]. Pick the date with
  the calendar button.". Sitting Fees (`TryReadDates`), Audit Trail (`LoadAuditTrail`) and Meeting Calendar
  (`LoadMeetings`, `NoList`) use them; Audit Trail and Meeting Calendar got the standard message block (`divErrLogin`,
  `spanErrLogin`, `MsgDisplay` HTML-encodes, `MsgHide`). Sitting Fees Individual checks the dates before it reads the
  Member value, which it reads with `int.TryParse`.
- Sitting Fees (R6, R8, R10). Every alert became `MsgDisplay` (HTML-encoded) in a new message block, with the same texts
  (`NoRecordMessage`, `SelectDesignationMessage`). The date boxes have `AutoPostBack` and `txtDate_TextChanged`, which
  calls `LoadMember` while Individual is shown; `LoadMember` keeps the chosen member when still listed, else shows
  "[name] has no sitting fee from [d] to [d], so the Member list shows - All - instead.". The Report Type radio list has
  `role="radiogroup"` and `aria-labelledby="lblReportTypeGroup"`.
- Session["ViewReportKind"] (R5). Agenda Approval, Notice and Sitting Fees remove it when they store a PDF, as the other
  report pages do.
- Headings (R9). A heading class set on a `TemplateField` is lost to `Utilities.GridViewDataTableSorting`, which resets
  every `HeaderStyle.CssClass`, so the S.No. heading of ten report grids is a `HeaderTemplate` with
  `<span class="wb-th-center">` and the Sitting Fees heading of Sitting Fees Applicable a `<span class="wb-th-num">`
  (bmms-workbench.css, scoped to `.wb-table > tbody > tr > th`). Audit Trail is unchanged.
- Titles (R14, R15, R16). See the paragraph on `Title="Untitled Page"` under "Pages and master pages".
- Followup reports (A19, A21, A22). Report/Followup.aspx: the "Meeting Date From / To" row is inside `pnlMeetingDates`
  (`Visible="false"`; `spr_GetFollowupReport` takes no dates), and View calls `CheckValidataion()` first, as Generate.
  Followup by Department: the Subject No lists have no `AutoPostBack` (no handler existed), and `BindSubjectNo` drops the
  rows whose `SubjectNoText` is empty and disables the lists when none is left.
- Subject No 0 (S0). `AgendaMgr.SubjectNoText` is now used on Agenda Approval (grid, PDF), Report/Followup (grid,
  report), Followup by Department (grid, report, lists) and Reports (grid, Minutes, Minutes Extract, Agenda Summary,
  Agenda Details). Agenda Summary prints "Meeting No." (R19) and the agenda PDFs print dates as dd-MMM-yyyy (R20).

### Pages in no menu and the unlisted page

- Report/FollowupActionTaken.aspx was in no menu until step RA1c2. It is now the last entry of the Controller's
  "Reports" menu, "Followup by Department" (after Followup Summary), with its own entry in PageSettings.xml
  (title "Followup by Department"), and PageAccess.xml gives it `roles="controller"` (before: controller and
  manager, with a comment that managers reach it from the dashboard action items; the code has no such link).
  The page calls `PageAccessModule.RequireRole("controller")` first in `Page_Load` and again first in the
  Generate Report handler, so a Manager who opens the address gets "Access denied". The Send Mail code of the
  page (`btnSendMail_Click`, `CreateBodyText`, `CreatePDF`, the download panel), whose button was commented out,
  was removed. Two fixes of the report:
  - Committee filter: `spr_GetActionItemByMeetingIdDeptId` selects by meeting number and department and
    ignores `@CommitteeId`, and meeting numbers start again in every committee, so the page filtered the rows by
    `CommitteeId` itself (`GetCommitteeFollowupRows`). Since step FU2b (step 49) this is done in the database: see
    "The Followup reports (step FU2b)" below.
  - PDF border: the report table was written with `border='1px'`, which the PDF converter rejects (it reads the
    border as a number), so Export to Pdf in the report window printed its fallback sentence; it is now
    `border='1'`, and the stray `<style>@media print` block of the report HTML was removed. When the report has
    Tamil or Hindi text, Export to Pdf is refused with a message on the page and no PDF is made; Export to Word and
    Print work. The reason (BMMSBAL/PdfFonts.cs, header comment): the PDF font, Noto Serif, has no Tamil or
    Devanagari letters, and iTextSharp 4 cannot join their letters even with a font that has them. The export
    handler of BMMS/Report/ViewReport.aspx.cs tests the report with `PdfFonts.HasIndicText` first and shows
    `PdfFonts.IndicTextMessageFor("use Export to Word or Print")`, that is the text of `IndicTextMessage`, "Tamil or
    Hindi text cannot be printed correctly in a PDF", followed by "; use Export to Word or Print.".
- Report/EventCalendar.aspx and Report/ReportPrint.aspx were removed in step RA1c1 (files, project entries
  and PageAccess.xml lines). An old bookmark to either gets "Page not found" (HTTP 404), because the pages
  are no longer in PageAccess.xml or on disk (the owner's test of 2026-11-11 saw this for both addresses).
- ChangePasswordFirst.aspx, Logout.aspx and Report/ViewReport.aspx are reached by redirects, buttons and
  report pop-ups, not by the menu. Change Password is a link of the header.
- Error/TestPage.aspx (a development page that wrote a PDF under ~/Files/PDF and was not listed in
  PageAccess.xml) was removed in step RA1c2 (files, project entries and the PageAccess.xml comment). PageAccessModule
  treats a page that is not in the file as not allowed (reason "page is not in PageAccess.xml"): in `Enforce`
  mode a logged-in user gets the "Access denied" page (HTTP 403) and the request is written to
  the page access log (`App_Data\PageAccessLog-yyyy-MM.txt`) as DENIED (the `LogOnly` mode, in which such a request
  would have run, was removed in step SP3a). A visitor who is not logged in is sent to the login page first. [[CONFIRM: what an old address of Error/TestPage.aspx now answers; the page is gone from disk and from PageAccess.xml, so it should be "Page not found" like the two pages of RA1c1, but the step test does not show it]]
- Pages that make their own choices from the query string: Reports.aspx (`rc`), Followup.aspx (`fc`) and
  ViewReport.aspx (`pdf=1`).

How the report pop-ups work: a report page builds the report as HTML and keeps it in the session
(`Session["ViewReport"]`, `Session["ViewReportName"]`), or builds a PDF in memory and keeps the bytes
(`Session["ReportPdf"]`, `Session["ReportPdfName"]`), then opens ViewReport.aspx in a window with the
JavaScript `popup(...)`. ViewReport shows the HTML or streams the stored PDF once (`?pdf=1`, and then clears
it); its Export to PDF builds the PDF in memory from the HTML (`PDFUtilities.HtmlReportToPdf`) and its Export to
Word sends a `.doc` with the content type `application/msword`: since step SX12 a single-file web page (MHTML) with
the logo inside (`ViewReport.WordDocument`, then `ReportHeader.WordMhtml`); no file is written on the server and Word
is not started.

No stored report (step RA1c1): when `Session["ViewReport"]` is null or empty (the window was opened by address,
or the session ended), `ViewReport.Page_Load` answers with a small HTML page that says "The report is no longer
available. Close this window and click Generate again.", with HTTP 200 and no entry in the error log
(`NoStoredReport`, `SendNoReportMessage`; the request ends with `Response.End`). The same text is used for
`?pdf=1` when no PDF is stored. The Export to PDF and Export to Word handlers (`btnExportToPdf_Click`,
`btnExportToWord_Click`) check again and send the same message; Page_Load answers first, so the second check
is a safeguard. The Management check of step RA1b stays first in Page_Load: a Management user with no report
kind is refused with "Access denied", before the message is considered.

### Code and test tidy (step SX5)

Code only; no database step. Drawn from the step's diff against 6d3f579.

- Ids read as whole numbers (C1). The 17 Master pages (Agenda, AgendaFinalization, Attendance, Committee, CommitteeMember,
  DecisionType, Department, Designation, Meeting, MeetingMember, Member, MemberType, MinutesConfirmation,
  MinutesFinalization, MinutesUpdate, SubjectType, User) and three Report pages (AttendanceDetails, Reports,
  SittingFeesApplicable) no longer read ids with `Convert.ToInt16`. They use `Common.TryParseId` (a whole number 0 or
  more, `NumberStyles.None`, invariant culture, read as `int`). Before a save, a hidden field or a posted choice that is
  not a whole number saves nothing and shows `Common.FormNotValidMessage`, "The form was not valid. Reload the page and
  try again."; where a page already has its own refusal for an empty choice it shows that one (Meeting: "Nothing was saved.
  Choose a Committee Name."; Update Minutes: "Nothing was saved. Choose a Meeting No."; Sitting Fees Applicable and Attendance Details: "Select
  committee name." / "Select meeting no."). A list that is being loaded reads a bad value as nothing chosen, with no
  message. User Master parses the department, designation and role in `PageValidation`. The data layer reads ids
  back with `Convert.ToInt32` (AttendanceDB, DecisionTypeDB, DepartmentDB, DesignationDB, MemberDB, MemberTypeDB,
  RoleDB, SubjectTypeDB). No procedure parameter is smallint, so nothing changed in the database.
- After the error page (C1, K2). `Utilities.GoToErrPage` redirects with `endResponse` false, so the code after the
  `catch` still ran. The save handlers that have code after their try/catch/finally return straight after the call:
  Agenda, Meeting, MeetingMember, Committee, CommitteeMember, DecisionType, Department, Designation, SubjectType,
  Member, MemberType and User.
- Stack traces kept (C2). The 15 `throw ex;` became `throw;` (Report/AgendaApproval, Followup, Notice, Reports;
  `Common.DecryptVal`) or, in BMMSDAL/CommonDB.cs, a `try`/`finally` without a `catch`.
- Removed with no caller (C3, C4): `Common.MondifyAppSettings`, and the data-layer and BAL methods of the seven
  procedures that are not in the database (chapter 04, "Called by the code, not in the database"). The search of
  .cs, .aspx, .ascx, .master, .js, .sql and .xml files found no other use.
- Mail TLS (C6). Global.asax `Application_Start` sets `ServicePointManager.SecurityProtocol` to TLS 1.2 only (chapter 07).
- Backup folder (C7, owner G3 and G7). `Sql_Backup_Mgr.IsBackupFolderNotFullPath` and `IsBackupFolderInsideSite`
  read the Web.config appSetting `BackupFolder` (since step SX8 replaced by `StoredFolderProblem` on the folder that
  `GetBackupFolder` returns: the System Settings setting, else Web.config; see "Master order, Member Type Code and the
  backup folder (step SX8)"). Backup Database checks them at page open and again just before the
  `BACKUP` statement; either one turns Backup off (the note, the greyed button and, at the click, a message;
  chapter 09). Application_Start writes one error-log line when either holds, without the value. Not a full path: a
  value that is not empty and is neither a drive path (`C:\...`) nor a UNC path (`\\server\share`); `/` counts as
  `\`. Inside the site: the full path is the site's folder or under it (compared as text, case ignored); a device
  path (`\\?\`, `\\.\`, `\??\`) or a value that cannot be read as a path counts as inside (`\??\` is already
  refused as not a full path, which is checked first). Not detected: an
  8.3 short name, a junction, symlink or mapped drive into the site, a UNC path to the web server itself (Known items).
  An empty value (SQL Server's default backup folder) and a UNC share stay allowed.

Drawn from: BMMS/MasterPage/Main.Master(.cs), MainNoMenu.Master(.cs), BMMS/UserControl/*.ascx(.cs),
BMMS/XML/PageAccess.xml, PageSettings.xml, MenuUserControl.ascx, the `MasterPageFile` and `Common.InitSetup`
Grep results, Report/ViewReport.aspx.cs (diff of step RA1c1), Report/FollowupActionTaken.aspx(.cs) (diff of
step RA1c2), PageAccessModule.cs.

### Procedure fixes on the pages (step SX7)

Database step 71 (chapter 04, "Step 71 (SX7)") and code; the database first. Drawn from the step's diff against 264c608.

- Agenda Finalize (Master/AgendaFinalization.aspx.cs; A7, A6). One call, all or nothing:
  `AgendaMgr.AgendaFinalizeByMeetingId(MeetingId, ActingUserId, ShownPendingIds, ShownApprovedIds, out RejectedIds)`
  (AgendaDB sends @ShownPendingIds, @ShownApprovedIds and reads the OUTPUT @RejectedIds). The page passes the ids of the
  pending list it showed (`IdList` of `ViewState["dtAgenda"]`) and of the approved items the confirm counted
  (`ViewState["ConfirmApprovedIds"]`); it no longer rejects item by item before the finalize. The rejection mails go out
  after the commit, for the ids the procedure returns; a mail that cannot be sent undoes nothing and its agenda number is
  named in the message. Refusals: Reason 41 shows `MeetingChangeReason.AgendaItemsChangedMessage` and the list and the
  confirm are bound again (`ShowListAgain`); a deadlock (SqlException 1205) shows "Nothing was rejected and the agenda
  was not finalized. Press Finalize again."; an agenda that is no longer Open (the page's own check in `PageValidation`,
  or Reason 3) shows "Nothing was rejected or changed: this agenda was already finalized.", a meeting that is gone (no
  meeting row, or Reason 4) "Nothing was rejected or changed: this meeting no longer exists.", and in both cases
  `ShowAlreadyFinalized` reads the meeting list again (Meeting No back at "- Select -", the pending list hidden); every
  other refusal has "Nothing was rejected and the agenda was not finalized. " before the refusal text.
- Dashboard (DashBoard/DashBoard.aspx.cs; R4). One text per refusal of the action item. Opening: Reason 42 "This action
  item is not in your list: it is not an item of your departments, or its minutes are not finalized. Nothing was
  changed."; Reason 38 "Your role has no action items."; Reason 4 the item-gone warning as before. Submit: Reason 4 "This
  action item no longer exists. Nothing was saved."; Reason 42 "You cannot change this action item: it is not an item of
  your departments, or its minutes are not finalized. Nothing was saved."; Reason 38 "You can read this action item.
  Your role cannot change it. Nothing was saved."
- Update Minutes (A11, A12). MinutesDB no longer sends @CreatedBy. Saving the Actual Resolution no longer changes the
  agenda item's Proposed Resolution; the hint above the Actual Resolution editor (Master/MinutesUpdate.aspx) reads "The
  Proposed Resolution of this item stays as approved."
- The Followup report (Report/Followup.aspx.cs) prints the minute's Actual Resolution; the Proposed Resolution only when
  the Actual Resolution is blank (`HtmlCleaner.IsBlank`).
- Attendance (Master/Attendance.aspx.cs). Read-only once the minutes are confirmed (`MeetingMgr.IsMinutesConfirmed`; until
  SX7 once they were finalized, `IsMinutesFinalized`): the page shows
  `MeetingChangeReason.AttendanceAfterConfirmationMessage`, and Update is refused with the same text and " Nothing was
  saved." (Reason 43 from the two procedures when the minutes are confirmed between the page's check and the save).
  `MeetingChangeReason.MinutesFinalizedMessage` (Reason 1: the members and agenda items) no longer names attendance and
  the chairman.
- Minutes Confirmation (Master/MinutesConfirmation.aspx.cs). Reason 18 shows "Nothing was confirmed. " and
  `MeetingChangeReason.AttendanceNotRecordedMessage` (now "... Enter the attendance (at least one member present) and the
  chairman (Master, Attendance) first."); the meeting stays chosen.
- Committee Member Tag / UnTag (Master/CommitteeMember.aspx.cs; F2). When the fee applies and the box is not empty, the
  page reads the fee with `decimal.TryParse`: text that is not a number or a negative fee gives "Nothing was saved.
  Applicable Fee must be a number, 0 or more.", a fee with paise "Nothing was saved. Applicable Fee must be a whole
  number of rupees." (step SX10); nothing is saved. The box takes no "-", so a negative fee comes only from a changed
  post. The rule is on the page only.
- New constants in BMMSBAL/MeetingMgr.cs (`MeetingChangeReason`): `AgendaItemsChanged` 41, `ActionItemOutOfScope` 42,
  `AttendanceAfterConfirmation` 43.

### Master order, Member Type Code and the backup folder (step SX8)

Database step 72 (chapter 04, "Step 72 (SX8)") and code; the database first. Drawn from the step's diff against 304cf8b.

- Department Master, Subject Type, Member Type (Master/Department.aspx, SubjectType.aspx, MemberType.aspx). The Display
  Order box is gone from the three forms (and its checks from JScript/Validation.js); a help line says the order is
  not typed. A column "Move" (before Edit and Delete) holds the buttons Up and Down (CommandName MoveUp, MoveDown;
  CommandArgument the row id; classes wb-link-btn wb-link-edit, cell wb-col-action).
- `GridMove` (BMMSBAL/Common.cs) is shared by the three pages:
  - `InDisplayOrder(list, orderColumn)`: true when the list as shown (its sort included) rises row by row. When it is
    false, both buttons of every row are greyed with the tooltip "Sort by Display Order to move rows", and a posted
    move is refused on the page with `SortFirstMessage`.
  - `SetButtons`: the tooltips "Move [name] up one place" / "... down one place"; Up greyed on the first row of the whole
    list, Down on the last ("This is the first row: it cannot move up", "This is the last row: it cannot move down"),
    through `GridDelete.Disable`.
  - `NeighbourId`: the row above or below in the whole list (not the page of the grid), passed to the move procedure,
    which refuses with Reason 45 when the table no longer has that neighbour.
  - `RefusalMessage(result, noun, up)`: the text chosen by the Reason number (44, 45, 46, 8, 4 or 38, otherwise a
    general text), never by a message text. Every text starts "Nothing was moved".
  - `ShowPageOf`, `ShowLastPage`, `ButtonToFocus`, `NewRowText`: Department (10 rows a page) follows a moved row to its
    page and shows the last page after an Add; after a move the focus goes to the same button of the moved row (the
    other one when that is greyed now); an Add says " The new [noun] is at the end of the list (place [n])."
  - A move that worked shows no message. A refused move loads the list again.
- The Reason constants `OrderAtEdge` (44), `OrderNeighbourChanged` (45) and `OrderRowNotFound` (46) are in
  BMMSBAL/MeetingMgr.cs (`MeetingChangeReason`).
- BAL and DAL: `DepartmentMgr.MoveDepartment`, `SubjectTypeMgr.MoveSubjectType`, `MemberTypeMgr.MoveMemberType` call
  `DepartmentDB.MoveDepartment`, `SubjectTypeDB.MoveSubjectType`, `MemberTypeDB.MoveMemberType` (spr_Move...: the row
  id, @NeighbourId, @Direction 'U' or 'D', @ActingUserId) and return a `MeetingChangeResult`. The save methods keep
  their order parameter; the save procedures ignore it since step 72.
- Member Type Code: the box is read-only. On Add it shows the next code (spr_GetNextMemberTypeCode) with the note
  "Given by BMMS when you save; the message after Save names the code that was saved.", or "No code is left (MT001 to
  MT999 are used): a new member type cannot be saved." when fn_NextMemberTypeCode returns ''. The code the procedure
  generated is read from the reloaded list by the name and shown HTML-encoded: "Member type [name] was saved. Member Type Code:
  [code]. The new member type is at the end of the list (place [n])."; ReasonDetail CodesUsedUp gives "Not saved: no
  Member Type Code is left (MT001 to MT999 are used). Nothing was changed."
- System Settings (Master/SystemSettings.aspx(.cs)), the card "Backup folder" (pnlBackupFolder; shown only when the row
  BackupFolder exists; DefaultButton btnCheckBackupFolder). `BackupFolderAction(checkOnly)` checks the role
  (`RequireRole("admin")`) outside the try, runs `Sql_Backup_Mgr.TypedFolderProblem` first (a network folder gives the
  owner's text at once, before the database is asked) and then `Utilities.SetBackupFolder(folder, ActingUserId,
  checkOnly)` (UtilitiesDB, spr_SetBackupFolder with its OUTPUT parameters). The message is chosen by Reason and
  ReasonDetail; a folder in a message is HTML-encoded and cut at 200 characters (`ShownFolder`). `LoadBackupFolder`
  shows the saved value, "Last changed by [name] on [dd-MMM-yyyy HH:mm].", the network note when the value is a network
  folder, and the warning when `StoredFolderProblem` finds the saved value unusable.
- Backup Database (Master/BackupDatabase.aspx.cs) reads the folder once per backup with `GetBackupFolder`, checks it
  (`StoredFolderProblem`) and passes the same folder to `BackupDatabase(fileName, folder)`. Its note and the turned-off
  texts now point to System Settings, under Backup folder.
- Global.asax.cs (Application_Start): the one error-log line about an unusable folder now says whether it is "The backup
  folder saved in System Settings" or "The BackupFolder setting in Web.config" (no value).
- Governance Matrix: `GovernanceMgr.SettingName` shows "Backup folder" for the setting BackupFolder in the change log
  (the values stay the folders as saved).
- CSS: `.wb-page .lblError` got `overflow-wrap: anywhere; word-wrap: break-word;` so a long folder path breaks inside
  the message box.

### Inactive department or designation in User Master (step SX11)

Database step 74 (chapter 04, "Step 74 (SX11)") and code; the database first. Drawn from the step's diff against 469651e.

- User Master (Master/User.aspx.cs), the region "Inactive department or designation (step SX11)":
  - `EditRec` calls `AddStoredInactive` for ddlDepartment and ddlDesignation (lists from `GetDepartmentList(-1)` and
    `GetDesignationList(-1)`) before it sets the chosen value. When the user's stored id is not in the list of active
    entries, the entry is added at the end as "[name] (inactive)" (`InactiveSuffix`). Before SX11 setting a value that
    was not in the list threw an error, so such a user could not be opened.
  - `PageValidation` calls `InactiveChoiceRefusal` after the duplicate-login check. It reads fresh, never from the
    "(inactive)" text: the user's status (`GetUserAccessState`) and stored values (`GetUserByUserId`; on Add both are
    -1), and the chosen entries (`FindRow`, `IsActiveRow` on the lists read again). `ChoiceRefusal` decides per list: an
    active entry passes; the stored entry, inactive, passes for an inactive user and is refused for an active one
    ("Nothing was saved. [Kind] [name] is inactive. Choose an active [kind], or Deactivate the user first."); another
    inactive entry is refused ("Nothing was saved. [Kind] [name] is inactive. Choose an active [kind]."); an id that is
    no entry (or "- Select -" that is not stored) gives the form-not-valid message. Names are HTML-encoded. A refusal
    is shown with `MessageKind.Error` (red) and the form stays open.
  - `ActivateRec` runs `ActivateDesignationRefusal` first: an inactive designation gives "Not activated: designation
    [name] is inactive. Reactivate it or change the user's designation first." (red) and no procedure is called. A
    refusal of the status procedure is red for Activate and stays a warning for Deactivate.
- BMMSBAL/UserMgr.cs: `UserChangeReason.DesignationInactive` (50) and its text `DesignationInactiveMessage` in
  `RefusalMessage`.
- BMMSBAL/MeetingMgr.cs (`MeetingChangeReason`): the constants `DepartmentInUse` (48) and `DesignationInUse` (49);
  `InUseMessage(isDepartment, name, detail)` builds the in-use text from ReasonDetail "[n]|[names]" (up to five names,
  then " and [n] more"; "This designation" when the name is empty) and HTML-encodes the name and the names;
  `StoredName(table, idColumn, nameColumn, id, typed)` gives the stored name (the typed one only when the row is not
  found), so a rename in the same Update does not appear in the refusal. `MeetingChangeResult.RefusalMessage` maps 49
  to `InUseMessage` as a fallback. The constants are here because Designation Master already uses
  `MeetingChangeResult`.
- Department Master: `DepartmentDB.AddEditDepartment` gained `out string ReasonDetail`, read from the result row;
  `DepartmentMgr.AddEditDepartment` turns Reason 48 into `InUseMessage(true, StoredName(...), detail)`.
- Designation Master (Master/Designation.aspx.cs): a refused Update with Reason 49 shows
  `InUseMessage(false, StoredName(GetDesignationList(-1), ...), result.ReasonDetail)`; the form stays open (unless the
  row was not found), in red.

### The print header (step SX12)

Code only, no database step. Drawn from the step's diff against 7748cbc and the new BMMSBAL/ReportHeader.cs.

- One header on every output: the organisation logo at the top left in a box of at most 18 mm high and 50 mm wide
  (scaled, larger or smaller, until it meets the box's width or height; proportions kept, never stretched), 4 mm to
  the text; the organisation name (bold,
  13 pt) and the address line (10 pt) to its right, centred on the logo; a 0.75 pt rule line 2 mm under them and 4 mm
  of space after it. Without a logo (no file, or a file that cannot be read) the name and address stand in the same
  place. The constants are at the top of `BMMSBAL/ReportHeader.cs`; HTML and PDF use the same values.
- Texts: `NameText` is `OrganisationDetails.Name`; `AddressText` is `OrganisationDetails.HeaderAddressLine` (the office
  label and the address, empty without an address), with the "City - PIN" end written with a no-break space
  (U+00A0) and a no-break hyphen (U+2011) so that it never breaks over two lines. Both characters are in Noto Serif
  (the PDF font) and Times New Roman (Print and Word). The texts are HTML-encoded.
- `ReportHeader.Html()` is the block for Print, the HTML reports and Word: a `div` with the space after it as its
  bottom margin, a one-row table (logo cell, text cell) with the rule as the bottom border of the cells. Every element
  sets margin, padding and line-height inline, with the Word properties `mso-margin-top-alt`,
  `mso-margin-bottom-alt`, `mso-padding-alt` and `mso-line-height-rule:exactly`, so that the page CSS and Word's
  paragraph defaults add no space; there are no empty paragraphs and no `<br>`. The block is framed by the comments
  `<!--BMMS-REPORT-HEADER-->` and `<!--/BMMS-REPORT-HEADER-->`.
- The HTML callers (`ReportHeader.Html`): Reports (Minutes and Minutes Extract), Followup and Followup Summary (one
  header at the start of each department), Followup by Department, and the Governance Matrix (the HTML of its two PDFs,
  and a print-only header in `div.wb-print-only`, shown only by `@media print` in bmms-workbench.css, for the Print of
  either view). The PDF callers (`ReportHeader.AddToPdf`): Notice, Agenda Approval, Reports (Agenda Summary, one
  header per department when it covers more than one meeting, and Agenda Details, one header per item) and the three
  Sitting Fees PDFs (PDF_Reports.cs).
- PDF: `ReportHeader.PdfTable` builds the same header as an iTextSharp table (logo scaled to the box, Noto Serif).
  `PDFUtilities.HtmlReportToPdf` cuts the report HTML at each marked header (`SplitAtHeaders`; the tags open at the cut
  are closed before it and opened again after it, `TrackOpenTags`) and adds the PDF header there, so that each header
  stands where it is in the HTML. It no longer adds a blank paragraph first; it adds one only when the report gave
  nothing at all, as a PDF needs one element. `AddToPdf` returns false when it added nothing.
- Word: `ReportHeader.WordMhtml` writes the report as a single-file web page (MHTML, quoted-printable HTML and the logo
  as a base64 part), saved as `.doc`. Word opens it as before; the logo is inside the file, so the document shows it on
  any computer and holds no server path. `ViewReport.WordDocument(ReportHtml)` lost its second argument.
- Tamil or Hindi: the Governance Matrix PDF and change log PDF now test the HTML with `PdfFonts.HasIndicText` and
  show `PdfFonts.IndicTextMessageFor("use Print")` as a Warning, the same text as the other PDF exports.
- Removed: `OrganisationDetails.ReportBannerHtml`, `HeaderLine`, `LogoReportSrc` (now in ReportHeader) and the
  upper-case header members; `PDFUtilities.AddCompanyLogo` and `CanReadImage`.
- Sitting Fees Individual (PDF_Reports.cs): the dashed-line row between the letter and the certificate is removed and
  the signatory stands in its own row instead of after two `<br />`, so that each certificate fits one A4 page with
  any logo; the wording, the signatory and the footer are unchanged.
- System Settings: the "No logo" text and a second help line on the logo size (at least 600 x 180 pixels, about 3:1,
  PNG with a transparent background). The upload rules are unchanged.

## Business layer (BAL)

BMMSBAL has 37 source files (not counting Properties). An area has a data class (`*BAL`), a list class (`*BALList`) and a `*Mgr`
class with static methods that call the data layer (see chapter 01, "Layers"). The pages do not call BMMSDAL
(chapter 01). The DB class of each area and the procedures behind each method are in chapter 04 ("How the
data layer calls them" and the tables of "Stored procedures and functions").

### Area classes

| BAL class (file) | Area | DB class it uses |
|---|---|---|
| ActionItemMgr | Action items and follow-up | ActionItemDB |
| AgendaMgr | Agenda entry, routing, approval, finalisation, minutes finalise and confirm, the agenda lock | AgendaDB |
| AlertMgr | Alerts of the Dashboard and the addresses of alert mails | AlertDB |
| AttendanceMgr | Attendance and sitting-fee amounts | AttendanceDB |
| AuditTrail_Mgr | Audit Trail and the backup log | AuditTrail_DB |
| CommitteeMemberMgr | Committee members, sitting fees applicable | CommitteeMemberDB |
| CommitteeMgr | Committees | CommitteeDB |
| DecisionTypeMgr | Decision types | DecisionTypeDB |
| DepartmentMgr | Departments; `DeleteDepartment` turns Reason 5 and 25 into the message; since GM1a `AddEditDepartment(dept, actingUserId, out message)` turns Reason 8 and 4 into the two "Not saved" messages | DepartmentDB |
| DesignationMgr | Designations | DesignationDB |
| GovernanceMgr | Governance Matrix and change log (step GM1a): the transactions list, the rows of the matrix, the rule notes, the reading of the menu, the Read-only access block, the refusal and change type texts, the CSV and PDF text; no state | GovernanceDB |
| MeetingMemberMgr | Meeting members | MeetingMemberDB |
| MeetingMgr | Meetings; also holds `MeetingChangeResult` and `MeetingChangeReason` (the result row of every procedure with a Reason, except the user ones) | MeetingDB, and MinutesDB for the list of meetings of the minutes reports |
| MemberMgr | Members | MemberDB |
| MemberTypeMgr | Member types, with its own `RefusalMessage` | MemberTypeDB |
| MinutesMgr | Minutes | MinutesDB |
| ReportsMgr | Report queries | ActionItemDB, MinutesDB, and `CommonDB.GetDataTableFromQuery` (3 direct text queries; chapter 04, "Report queries built in the code") |
| RoleMgr | Roles | RoleDB |
| SubjectTypeMgr | Subject types | SubjectTypeDB |
| SysCodeMgr | Code lists (`SysCode`) | SysCodeDB |
| UserMgr | Users, login, status, password reset; also holds `UserChangeResult` and `UserChangeReason` | UserDB |
| Utilities | Error log, error page helpers, settings, SMTP master, reset database, login audit, grid sorting (see below) | UtilitiesDB |

Step 52 (MR1) changed two of these classes. `MeetingMgr.cs` has the constant
`MeetingChangeReason.DecisionAfterMeetingDate` (Reason 28: a Manager's approve or reject after the meeting date) and
its text `DecisionAfterMeetingDateMessage`, which the `RefusalMessage` of that file returns for that Reason; the text
is the same as the Dashboard's own meeting-date check, which normally stops the request first (chapter 04, "Reason
codes"). `UserMgr.cs` builds the refusal messages of the Manager release (Reason 24) in `LastManagerMessage`: it reads
the `ReasonDetail` of the form `open:[n]|past:[n]|[department part]` and writes one line for the items still open, one
for the items of meetings whose date has passed with the agenda never finalized, and one for the last active Manager of
a department (`DepartmentCounts` says the count as the department's); a detail in the older step 39 form gets the
step 39 message. The helpers `Items` and `Capitalise` format the counts and the first letter.

### Shared helpers, mail, PDF, Word and files

| Class (file) | Purpose | Notes |
|---|---|---|
| Common | Settings from XML, the logged-in check, password hashing, secrets, message styles, drop-down loading, footer text, the mail audit write (see below) | Uses ConnectDB and CommonDB; `SaveSendMail` calls `spr_SaveSendMail` itself |
| Mail_Mgr | Sends every mail through the SMTP settings of the database (`SendWebEmail`, `FindInvalidMailAddress`) | When, to whom and what is sent is in chapter 07. `EnableSsl` (STARTTLS) from the settings since step SP2 |
| AgendaMail | The parts shared by the agenda mails: detail rows, the comment row, the item read after the save (`ReadItemAfterSave`) | No database access of its own; it calls AgendaMgr |
| PDF_Reports | The three sitting-fee certificates and reports as PDF bytes, and the Tamil/Hindi test for them; the financial-year label (`FinancialYearLabel`: 1 April to 31 March, written "2026-27") and `IsWithinOneFinancialYear`, with which Sitting Fees refuses a period of two financial years for Individual and Designation (step SF2) | Fixed wording in the code (see "Known limitations in the code") |
| PDFUtilities | PDF building blocks: cells, HTML text, page numbers, uploaded agenda text, and `HtmlReportToPdf` (which puts the print header of `ReportHeader` at each marked header, step SX12) | iTextSharp 4.0.2.0 (chapter 01, "Third-party components") |
| HtmlToPdfBuilder (with `HtmlPdfPage`) | Builds a PDF from HTML pages and style sheets | Used by `PDFUtilities.GenerateHTMLPdf`, which no page calls since RA1c2 removed TestPage (Grep) |
| PdfFonts | The Noto Serif fonts of the PDF output, the test for Tamil or Hindi text and the message for it | Constant `IndicTextMessage` |
| WordUtilities | Old HTML helpers (`ExportToWord`, `ExportToPdf`, `ReadWordDocument`). Since step AZ1 `CreateWord` (Word started through Office Interop, no caller) is removed | No page or class calls any of its methods (Grep); the Word export of a report is `ViewReport.WordDocument` and needs no Word |
| HTML_Report | `ReplaceRichTextFont` (changes typed font and colour text) and `HTML_PageBreak` | Used by the Agenda, Followup, Reports and PDF code |
| HtmlCleaner | Cleans rich text to a fixed allow-list of tags and attributes, using HtmlAgilityPack | Called before rich text is saved or shown |
| RichTextPost | Encodes and decodes the rich-text value as Base64 of its UTF-8 bytes in the hidden field | Result `Text`, `Empty`, `TooLong` or `Invalid` |
| RichTextLimits | The two size limits (`RichTextMaxChars` 200000 and `RichTextMaxTotalChars` 600000 by default) read from Web.config appSettings | `TooLongMessage` is "The text is too long. Shorten it or attach the document as a file." |
| SafeFileName | Makes an uploaded file name safe and unique | |
| ReportHeader | The one print header of every output (step SX12): `Html` for Print, the HTML reports and Word, `AddToPdf` / `PdfTable` for the PDFs, `WordMhtml` for the Word file | Reads the logo file and OrganisationDetails |
| OrganisationDetails | The organisation settings and the logo file printed on notices, minutes, reports and certificates | Uses UtilitiesDB; the logo file is under Files/Branding |
| LogRetention | The log retention of step LR1: the setting LogRetentionDays (30 to 730, default 90) read at the start of the site (`Load`, from `Application_Start`) and after a save (`Set`), the monthly file name of the page access log (`PageAccessLogFileName`), and the once-a-day deletion of old log files (`AfterErrorLogLine`, `AfterPageAccessLogLine`) | Static class. The value starts unknown (0): nothing is deleted until a read succeeds. Called by `WriteErrorLog` and PageAccessModule inside their own locks; it never throws. What is deleted is in chapter 09, "Logs" |
| Sql_Backup_Mgr | Backup Database: a `BACKUP DATABASE` command built on a connection from ConnectDB, with a 600-second timeout; since step SP2 `BackupFolder` (the Web.config appSetting, or SQL Server's default folder when it is empty), `IsBackupSupported` (SERVERPROPERTY EngineEdition 1 to 4); since step SX8 `GetBackupFolder(out source)` (the App_Setting row BackupFolder, else the Web.config appSetting, else ''; `SourceSetting`, `SourceConfig`, `SourceDefault`), `BackupDatabase(fileName, folder)` (the folder checked is the folder used), `TypedFolderProblem` and `StoredFolderProblem` (Length, Characters, Network, NotFullPath, InsideSite), `IsNetworkFolder` | The destination must be writable by the SQL Server service account; nothing is written under the site |

The project's own rich-text control, `BMMS.Controls.RichTextEditor` (BMMS/RichTextEditor.cs), is in the web
project, not in BMMSBAL. It is a WebControl with a toolbar over a contenteditable box, driven by
JScript/RichTextEditor.js. The text travels in one hidden field through `RichTextPost`; the server cleans every
posted value with `HtmlCleaner.Clean`; a read-only editor ignores posted values. A page's save, attach and
upload handlers call `RichTextEditor.IsTooLong(Page)` first and refuse with `RichTextLimits.TooLongMessage`.
It is registered in Web.config with the tag prefix `bmms`.

### Common.cs

- Settings from the XML files. `Common.GetAppSetting(key)` loads XML/AppSettings.xml, `GetReportSettings(key)`
  loads XML/ReportSettings.xml and `InitSetup` loads XML/PageSettings.xml, each time they are called (no
  caching), and returns an empty string for a key that is not found. The keys of AppSettings.xml read by the
  code are `PageTitle`, `NoRecord`, `LoginIdMaxLength`, `PasswordMaxLength`, `PasswordMinLength` (since step SP1 read through
  `Common.PasswordMinLength` and `Common.PasswordMaxLength`: never below 8, maximum 64 when missing),
  `delete_reference`, `data.notDelete` and `delete_msg`; a search finds no reader of `CommonErrMsg`.
  ReportSettings.xml holds the pop-up widths `MinutesReport_Width`, `MinutesExtractReport_Width` and
  `FollowupReport_Width`. The settings that an Admin changes on System Settings are rows of the database
  (chapter 04, "Settings rows"; chapter 06), not these files. Nothing writes AppSettings.xml (the unused
  `MondifyAppSettings` was removed in step SX5).
- Password hashing. `HashPassword` uses PBKDF2 (`Rfc2898DeriveBytes`) with 100,000 iterations and a random
  16-byte salt, and stores `iterations.salt.hash` as Base64 text. `VerifyPassword` compares in constant time
  and returns false for a stored value that is not in that format (`IsLegacyFormat`).
  The branch of Default.aspx.cs that upgrades an old-format password runs only after `VerifyPassword` has
  accepted the password, so it does not run for a value in the old format.
  `HashPassword` is called by Change Password, Change Password First, Reset Password and User Master (Save).
- The default password. `Common.DefaultPassword` is a constant of the code. Reset Password sets a user's
  password to it (`ResetPassword.aspx.cs`), Reset Database seeds the default accounts with it (chapter 04,
  "Reset Database and backup"), and the login page opens ChangePasswordFirst.aspx instead of the Dashboard when
  the password typed equals it. The value is not written in this manual.
- Secrets. `ProtectSecret` and `UnprotectSecret` keep the SMTP password with Windows DPAPI at machine scope
  and a fixed entropy text, with the prefix `dpapi:` in front. A value without the prefix is read with
  `DecryptVal` (a Triple DES routine kept for a value saved before DPAPI, through v1.1.0); `EncryptVal` was removed in step SP2 (it had no caller).
  After the database is restored on another server the SMTP password must be entered again.
- Logged-in check. `IsLoggedIn` is true when the session holds a numeric `UserId` above 0 (step UN2).
  `IsSystemAccountSession` reads `Session["IsSystem"]`.
- Display and messages. `MessageKind` and `MessageCss` (see "Messages shown to users"); `UserDisplayName`
  ("Name (login)", with " (inactive)") and `UserCaptionName` (the name alone) are the two formats of a person;
  `LoadDropdownlist`, `LoadDDLwithAll` and `LoadDDLwithAllNew` fill a drop-down list with "- Select -" or
  "- All -"; `ProductFooter` and `FooterDatabaseName` build the footer (the database name is read once per
  application from the open connection, only for a logged-in Admin or Controller, and is HTML-encoded).
- Grid Delete (step MD1). The class `GridDelete` in Common.cs (`InUse`, `Count`, `Reason`, `Disable`) greys out Delete on a
  master grid row in use; see "Delete greyed on a row in use (MD1)". Since step SX1 Member Type builds its tooltip with
  `Reason` too, and `FailedMessage(noun)` gives the text of a delete that failed with an error other than a foreign-key
  conflict (Member, Committee, Committee Member, Designation, Subject Type, Decision Type, Department; the error is written
  to the error log): "Nothing was deleted. The [noun] could not be deleted because of an error. Try again. " followed by
  `ErrorEnding.Ending()` (step SX10; also Agenda Entry, "agenda item"). Since SX10 (G6) the success text names the item:
  `DeletedMessage(noun, name)` gives "[Noun] [name] was deleted." (the name HTML-encoded; "The [noun] was deleted." when
  it is empty) and `RowLabelText(commandSource, labelId)` reads the name from the label of the pressed button's grid row
  (decoded, empty on any failure) before the list is bound again: Committee, Committee Member and Meeting Member, Decision
  Type, Department, Designation, Member, Member Type, Subject Type and User by their name, Meeting by its Meeting No.
  The Save texts follow the same pattern since SX10 (G8): `SaveText.Saved(noun, name, isNew)` gives "[Noun] [name] was
  saved." or "[Noun] [name] was updated." (the name HTML-encoded, "The [noun] was saved." when it is empty); each page
  takes the name from its own box or list and chooses the message colour from its saved flag (green saved, yellow saved
  with something to read, red nothing saved), never by comparing the text.
- Error ending (step SX10, class `ErrorEnding` in Common.cs). `TellAdmin` "If it happens again, tell your Admin.",
  `ContactSupport` "If it happens again, contact BMMS support.", `Ending()` the second when `ReaderIsAdmin()` (the
  session can be read and holds RoleCode admin), otherwise the first, and `TryAgain()` "Try again. " + `Ending()`.
  `ReaderIsAdmin()` never throws: any failure, or no session, gives "tell your Admin". No on-screen text names the
  error log; the log keeps its detail. A "saved, but the mail could not be sent" text ends with `TellAdmin` and no
  "Try again". Admin-only pages use `ContactSupport` (Reset Database).
- Move buttons (step SX10). `GridMove.SetButtons` adds aria-label "Move [name] up" / "Move [name] down" next to the
  tooltip; `GridMove.ClearSortArrows` empties the heading sort class and `GridMove.ClampPage` sets the page index to at
  most the last page; Department, Subject Type and Member Type call both before they bind the list again in Display
  Order (Department also after a refused move).
- Mail audit. `SaveSendMail` writes one row per sent mail (`spr_SaveSendMail`; chapter 04, "Settings and mail").

### Utilities.cs

`Utilities` holds the error helpers (`WriteErrorLog`, `GoToErrPage`, `LogUnhandledError`,
`LogAsyncPostBackError`, `IsReturnablePage`; see "Error handling"), `GridViewDataTableSorting` for the sort
headers, and thin methods over UtilitiesDB: `ResetDatabase`, `GetDatabaseName`, `GetSMTPMaster`,
`UpdateSMTPMaster`, `GetStateMaster`, `AddEditAuditTrialLogin`, `GetAppSetting` and `SetAppSetting`
(the database settings; constants `AgendaControllerBypass` and `DeptNoManagerAction`) and
`SetDepartmentManagerRule` and `SetLogRetentionDays` (step LR1). Since step SP2: `SmtpEnableSsl` (the secure-connection
setting) and the constant `RequestValidationMessage`. `GetLocalIPAddress` returns an address of the machine that runs the site.

### Mail_Mgr.cs

`Mail_Mgr.SendWebEmail(To, Subject, Body, AttachFile, [AttachName,] Bcc, [ToRequired])` reads the SMTP settings
through `Utilities.GetSMTPMaster`, adds the configured Bcc to the caller's Bcc, builds an HTML mail in UTF-8
with a fixed closing note, sends it with `SmtpClient` on the stored port (25 when the port is not a number; since step SP2 with `EnableSsl` from
`Utilities.SmtpEnableSsl`, which reads SMTP_Master.EnableSsl defensively: no row, no column or NULL means off) and
then writes the audit row. It returns the text "Success", or "Error: [message]" after writing the exception to
the error log; the pages test for "Success" and show their own text. It writes neither the settings nor the password to the
log (step SP2 removed the commented lines that did). The rules for recipients, the Bcc, the
skipped bad addresses and when each mail is sent are in chapter 07.

Drawn from: BMMSBAL/*.cs (class lists, `*DB.` calls by file), Common.cs, Utilities.cs, Mail_Mgr.cs,
AgendaMail.cs, WordUtilities.cs, Sql_Backup_Mgr.cs, PDFUtilities.cs, PdfFonts.cs,
HtmlCleaner.cs, RichTextPost.cs, RichTextLimits.cs, SafeFileName.cs, OrganisationDetails.cs, LogRetention.cs,
BMMS/RichTextEditor.cs, BMMS/Report/ViewReport.aspx.cs, the Grep for callers of the Word and PDF methods.

## Data layer (DAL)

BMMSDAL is 22 files: `CommonDB`, `ConnectDB` and 20 `*DB` classes. A `*DB` method builds a `SqlParameter` array
and calls `CommonDB` with the procedure name as a string; it does not read the result.

### CommonDB and ConnectDB

| Method | What it does |
|---|---|
| `CommonDB.GetDataTable(name, parameters)` | Opens a new connection, runs the stored procedure (`CommandType.StoredProcedure`), fills a `DataTable` with `SqlDataAdapter` and closes the connection |
| `CommonDB.GetDataTable(transaction, name, parameters)` | Step FU3: one procedure call on the connection of an open `SqlTransaction` (the caller opens, commits or rolls back and closes it; `MinutesDB.UpdateMinutesAll`). The procedure then sees @@TRANCOUNT 1 and uses its savepoint |
| `CommonDB.OpenConnection()` | Step FU3: a new open connection for a transaction (the caller disposes it) |
| `CommonDB.ExecuteProcedure(name, parameters)` | The same with `ExecuteNonQuery`; returns the affected-row count and no result set |
| `CommonDB.GetDataTableFromQuery(sql)` | Runs a text query (`CommandType.Text`) with no parameters; the callers are `ReportsMgr` (3; `ActionItemDB.GetFollowup`, the follow-up query, was removed in step FU2b), `UtilitiesDB.GetDatabaseName`, `UserDB` (`HasUserHistory`), `MinutesDB.HasDueDateParameter` and `AgendaDB` (the last three check the parameters of a procedure) |
| `ConnectDB.GetConnectionString()` | Returns the connection string named `ConnectionString` of the application's configuration; the connection strings are read from a separate file that Web.config names (chapter 01, 06). The value is never written in a document |
| `ConnectDB.GetConnectedDatabaseName()` | Opens a connection and returns `SqlConnection.Database` (used for the footer) |

Parameters, timeouts and errors:

- Parameters are `SqlParameter` objects made by the `*DB` method; most carry only a name and a value, so the
  type follows the value. A few set the type and size: `@DepartmentIds` (varchar max) in `UserDB`, `@DueDate`
  (datetime) in `MinutesDB.UpdateMinutes`, the organisation settings (nvarchar 400) and
  `@ConfirmDatabaseName` (nvarchar 128) in `UtilitiesDB`. `CommonDB` clears the parameter list after the call.
- Timeouts. `CommonDB` sets no `CommandTimeout`, so the ADO.NET default applies. Two other places set their own:
  `UtilitiesDB.ResetDatabase` builds its own command with 300 seconds, and `Sql_Backup_Mgr.BackupDatabase`
  uses 600 seconds.
- Errors. The three methods close the connection in `finally` and let the exception pass; since step SX5 (C2) they
  have no `catch`, so the stack trace still starts at the procedure call (before: `throw ex;`, which restarted it). The data layer never turns an error into a
  result (chapter 04, "A refusal is not a database error"). A connection is made for every call; no
  transaction is opened in the code (a procedure that needs one opens it itself).
- Optional parameters. Two methods ask the database whether a procedure has a newer parameter before calling
  it: `MinutesDB.HasDueDateParameter` (`@DueDate` of `spr_UpdateMinutes`, step 38) and
  `AgendaDB.SaveAgendaRow` with an output parameter `@ChangedFields` (step 37). A build that is ahead of its
  database then still works, and the page says so in its message (see "Messages shown to users"). Both read
  `sys.parameters` with a text query; the procedure names in it are fixed in the code.

### The *DB classes

The count is the number of lines in the class with a call of `CommonDB.GetDataTable` or `ExecuteProcedure`
that names the procedure as a literal (Grep). The procedures themselves and the methods that call them are in
chapter 04.

| DB class | Area | Literal calls |
|---|---|---|
| ActionItemDB | Action items, follow-up | 12 |
| AgendaDB | Agenda | 25 |
| AlertDB | Alerts | 5 |
| AttendanceDB | Attendance | 6 |
| AuditTrail_DB | Audit trail | 3 |
| CommitteeDB | Committees | 5 |
| CommitteeMemberDB | Committee members | 9 |
| DecisionTypeDB | Decision types | 5 |
| DepartmentDB | Departments | 6 |
| DesignationDB | Designations | 5 |
| MeetingDB | Meetings | 18 |
| MeetingMemberDB | Meeting members | 6 |
| MemberDB | Members | 9 |
| MemberTypeDB | Member types | 6 |
| MinutesDB | Minutes and the minutes reports | 12 (recounted at step FU3: 10 at ae9fbb8, the earlier 7 was out of date; plus the transaction overload of UpdateMinutesAll and GetConfirmedFollowupMinutes) |
| RoleDB | Roles | 5 |
| SubjectTypeDB | Subject types | 5 |
| SysCodeDB | Code lists | 1 |
| UserDB | Users and login | 17 |
| UtilitiesDB | Settings, SMTP master, login audit, organisation settings, Reset Database | 10 |

`UtilitiesDB.ResetDatabase`, `GetDatabaseName` and the optional-parameter checks are the methods that do not
go through the two procedure methods of `CommonDB` with a literal name.

Drawn from: BMMSDAL/CommonDB.cs, ConnectDB.cs, UtilitiesDB.cs (ResetDatabase), MinutesDB.cs (UpdateMinutes,
HasDueDateParameter), AgendaDB.cs (SaveAgendaRow), BMMSBAL/Sql_Backup_Mgr.cs, the Grep count of
`CommonDB.` calls with a literal name per file, chapter 04 ("How the data layer calls them").

## Messages shown to users

Where the texts come from:

| Source | What it holds | Examples |
|---|---|---|
| The page code | Most messages: constants and literals of the code-behind, built with the name or number the screen fills in | "Department [name] was saved."; "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." (Default.aspx.cs); "Your account is inactive. Contact your Admin." |
| XML/AppSettings.xml | Common texts: `delete_reference` ("You cannot delete this record, because it has references."), `delete_msg` ("Record deleted successfully.", the delete success text of every master page and User Master from step SX1 to SX10; since SX10 no page reads it: `GridDelete.DeletedMessage` names the item), `data.notDelete`, `NoRecord` ("No such records found", kept in `Session["NoRecord"]` for the grids' empty rows) | Read by `Common.GetAppSetting`; the other keys are limits and the page title (see "Common.cs") |
| The result classes of the BAL | The message for a Reason code: `RefusalMessage()` of `MeetingChangeResult` and `UserChangeResult`, `MemberTypeMgr.RefusalMessage`, `DepartmentMgr.DeleteDepartment` | The mapping, the fallbacks and the pages that choose their own wording are in chapter 04, "How the data layer and the pages read the row" and "Reason codes" |
| Fixed texts of the error paths | `Utilities.AsyncPostBackErrorMessage`, `Utilities.RequestValidationMessage` (step SP2), the safe error page and the "Not saved" page of Global.asax.cs, the text of ErrorPage.aspx, the texts of AsyncPostBackError.js, the "Access denied" page of PageAccessModule | See "Error handling" |
| Constants of helper classes | `RichTextLimits.TooLongMessage`, `PdfFonts.IndicTextMessage` and `PdfFonts.IndicTextMessageFor(...)` | Shown by the pages that use them |

How a page shows a message:

- The message box. Most pages have a `divErrLogin` with a `spanErrLogin` and a private `MsgDisplay(text, kind)`
  and `MsgHide()` of their own (32 code-behind files define `MsgDisplay` and most of them `MsgHide`; they are copies, not one shared method).
  `MsgDisplay` sets the class of the box with `Common.MessageCss(kind)` and puts the text into the box
  (`InnerHtml`). The kind is `MessageKind.Warning` (the default: refusals, "please select", checks; the class
  `divError`), `Success` (class `divError msg-success`) or `Error` (class `divError msg-error`); the styles are in
  CSS/bmms-workbench.css. Because the text goes into the box as HTML, a text that contains typed or database
  text is encoded by the page first (for example System Settings uses `HttpUtility.HtmlEncode(message)`). Since step SP2 the grid
  labels that show database text read `HttpUtility.HtmlEncode(Eval(...))` (33 labels; chapter 08, "Output").
- Alert windows. The Dashboard refusal and the report pages (Agenda Approval, Followup, Followup by Department,
  Notice, Sitting Fees) use `ScriptManager.RegisterStartupScript` with a JavaScript `alert(...)`; the text is
  encoded for JavaScript (`HttpUtility.JavaScriptStringEncode`) where it can hold typed text. ChangePasswordFirst
  shows an alert and then goes to the login page.
- A failed UpdatePanel request. The masters and the login page show the fixed text in the bar `wbAsyncError`
  (see "Error handling").

A text that a screen fills in is written in square brackets in the documents ("Saved. Not restored:
[departments]"), because the code builds it with the name or list at run time.

### "Saved, but the mail could not be sent"

Several pages save first and send the mail second, and a failed mail never undoes the save. The code of each
page follows the same steps (steps M1, M2, M3, ML1 and ML2c in Database/README.md describe how it came about):

```mermaid
sequenceDiagram
    participant P as Page code-behind
    participant B as Mgr class
    participant M as Mail_Mgr
    P->>B: Save (database accepts or refuses)
    B-->>P: Result 1, or a refusal
    alt refused
        P->>P: Show the refusal, no mail
    else saved
        P->>M: GenerateMail builds the body, SendWebEmail
        alt mail returns Success
            P->>P: Show the success text
        else mail returns an error, or GenerateMail throws
            P->>P: Write the error log (the mail method does) and show the "saved, but" text as a Warning
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Page | Mgr class | The item and the acting user | The mail is built only when the result is 1 |
| Page | Mail_Mgr | To, Subject, Body, Bcc | `GenerateMail` catches its own exception, writes the error log and returns "Error" |
| Mail_Mgr | Page | "Success" or "Error: [message]" | The page tests for "Success" and does not show the error text |
| Page | User | One message | Warning kind; the text says the item is saved and ends "If it happens again, tell your Admin." (step SX10) |

| Page (code-behind) | Message when the mail fails | Where in the code |
|---|---|---|
| Master/Agenda.aspx.cs, Save | "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin." (followed by the submission-date notice when there is one) | `MailNotSentMessage`, line 33; used line 814 |
| Master/Agenda.aspx.cs, Update | "The agenda item was updated, but the mail could not be sent. If it happens again, tell your Admin." (also shown when the database does not have step 37) | `UpdateMailNotSentMessage`, line 36; used line 820 |
| Master/Meeting.aspx.cs | "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin." | `MailNotSentMessage`; since step 55 also `NoRecipientsMessage`, "The meeting was saved. No mail was sent because there were no recipients." (green; no mail at all). Line numbers of this row were not recounted after step 55 |
| Master/Committee.aspx.cs (since step 55) | "The committee was saved, but the mail could not be sent. If it happens again, tell your Admin."; with no recipients, green: "The committee was saved. No mail was sent because there were no recipients." | `MailNotSentMessage`, `NoRecipientsMessage`; the Committee mail was switched off in the code until step 55 |
| DashBoard/DashBoard.aspx.cs, Approve | "The item was approved, but the mail could not be sent. If it happens again, tell your Admin." | line 23; used line 1232 |
| DashBoard/DashBoard.aspx.cs, Reject | "The item was rejected, but the mail could not be sent. If it happens again, tell your Admin." | line 24; used line 1339 |
| Master/AgendaFinalization.aspx.cs | Since SX7 the agenda numbers of the rejection mails that failed are named: "Agenda Finalized. [n] items not yet approved were rejected. The agenda and the rejections are saved. The rejection mail could not be sent for: [agenda numbers]. Tell the people concerned, or ask your BMMS Admin to check SMTP Configuration." (a warning; each number kept on one line). Until SX7 the count was added: "[n] rejection mail(s) could not be sent. The error is in the error log." | `btnFinalize_Click` |
| Master/ResetPassword.aspx.cs | "The password was reset to the default password, but the mail could not be sent. Check SMTP Configuration, or tell the user that the password was reset. The user chooses a new password at the next sign-in." (since step 55 also for a refusal of spr_GetResetPasswordMail after the reset; an inactive user gets the green "The password was reset to the default password. No mail was sent because the user is inactive.") | `MailNotSentMessage`, `InactiveNoMailMessage`; line number not recounted after step 55 |
| Report/Notice.aspx.cs | "[n] mail(s) could not be sent. Check those members' e-mail addresses in Member Master, or ask your BMMS Admin to check SMTP Configuration, then press Send Mail again; ..." added to the result; an unexpected failure: what was sent, then "Try again. If it happens again, tell your Admin." when nothing was sent, otherwise "Check with the members which of them have the notice before you press Send Mail again. If it happens again, tell your Admin." (step SX10) | `SendNoticeMail`, `SentBeforeFailureText` |
| Report/SendMail.aspx.cs | "The mail was not sent, or it reached only some of the addresses. Check the addresses in To before you send it again." then " The attachment is kept." when there is one, then " If it happens again, tell your Admin." (Error kind; one mail to all the addresses, and a server that refuses some addresses can still deliver to the others, so the page says no "Try again"; step SX10) | `btnSend_Click` |

The reading of the item after a saved decision is part of the same pattern: `AgendaMail.ReadItemAfterSave`
returns `null` when the item cannot be read, writes the error log, and the mail is sent without the comment
row. A bad address in To or Bcc is skipped and logged by `Mail_Mgr.AddRecipients`; the mail fails only when
no valid address is left (Reset Password and Notice need a valid To). Both rules are described in chapter 07.

Drawn from: BMMSBAL/Common.cs (MessageKind, MessageCss), Mail_Mgr.cs, AgendaMail.cs, BMMS/XML/AppSettings.xml,
the pages named in the table, the Grep results for `MsgDisplay`, `RegisterStartupScript` and `GetAppSetting`,
chapter 04 ("Result, Reason and ReasonDetail", "Reason codes").

## Session and role handling

Session state is in process with a timeout of 10 minutes (Web.config, chapter 01). Nothing in the code
keeps a user logged in after the session ends.

### Session keys

| Key | Set by | Used by | Notes |
|---|---|---|---|
| `UserId` | Default.aspx.cs (after the password is verified and the account is active) | `Common.IsLoggedIn`, PageAccessModule, Main.Master, almost every save | The identity of the logged-in user; a number as text |
| `UserName` | Default.aspx.cs | Header of the masters, the access-log line of PageAccessModule | The person's name |
| `LoginName` | Default.aspx.cs | Header tooltip, the access-log line | The login ID |
| `RoleCode` | Default.aspx.cs | MenuUserControl, PageAccessModule, `Common.FooterDatabaseName`, the pages that choose by role | admin, controller, manager, user, mgmt or executive |
| `RoleName` | Default.aspx.cs | Header of the masters | |
| `DesignName` | Default.aspx.cs | A search finds no reader | |
| `IsSystem` | Default.aspx.cs | `Common.IsSystemAccountSession` | "1" for the protected system account, otherwise "0" |
| `DepartmentSet` | Default.aspx.cs (from `UserMgr.GetUserAccessState`, step RA1d) | PageAccessModule (compared on every request) | The department stamp: Users.DepartmentId, a vertical bar, the open department rows, the home one marked "h" (as in the procedure's output, chapter 04). `RoleCode` and `RoleName` come from the same read |
| `NoRecord` | Default.aspx.cs (text of the AppSettings key `NoRecord`) | The empty row of the grids (aspx files) | |
| `LoginCount` | Default.aspx.cs | Nothing | Counts failed passwords in the session; the call that would lock the user is commented out |
| `PageTitle`, `PageURL` | `Common.InitSetup` (`PageURL` also by Default.aspx.cs) | The masters (`PageTitle`) | `PageURL` is no longer used by the error page's Exit |
| `ErrorReturnPage` | `Utilities.GoToErrPage` | ErrorPage.aspx Exit | The page that failed, with its query string |
| `ViewReport`, `ViewReportName`, `ReportPdf`, `ReportPdfName`, `FollowupHTML` | The report pages | ViewReport.aspx | The report HTML or PDF bytes handed to the pop-up |

Set at login (Default.aspx.cs, `btnLogin_Click`): the login page reads the user by login ID
(`UserMgr.GetUserByLoginName`), then checks in this order: a user who does not exist, a wrong password or a paused
account gives "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15
minutes." (one text for all three; since step SP1 each is recorded by `UserMgr.RecordSignInFailure`); a password that is right for an inactive account gives
"Your account is inactive. Contact your Admin." (checked after the password so the text does not reveal
that the login exists); otherwise (step RA1d) `UserMgr.GetUserAccessState` reads the role, status and department set
(a user missing or inactive at that moment gets the inactive text), `UserMgr.RecordLogin` writes the access-log row,
the session keys are set (`RoleCode` and `RoleName` from the access-state read, and `DepartmentSet`) and the user goes
to ChangePasswordFirst.aspx (a user who must choose a new password) or to the Dashboard. Since step SP1 the keys are not
set in the session of the sign-in page: they go to a one-time entry of the server cache and fill a new session
(chapter 08, "Session"); the session also holds the sign-in stamp (`SignInStamp`), and a user who must choose a new
password gets `PasswordChangePending` instead of the role and the department set. A database error gives "Database not
connected" and an error log entry.

Cleared at logout: Logout.aspx.cs writes the end of the login (`Utilities.AddEditAuditTrialLogin`), then calls
`Session.Clear()` and `Session.Abandon()` and redirects to Default.aspx. Since step RA1d PageAccessModule ends a
session whose access changed with `Session.Abandon()` only (no `Clear`), so `Session_End` in Global.asax.cs still
finds the UserId and writes the same audit row; the same happens when the session ends by timeout. `Session_End` runs
its audit call inside a try/catch that writes the error log, and reads the UserId with `int.TryParse` (a value that does
not parse, or is not above 0, skips the call).

```mermaid
flowchart TD
    aUser(["User"])
    pLogin("Default.aspx")
    bUser["UserMgr.GetUserByLoginName, RecordLogin"]
    tSession[("Session: UserId, RoleCode, ...")]
    pDash("DashBoard.aspx or ChangePasswordFirst.aspx")
    aUser -->|"login ID, password"| pLogin
    pLogin -->|"login ID"| bUser
    bUser -->|"user row"| pLogin
    pLogin -->|"session keys"| tSession
    pLogin -->|"redirect"| pDash
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Default.aspx | Login ID and password | Maximum lengths come from `LoginIdMaxLength` and `PasswordMaxLength` (since step SP1 `Common.PasswordMaxLength`) |
| Default.aspx | UserMgr | Login ID, the address of the machine running the site, the URL | The password is not sent to the database; it is verified in the code against the stored hash |
| UserMgr | Default.aspx | User row | Includes the hash, the account status, the role |
| Default.aspx | Session | The keys of the table above | |
| Default.aspx | Dashboard or Change Password First | Redirect | `Response.Redirect(..., false)` |

Drawn from: BMMS/Default.aspx.cs, Logout.aspx.cs, Global.asax.cs, BMMSBAL/Common.cs (`IsLoggedIn`), the Grep of
`Session["..."]` over BMMS and BMMSBAL.

### PageAccessModule

The request flow is in chapter 01 ("Request life cycle"). The points a developer needs:

- It is an `IHttpModule` (`BMMS.Security.PageAccessModule`) registered in Web.config in `httpModules` and in
  `system.webServer/modules`; it runs on `PostAcquireRequestState` for `.aspx` requests and, since step SP3b1, for
  every request for a file under Files/ (a signed-in session that still matches the database and has no first
  password change pending; no role check; a read-only session asked for in `PostMapRequestHandler`; a refusal is the
  "Access denied" page with "Please sign in again to open this file." and a DENIED-FILE line; 08-Security,
  "Uploads"). Images, scripts and CSS outside Files/ are not checked by it.
- Public pages (`<public>`): Default.aspx, Logout.aspx and Error/ErrorPage.aspx. Every other page needs a
  logged-in user in both modes (`Common.IsLoggedIn`: a `UserId` in the session); if there is none the request is
  redirected to Default.aspx, or answered in the AJAX "pageRedirect" format for an UpdatePanel postback.
- Session check (step RA1d, replacing the active-user check of step 14). On every request for a page that is not
  public, `ReadAccessState` makes one call, `UserMgr.GetUserAccessState` (spr_GetUserAccessState, step 51), and keeps
  the result in `HttpContext.Items` for the rest of the request. `SessionMatches` then compares it with the session:
  user missing ("missing"), status other than 1 ("inactive"), `RoleCode` different (trimmed, case ignored: "role X to
  Y"), `DepartmentSet` different or absent ("departments changed"). On a difference `EndSession` writes one
  SESSION-ENDED line (user id and reason), calls `Session.Abandon()`, redirects to `Default.aspx?status=changed` (role
  or departments) or `?status=inactive` (missing or inactive; the constants `StatusChanged` and `StatusInactive`), and
  expires the session cookie after the redirect (the cookie name is read from the sessionState section, default
  ASP.NET_SessionId). `RedirectToLogin` gives an UpdatePanel postback the AJAX pageRedirect answer. If the read fails the
  error is written to the error log, one SESSION-CHECK-ERROR line is written, the session is kept and the request
  ends with the safe error page (`Global.WriteSafeAnswer`, HTTP 500; for an UpdatePanel postback the error bar); the
  next request checks again. Before step RA1d a failed read let the request through. `RequireRole` and `HasRole` reuse
  the read of the same request, so there is still one database call per request.
- Role check. The role in `Session["RoleCode"]` must be in the page's `roles` (case-insensitive; `*` is every
  logged-in user). A page that is not in PageAccess.xml is not allowed.
- Mode. The `mode` attribute must be `Enforce`: a refusal writes a DENIED line and answers with the "Access denied"
  page and HTTP 403 ("Your role does not have access to this page." and a link back to the Dashboard). Until step SP3a
  any other value meant `LogOnly` (nothing blocked for a role reason, a WOULD-DENY line); since step SP3a any other
  value, or none, counts as a policy that could not be read.
- Fail closed (step SP3a). When the policy file is missing, cannot be read, is not valid XML or its mode is not
  `Enforce` (`LoadPolicy` sets `LoadError`), only the fixed list `FallbackPublicPages` (Default.aspx, Logout.aspx,
  Error/ErrorPage.aspx) opens; every other request, a session waiting for ChangePasswordFirst included, gets a DENIED
  line with the reason "policy not loaded ..." and the "Access denied" page. `GetPolicy` loads under a lock (`LoadLock`),
  so one POLICY-NOT-LOADED line is written per load attempt; a failed load is cached for at most 30 seconds
  (`FailedLoadSeconds`, priority NotRemovable, with a dependency on the file so that putting the file back reloads at
  once); a good policy is cached until the file changes. `XmlResolver` is null. Before step SP3a a failed load let
  every signed-in request through and wrote a POLICY-NOT-LOADED line per request.
- The log. Lines are appended to `App_Data\PageAccessLog-yyyy-MM.txt`, one file per month named by the time of the line (since step LR1; before it, one file `PageAccessLog.txt`, which is left in place) (tab-separated: time, action, user as
  "Name (login)", role, page, reason; since step RA1d every value is cleaned of control characters, so a line always has six columns; the actions include SESSION-ENDED and SESSION-CHECK-ERROR). App_Data is not served by IIS. A write failure never breaks the request.
  After a line is written, inside the same lock, `LogRetention.AfterPageAccessLogLine` deletes the monthly files
  older than the retention, once a day (chapter 09, "Logs").
- The page check `RequireRole` (step RA1a). `PageAccessModule.RequireRole(params string[] roles)` is a second check
  inside a page, for pages that only some roles may use. It reads the user's role and account status from the
  database by the session's `UserId`, not from `Session["RoleCode"]`. Since step RA1d it reuses the
  `spr_GetUserAccessState` read that the module made for the request (`ReadDatabaseRole`, BMMS/PageAccessModule.cs), so the nine pages
  make no second call; `UserMgr.GetUserDataTableByUserId` is the fallback only, for a request the module did not
  check. It therefore
  also holds when PageAccess.xml allows more than the page (until step SP3a also in `LogOnly` mode), for a session
  opened before a deployment and for a role changed during the session. Since step SP3a every page with a role list
  in PageAccess.xml calls it with the same roles (08-Security, "Page access", the table of pages). When the user is not an active user with one of the roles it writes a DENIED-PAGE line to the page
  access log (reason "role not allowed by the page (allowed: [roles])"), answers the same "Access denied" page
  (HTTP 403) and ends the request with `Response.End()`, so no event handler of the page runs. A database error
  denies (fail closed) and is written to the error log. It is called outside any try/catch, as the first line of
  `Page_Load` of nine pages: Master/User, Department, Designation, MemberType, SubjectType, DecisionType,
  ResetPassword, BackupDatabase and Report/AuditTrail, each with `RequireRole("admin")`; and again first in the
  Reset Password and Backup Database button handlers. Since step RA1d a role changed
  during the session also ends the session before any page runs (the session check above); see chapter 08, "Page access".
- `PageAccessModule.RolesForPage(path)` (step GM1a) returns the roles PageAccess.xml allows for an application-relative page path,
  read from the same cached policy the module enforces: an empty array for a page that is not listed (not allowed), `*` as
  written, null when the policy could not be read or there is no request. The Governance Matrix uses it for the transactions
  whose rule is a page rule, so it keeps no copy of the policy. Since GM1a `Report/GovernanceMatrix.aspx` also calls
  `RequireRole("admin", "controller")` first in `Page_Load` (a tenth page with the check).
- The logged-in check by user id (step UN2) replaced a test of the person's name: before it, pages tested
  `Session["UserName"]`, which is display text and not an identity.
- The menu and the module are two lists to keep in step: MenuUserControl.ascx shows links by role, and
  PageAccess.xml allows pages by role. A role that is listed in one and not in the other either sees a link that
  ends in "Access denied" or can open a page it has no link to. Chapter 08 describes the security rules.

Drawn from: BMMS/PageAccessModule.cs, BMMS/XML/PageAccess.xml, BMMS/Web.config, BMMS/UserControl/MenuUserControl.ascx,
BMMSBAL/Common.cs, Database/README.md (step UN2 as a lead).

## Error handling

Three paths lead to an error message. None of them shows an exception text to the user.

```mermaid
flowchart TD
    pPage("Page code-behind")
    bGoToErr["Utilities.GoToErrPage"]
    fLog[/"Log/yyyy_MM_dd_ErrorLog.txt"/]
    pErr("Error/ErrorPage.aspx")
    bAppError["Global.asax Application_Error"]
    pFixed("Fixed error page, Not saved page or 404 page")
    bAsync["Master and login page async handler"]
    pBar("AsyncPostBackError.js message bar")
    pPage -->|"caught exception"| bGoToErr
    bGoToErr -->|"class, method, exception"| fLog
    bGoToErr -->|"redirect"| pErr
    pPage -->|"unhandled exception"| bAppError
    bAppError -->|"exception, path, user id"| fLog
    bAppError -->|"fixed text, status"| pFixed
    pPage -->|"error in an UpdatePanel postback"| bAsync
    bAsync -->|"exception, source control"| fLog
    bAsync -->|"fixed text"| pBar
```

| From | To | Data | Notes |
|---|---|---|---|
| Page | `Utilities.GoToErrPage` | Class name, method name, exception | 171 call sites in 36 files (Grep of `GoToErrPage(` over the .cs files at 3172059: 174 matches, less the definition in Utilities.cs and two commented-out lines in PDFUtilities.cs and PDF_Reports.cs); the pages catch the exception around their calls |
| `GoToErrPage` | Error log | The exception | `Utilities.WriteErrorLog` through `DescribeForLog` |
| `GoToErrPage` | ErrorPage.aspx | Redirect | `Session["ErrorReturnPage"]` keeps the failed page for Exit |
| Page | Global.asax `Application_Error` | An unhandled exception | Also request-validation errors and a dangerous URL path (HTTP 400) |
| `Application_Error` | Error log | Exception, request path, user id | One entry; none for HTTP 404; none when the async handler already logged it. A refused form field (step SP2): one short entry "Request validation POST" with the field name and the path only |
| `Application_Error` | Browser | A fixed page with the status | No exception text, no redirect. A refused form field (step SP2): the "Not saved" page (status 400) or, for an UpdatePanel postback, `RequestValidationMessage` with code 400, which AsyncPostBackError.js shows in the bar. In a Release build customErrors (ResponseRewrite to ErrorPage.aspx) is only a fallback |
| Page | Master async handler | The error of an UpdatePanel postback | `OnAsyncPostBackError` of Main.Master, MainNoMenu.Master and Default.aspx |
| Async handler | Browser | `AsyncPostBackErrorMessage` | JScript/AsyncPostBackError.js shows it in the bar `wbAsyncError` |

### Utilities.WriteErrorLog and the log file

`Utilities.WriteErrorLog(class, method, message)` appends to the file `yyyy_MM_dd_ErrorLog.txt` (one file per day)
in the folder `Log` under the application's base directory, creating the folder when it is missing. One entry is a
line of dashes, the date and time, "Class  Name", "Method Name", "Description" and a closing line. One writer at
a time (a lock); the method never throws, so that a logging failure does not hide the caller's error. Web.config
hides the segment `Log` (and `PDF` and `SqlBackup`) from browsers with `requestFiltering`, so the files are not
served. The text written for an exception is `Exception.ToString()`, except for a request-validation error: the
value the user typed is replaced by "(value not logged)". Form values are never written. After the entry is written,
inside the same lock, `LogRetention.AfterErrorLogLine` deletes the files older than the retention, once a day (step
LR1; chapter 09, "Logs").

### The paths

- Caught in a page (`GoToErrPage`). It writes the log, remembers the failed page (only a normal `.aspx` path
  of the application; `IsReturnablePage` refuses anything that could point to another site) and redirects to
  Error/ErrorPage.aspx. The page shows a fixed text ("This action could not be completed because of an error on
  the server. Use Exit to return to the page and check what was saved, then try again. If it happens again, tell
  your Admin."; for the Admin "... contact BMMS support.", set in Page_Load from `ErrorEnding`, HTML-encoded; on any
  failure the markup text stays) and the Exit button, which returns to the failed page when the file exists, otherwise to the
  Dashboard. With no session the page sends the visitor to the login page.
- Not caught (`Application_Error`, Global.asax.cs). It logs once through `Utilities.LogUnhandledError`, clears the
  error and writes a short fixed page: "This action could not be completed because of an error on the server. Open
  the page again and check what was saved, then try again." and the role ending (`SafeErrorText()`), with the status
  of the error (HTTP 500 when there is none) and links "Open the page again" and "Back to home". The link is left
  out for a 400, for the error page itself and for a path that could point elsewhere, and the text then leaves
  out that sentence. For an UpdatePanel request the answer is the fixed text only. HTTP 404 gets a "Page not
  found." page, is not logged and shows no path. If the page cannot be written the answer is status 500 with no
  body. The "Access denied" page of PageAccessModule does not pass through this handler.
- Error in an UpdatePanel postback. The handler of the master sets `AsyncPostBackErrorMessage` ("The action could
  not be completed. Reload the page and check what was saved, then try again." and the role ending) and logs the exception, the page, the control that posted and
  the user id (`Utilities.LogAsyncPostBackError`); it marks the request as logged, so `Application_Error` does
  not write a second entry. The script shows a bar with its own text: "This action could not be completed because
  of an error on the server. Reload the page and check what was saved, then try again.", or "The server did not
  answer in time. Reload the page and check what was saved, then try again." for a timeout, each followed by the
  role ending. Since step SX10 the master pages write both texts with the reader's ending into one script block
  (`window.bmmsServerErrorText` and `window.bmmsTimeoutText`, `Utilities.ServerErrorBarText()` and
  `TimeoutBarText()`, `HttpUtility.JavaScriptStringEncode`); without them (the sign-in page) the script's own texts
  end "If it happens again, tell your Admin." The bar is hidden at the start of the next request. A page that adds its own end-request
  handler first can mark the error as handled (Reset Database does).
- Refusals are not errors. A refusal is a result row with a Reason code, and the page shows the message of its
  Reason (chapter 04, "A refusal is not a database error"). A database error is the other path and ends in one of
  the three above.

Web.config has no `customErrors` and no `httpErrors` element: errors reach `Application_Error`, and the pages
and modules answer for themselves. Request validation is on (`requestValidationMode="2.0"`) with
`ValidateRequest="false"` on 11 pages (a Grep of the aspx files; Database/README.md names them in the step A2a
item of its known-items list). The version headers are off (`enableVersionHeader="false"`, no `X-Powered-By`).

Drawn from: BMMS/Global.asax.cs, BMMSBAL/Utilities.cs, BMMS/Error/ErrorPage.aspx(.cs), BMMS/MasterPage/Main.Master(.cs),
BMMS/JScript/AsyncPostBackError.js, BMMS/Web.config, Database/README.md (steps E1, E2, E2b, E2c as leads).

## Known limitations in the code

The list is from Documentation/Architecture/BMMS-Architecture.md section 9 (a lead) and from the "Known items for
later steps" list of Database/README.md, each checked against the code. The limits that sit in the database are in
chapter 04 ("Known database limitations"). The full backlog stays in Database/README.md.

| Limitation | Evidence in the code |
|---|---|
| Some report and certificate texts are fixed in the code. The old note says that making them company-specific is planned. The organisation name, address and logo are settings (`OrganisationDetails`), but the wording is not | PDF_Reports.cs line 182 ("This is to certify that we have paid to Shri. ..."); Report/Reports.aspx.cs line 626 ("Minutes of the ... meeting of the ...") |
| Old mail and login audit rows can show the wrong user (the old note says ids of users deleted long ago were reused) | A data matter, not a code fault; see chapter 04. The audit writes are `Common.SaveSendMail` and `Utilities.AddEditAuditTrialLogin` |
| Mail has no TLS: the code never sets `EnableSsl`, so only a server that accepts plain SMTP works | Mail_Mgr.cs, `SendWebEmail` (the `SmtpClient` is made with a host and port only) |
| The mail audit row keeps the full server path of the attachment, and a mail that was sent but whose audit row could not be written is reported as a failure | Mail_Mgr.cs line 109 (`Common.SaveSendMail` with the attachment path, after `smtp.Send`, inside the same `try`) |
| The IP address recorded at login is an address of the machine that runs the site, not of the user's computer | Default.aspx.cs line 71 (`Utilities.GetLocalIPAddress`, which uses the server's own host name) |
| Closed in step SX5 (C1): user ids were read with `Convert.ToInt16` in several places, so an id above 32767 failed there | Logout.aspx.cs (line 15), Master/ResetPassword.aspx.cs and other places (a Grep finds 85 matches of `Convert.ToInt16` in 27 .cs files of BMMS at 3172059; not every match reads a user id). Global.asax.cs `Session_End` no longer does: it reads the UserId with `int.TryParse` and `UserId > 0` |
| Code with no caller: `WordUtilities` (all methods; `DocToString` was removed in step AZ1), `Common.EncryptVal`, `Common.CreateRandomPassword` (`Common.MondifyAppSettings` was removed in step SX5); the Send Mail handler `btnSendMail_Click` of Report/Followup has no button (the same code of Report/FollowupActionTaken was removed in RA1c2); `PDFUtilities.GenerateHTMLPdf` and `HtmlToPdfBuilder` have no caller since RA1c2 removed TestPage; `MeetingMgr.GetScheduleMeet` and `MeetingDB.GetScheduleMeet` have no caller since UN6b (the Dashboard reads `GetDashboardMeetings`) | Grep for callers |
| Files under ~/Files (uploads, attachments) are plain files served by IIS. Since step SP3b1 PageAccessModule requires a signed-in session for each of them (any role), and Web.config keeps only the static file handler there, refuses script extensions and sends nosniff; it hides the segments `PDF`, `SqlBackup` and `Log`. A check by department, role or meeting needs a checked download page (step 27, v1.2.0 decision; Database/README.md) | PageAccessModule.cs (IsFilesRequest, CheckFileRequest); Web.config `location path="Files"` and `hiddenSegments` |
| Web.config sets no `maxRequestLength`, so the ASP.NET default applies to uploads; the old list says a larger upload is refused before the page runs and shows the safe error page | Web.config (`httpRuntime`); [[CONFIRM: the effective upload limit on the installed site; check the installed Web.config and the IIS request-filtering limit]] |
| Closed in step SX5 (C2): `CommonDB` rethrew with `throw ex;`, so the stack trace of an error started at `CommonDB` and not at the procedure call | CommonDB.cs (no `catch` since SX5) |
| `Common.GetAppSetting` reads and parses the XML file on every call | Common.cs `GetAppSetting` |
| `DecryptVal` (Triple DES) is kept only for an SMTP password saved before DPAPI; the code marks the line as transitional | Common.cs `UnprotectSecret` |

Other items of the Database/README.md list that concern single pages (for example the Agenda Approval PDF and
the Agenda Details report) were not rechecked in this chapter and stay in that list.

Drawn from: Documentation/Architecture/BMMS-Architecture.md section 9 (lead), Database/README.md "Known items for
later steps" (lead), BMMSBAL/PDF_Reports.cs, Mail_Mgr.cs, Common.cs, Utilities.cs, BMMS/Default.aspx.cs,
Global.asax.cs, Logout.aspx.cs, Master/ResetPassword.aspx.cs, Report/Reports.aspx.cs,
PageAccessModule.cs, Web.config, BMMSDAL/CommonDB.cs.

## Change record (SX7)

- New section "Procedure fixes on the pages (step SX7)".
- The Dashboard action item sentence of step UN6c1 and the Agenda Finalisation bullet of SX3: annotated (changed by SX7).
- The mail-failure row of Master/AgendaFinalization.aspx.cs: the agenda numbers are named; no mention of the error log.

## Change record (PS1)

- The Dashboard alerts: the opened alert and Remove from my list with the results of step 69 (the Remove text "This item no
  longer exists.").

## Change record (WF2f)

- The paragraph on the PDF border in the Report folder section: the open point on the Tamil and Hindi PDF is resolved (the PDF font has no Tamil or Devanagari letters, iTextSharp 4 cannot join their letters; Export to Pdf is refused with a message, Export to Word and Print work) and the inline confirm point is removed.
- The To confirm list no longer holds the Tamil and Hindi reason.
