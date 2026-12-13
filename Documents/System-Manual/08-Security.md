# Security

- Title: Security
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX9 (database step 73: the new section "Step 73 (SX9): the report sort and the approved-only filter"; the step 54 decision-rules bullet); SX8 (database step 72: the new section "Step 72 (SX8): the master order and the backup folder"; the Governance_Change_Log row of a backup folder change; three hardening items); SX7 (database step 71: the new section "Step 71 (SX7): the procedure fixes"; the Dashboard action item refusals of steps 43 and 48 annotated; the audit row of the Short Text; five open items); SX6 (documents only: the WF2f change record of spr_UpdateMinutes annotated; the GM1a C7 item left the open items (closed by SP3b2); the line numbers of the dynamic SQL in spr_sys_ResetDatabase dropped); SX5 (code only: "Open items": the backup-folder item and the TLS item of Mail); AR1 (database step 70: the new section "Database rights of the application user"; "Azure SQL Database" (the local copies, the Azure copy since step 70, the retired SP3b3 scripts removed); the rights in the governance log paragraph and in "Procedures that rely on page access only"; "Dynamic SQL and SQL text in the code" (the Fix 70 check); Recommended hardening (GM1a gate B, the Azure items, the A4 item closed); the change record); PS1 (database step 69: "Procedures that rely on page access only" (the 9 procedures checked by step 69, spr_GenerateSubjectNoByMeetingId covered by the approval, D7); two items of "Procedures and acting user" closed; the change record); MD1 (database step 68: one sentence on the greyed Delete under the step 66 table); RA2 (database step 67 and code: who may use what; the table of the roles written in the page; the role columns of the step 65 and 66 tables; the new section "Step 67 (RA2): the six functional masters Controller only"; one Known item under Recommended hardening; the change record); SP3b3 (database step 66: the new section "Step 66 (SP3b3): the master and SMTP procedures" with its acting-user column; the step 65 line "Not in step 65"; "Procedures that rely on page access only" (the rows of the 14 procedures taken out); "Azure SQL Database" (the rights scripts of item 7); the hardening lists (items closed and added)); SP3b2 (database step 65: the new section "Step 65 (SP3b2): the meeting, agenda and minutes procedures" under "Role and acting-user checks in procedures"; the rows of the 11 procedures that now check the role taken out of "Procedures that rely on page access only"; two items of "Procedures and acting user" marked closed); SP3b1 (files under Files for a signed-in session only, code only, no database step: "Page access" layer 1 and the "Not checked" list of step RA1b (the requests for a file under Files); "Uploads" (the Send Mail row: the allowed types; the part "Files served by the web server" rewritten); the hardening lists (the SP1 file item closed, the step 27 item rewritten, three SP3b1 items)); SP3a (server-side page checks, code only, no database step: "Page access" (layer 1 fails closed and has no LogOnly mode any more; the table of the pages that check their roles in the page code; a waiting new password while the policy cannot be read); "Azure SQL Database" (the three bmms_app scripts); the hardening lists (the SMTP page item narrowed to the procedure, the ViewReportKind item closed, the Azure bmms_app item rewritten)); SP2 (security pass part 2, database step 64: "Request validation" (the own answer to a refused form field); "Output" (the encoding of SP2, the safe answer of Application_Error, customErrors as a fallback, the Notice text); "Dynamic SQL and SQL text in the code" (the backup path, the SERVERPROPERTY exception); "The old Triple DES routine" (the encrypt routine removed); the hardening lists (items closed and added by SP2)); SP1 (sign-in, passwords and session, database step 63: "Sign-in and passwords" rewritten except password storage and the Triple DES routine; "Session"; the audit rows of the client's address and of Sign_In_Failure; the hardening items of SP1); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; the roles paragraph: the code md_sect until step 62; history kept); RD1 (the default password and the first sign-in: the six default users of step 61 and the first install); LR1 (the page access log is one file per month: its name in "Page access", in the session check and in "Audit and logs"; one item on the retention of the two log files); SF3 (the two PDF-only refusal texts); WF2f (documents only: "Procedures that rely on page access only": the lead sentence, the corrected rows of spr_UpdateMinutes and spr_MinutesFinalizeByMeetingId and new rows for the Meeting, Member, Committee, Committee Member, Designation, Subject Type and Decision Type procedures, read in the catalog export of 2026-11-29 at step 59; the line on the summary cards re-checked and unchanged); UD1d (step 59: the paragraph "The Created mail of a Manager's new item since step 59 (UD1d)" under "Role and acting-user checks in procedures"); FU3 (step 58: the paragraph "Update Minutes since step 58 (FU3)" under "Role and acting-user checks in procedures" and the Reason 35 text in the row of spr_UpdateMinutes in "Procedures that rely on page access only"); WF2c2 (the chapter written: sign-in and passwords, session, page access complete, role and acting-user checks, procedures that rely on page access only, input and output, uploads, audit trail, Azure SQL Database, recommended hardening; the three Outdated drift rows closed: MD Secretariat statistics, the meeting-date rule in the database, the THROW count); GM1a (step 56: the paragraph "Step 56 (GM1a)" under "Role and acting-user checks in procedures"); IU1 (step 55: section "Page access", the new bullet "Decision rules in the database since step 55 (IU1)"); UD1c (step 54: section "Page access", the new bullet "Decision rules in the database since step 54 (UD1c)"); UD1b (step 53: section "Page access", the bullet "Decision rules in the database since step 53 (UD1b)"); MR1 (step 52: section "Page access", the bullet "Decision rules in the database"); RA1d (step 51: section "Page access": layer 1b, the session check on every request, and the former security lead replaced by "Session check since step RA1d"); FU2b (the paragraph "Step 49 (FU2b)" under "Role and acting-user checks in procedures": the report procedures with the acting user, the refusals, no string SQL on the Followup reports, the one list of blank reopen characters); FU2a (the paragraph "Step 48 (FU2a)" under "Role and acting-user checks in procedures": role checks before the lock, a confirmed followup final for every role, the status texts); FU1 (the paragraph "Step 47 (FU1)" under "Role and acting-user checks in procedures": the Followup list, the final confirmed state, Reopen, the reason text and its encoding); UN6d (the paragraph on the Followup saves and the Action Item Details panel under "Role and acting-user checks in procedures"); UN6c2b (the paragraph on the summary cards and the Committee filter under "Role and acting-user checks in procedures"); UN6c2a (the paragraph on the approval rule under "Role and acting-user checks in procedures"); UN6c1 (the paragraph on the Dashboard alerts and Action Items under "Role and acting-user checks in procedures"); UN6b (the paragraph on the Dashboard meeting list under "Role and acting-user checks in procedures"); the rest RA1c2
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX9, based on af57f45 (one section, one sentence, one change record); SX8, based on 304cf8b (one section, one table cell, three bullets, one change record); SX7, based on 264c608 (one section, two sentences, one table cell, five bullets, one change record); SX6, based on 25bfb66 (one bullet, one sentence, one change-record line); SX5, based on 6d3f579 (two bullets); AR1, based on 4cad2bd (the parts named under Applies to); PS1, based on c3a45bb (the parts named under Applies to); MD1, based on a8d8ab4 (the parts named under Applies to); RA2, based on 24dfa31 (the parts named under Applies to); SP3b3, based on 7bd3b94 (the parts named under Applies to); SP3b2, based on 5dd7f0e (the parts named under Applies to); SP3b1, based on 9c05a7a (the parts named under Applies to); SP3a, based on 7a0999a (the parts named under Applies to); SP2, based on a18336e (the parts named under Applies to); SP1, based on 86bdaf8 (the sign-in, the passwords, the session, two audit rows, the hardening lists); RN1, based on 59d93af (the role name and code); RD1, based on 4b97448 (one paragraph of "The default password and the first sign-in"); LR1, based on 32a068b (the log file name in four places, one item of "Audit and logs"); SF3, based on 7aff295 (the two PDF-only refusal texts); WF2f, based on 3cd5e12 (the table of procedures that rely on page access only); UD1d, based on 871901c (the UD1d paragraph); FU3, based on ae9fbb8 (the FU3 paragraph and one table row); WF2c2, based on f8d57ed (the whole chapter); GM1a, based on 32c619d
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX9: Database/BMMS-Fix-ReportSort-Step73.sql (the acting-user, Reason and WHERE lines of the 3 procedures), BMMSBAL/ReportsMgr.cs (TryGetReportSort, ReportRefusedMessage), BMMS/Report/Reports.aspx.cs (GetReportDetails, ddlSortBy), BMMS/Report/Reports.aspx (ddlSortBy, the grid without sort), BMMSDAL/AgendaDB.cs (the @SortBy parameter); for SX8: Database/BMMS-Fix-MasterOrder-Step72.sql (the acting-user, lock and Reason lines of the move procedures, spr_AddEditMemberType, spr_SetBackupFolder and spr_GetBackupFolderSeen), Database/BMMS-Set-BackupFolder.sql (header), BMMSBAL/Sql_Backup_Mgr.cs and BMMS/Master/SystemSettings.aspx.cs (diff), the three security-reviewer records of step SX8 and the owner's test D, Database/README.md section Step SX8; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (the header and the comment lines of the 11 procedures; the role check of spr_OpenDashboardActionItem), BMMS-Rollback-ProcedureFixes-Step71.sql (header), BMMS/Master/CommitteeMember.aspx.cs and BMMS/DashBoard/DashBoard.aspx.cs (diff against 264c608), Database/README.md (section Step SX7 and its Known items); for SX6: Database/BMMS-Fix-ActingUser-Step65.sql (header: the 16 procedures), Database/BMMS-Fix-SignIn-Step63.sql (spr_sys_ResetDatabase), Database/README.md (Known items, Step SP3b2 closes); for SX5: git diff against 6d3f579 of BMMS/Global.asax.cs, BMMSBAL/Sql_Backup_Mgr.cs and BMMS/Master/BackupDatabase.aspx.cs; the security-reviewer records of step SX5; for AR1: Database/BMMS-Fix-AppRights-Step70.sql and BMMS-Rollback-AppRights-Step70.sql (headers, guards, the list of 26), BMMS-Test-AppRights-Step70.sql and BMMS-Test-ResetAsApp-Step70.sql (headers), BMMS-Check-InstalledSteps.sql (the step 70 rows), the git diff of Tests/_runner/Setup-Quality.ps1 and Tester.Common.ps1, Database/README.md (section Step AR1 and Known items) and the owner's tests of 2026-12-11 on BMMS_Test; for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (header and the 10 procedures), Database/README.md (section Step PS1); for RA2: git diff against 24dfa31 of BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx and the six pages BMMS/Master/Member, Committee, CommitteeMember, Meeting, MeetingMember, Attendance .aspx.cs (the RequireRole lines); Database/BMMS-Fix-ControllerMasters-Step67.sql (header, guards, the role line of the 13 procedures); Database/README.md (section Step RA2, Known items); the owner's tests of 2026-12-10 as given;
  for SP3b3: Database/BMMS-Fix-MastersActingUser-Step66.sql (header, guards, the @AllowedRoles line and the acting-user line of the 14 procedures), BMMS-Rollback-MastersActingUser-Step66.sql (header), BMMS-Test-MastersActingUser-Step66.sql (66 checks), BMMS-Check-InstalledSteps.sql (the 14 rows of step 66), the five item 7 rights scripts (headers and guards; retired by step AR1), the C# callers (git diff against 7bd3b94: the eight master pages, BMMSBAL, BMMSDAL), BMMS/XML/PageAccess.xml, Database/README.md (section Step SP3b3 and Known items); the result on BMMS_Test of 2026-12-10, the tester runs Tests/_results/2026-12-10_145143 and 2026-12-10_161142 (PASSED) and the owner's tests of 2026-12-10 as given;
  for SP3b2: Database/BMMS-Fix-ActingUser-Step65.sql (header, guards, the four new objects, the role and date lines of the 16 procedures), BMMS-Rollback-ActingUser-Step65.sql (header), BMMS-Test-ActingUser-Step65.sql (46 checks), BMMS-Check-InstalledSteps.sql (the 21 rows of step 65), BMMSBAL/MeetingMgr.cs (Reasons 38 to 40 and their texts), Database/README.md (section Step SP3b2); the result on BMMS_Test of 2026-12-10, the C# callers of the 16 procedures (git diff against 5dd7f0e: BMMSDAL AgendaDB, AttendanceDB, MeetingDB, MeetingMemberDB, UtilitiesDB; the nine pages), BMMS/XML/PageAccess.xml and Tests/packs/access-matrix/expected.csv (column admin);
  for SP3b1: git diff against 9c05a7a of BMMS/PageAccessModule.cs (OnPostMapRequestHandler, IsFilesRequest, FirstSegmentIsFiles, CheckFileRequest, Deny, CutPath, Log), BMMS/Web.config (the Session module lines, the location Files) and BMMS/Report/SendMail.aspx.cs (AllowedExtensions, IsAllowedType, btnAttachment_Click); Database/README.md (section Step SP3b1 and its Known items); the SP3b1 build reports (the probes without a sign-in and the signed-in proofs) and the tester runs Tests/_results/2026-12-09_231058 and 2026-12-09_233123 (PASSED), as given; for SP3a: git diff against 7a0999a of BMMS/PageAccessModule.cs (the class comment, IsFallbackPublic, the fail-closed branches, GetPolicy and LoadPolicy), BMMS/XML/PageAccess.xml (the header comment; no page line changed), the 27 page files (the RequireRole lines), Database/BMMS-Azure-AppUserRights-Report.sql, -Change.sql and -Rollback.sql (headers and guards), Tests/packs/access-matrix/README.md (check 2b, proofs 6 and 7); the first RequireRole call of every page with a role list read with a Grep of BMMS/*.cs; the SP3a build report (proofs 2, 3, A1, A2, A4), the tester run Tests/_results/2026-12-09_172852 (PASSED) and the owner's browser tests of 2026-12-09 as given; for SP2: git diff against a18336e of BMMS/Global.asax.cs (Application_Start, Application_Error, IsRefusedFormField, WriteRequestValidationAnswer), BMMS/JScript/AsyncPostBackError.js, BMMSBAL/Utilities.cs (RequestValidationMessage), BMMSBAL/Sql_Backup_Mgr.cs, BMMS/Master/BackupDatabase.aspx.cs, BMMS/Report/Notice.aspx.cs, BMMSBAL/PDF_Reports.cs, BMMSBAL/Common.cs, BMMSBAL/Mail_Mgr.cs, BMMS/Web.Release.config, BMMS/BMMS.csproj; Database/README.md (section Step SP2 and its Known items); the proofs P1 to P8 and the tester runs of 2026-12-09;
  for SP1: git diff against 86bdaf8 of BMMS/Default.aspx.cs, BMMS/PageAccessModule.cs, BMMS/ChangePasswordFirst.aspx(.cs), BMMS/Master/ChangePassword.aspx(.cs), BMMS/Master/ResetPassword.aspx.cs, BMMS/Master/User.aspx(.cs), BMMS/Global.asax.cs, BMMS/Web.config, BMMS/XML/AppSettings.xml, BMMSBAL/Common.cs (CheckNewPassword, OldPasswordAccepted), BMMSBAL/Utilities.cs (GetClientAddress), BMMS/Master/BackupDatabase.aspx.cs; Database/BMMS-Fix-SignIn-Step63.sql (header R1 to R5, spr_RecordSignInFailure, spr_sys_UnlockUser); Database/README.md (section Step SP1, owner decisions, Known items of SP1); for RD1: Database/BMMS-Fix-DefaultLogins-Step61.sql (the seed block: IsSystem, the hash form; no value copied), Database/README.md (section Step RD1 and the Known item on the default passwords), BMMS/Master/ResetDatabase.aspx (diff); for LR1: git diff of BMMS/PageAccessModule.cs, BMMSBAL/LogRetention.cs, Database/BMMS-Fix-LogRetention-Step60.sql (spr_SetLogRetentionDays: Reasons 8, 4 and 3, the audit row); for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2f: the module texts of spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_UpdateAttendance, spr_UpdateAgendaShortText, spr_AddEditMember, spr_DeleteMemberByMemberId, spr_DeleteCommitteeByCommitteeId, spr_AddEditCommitteeMember, spr_DeleteCommitteeMemberByCommitteeMemberId, spr_AddEditDesignation, spr_DeleteDesignationByDesignationId, spr_AddEditSubjectType, spr_DeleteSubjectTypeBySubjectTypeId, spr_AddEditDecisionType and spr_DeleteDecisionTypeByDecisionTypeId (read in full) and of spr_UpdateMinutes (parameter use), spr_MinutesFinalizeByMeetingId (the two inserts) and spr_GetDashboardSummary (the Reason lines) in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12 (step 59; outside the repository), Database/BMMS-Fix-InactiveUsers-Step55.sql (the finalisation inserts), Database/README.md (Known items: steps GM1a C7, IU1 G6, GM1a review and RA1a); for step UD1d: Database/BMMS-Fix-ManagerNewItem-Step59.sql (spr_GetManagerItemCreationMailId read in full), BMMS/Master/Agenda.aspx.cs (GenerateMail, diff), Database/README.md (section Step UD1d: the rules, not the findings); for step FU3: Database/BMMS-Fix-ConfirmedDecision-Step58.sql (spr_UpdateMinutes: the lock read, the Reason 35 check, the write paths, the CATCH block; spr_GetConfirmedFollowupMinutes: the acting-user check), BMMSDAL/MinutesDB.cs (UpdateMinutesAll), BMMS/Master/MinutesUpdate.aspx.cs (diff), BMMSBAL/MeetingMgr.cs (the message and its encoding), Database/README.md (section Step FU3: the rules, not the findings); for step WF2c2: BMMS/Default.aspx.cs, ChangePasswordFirst.aspx(.cs), Master/ChangePassword.aspx.cs and ResetPassword.aspx.cs, BMMSBAL/Common.cs (HashPassword, VerifyPassword, ProtectSecret, UnprotectSecret, IsLoggedIn), BMMS/Web.config, XML/AppSettings.xml and PageAccess.xml, PageAccessModule.cs, Global.asax.cs, Logout.aspx.cs, JScript/Validation.js (ChangePasswordValidation, ChkPasswordRules), BMMSBAL/HtmlCleaner.cs, SafeFileName.cs, OrganisationDetails.cs (PrepareLogo, UploadLogo), Sql_Backup_Mgr.cs, BMMSDAL/CommonDB.cs, Master/Agenda.aspx.cs, Member.aspx.cs, SystemSettings.aspx.cs and Report/SendMail.aspx.cs (the upload code), the aspx files (Grep for ValidateRequest), Database/BMMS-Fix-GovernanceLog-Step56.sql (the DENY lines 227, 1044 and 1045), Database/README.md (Known items for later steps, Step GM1a C5), and in the catalog export of 2026-11-28 (step 57; outside the repository) parameters.txt, columns.txt and the module texts of fn_UserChangeRefusal, spr_GetUserAccessState, spr_AgendaFinalizeByMeetingId, spr_UpdateMinutes, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId, spr_AddEditCommittee, spr_DeleteDepartmentByDeptId, spr_UpdateAgendaByAgendaId, spr_GetDashboardMeetings and spr_GetDashboardSummary; the roles and permissions of bmms_app and public's step 56 DENY rows on the Azure copy are the owner's check of 2026-11-28 (read-only queries, as given); chapters 03, 04, 05, 06 and 07 for the links; for step GM1a: Database/BMMS-Fix-GovernanceLog-Step56.sql (the table, the DENY, fn_GovernanceRefusal, the five read procedures and the Reason lines of spr_AddEditDepartment and the other replaced procedures read), BMMS/Report/GovernanceMatrix.aspx.cs and BMMSBAL/GovernanceMgr.cs (read in full), BMMS/Master/Department.aspx.cs (diff), Database/README.md (section Step GM1a: the rules and grants, not the findings); the refusal at nesting level 1 of the internal procedures is taken from Database/README.md and the header comments, the procedure text not read line by line; for step IU1: Database/BMMS-Fix-InactiveUsers-Step55.sql (fn_FunctionalUsers, spr_GetMeetingCommitteeMailId and spr_GetResetPasswordMail read in full), BMMS/Master/ResetPassword.aspx.cs (diff), Database/README.md (section Step IU1: the rules, not the findings); for step UD1c: Database/BMMS-Fix-ManagerScope-Step54.sql (the seven new objects and the Reason 30 and 31 checks read), BMMS/Master/Agenda.aspx.cs, BMMS/Master/User.aspx.cs and BMMS/Report/Reports.aspx.cs (diff), Database/README.md (section Step UD1c: the rules, not the findings); for step UD1b: Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_DepartmentManagers, fn_AgendaWaitingFor, spr_SetManagerAlertRows and the comment of spr_UpdateAgendaByAgendaId read), Database/README.md (section Step UD1b: the rules, not the findings); for step MR1: Database/README.md (section Step MR1: the rules, not the findings), BMMSBAL/MeetingMgr.cs and UserMgr.cs (diff); for step RA1d: BMMS/PageAccessModule.cs, BMMS/Default.aspx.cs, BMMS/Global.asax.cs (diff), BMMSBAL/UserMgr.cs and BMMSDAL/UserDB.cs (diff), Database/BMMS-Fix-SessionCheck-Step51.sql (read in full), Database/README.md (section Step RA1d: the rules, not the findings), Tests/packs/session-check/README.md, the Test and tester results as given;
  for step FU2b: Database/BMMS-Fix-FollowupReports-Step49.sql (the role and Reason lines of the three new procedures and spr_ReopenFollowup, read), BMMS/Report/Followup.aspx.cs and FollowupActionTaken.aspx.cs (diff: the refusals, HtmlEncode of the status texts), BMMSBAL/ActionItemMgr.cs, ReportsMgr.cs and BMMSDAL/ActionItemDB.cs (diff: GetFollowup(string) removed), Database/README.md (section Step FU2b, the rules, not the findings);
  for step FU2a: Database/BMMS-Fix-DashboardFollowupFinal-Step48.sql (the Reason lines of the three procedures), BMMS/DashBoard/DashBoard.aspx.cs (diff: SetActionItemPanelMode, ShowConfirmedAfterSave, InnerText), Database/README.md (section Step FU2a, the rules, not the findings); the system account refusal is taken from the step 43 rule as described in README, not re-read in the script;
  for step FU1: BMMS/Master/Followup.aspx and .aspx.cs (the "<" check, HtmlEncode in grvFollowup_RowDataBound, the reason checks, the Reason texts), BMMSBAL/ActionItemMgr.cs and BMMSDAL/ActionItemDB.cs (diff), Database/README.md (section Step FU1, the rules; the procedure texts of step 47 as described there, the script not read line by line);
  for step UN6d: Database/BMMS-Fix-FollowupSave-Step46.sql (both procedures, read in full), BMMS/Master/Followup.aspx.cs and BMMS/DashBoard/DashBoard.aspx.cs (diff), BMMSBAL/ActionItemMgr.cs and BMMSDAL/ActionItemDB.cs (diff), Database/README.md (section Step UN6d, the rule, not the findings); for step UN6c2b: Database/BMMS-Fix-DashboardSummary-Step45.sql (fn_DashboardCommitteeFilter, spr_GetDashboardSummary, the Reason checks of the three replaced procedures), BMMS/UserControl/MeetingSummary.ascx.cs and BMMS/DashBoard/DashBoard.aspx.cs (diff), Database/README.md (section Step UN6c2b and its Known items); and before: for step UN6c2a: Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (fn_AgendaWaitingFor, spr_GetAgendaApprovalState, spr_GetDashboardApprovals, spr_UpdateAgendaByAgendaId, spr_GetDashboardMeetings, read in full), BMMS/DashBoard/DashBoard.aspx.cs (what is sent, what is read back), BMMSDAL/AgendaDB.cs (diff), Database/README.md (section Step UN6c2a, the rule and the hardening, not the findings); for step UN6c1: Database/BMMS-Fix-DashboardAlerts-Step43.sql (the procedures and functions), BMMS/DashBoard/DashBoard.aspx.cs (what is sent and read back),
  Database/README.md (section Step UN6c1, rules); for step UN6b: Database/BMMS-Fix-DashboardMeetings-Step42.sql (spr_GetDashboardMeetings,
  spr_GetDashboardDepartments, fn_UserDepartmentScope), BMMS/UserControl/MeetingSummary.ascx and .ascx.cs (what is
  sent, what is read back, the encoding), BMMSDAL/MeetingDB.cs and DepartmentDB.cs (diff), Database/README.md
  (section Step UN6b, scope and filters); for step RA1c2: git diff against 1db6ac6 (BMMS/Report/FollowupActionTaken.aspx(.cs),
  BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx); for step RA1b (step 41): BMMS/PageAccessModule.cs (HasRole, RefuseRequest,
  ReadDatabaseRole), BMMS/Report/Reports.aspx.cs, Followup.aspx.cs, ViewReport.aspx.cs,
  BMMS/XML/PageAccess.xml, Database/BMMS-Fix-ReportAccess-Step41.sql (header, guards); before: none yet
  (leads from the old Architecture notes added in WF2b1); the THROW
  pointer is from 04-Database.md and the BMMS_Test catalog export of 2026-11-09; for the RA1a
  paragraphs BMMS/PageAccessModule.cs, BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx,
  the Page_Load of the nine pages, Database/BMMS-Fix-RoleAccess-Step40.sql (fn_UserChangeRefusal),
  BMMSBAL/UserMgr.cs and MemberTypeMgr.cs
- To confirm:

## Sign-in and passwords

### What step SP1 changed

Step SP1 (database step 63) closed nine sign-in gaps before release 1.1.0. Each is described below.

1. Forced password change on the server: the default password, a reset by an Admin and a new user mark the user; a marked session reaches only ChangePasswordFirst ("The default password and the first sign-in").
2. One password rule, checked on the server ("The password rule").
3. Failed sign-ins are counted: 5 in a row pause sign-in for 15 minutes ("Failed sign-ins and the pause").
4. One failure text that never says whether the User ID exists or is paused ("The sign-in flow").
5. After a password change the user's other sessions end; after the first change the user signs in again ("Session").
6. A new session id at every sign-in, through a one-time sign-in key ("Session").
7. Every cookie HttpOnly, and Secure on https ("Session").
8. The login audit and the backup audit record the client's address, not the server's ("Audit trail").
9. Reset Database ends every other session (a new SignInStamp for its seed users), and user ids are read as whole numbers, no longer as 16-bit values (Common.SessionUserId, Common.TryParseId).

### The sign-in flow (BMMS/Default.aspx.cs, btnLogin_Click)

1. The User ID and the password are trimmed. The lookup (`UserMgr.GetUserByLoginName`, spr_GetUserByLoginName) reads the user's row with the stored password text and IsLocked (1 while a pause lasts, judged by the database's clock); it does not compare the password.
2. The password is always checked against a hash: for a name that is no user, against a fixed dummy hash, so the time taken does not tell whether the name exists.
3. No such user, a wrong password, or a paused account: one text, "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes.", both boxes emptied, and one failure recorded (spr_RecordSignInFailure with the user id, or 0 for no user, and the client's address). The pause is tested before the account status, so a paused account never shows "inactive".
4. Password accepted but `AccountStatus` is not 1: "Your account is inactive. Contact your Admin." This is tested after the password, so the message does not tell a stranger that a User ID exists.
5. Active account: the page reads the access state (spr_GetUserAccessState; a missing or inactive user gets the inactive message) and records the sign-in (spr_RecordLoginByUserId, which reads the user again under a lock: a pause started meanwhile by another sign-in refuses with the failure text and records the try; a success sets the count to 0). A database error shows "Database not connected" and writes the error log.
6. A sign-in with the default password marks the user (spr_SetMustChangePassword), if not marked yet.
7. The page hands over to a new session (the one-time sign-in key, "Session") and the browser goes on to ChangePasswordFirst.aspx for a marked user, otherwise to the Dashboard.

A stored value that is not in the form `iterations.salt.hash` (the old single-blob form) is refused by `VerifyPassword`, so that user gets the failure text.

### Password storage (BMMSBAL/Common.cs, HashPassword and VerifyPassword)

- PBKDF2 through `Rfc2898DeriveBytes` (the constructor with password, salt and iteration count; the code names no hash algorithm), 100,000 iterations (constant `HashIterations`), a 16-byte random salt per password from `RNGCryptoServiceProvider`, a 32-byte derived key.
- The stored form is `100000.<base64 salt>.<base64 hash>` in Users.Password. `VerifyPassword` reads the iteration count, the salt and the hash from the stored text, so the count can be raised for new passwords without breaking old ones.
- The comparison XORs the two byte arrays and tests the result at the end (a fixed-time comparison, written inline in `VerifyPassword`; the separate `FixedTimeEquals` helper is not called).
- No hash value is written in any document. The four user-list procedures still return the Password column to the server (the hashes do not reach a page; Database/README.md, Known items).

### The default password and the first sign-in

One default password is fixed in the source (`Common.DefaultPassword`; its value is not written in any document). Reset Password (Admin) sets it, and Reset Database seeds the default users with its hash: since step 61 (RD1) six users, the protected system account and one login for each of the other five roles (IsSystem = 0).

Since step SP1 the change is forced on the server (Users.MustChangePassword):

- Marked: every user who signs in with the default password (Default.aspx); a user whose password an Admin resets (spr_ResetPasswordByUserId); a new user saved on User Master (spr_AddEditUser); the six seed users of Reset Database.
- A marked user's session holds the user id, the names and the sign-in stamp, but no role and no department set. PageAccessModule sends every request of that session (a page, a postback, an UpdatePanel postback, a report or an export) to ChangePasswordFirst.aspx, and ends it when the user is missing, inactive, no longer marked or has another stamp.
- ChangePasswordFirst.aspx shows "Choose a new password before you continue. After the change, sign in again with the new password." After a saved change (spr_ResetPasswordByUserId clears the mark and writes a new stamp) the session ends (Session.Abandon, the session cookie expired) and the sign-in page says "Your password was changed. Sign in with your new password."
- Master/ChangePassword.aspx (a signed-in user's own change) keeps its session, which takes the new stamp, and shows "Your password was changed. Use it the next time you sign in. Any other open session of yours has ended." If the new stamp cannot be read, the session ends as after the first change.
- The old password on both pages is a sign-in try (Common.OldPasswordAccepted): a wrong one is counted toward the same pause as the sign-in, and while the pause lasts the old password is refused even when it is right. The page shows only "Please enter the correct old password." in both cases.
- A refusal by the database on save shows "Your password was not changed. Please try again."

### The password rule

One rule on the server, `Common.CheckNewPassword` (BMMSBAL/Common.cs), for ChangePasswordFirst, Change Password and the password of a new user on User Master. The browser script (BMMS/JScript/Validation.js) checks the same rule except the last two points; the server checks again after the postback. The pages list the rule as:

- At least 8 characters (at most 64).
- At least one capital letter, one small letter, one number and one of these signs: ~ ` ! @ # $ % ^ & * ( ) _ + { } [ ] : ' > < ? / |
- No spaces, full stops, commas or semicolons.
- Not the default password, and not your current password.

The new password and its confirmation must be the same. The limits come from AppSettings.xml: PasswordMinLength 8 (a lower value is read as 8) and PasswordMaxLength 64 (chapter 06). The messages of the rule are:

- "Enter a new password."
- "The new password must have at least [n] characters."
- "The new password can have at most [n] characters."
- "The new password cannot contain spaces, full stops, commas or semicolons."
- "The new password must contain a capital letter, a small letter, a number and one of these signs: ~ ` ! @ # $ % ^ & * ( ) _ + { } [ ] : ' > < ? / |"
- "The new password and the confirmation are not the same. Type them again."
- "The new password cannot be the default password. Choose another one."
- "The new password must be different from your current password."

Reset Password does not use the rule; it sets the default password and marks the user.

### Failed sign-ins and the pause

- Users.FailedSignInCount counts wrong passwords in a row (spr_RecordSignInFailure). At the fifth, Users.LockedUntil is set to now plus 15 minutes, the count goes back to 0 and one Audit_Trail_Master row is written (table Users, field SignInLock). A try while the pause lasts is refused and not counted.
- The pause applies to every account, the protected system account included. Repeated wrong tries can therefore keep the protected admin paused (15 minutes after each fifth try); the owner accepted this (SP1, addition E).
- Every failed try is one row of Sign_In_Failure: the time, the client's address and the kind (F wrong password, L a try while paused, U a name that is no user). The login name is copied from Users only for a name that exists; the typed password and an unknown typed name are never stored. Rows older than LogRetentionDays (step 60; 90 when the setting is missing or not valid) are deleted each time a row is written. No page shows the table.
- A successful sign-in sets the count to 0. A pause ends after 15 minutes, or earlier by Reset Password (an Admin; one audit row "Unlocked by password reset" when a pause was running), or from SSMS by a db_owner with spr_sys_UnlockUser (one audit row by the system account; chapter 09, "First install"). No Admin may reset the password of the protected system account, so for it only the time or spr_sys_UnlockUser ends a pause.

### Inactive and changed accounts

Users.AccountStatus is 1 (active) or 0 (inactive). Sign-in refuses an inactive account after the password check (step 4 of the sign-in flow). After sign-in PageAccessModule reads the status, the role, the department set, the mark and the sign-in stamp again on every checked request and ends the session when the user is missing, inactive or changed (section "Session" and "Page access"). The sign-in page then says why with a fixed text: "Your account is inactive. Contact your Admin.", "Your access has changed. Please sign in again." or "Your password was changed or reset. Please sign in again."

### The User ID rule

Since step SP1 spr_AddEditUser refuses on Save a User ID that is empty, longer than 12 characters, or holds a space, a full stop, a semicolon or a control character (Reason 36: "Not saved: the User ID must have 1 to 12 characters, with no spaces, full stops or semicolons. Nothing was changed."), and a User ID that another user has, whatever the capitals or the status (Reason 37: "Not saved: another user already has this User ID. Choose another one. Nothing was changed."). The unique index UX_Users_LoginName backs the rule. On Update the stored User ID is kept.

### The sign-in box limits

The User ID box takes LoginIdMaxLength (12) characters and the password boxes PasswordMaxLength (64). These are browser limits; the server checks the password rule above and the User ID rule on save. The sign-in itself compares only the stored hash.

### The old Triple DES routine and the DPAPI value

`Common.DecryptVal` (BMMSBAL/Common.cs; its encrypt counterpart was removed in step SP2, nothing called it) is the older routine, kept for values saved before DPAPI. It derives its key from fixed text in the source code and uses a fixed IV, so a value stored in that form is not protected against anyone who has the source. The routine is reached only through `Common.UnprotectSecret`, for a stored value that does not start with `dpapi:` (marked transitional in the code). `Common.ProtectSecret` writes the DPAPI form (machine scope, prefix `dpapi:`); no key is held in code or configuration for a value with that prefix (chapter 07, "Where the settings live and who edits them", says the same for the SMTP password).

Installer action after an upgrade (owner decision D4):

1. Sign in as the Admin and save the SMTP password once on SMTP Configuration (it is saved in the DPAPI form).
2. Check that the stored value now starts with `dpapi:`. The value is in table SMTP_Master, column Password. Check only that the start of the text is `dpapi:` (for example compare `LEFT(Password, 6)`); do not select or print the whole value.

Users.Password does not use this routine: it holds the PBKDF2 form.

## Session

- Mode and timeout (BMMS/Web.config): `<sessionState timeout="10" mode="InProc"/>`: the session lives in the memory of the web application (it is lost when the application restarts or is recycled, and it is not shared between servers) and ends after 10 minutes without a request (the timeout is in minutes). Deleting a folder inside the application folder restarts the application (Database/README.md, Known items).
- Authentication: Web.config has `<authentication mode="Windows"/>`. The application sets no forms-authentication cookie: "signed in" means that `Session["UserId"]` holds a whole number above 0 (`Common.IsLoggedIn`), set by Default.aspx after a successful sign-in.
- The session check (step 51, RA1d): PageAccessModule reads spr_GetUserAccessState on every checked request and ends the session when the user is missing, inactive, or has another role or department set than at sign-in. The details are in "Page access", "Session check since step RA1d".
- Session_End (Global.asax.cs): when a session times out or is abandoned it calls the audit procedure that closes the user's open login rows, inside a try/catch that writes the error log; Logout.aspx does the same, then `Session.Clear()`, `Session.Abandon()` and a redirect to the sign-in page.
- The sign-in stamp (step SP1): the session keeps Users.SignInStamp from the sign-in. Every password change or reset writes a new value, and Reset Database gives its seed users new values; a session holding another value ends at its next request with "Your password was changed or reset. Please sign in again." Change Password keeps the session it is made in (it takes the new value), so only the user's other sessions end.
- A new session id at every sign-in (step SP1, the one-time sign-in key): a correct sign-in keeps the session values in a one-time entry of the server cache (key of 32 random bytes, 60 seconds, removed on use; never the password), sets the cookie BMMS_SignIn (HttpOnly, SameSite=Lax, Secure on https, Path /), ends the sign-in page's session, expires its cookie and sends the browser back to Default.aspx. That request comes without a session id, so ASP.NET gives the new session a new one; the entry fills it. A browser that still sends a session cookie is sent round once more with a new key, then refused. An expired or used key shows "The sign-in was not completed. Please sign in again." The entry lives in this server's memory, as the InProc sessions do (a web farm would need a shared store for both).
- Cookies (step SP1): the session cookie has the default name `ASP.NET_SessionId`. Web.config sets `httpCookies httpOnlyCookies="true"`, and Global.asax.cs (Application_EndRequest) makes every cookie of an answer HttpOnly and, when the request came over https, Secure (requireSSL stays false, so http on a local copy keeps working). The cookie that PageAccessModule expires when it ends a session follows the same rule. No script of the site reads document.cookie.
- What an installer can do: serve the site over HTTPS only (a redirect from http to https at the web server or hosting level). Behind a TLS proxy that forwards plain http the site does not see https and sets no Secure flag; such an install sets `requireSSL="true"` in the httpCookies line of Web.config.

## Page access

Four layers decide who may do what. In the order a request meets them:

1. Layer 1, by address: PageAccessModule (BMMS/PageAccessModule.cs, registered in Web.config in both `httpModules` and `system.webServer/modules`) runs after the session is available. It looks at a request only when its application-relative path ends in `.aspx`; any other request (a static file, WebResource.axd, ScriptResource.axd) is not seen by it, except, since step SP3b1, a request for a file under Files ("Uploads", "Files served by the web server"). Pages listed under `<public>` in BMMS/XML/PageAccess.xml (Default.aspx, Logout.aspx, Error/ErrorPage.aspx) pass. For every other page it requires a signed-in session, then layer 1b, then the role in the policy.
2. Layer 1b, the session check of step 51 (below): the session must still match the database.
3. Layer 2, by the page: `PageAccessModule.RequireRole(...)` and `HasRole(...)` read the role from the database for the page or the action (below). Since step SP3a every page with a role list in PageAccess.xml has this check, so no page relies on PageAccess.xml alone.
4. Layer 3, the database: procedures that check the acting user and the role and answer with a Reason (next section).

The mode is the `mode` attribute of the root element of PageAccess.xml, and since step SP3a it must be `Enforce` (the value in the repository file): a refused request gets the "Access denied" page, HTTP 403, and a DENIED line in the page access log (`App_Data\PageAccessLog-yyyy-MM.txt`, one file per month since step LR1). A page that is not listed is treated as not allowed. Until step SP3a a second mode, `LogOnly`, blocked nothing for role reasons and only wrote WOULD-DENY lines; that mode is gone, and any other value, or none, counts as a policy that could not be read. `RequireRole` does not depend on the policy file.

Fail closed when the policy cannot be read (since step SP3a). When PageAccess.xml is missing, cannot be read (for example locked), is not valid XML or its mode is not `Enforce`:

- Only the sign-in page, Logout and the error page open. They are a fixed list in PageAccessModule (the same three as `<public>`), so a visitor still reaches the sign-in page and the sign-in page does not send the browser to itself.
- Every other page answers "Access denied" (HTTP 403) with a DENIED line whose reason is "policy not loaded (PageAccess.xml missing, unreadable or not mode Enforce)". A user who signs in afresh is taken to the Dashboard and lands on "Access denied"; the link "Back to home" on that page leads to the Dashboard, so a click on it stays on "Access denied" (a loop of clicks only, not an automatic redirect loop). The page text "Your role does not have access to this page." does not say that the file is the cause; the log lines do.
- A session waiting for a new password (ChangePasswordFirst, step SP1) also gets "Access denied", ChangePasswordFirst.aspx included: the user cannot choose the new password until the file is put right.
- One POLICY-NOT-LOADED line (the error and "every page but the sign-in page, Logout and the error page is refused") is written per attempt to read the file, not per request: normally at most one line per 30 seconds, and one more each time the file changes while it is still broken. A failed read is kept for at most 30 seconds, and dropped at once when the file is put back or changed; then the file is read again. A good file is kept until it changes.
- Before step SP3a the module failed open in this state: every signed-in request passed the role check (only the sign-in and session checks applied), one POLICY-NOT-LOADED line was written per request, and the empty public list sent a visitor on the sign-in page round in a redirect loop.

What to do: put a valid PageAccess.xml with `mode="Enforce"` back in `<site>\XML\` (chapter 03, "Web application install"; chapter 09, "Common support cases").

The six roles (Roles.RoleCode) are admin, controller, manager, user, mgmt (Management) and executive (Executive; until step 62 (RN1) the code md_sect, MD Secretariat, with the same rights; no page, menu or procedure accepts md_sect any more, and a session that still holds it is ended by the session check of step 51). PageAccess.xml lists, per page, the roles allowed (`*` is any signed-in user); the menu (MenuUserControl.ascx) shows each role the links it may open. The menu is built from `Session["RoleCode"]` and is not a security check. The Governance Matrix (Report/GovernanceMatrix.aspx) shows the rules that apply, read from PageAccess.xml itself (`RolesForPage`).

How a page is protected, by step:


- Layer 1, by address: BMMS.Security.PageAccessModule checks every .aspx request against
  BMMS/XML/PageAccess.xml (login required, the session still matching the database (see "Session check since step
  RA1d" below), `Session["RoleCode"]` in the page's roles). A refused request gets the "Access denied" page
  (HTTP 403) and a DENIED line in `App_Data\PageAccessLog-yyyy-MM.txt`; when the policy cannot be read, every page
  but the three public ones is refused (fail closed, above).
- Layer 2, by the page: since step RA1a the nine pages that only an Admin may use call
  `PageAccessModule.RequireRole("admin")` first in `Page_Load` (and in the Reset Password and Backup
  Database button handlers). It reads the user's role and account status from the database by the session's
  `UserId`, so it holds when PageAccess.xml allows more than the page (until step SP3a also in the former `LogOnly`
  mode), for a session opened before a deployment and for a role changed during the session. A refusal writes DENIED-PAGE to the same log, answers the "Access
  denied" page and ends the request; a database error refuses (fail closed). The nine pages: Master/User,
  Department, Designation, MemberType, SubjectType, DecisionType, ResetPassword, BackupDatabase and
  Report/AuditTrail.
- Layer 3, the database: the user and member type procedures refuse a Controller (below).
- The menu (MenuUserControl.ascx) hides the links by `Session["RoleCode"]`; it is not a security check.
- Who may use what since RA1a: Admin only: User Master, Department, Designation, Member Type, Subject Type,
  Decision Type, Reset Password, Backup Database, Audit Trail, SMTP Configuration, System Settings and Reset
  Database. The Controller keeps Member Master, Committee Master, Committee Member Tag / UnTag, Meeting
  Master, Meeting - Member Tag / UnTag and Attendance, and changes only its own password. Since step RA2
  (owner, 2026-12-10) these six functional masters are the Controller's only: the Admin and the protected
  system account get "Access denied" on them, and the Admin's Master menu shows the six setup masters
  (Department Master, Designation Master, Member Type, Subject Type, Decision Type, User Master). No
  read-only mode for the Admin (decision D1); the system account follows the Admin (decision D2).
- Owner principle (decided 2026-11-10): the Admin is superior for the technical items and the Controller is
  superior for the functional items and gets all functional rights. The first list above is the technical
  group; the Controller's functional rights are the agenda, meeting, minutes, follow-up and report pages.
- Report pages since step RA1b (step 41), checked in the page, with the role read from the database:
  - `PageAccessModule.HasRole(roles)` is new: true for an active user with one of the roles, read from the
    database as `RequireRole` reads it; it refuses nothing, a page uses it to choose a path; a database error
    gives false and an entry in the error log. `PageAccessModule.RefuseRequest(reason)` is new: it refuses the
    current request as `RequireRole` does (DENIED-PAGE in the log with the reason, the "Access denied" page,
    `Response.End`), for a request the page itself rejects.
  - `PageAccess.xml` adds mgmt to Report/Reports.aspx, Report/Followup.aspx and Report/ViewReport.aspx. Reports.aspx:
    any `rc` other than minutes, minutes_extract, agenda_summary and agenda_details is refused ("unknown report
    code"); minutes needs controller, manager or mgmt; the other three need controller or manager, so
    Management with another code is refused on the server. Followup.aspx: any `fc` other than followup and
    summary is refused; the roles are controller and mgmt; a session whose role is mgmt but whose database role
    could not be read is refused (never given the Controller's path).
  - The every-status Minutes report is chosen by `rc == "minutes"` and `HasRole("controller", "mgmt")`, for every
    request, not from the address or ViewState. A database error that hides the role gives the finalised-only
    report (less data, never more). The three step 41 procedures check the acting user again in the database
    (Reason 8 missing or inactive; Reason 4 another role) and return no rows when refused.
  - ViewReport.aspx: for a user whose database role is mgmt, or whose session role is mgmt (fail closed), Page_Load
    refuses a missing, empty or unknown `Session["ViewReportKind"]` and `?pdf=1`; only minutes, followup and
    summary pass. Reports.aspx and Followup.aspx clear the kind on Generate and set it after the report is
    stored. This covers the report, `?pdf=1` and the Export to Word and Export to Pdf postbacks; Print is the
    browser printing the page. The other roles are not affected. Agenda Approval, Notice and Sitting Fees neither set
    nor clear the kind; the review item about a kind left behind after a role change to Management was closed in step
    SP3a as not reproducible: since step RA1d a role change ends the session, so the new session starts with no kind.
  - Unchanged: Management gets no Minutes Extract and no agenda report.
- Followup by Department since step RA1c2 (Report/FollowupActionTaken.aspx): `PageAccess.xml` gives it
  `roles="controller"` (the Manager had it before), and the page calls `PageAccessModule.RequireRole("controller")`
  first in `Page_Load` and again first in the Generate Report handler, with the role read from the database as in
  RA1a. A Manager, or any other role, gets the "Access denied" page. The Generate Report handler runs the same
  input checks as the View button (committee, meeting and ranges) before it builds the report, clears
  `Session["ViewReportKind"]` before it stores the report (so a kind left by an earlier Minutes or Followup report
  does not stay behind), and the grid labels of meeting number, time, agenda number, subject number and department
  name are HTML-encoded. This is the tenth page that checks the role in the database (the nine of RA1a),
  beside the report pages of RA1b.
- Page checks on every page with a role list since step SP3a: every page that PageAccess.xml does not open to every
  signed-in user (`*`) calls `PageAccessModule.RequireRole` with its roles written in its code, as the first line of
  `Page_Load` (Reset Database: `Page_Init`), outside any try. The roles are those of PageAccess.xml; a change in one
  must be made in the other (the access-matrix test pack compares the two, check 2b in chapter 10). A refusal is the
  same as in RA1a: a DENIED-PAGE line, the "Access denied" page, the request ended before any event handler runs.
  Normally layer 1 refuses first; layer 2 decides when PageAccess.xml allows more than the page (a wrong or widened
  file, proven in SP3a by widening the site copy's file for every page). No database call is added: RequireRole uses
  the read of the session check.

  | Roles written in the page | Pages | Checked again first in |
  |---|---|---|
  | admin | Master/User, Department, Designation, MemberType, SubjectType, DecisionType, ResetPassword, BackupDatabase, Report/AuditTrail (since RA1a); Master/SystemSettings, SMTPServerConfig, ResetDatabase (since SP3a) | Reset Password and Backup Database (RA1a); the six save, upload and remove buttons of System Settings, Update of SMTP Configuration, Reset Database (SP3a) |
  | admin, controller | Report/GovernanceMatrix (GM1a) | - |
  | controller, manager, user | Master/Agenda (SP3a) | - |
  | controller, executive | Master/Followup (SP3a) | - |
  | controller (since RA2; admin, controller from SP3a to RA2) | Master/Member, Committee, CommitteeMember, Meeting, MeetingMember, Attendance | Save and the grid's row commands (Delete among them) of Member, Committee and Committee Member (SP3a); Save and the row commands of Meeting and Meeting Member, Update of Attendance (RA2) |
  | controller | Report/FollowupActionTaken (RA1c2); Master/AgendaFinalization, MinutesUpdate, MinutesFinalization, MinutesConfirmation, Report/AgendaApproval, AttendanceDetails, CommitteeMaster, CommitteeMember, MeetingCalendar, MeetingMaster, Notice, SendMail, SittingFees, SittingFeesApplicable (SP3a) | Generate Report of Followup by Department (RA1c2) |
  | controller, mgmt | Report/Followup (RA1b; narrowed by `fc`) | - |
  | controller, manager, mgmt | Report/Reports (RA1b; narrowed by `rc`), Report/ViewReport (SP3a; Management is narrowed further by the kind of report, RA1b) | - |

  The pages open to every signed-in user (DashBoard, ChangePasswordFirst, Master/ChangePassword) and the three public
  pages call no RequireRole. Reset Database checked the session role before step SP3a and answered a plain text
  "Access denied." with no log line; it now uses RequireRole("admin") like the other Admin pages. The second check
  in a button handler cannot be reached from a browser on its own (Page_Load refuses first); it is there for
  defence in depth and is checked by reading the code and by check 2b.
- Decision rules in the database since step 52 (MR1): a Manager's approve or reject of an item after the meeting date is refused
  by spr_UpdateAgendaByAgendaId (Reason 28; nothing saved, no mail, no alert), so the rule no longer depends on the Dashboard page
  alone; the Controller's reject is not refused. A Manager who has items routed to him cannot be released (role changed away from
  Manager, a department removed, Deactivate) while they wait (Reason 24); the personal part reads the one rule of who may decide an
  item (fn_AgendaWaitingFor). The date is the database server's date.
- Decision rules in the database since step 53 (UD1b): who may approve or reject an item at AC is every active Manager of the item's
  department (fn_DepartmentManagers: role Manager read from Users, active, not the protected system account, an open department
  mapping), never the item's creator; the creator's Reporting Person and the alert rows no longer decide. The rule is one function
  (fn_AgendaWaitingFor) read by the approval procedure, by the panel and the buttons, and by rule 12. The item is locked first,
  so the first decision wins and a second Manager gets Reason 14. The route of a new item is decided in the database
  (fn_AgendaRoute); the page's route check is only a first look, and the procedure refuses again (Reason 29, 11, 15). The
  procedure that writes and releases the Managers' alert rows (spr_SetManagerAlertRows) is internal: it refuses a direct call
  (@@NESTLEVEL 1) and an acting user who is unknown or inactive; the protected system account is allowed because, as an Admin, it
  may change users in User Master. The Admin role gets no alert rows and no functional mail. A user who handled an alert row
  (Alert_User_Map.HandledBy, a key to Users) cannot be deleted. Nothing is granted to any role by the step.
- Decision rules in the database since step 54 (UD1c): a Manager's departments are one rule, fn_ManagerDepartments (the
  departments of which he is an active Manager by fn_DepartmentManagers), read in the database at the moment of each use and never
  taken from a posted value or from the session. A Manager's new item is refused (Reason 30) outside his active departments, and an
  Update outside his departments of an item he did not enter; the Agenda Entry page checks first and the procedure again. The
  Agenda Summary, Agenda Details, Minutes and Minutes Extract procedures (spr_GetAgendaReport, spr_GetMinutesReportByUser,
  spr_GetReportSubjectNos) and the Manager's department list (spr_GetManagerDepartments) take the acting user: an unknown, inactive
  or system account gets Reason 8, another role or a Manager's department that is not his Reason 4, and no rows. The reports no
  longer build SQL text in the code. Since step 73 (SX9) spr_GetMinutesReportAllStatus refuses the system account as well,
  and the three report procedures list only items approved by the Controller (see "Step 73 (SX9)"). The Reporting Person must be an active Controller or an active Manager of the user's
  department, never the user himself (fn_ReportingPersonAllowed); spr_AddEditUser refuses otherwise (Reason 31) on Create and on
  every Update; spr_GetReportingPersonList answers the Admin only. Nothing is granted to any role by the step.
- Decision rules in the database since step 55 (IU1): the users who get a functional alert row, mail or action item row are one
  rule, fn_FunctionalUsers (active, not the protected system account, not the Admin role), read in the database. The Bcc of the
  Meeting and Committee mails comes from spr_GetMeetingCommitteeMailId, which takes the acting user only and refuses an acting user
  who is missing or inactive (Reason 8) or who has a role other than Admin or Controller (Reason 4). The Reset Password mail no
  longer trusts the page: the address and the active status of the chosen user are read by spr_GetResetPasswordMail, under the
  acting-user check of the reset itself (fn_UserChangeRefusal, action 'ResetPassword'), and the page's hidden field for the address is
  removed. Nothing is granted to any role by the step.
- Session check since step RA1d (step 51), which closes the earlier gap that only the pages above read the role
  from the database and every other page followed `Session["RoleCode"]` until sign-out:
  - What is checked: every .aspx request that PageAccess.xml does not open to visitors, with its postbacks and
    UpdatePanel postbacks, the report pop-up Report/ViewReport.aspx, the PDF and Word exports and
    ChangePasswordFirst.aspx. Not checked: Default.aspx, Logout.aspx, Error/ErrorPage.aspx (public in
    PageAccess.xml), WebResource.axd, ScriptResource.axd and static files outside Files. The module sees paths ending
    in .aspx and, since step SP3b1, every request for a file under Files (sign-in only, no role check: "Uploads"); the
    project has no .ashx, .asmx or .svc, and a handler type added later must be added to the check in the same step.
  - What is compared: at sign-in the session keeps the role (`Session["RoleCode"]`) and a department stamp
    (`Session["DepartmentSet"]`: Users.DepartmentId, "|", the user's open department rows of step 39 with the home
    department marked, for example "4|4h,5"), both from spr_GetUserAccessState. On every request the module reads
    the same procedure once (the result is kept for the request, and RequireRole and HasRole reuse it, so there is
    one database call per checked request) and compares: user missing, user inactive, role different (trimmed, case
    ignored), department set different or missing from the session. The protected system account follows the same
    rule.
  - On a difference: one SESSION-ENDED line in the page access log (`App_Data\PageAccessLog-yyyy-MM.txt`) (user, role, page, "UserId [n]; [reason]",
    the reason being "missing", "inactive", "role X to Y" or "departments changed"); `Session.Abandon` without
    `Clear`, so Session_End still finds the UserId and closes the open login rows as at sign-out; the session cookie
    (the cookieName of the sessionState section, ASP.NET_SessionId by default) is expired; the redirect to the
    sign-in page with `?status=inactive` (missing or inactive) or `?status=changed` (role or departments). Default.aspx
    compares the value with these two fixed codes and shows a fixed text ("Your account is inactive. Contact the
    administrator." or "Your access has changed. Please sign in again."); any other value shows nothing and is never
    written to the page. An UpdatePanel postback gets the redirect in the ASP.NET AJAX form and the pop-up and the
    exports get it before any byte of the page or file. Unsaved work is lost.
  - On a database error during the check: the session is kept, the page does not run, the safe error page is shown
    (HTTP 500; the error bar for an UpdatePanel postback), the error is written to the error log and one
    SESSION-CHECK-ERROR line to the page access log; the next request checks again (fail closed for that request
    only). Sign-in keeps "Database not connected". Before step RA1d a database error let the request through.
  - Logged values: every value written to the page access log is cleaned of control characters (tab, line breaks), so a
    line always has six columns.
  - Session_End (Global.asax.cs) calls the audit procedure inside a try/catch that writes the error log, and reads
    the UserId with int.TryParse (a UserId that does not parse or is not above 0 skips the call).
  - Unchanged: who may open which page. The menu still hides links by `Session["RoleCode"]` and is not a check; after
    a change the session ends before the menu is built.
  - Deployment: step 51 must be installed before this build, or every signed-in request fails closed. Roll back the
    build first, then the Rollback script of step 51.

## Role and acting-user checks in procedures

The stored procedures decide which changes a role may make, so that a request that gets past the page checks still meets a rule in the database. dbo.fn_UserChangeRefusal (step 13 onwards; text in the catalog export of 2026-11-28) says who may change which user. It returns a Reason number, 0 for allowed, and is called by spr_AddEditUser (Create, Edit, RoleChange), spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_ResetPasswordByUserId and spr_CheckUserChange. In the order the function tests:

- Acting user 0, missing or inactive: Reason 8.
- The protected system account (Users.IsSystem = 1): nobody may Edit, Delete, Deactivate or change the role of it, even the account itself; only the account itself may reset its password (Reason 7 otherwise). It takes no part in the workflow (it is left out of fn_FunctionalUsers and of the approver functions).
- Own account: no Delete, Deactivate or RoleChange of yourself (Reason 1).
- Role: an Admin may do anything the other rules allow; every other role, the Controller included, may only Edit and ResetPassword its own account (Reason 4).
- The last active ordinary Admin (the system account does not count) and the last active Controller cannot be deleted, deactivated or given another role (Reasons 2 and 3). The procedures take a lock on the Users table (`UPDLOCK, HOLDLOCK`) before they call the function, in the same transaction, so two changes at the same moment cannot both pass.

Every protected procedure returns one row Result, Reason, ReasonDetail (Result 1 done, 0 refused; chapter 04, "Result, Reason and ReasonDetail"); the data layer reads it into a result object (UserMgr.cs: `UserChangeResult`, MeetingMgr.cs: `MeetingChangeResult`) and the page turns the Reason into a sentence. A refusal is never raised as an error, and a database error is never turned into Result 0. The procedures roll back in a CATCH block and raise the error again (`THROW;` or RAISERROR); `BMMSDAL/CommonDB.cs` catches the exception and throws it again (`throw ex`), so it reaches the page's error handling (the error log and the fixed error page, chapter 05, "Error handling"). A result table without a Reason column raises an InvalidOperationException in the data layer.

The acting user is the signed-in user, taken from the server-side session only (`Session["UserId"]`, 0 when missing; for example `ActingUserId()` in Master/User.aspx.cs) and passed as @ActingUserId. 54 stored procedures in the catalog export of 2026-11-28 take @ActingUserId (parameters.txt: 57 modules, with the functions fn_AgendaChangeRefusal, fn_GovernanceRefusal and fn_UserChangeRefusal); a missing, 0 or inactive acting user is refused (Reason 8), and for the Dashboard and report procedures the protected system account gets Reason 12. Other procedures take the user as @UserId, @UpdatedBy or @CreatedBy (see the next list).

SQL Server version (owner decision D3, statement of 2026-11-28): "No minimum SQL Server version is set. BMMS is tested on SQL Server 2025 (17.x) Express and Developer and on Azure SQL Database; older versions are not tested." The catalog export of 2026-11-28 holds 24 THROW statements in 23 modules (chapter 04, "A refusal is not a database error"), although the house rule for Database/ scripts is no THROW at compatibility level 100; BMMS_Test runs them at level 100.

Since step 40 (RA1a), dbo.fn_UserChangeRefusal has no branch for the Controller. An Admin may change any user (the rules below still apply); every other role, the Controller included, may only Edit and ResetPassword its own account, and Create or any action on another account is refused with Reason 4 ("You are not allowed to [action]. Only an Admin can change other users' accounts."). Until step 40 a Controller could change Manager, User, Management and Executive accounts. spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId refuse anyone but an active Admin with Reason 4 ("Only an Admin can change member types."; Reason 8 for a missing or inactive acting user). The Reason codes and the procedures are in chapter 04.
Update Minutes since step 58 (FU3) keeps a confirmed followup final in the database, not only on the page. spr_UpdateMinutes (Code 'All') refuses a decision other than Followup (also none) for a minute whose action item is confirmed: Result 0, Reason 35, ReasonDetail the agenda number, nothing written and no error-log line. The refusal is decided from the item's state read inside the save's own transaction, after the page was loaded, so a Confirm made between the page load and the save is caught, and a Confirm made at the same moment waits for the save. The page greys the Decision drop-down of such a minute as a help only; a changed or forged post-back meets the same refusal. The Submit saves every row in one transaction, so a refusal of any row (Reason 35, 7, 17, 18 or 22) saves nothing. A minute that stays Followup with a confirmed item writes nothing to the action item or its user rows. The read that tells the page which minutes are confirmed, spr_GetConfirmedFollowupMinutes, checks the acting user (the session user, never a value from the page): Reason 8 for a missing, inactive or system account, Reason 4 for a role other than Controller, and no rows when refused; it reads only. spr_UpdateMinutes itself still takes @UpdatedBy as a value to record and checks no acting user (see "Procedures that rely on page access only"; the check is a later step). Agenda numbers in the refusal message are HTML-encoded before they reach the message box.
The Created mail of a Manager's new item since step 59 (UD1d) reads the Controllers' addresses by the acting user: spr_GetManagerItemCreationMailId takes the session user (never a value from the page) and returns rows only for an active, non-system Manager; Reason 8 for a missing or inactive acting user, Reason 4 for any other role or the system account, and no rows when refused. A refused read leaves the item saved, writes a line to the error log and the page says the mail was not sent. The procedure reads only. The alert row of another Manager (type AMN) gives him no more right than any alert row: the Agenda Alert panel opens the item read-only and offers no Approve or Reject, because who may decide is still read from fn_AgendaWaitingFor (the item waits for the Controller).
The Dashboard meeting list since step 42 (UN6b) takes its scope from the database, not from the page. The page
sends the acting user id (`Session["UserId"]`) and two filter values (a committee id and a department id, 0 for all).
spr_GetDashboardMeetings and spr_GetDashboardDepartments read the acting user's role and account status
themselves (Users and Roles; an inactive or missing user gets Reason 8 and no rows), take a Manager's or a User's
departments from fn_UserDepartmentScope (the open User_Department rows and the home department), and check both
filter values against that scope: a department that is not one of the user's, or any department for another role,
or a committee that does not exist gives Reason 4 and no rows. So a changed drop-down value or a forged post-back
cannot widen what a Manager or a User sees: a completed meeting is listed only when it has an item of one of the
user's departments, and the counts cover only those items. Controller and Management see every meeting and every
count; since step 45 (UN6c2b) the Executive gets the statistics too (read only, as Management; no Waiting for me column), and only the Admin gets the meetings without counts (NULL, @StatisticsShown 0). The
page takes the role code and the statistics flag from the procedure, never from ViewState, the query string or
`Session["RoleCode"]`. Both procedures read only and change no data. Department names, committee names and
other text from the database are encoded on output (`HttpUtility.HtmlEncode` in the grid templates, `InnerText`,
a Literal in encode mode). A failure is written to the error log and the card shows a fixed message; no SQL
text or exception detail reaches the page. The recommended hardening is unchanged: the page itself is still
protected by the page-access module like every page (`*` in PageAccess.xml); the meeting list adds no new page
and no new address.
The Dashboard Alerts card, the header count and the Action Items card since step 43 (UN6c1) work the same way:
the page sends the acting user id and, for the alerts, a mode (R, U or A) and a page number; the role is read
from the database by the procedures and never from the page or `Session["RoleCode"]`. fn_DashboardAlerts is the
one listing rule (an Admin gets no functional alerts; a Controller does not get ACA and ACR, a Manager does not
get AMA and AMR), fn_DashboardActionItems the one scope rule (a Controller and Management every item that is not
confirmed; a Manager and a User the items of their departments whose minutes are finalised or confirmed; Executive
and Admin none). spr_RemoveAlertForUser changes a row only when it is the acting user's own: the row
id comes back from the page in a hidden field, and another user's or an unknown id gives Reason 4 and changes
nothing. spr_OpenDashboardActionItem and spr_SaveDashboardActionText check the scope again on the server whatever
the page sends: Management can open an item but its save is refused (Reason 4), as are Executive, Admin and
an item of another department; the scope is part of the UPDATE itself. Opening an item writes only the person's
own read row. (Since step 71 the two procedures give one reason per refusal: 38 the role, 4 only an item that does not
exist, 42 an item outside the scope; see "Step 71 (SX7): the procedure fixes".) A mode other than R, U or A and a page number below 1 give Reason 4. The two mail procedures leave
the Admin role out. Failures are written to the error log and the cards show fixed messages.
Who may approve or reject an agenda item since step 44 (UN6c2a) is one rule on the server, the function
fn_AgendaWaitingFor, and every use of it agrees: the My approvals panel (spr_GetDashboardApprovals), the Waiting
for me column (spr_GetDashboardMeetings), the Approve and Reject buttons (spr_GetAgendaApprovalState) and the
approval itself (spr_UpdateAgendaByAgendaId, Reason 14 for what the rule does not allow). The page sends the acting
user id (and, for the panel, a committee id, a department id and a page number); the role is read from the database.
The function returns nothing for an inactive user and for the protected system account, and nothing for a role
other than Manager and Controller; spr_GetDashboardApprovals and spr_GetAgendaApprovalState refuse the system
account as such (Reason 12) before they look at the role. A Manager sees and may decide only the items routed to
him (he is the creator's manager, or has a row in Alert_User_Map for the item's alert), whatever drop-down value is
posted: a department that is not his, any department for a Controller, an unknown committee or a page below 1 gives
Reason 4 and no rows. The three read procedures take the date from the database server (GETDATE()), and the page no longer compares
the meeting date with the web server's date. The meeting-date rule (no decision once the meeting date
has passed): the page reads it from spr_GetAgendaApprovalState before it shows the buttons and before a decision,
and since step 52 (MR1) spr_UpdateAgendaByAgendaId refuses a Manager's approve or reject after the meeting date with
Reason 28 by the function's DateOpen flag (nothing saved, no mail, no alert; the Controller's reject is not refused; see "Decision rules in the
database since step 52" under "Page access"). The grants are
unchanged: step 44 grants nothing and the application login keeps EXECUTE on the schema.
The summary cards and the Committee filter since step 45 (UN6c2b) work the same way. spr_GetDashboardSummary takes the
acting user id, a committee id and a department id, and reads the role and the departments from the database: the
Controller, Management, Manager and User get counts; Executive and Admin get Reason 4 and no counts; the system
account Reason 12; a missing or inactive user Reason 8. The Committee filter is one function,
fn_DashboardCommitteeFilter, read by all four Dashboard procedures (meeting list, summary, My approvals, Action Items):
0, or an active committee; an inactive, unknown or negative id gives Reason 4 and no rows, whatever the drop-down
sent. The Action Items procedure now takes the department filter too and checks it against the user's departments
(any department is refused for the Controller and Management). The page may send a stale or forged department value
(it sends the last one chosen even when the drop-down is not shown); the server checks it and a wrong one gives
Reason 4, dashes and a message, never other people's data. The count a card cannot read is shown as a dash with the
text "count not available", never as 0. Step 45 grants nothing and the application login keeps EXECUTE on the schema.
The two saves of the Followup page (Master/Followup.aspx) since step 46 (UN6d) are decided on the server. The page
sends the acting user id (`Session["UserId"]`; a session without a usable id is sent to the sign-in page) and the item
id or the list of item ids and ticks. spr_SaveFollowupActionText and spr_SaveFollowupConfirmed read the role and the
account status from the database: only an active Controller that is not the system account may save; the system
account gets Reason 12, a missing, 0, NULL or inactive user Reason 8, every other role (Manager, User, Management, Executive,
Admin) Reason 4, and a refused call writes nothing. The Submit is one call and one transaction, so one
refused row (an item that does not exist, an id given twice, a tick other than 0 or 1, a list that cannot be read)
refuses the whole Submit. The list is built with XmlWriter and read as XML by the procedure, and the ids are checked
as whole numbers, so nothing the page sends is read as markup or as SQL. Before step 46 the page called
spr_UpdateActionItem with no acting user, so any session that reached the page, the Executive too, could save.
What the page shows by role (Save, Submit, the ticks, the read-only line, "View" in place of "Edit") follows
`Session["RoleCode"]` and is for display only: a forged post-back of a hidden button is still refused by the
procedure. The same holds for the Dashboard's Action Item Details panel since UN6d (Submit and Cancel for the
Controller, Manager and User, Close and a read-only line for every other role): the buttons follow the session
role, and spr_SaveDashboardActionText (step 43, not changed) decides. A role changed while a person is signed in
shows the old buttons until the next sign-in, and a save is then refused or allowed by the new role. PageAccess.xml is
not changed: the Followup page still opens for controller and executive. Step 46 grants nothing and the application
login keeps EXECUTE on the schema. A failed save is written to the error log and the page shows a fixed message.
Step 47 (FU1) keeps the same rules and adds three. (1) The Followup list is read through spr_GetFollowupList with the
acting user id: only an active Controller or Executive that is not the system account gets rows (Reason 12 for the
system account, 8 for a missing, 0, NULL or inactive user, 4 for any other role); the result is always one result set,
empty when refused. (2) A confirmed followup is final on the server, not only on the page: spr_SaveFollowupActionText
refuses an item that is confirmed (Reason 26) and spr_SaveFollowupConfirmed skips a row that is already confirmed and
counts it, so a stale page cannot overwrite or confirm twice; the page's own Pending test is for display only. (3) Only
spr_ReopenFollowup (an active Controller, same Reasons 12, 8 and 4) turns a confirmed item back to Pending, one item
per call, with a reason that must not be blank (Reason 4); an item that is not confirmed gives Reason 27. Every confirm
and every reopen writes one row of Action_Item_Status_History (who, when, and for a reopen the reason); no procedure
updates or deletes those rows. The XML list of spr_SaveFollowupConfirmed now accepts the attribute id only: the
attribute c that the build of step 46 sent makes the whole call a refusal (Reason 4), so the old build cannot save
after step 47. The reopen reason is plain text: the page checks its length (500 characters) and refuses a "<" followed
by a letter, "!", "/" or "?", or "&#" in the browser, because ASP.NET request validation would otherwise send the person
to the error page; every text from the database that the Status cell shows (names, reason, date) is HTML-encoded with
HttpUtility.HtmlEncode and written through a Literal. spr_DeleteUserByUserId refuses a user who has history rows
(Reason 6), so the record of who acted keeps its person. Step 47 grants nothing; the application login keeps EXECUTE on
the schema.
Step 48 (FU2a) carries the finality of a confirmed followup to the Dashboard, again on the server. spr_SaveDashboardActionText
checks in this order: the role (Reason 8 for a missing, 0 or inactive user; Reason 4 for Management, Executive,
Admin and the system account), then, in one transaction (its own only when the caller has none), the item read under
UPDLOCK, HOLDLOCK together with the scope rule (an item outside the person's scope, or unknown, whether confirmed or
not, gives Reason 4, so a confirmed item outside the scope is not revealed; since step 71 the role gives Reason 38, an
unknown item Reason 4 and an item outside the scope Reason 42, confirmed or not), then a confirmed item in scope gives
Reason 26 and nothing is saved, for every role that may save; only then the UPDATE. The lock closes the gap between the
test and the write, so a confirm that comes in between is not overwritten. A stale page, a panel opened before the
confirm or a forged post-back therefore cannot change a confirmed item; what the panel shows (read-only, no Submit) is
for display only. spr_OpenDashboardActionItem now returns a confirmed item, but only one in the person's scope (the same
scope function, fn_DashboardActionItemScope; the card itself still lists no confirmed item). Who confirmed or reopened
an item (name, login, time and the reopen reason, at most 500 characters) is shown only to a person who may open that
item. Every such text is plain text: the panel sets it with InnerText and so encodes it. Step 48 grants nothing; the
application login keeps EXECUTE on the schema.
Step 49 (FU2b) moves the Followup reports to procedures that decide on the server. spr_GetFollowupReport (Followup and
Followup Summary) reads the role of @ActingUserId in the database (active, not the system account): Reason 8 for a missing,
0, inactive or system account, Reason 4 for every role but the Controller and Management, then the same columns with no rows;
the minutes columns are filled for Management only. spr_GetFollowupByDepartmentReport allows the Controller only (Reason 4 for
Management too, Reason 8 as above). The page passes the session's UserId and shows the refusal text for Reason 8 or 4 in View,
Generate and Export; the page's own RequireRole check stays first. The Followup reports no longer build SQL text in the code:
the one path that ran a string (ActionItemDB.GetFollowup) is removed, the filters (including the subject range of Followup by
Department, two integer parameters parsed on the page) go as parameters, and the committee and subject filters that the page
did in row filters are in the procedure. The status texts (names, login, reason, date) are plain text: every one is
HtmlEncode-d before it is written in the grid cell, the report HTML and the printed Summary; the reason is at most 500
characters. spr_ReopenFollowup and the page now refuse a reopen reason that holds only blank characters by one list of 27
characters (tab, line breaks, the Unicode spaces, zero-width space and BOM), the same list in C# and in the procedure, so a
reason of zero-width spaces can no longer pass the page and be stored or be refused with a misleading message. Step 49 grants
nothing; the application login keeps EXECUTE on the schema.
Step 56 (GM1a) adds the Governance Matrix, read only, and a change log that only the procedures can write. (1) Page: Report/GovernanceMatrix.aspx
is listed for admin and controller in PageAccess.xml, and its Page_Load calls RequireRole("admin", "controller") first, so the role is read
from the database on every request. The page has no control that saves. (2) Reads: spr_GetGovernanceMatrix, spr_GetGovernanceSettings,
spr_GetGovernanceDepartments, spr_GetGovernanceChangeLog and spr_GetGovernanceLogUsers take the session's user id and check it again
in fn_GovernanceRefusal: Reason 8 for a missing, 0 or inactive user, Reason 4 for every role but Admin and Controller, then no rows;
the date is checked on the server (Reason 32 before the history start, 33 missing or after today, 34 for the change log range), whatever
the page sends. (3) The log: Governance_Change_Log has DENY INSERT, UPDATE and DELETE to public, so the application's database users
(EXECUTE on schema dbo, and no table right since step 70; see "Database rights of the application user") cannot write it directly; the seven procedures that change users, departments and
settings write it inside their transaction (ownership chaining, all objects dbo) through spr_WriteGovernanceChange and
spr_WriteGovernanceUserChanges, which are denied to public and refuse a call at nesting level 1. A key to Users on ChangedBy keeps the
record of who acted: a user who is ChangedBy of a row cannot be deleted (Reason 6, group "user changes"). (4) Department Master: since
step 56 spr_AddEditDepartment takes the signed-in user and refuses an inactive or missing user (Reason 8) and any role but Admin
(Reason 4) before it changes anything, so the save no longer depends on the page check alone. (5) Output: every value on the page is plain
text, encoded by the grids, the literals and the exports; the CSV puts a ' before a cell that begins with = + - @, a tab or a
carriage return, so a spreadsheet does not read it as a formula; the downloads carry X-Content-Type-Options: nosniff; the page is sent
no-cache and no-store. Step 56 grants nothing new beyond the DENY and the two denied procedures.
### Step 65 (SP3b2): the meeting, agenda and minutes procedures

Since step 65 the procedures behind the meeting, agenda and minutes pages check the acting user themselves, with the role the
page allows (BMMS/XML/PageAccess.xml), through dbo.fn_ActingUserRefusal: Reason 8 for a missing or inactive acting user,
Reason 38 for another role (an exact match of the role code). The check runs inside the procedure's transaction after its locks,
before every other rule, and a refusal writes nothing. The pages pass the session user (Common.SessionUserId(); 0 without a
session, which gives Reason 8), never a value from the request.

| Page | Procedures | Roles allowed |
|---|---|---|
| Agenda Finalization, Update Minutes, Finalize Minutes, Minutes Confirmation | spr_AgendaFinalizeByMeetingId, spr_UpdateMinutes, spr_UpdateAgendaShortText, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId | Controller |
| Meeting Master, Meeting - Member Tag / UnTag, Attendance (with the chairman) | spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_UpdateAttendance | Admin or Controller; Controller only since step 67 (RA2) |
| Agenda Entry | spr_AddEditAgendaByController and spr_DeleteAgendaByAgendaId; spr_AddEditAgendaByManager; spr_AddEditAgenda; the list spr_GetAgendaByMeetingIdDeptId | Controller; Manager; User; Manager or User (no rows otherwise) |

- The protected system account (login admin, role admin, IsSystem 1) cannot open Agenda Entry, the four Controller pages or
  Notice (the access matrix, column admin, reads "Access denied" for them), and the procedures refuse it there (Reason 38). It
  passed, as an Admin, on Meeting Master, Meeting - Member Tag / UnTag and Attendance until step 67 (RA2); since then the
  pages and the procedures refuse it there too.
- Agenda Entry on the server (dbo.fn_AgendaItemRefusal): a User may update only the items he entered (Reason 40); the User
  and the Manager may not update an item once it was approved or rejected (Reason 39; the Manager only after a Controller
  decision); no save or delete on a meeting whose date is before the business date (Reason 20; a meeting with no date is
  open). The Controller has no owner or approval-status rule, as on the page. Delete is the Controller's only.
- Meeting Master: an Update of a meeting whose saved date is before the business date is refused (Reason 20).
- The business date (dbo.fn_BusinessToday, App_Setting BusinessUtcOffsetMinutes, chapter 06) is used by these procedures and
  by the pages, so a request made between 00:00 and 05:30 India time on the UTC servers of Azure meets the same day on the page
  and in the database.
- Notice (BMMS/Report/Notice.aspx.cs; code only): Send Mail and Create PDF read the meeting again by its id at the click and
  refuse a meeting whose date is before the business date ("The notice was not sent: the meeting date ([dd-MMM-yyyy]) has
  passed. A notice can be sent up to and on the meeting date." and "The notice was not created: ..."). On the meeting date,
  and for a meeting without a date, they go on.
- Not in step 65: the Member Master, Committee and Committee Member procedures, the masters and spr_UpdateSMTPMaster (done
  in step 66, SP3b3; next section).

### Step 66 (SP3b3): the master and SMTP procedures

Since step 66 the save and delete procedures of the masters and the SMTP save check the acting user themselves, with the same
function and the same Reasons as step 65 (dbo.fn_ActingUserRefusal: 8 for a missing, 0, NULL or inactive acting user, 38 for
another role). The role list is one line in each procedure (`DECLARE @AllowedRoles VARCHAR(100) = '...'`), taken from the
roles the page allows in BMMS/XML/PageAccess.xml. The check runs inside the procedure's transaction after its locks (the row
of a delete, the SMTP_Master table), before every other rule; a refusal writes nothing. Every page fills the acting user from
Common.SessionUserId() (0 without a session, which gives Reason 8), never from a grid key, a hidden field or ViewState.

| Page | Procedures | Acting user | Roles allowed |
|---|---|---|---|
| Member Master | spr_AddEditMember; spr_DeleteMemberByMemberId | @CreatedBy (Save) or @UpdatedBy (Update); @ActingUserId (new, no default) | Admin or Controller; Controller only since step 67 (RA2) |
| Committee Master | spr_AddEditCommittee; spr_DeleteCommitteeByCommitteeId | @CreatedBy or @UpdatedBy; @ActingUserId | Admin or Controller; Controller only since step 67 (RA2) |
| Committee Member Tag / UnTag | spr_AddEditCommitteeMember; spr_DeleteCommitteeMemberByCommitteeMemberId | @CreatedBy or @UpdatedBy; @ActingUserId | Admin or Controller; Controller only since step 67 (RA2) |
| Designation Master, Subject Type, Decision Type | spr_AddEditDesignation, spr_AddEditSubjectType, spr_AddEditDecisionType; spr_DeleteDesignationByDesignationId, spr_DeleteSubjectTypeBySubjectTypeId, spr_DeleteDecisionTypeByDecisionTypeId | @CreatedBy or @UpdatedBy; @ActingUserId | Admin |
| Department Master (delete; the save since step 56) | spr_DeleteDepartmentByDeptId | @ActingUserId | Admin |
| SMTP Configuration | spr_UpdateSMTPMaster | @ActingUserId | Admin |

- The protected system account has the role admin, so it passes on every Admin row of this table (since step 67 not on the
  Member, Committee and Committee Member rows).
- Every procedure of the table returns one row Result, Reason, ReasonDetail. A delete refused because the row is in use
  returns Reason 21 and the page keeps its "in use" text; the Department delete keeps its Reasons 5 and 25. A save that wrote
  nothing for another reason gives "Record Not Saved". Since step 68 (MD1) the master grids also grey out Delete on a row in
  use, from the CanDelete column of the list procedure (chapter 04, "Step 68 (MD1)"); that is visual only, and the delete
  procedure with its acting-user, role and reference checks stays the check (a row can become in use after the list was shown).
- Committee Master sends its Created or Updated mail only when the save returned Result 1. The CC and CU alert rows are
  written by the acting user that was checked and leave that user out.
- SMTP Configuration says "SMTP settings were updated." only when the save returned Result 1.
- spr_DeleteDepartmentByDeptId runs in one transaction with the row locked since step 66; it still writes no log row
  (Database/README.md, Known items).

### Step 67 (RA2): the six functional masters Controller only

Owner decision of 2026-12-10: the Admin keeps the setup masters, the Admin menu and the header; Member Master, Committee
Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag and Attendance are the Controller's only.
No read-only mode for the Admin (D1); the protected system account follows the Admin, with no special case (D2).

| Layer | What changed |
|---|---|
| PageAccess.xml (layer 1) | The six pages roles="controller" (were "admin,controller") |
| The page code (layer 2) | PageAccessModule.RequireRole("controller") in Page_Load and again, outside any try, in every save, delete, tag / untag and attendance handler (Member, Committee, Committee Member: Save and the row command; Meeting: Save and the row command, new; Meeting Member: Save and the row command, new; Attendance: Update, new). A refusal writes a DENIED-PAGE line in `App_Data\PageAccessLog-yyyy-MM.txt` and shows "Access denied" (HTTP 403); the handler does not run |
| The menu (not a check) | MenuUserControl.ascx shows the six items to the Controller only; the Admin's Master menu has Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master |
| The database (layer 3, step 67) | The twelve save and delete procedures of the six pages allow 'controller' only (one @AllowedRoles line each); the Admin and the system account get Reason 38 with the existing text. spr_GetMeetingCommitteeMailId (the Bcc after a Committee or Meeting save) is Controller only and keeps its own Reason 4 (chapter 04, "Step 67 (RA2)") |

- ChangePasswordFirst.aspx (the first sign-in) stays open to the Admin.
- Recovery: if no Controller can sign in, the Admin creates or reactivates a Controller user in User Master; after Reset
  Database the seeded Controller (login controller, step 61) is active.
- The Governance Matrix rows "Meeting create and update", "Committee create and update" and "Attendance" take their people
  from the current PageAccess.xml (`PageAccessModule.RolesForPage`), so they list the Controllers only and read "Rule of the
  page: Controller.". The page roles are not kept by date: an earlier date shows the same (Database/README.md, Known items).
- The access-matrix pack: the admin cells of the six pages read "Access denied" (rule "RA2 owner 2026-12-10", which replaces
  rule W5); chapter 10.

### Step 71 (SX7): the procedure fixes

Step 71 (Database/BMMS-Fix-ProcedureFixes-Step71.sql; chapter 04, "Step 71 (SX7)") replaces 11 procedures. It changes no
table, function or right. It changes no acting-user check: where a procedure had one, it stays first. Two of the 11
are different: spr_GetTotAmtByMemberId has no acting-user parameter and no check (read-only; it relies on page access
only), and spr_UpdateAgendaByAgendaId keeps its own order of refusals (12, 8, 4, 5, 14, 28; its role rule is
fn_AgendaWaitingFor, Reason 14, not Reason 38). spr_OpenDashboardActionItem and spr_SaveDashboardActionText check the
account status for Reason 8, as before.

- Agenda Finalisation is one call and one transaction (spr_AgendaFinalizeByMeetingId): the Controller's rejections of the
  pending items and the finalize are written together or not at all. The ids the page showed are compared, as sets, with
  the items read again under the locks; a list that differs, that is not valid (only digits and commas are accepted) or
  that is missing while items are pending gives Reason 41 and nothing is written. The ids are only compared; the items
  rejected are the meeting's own pending items, never an id from the page. The rejection mails go out after the commit.
- The Dashboard action item (spr_OpenDashboardActionItem, spr_SaveDashboardActionText): one reason per refusal, in this
  order: 8 the acting user; 38 a role without the right (opening: Executive and Admin; saving: Management, Executive and
  Admin); 4 an item that does not exist; 42 an item that exists but is outside the acting user's scope; on save, 26 a
  confirmed followup. A refused call returns no row and writes nothing, as before. Known item (owner's decision): a person
  who has the Action Items card can tell an id that exists from one that does not, by the two texts.
- The Controllers are read by the role code 'controller', not by RoleId 2, in spr_UpdateAgendaByAgendaId,
  spr_GetAlertMailId and spr_AddEditAgendaByManager (the alert rows and the mail addresses of the Controllers).
- Update Minutes (spr_UpdateMinutes): saving the Actual Resolution no longer writes the agenda item's Proposed Resolution,
  so the approved text stays; a Short Text change writes an audit row with the acting user; @CreatedBy is ignored (the
  acting user is @UpdatedBy, checked since step 65).
- Attendance and the chairman (spr_UpdateAttendance, spr_UpdateMeetingChairman) can be saved until the minutes are
  confirmed; then Reason 43 and nothing is written. The stored sitting fee of a member already present is not changed by a
  later save. Tagging and untagging the meeting's members stays refused from Minutes Finalisation (Reason 1).
- Minutes Confirmation (spr_MinutesConfirmByMeetingId) refuses a meeting created after step 23 with no chairman or no
  member present (Reason 18), whatever the page showed.
- The sitting fee on Committee Member Tag / UnTag: a fee with paise, a negative fee or a text that is not a number is
  refused on the page only (BMMS/Master/CommitteeMember.aspx.cs); spr_AddEditCommitteeMember does not check it (open item).
- Rollback 71 drops and creates spr_GetTotAmtByMemberId inside its transaction and writes the rights given or denied on
  that procedure again; the other ten are altered in place and keep their rights. The rights come back with the
  person who runs the Rollback as grantor. The application user reaches that procedure through EXECUTE on schema dbo
  (the schema right that step 70 keeps).

### Step 72 (SX8): the master order and the backup folder

Step 72 (Database/BMMS-Fix-MasterOrder-Step72.sql; chapter 04, "Step 72 (SX8)") changes no right: the new procedures
are reached through EXECUTE on schema dbo (step 70). No dynamic SQL; every folder is a parameter.

- Up and Down (spr_MoveDepartment, spr_MoveSubjectType, spr_MoveMemberType): the acting-user check of the master's save
  procedure comes first (an active Admin; Reason 8, then 4, or 38 for Subject Type through fn_ActingUserRefusal). The
  table lock of Add and Delete (UPDLOCK, HOLDLOCK) is taken before the order is read, so two Admins moving at once run
  one after the other; the second gets Reason 45 when its neighbour has changed. A posted id or neighbour only gets a
  move that an Admin may make anyway. A move writes no audit row and no governance row, the same as an Edit of these
  masters.
- The Member Type Code is generated in spr_AddEditMemberType under the table lock; a posted code is ignored. The unique
  index on MemberTypeCode stays.
- The backup folder (spr_SetBackupFolder): only an active Admin (Reason 8, 4); the page checks the role too
  (`RequireRole("admin")`). The same checks run in the page and in the procedure, except the inside-the-site check, which only the pages make (the procedure cannot know the site's folder). A changed value writes one
  Audit_Trail_Master row and one Governance_Change_Log row (type ST), with the Source 'spr_SetBackupFolder/page', or
  'spr_SetBackupFolder/script:' and ORIGINAL_LOGIN() for BMMS-Set-BackupFolder.sql (ORIGINAL_LOGIN() is not changed by
  EXECUTE AS, so the row names the real login; the Governance Matrix shows such a Source as "Recorded").
- Network folders: the page refuses them (owner's decision), so a page never makes the SQL Server service sign in to a
  host an Admin typed. spr_SetBackupFolder lets a network folder through only when @FromScript = 1 and the login is a
  member of the sysadmin server role together (IS_SRVROLEMEMBER); the flag alone is not trusted. This holds only while
  the site's login is not a sysadmin, which it must never be (Known item).
- The folder lookup (spr_GetBackupFolderSeen, sys.dm_os_file_exists): internal (a call at nest level 1 is refused); the
  acting user must be an active Admin; for a login that is not a sysadmin only a drive path is looked up (an allow-list:
  a letter, a colon and a backslash, no other colon, no control character), so a wrapped call cannot have a host looked
  up either. xp_fileexist is not used: it answers "no folder" to a login that is not a sysadmin. A lookup that gives no
  answer or an error is 'NotChecked' and nothing is saved (fail closed).
- Check folder tells an Admin whether a folder exists on a drive of the database server (names only, never content).
  Accepted by the requirement (Known item).
- Backup Database reads the folder once per backup, checks it and passes the same folder to the backup, so the folder
  checked is the folder used. A saved folder inside the site, or not a full path, turns Backup off as before.

### Step 73 (SX9): the report sort and the approved-only filter

Step 73 (Database/BMMS-Fix-ReportSort-Step73.sql; chapter 04, "Step 73 (SX9)") changes no right and adds no procedure.
No dynamic SQL; the sort is a parameter.

- Sort by (Agenda Summary, Agenda Details): the posted value of the drop-down is not trusted. The page looks it up in a
  fixed map (BMMSBAL/ReportsMgr.cs, TryGetReportSort: AgendaNo, SubjectNo, Department, SubjectType, compared ordinal); any
  other value is refused with Reason 47 and the fixed text "This sort order is not available. Choose one from the Sort by
  list and try again.", before the database is asked. ASP.NET event validation refuses a value outside the list too.
  The number goes to spr_GetAgendaReport as a typed SqlParameter (@SortBy); the procedure checks 1 to 4 again (Reason
  47, no rows), after the acting-user checks (Reason 8, then 4), so a refusal of the sort never hides a scope refusal.
- Approved items only: the three report procedures filter AgendaStatusCode 'ACA' and SubjectNo greater than 0 in the
  database; the page hides no row itself.
- The acting user: spr_GetMinutesReportAllStatus reads the acting user with IsSystem = 0 like the other two, so the
  protected system account gets Reason 8 and no rows (before step 73 it passed the role check only if its role was
  Controller or Management).
- The grid of Report/Reports.aspx no longer sorts by heading, and the extra ViewState entry that held the report rows
  for that sort is removed. The grid's own ViewState is unchanged (it still holds what the grid shows).

### Procedures that rely on page access only

Since step 66 (SP3b3) none of the procedures this section listed until then relies on page access alone: the rows (spr_AgendaFinalizeByMeetingId,
spr_UpdateMinutes, spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId, the Meeting, Meeting Member, Chairman,
Attendance and short-text procedures, step 65; spr_AddEditCommittee, spr_DeleteDepartmentByDeptId, spr_AddEditMember,
spr_DeleteMemberByMemberId, spr_DeleteCommitteeByCommitteeId, spr_AddEditCommitteeMember,
spr_DeleteCommitteeMemberByCommitteeMemberId and the three type save and delete procedures, step 66) check the acting user
and the role (see "Step 65 (SP3b2)" and "Step 66 (SP3b3)"). This is not a full list of every procedure the pages call. Step 69
(PS1) took 10 procedures that a page called without an acting user, found by an inventory of the procedures of BMMS_Test
(Database/README.md, section Step PS1). Not in that step: the sign-in, sign-in failure, logout and session procedures,
spr_sys_ResetDatabase, and the 26 procedures that no page calls (since step 70, AR1, denied to the application user; to be dropped in a later clean-up step). Of the 10, spr_UpdateAlertByMeetingId,
spr_AddEditAuditTrailSqlBackup, spr_UpdateAlertByUserId, spr_RemoveAlertForUser, spr_SaveSendMail,
spr_GetAuditTrailMasterByUserId, spr_GetAlertMailId, spr_GetAgendaCreationMailId and spr_GetAgendaUpdateMailId now check the
acting user and the role through dbo.fn_ActingUserRefusal, as in steps 65 and 66. One is left without its own check:

- spr_GenerateSubjectNoByMeetingId (@MeetingId and @AgendaId), called from the Dashboard approval: covered by the approval
  (D7). The Dashboard calls it only after spr_UpdateAgendaByAgendaId has saved the approval, and that procedure checks the
  same session user in the same click. Since step 69 it locks the meeting row before it takes the next number and numbers
  only an item the Controller approved that has no subject number yet.

## Input and output handling

### Request validation

`httpRuntime requestValidationMode="2.0"` (Web.config) keeps ASP.NET request validation on for pages (it does not check other requests). `ValidateRequest="false"` is set on 11 pages (Grep of the aspx files): ChangePasswordFirst, Logout, Master/AgendaFinalization, Attendance, BackupDatabase, ChangePassword, MinutesConfirmation, MinutesFinalization, ResetPassword, SMTPServerConfig and Report/AttendanceDetails. Agenda Entry, Update Minutes, the Dashboard, Followup and Send Mail have it on (Database/README.md, steps A2a and A3): a `<` followed by a letter, or `&#`, in a plain text box there is refused.

Since step SP2 a refused form field gets its own answer from `Application_Error` (BMMS/Global.asax.cs, `IsRefusedFormField` and `WriteRequestValidationAnswer`); request validation itself stays on:

- The user reads "Nothing was saved. The text contains characters that are not allowed, such as < or &#. Remove them and save again." (`Utilities.RequestValidationMessage`; the same text is in JScript/AsyncPostBackError.js, change both together). A full postback gets a short page "Not saved" (status 400) with "Go back" (the browser's Back keeps what was typed) and "Back to home". An UpdatePanel postback gets the error in the partial-postback format (HTTP 200, code 400 and the text), and AsyncPostBackError.js shows the text in the page's message bar; the page and the typed text stay.
- The error log gets one short entry: class Global, method "Request validation POST", "Refused: characters that are not allowed (such as < or &#) in form field [name] on [path]. Nothing was saved." No value and no stack; the name and the path are cut to letters, digits and `$ _ . - /` (at most 100 characters). The entry is not written again when the UpdatePanel handler has already logged the request.
- A refused query string or cookie keeps the safe error page and the full entry with the value replaced by "(value not logged)".

### Rich text (BMMSBAL/HtmlCleaner.cs)

Rich text from the editor is cleaned to an allow-list before it is saved or shown.

- Kept: p, br, b, strong, i, em, u, ul, ol, li, table, thead, tbody, tr, th, td; `align` (left, right, center, justify) on p, td and th, also read from `style="text-align:..."`; colspan and rowspan from 1 to 100 on td and th. Every table is written with `border="1" cellpadding="4" cellspacing="0"`.
- Changed: div becomes p, h1 to h6 a bold paragraph, tfoot tbody.
- Removed with their content: script, style, iframe, frame, frameset, object, embed, applet, param, noscript, template, svg, math, head, title, meta, link, base, xml, input, select, option, optgroup, textarea, button, img, picture, source, audio, video, track, canvas, map, area, caption, col, colgroup, and comments.
- Any other tag (a, span, font, o:p, code ...) is removed and its text kept; every other attribute is removed.
- The output is written by the cleaner, never taken from HtmlAgilityPack, and the text uses only `&amp;`, `&lt;`, `&gt;` and `&nbsp;` as entities. Nesting deeper than 200 levels keeps the text only. A text it cannot read is returned as encoded plain text. Cleaning the output again gives the same text.

### Output

Text from the database or from a user is encoded on output with `HttpUtility.HtmlEncode` (grid templates, literals in encode mode, report and Followup status texts), or set with `InnerText`. The message boxes of the pages set `spanErrLogin.InnerHtml`, so a message that holds user text must be encoded first; System Settings does this (`HttpUtility.HtmlEncode(message)`), the sign-in page and ChangePassword set fixed texts. The sign-in page shows the `status` query value only through two fixed codes.

Step SP2 encoded the values that were still written raw: 33 labels in the grid templates of Agenda, Agenda Finalization, Attendance, Followup (Master and Report), Update Minutes, Agenda Approval, Committee Member and Reports (`HttpUtility.HtmlEncode(Eval(...))`; Update Minutes decodes lblAgendaNo once before it uses the text again), the member photo address on Member (`HtmlAttributeEncode`), every value of the Sitting Fees certificate before HTMLWorker reads it (BMMSBAL/PDF_Reports.cs), the two meeting numbers of the Reports agenda summary PDF and the two approval status texts of the Agenda messages.

No exception text or server path reaches a user. `Application_Error` answers every error with a fixed text, never a stack or a version: the safe error page (status 500), the "Page not found." page (404), or the "Not saved" answer to a refused form field (status 400; see "Request validation"); for an UpdatePanel postback the fixed text in the message bar. customErrors in Web.Release.config (mode On, ResponseRewrite to ~/Error/ErrorPage.aspx) is only a fallback. The Notice page shows a fixed text when the mail fails (what was sent, then "Try again. If it happens again, tell your Admin." or, when some members have it, what to check; no on-screen text names the error log since step SX10) and writes the exception to the error log only. A Release publish carries compilation debug="false", no .pdb files and no connectionStrings.config (BMMS.csproj, ExcludeGeneratedDebugSymbol and ExcludeFilesFromDeployment).

### Dynamic SQL and SQL text in the code

- Stored procedures: in the catalog export of 2026-11-28 the only dynamic SQL is two calls of `EXEC sp_executesql @Sql` in spr_sys_ResetDatabase, which reset identity counters from a list of table names inside the procedure; no parameter reaches the string. There is no `EXEC(` with a string and no `EXEC @variable` in a spr_ or fn_ module. See chapter 04, "Dynamic SQL in the stored procedures". This replaces the older lead that found none. Since step 70 (AR1) Fix 70 refuses to install when a module other than spr_sys_ResetDatabase and the SSMS diagram objects holds dynamic SQL (dynamic SQL would need a table right the application user no longer has); the check is a text search of the module texts and does not see EXEC through a variable (Database/README.md, Known items).
- Reports: since step 54 (UD1c) no report query is built in `ReportsMgr`; the report procedures take parameters (chapter 04, "Report queries built in the code").
- Text queries still run through `CommonDB.GetDataTableFromQuery` (a Grep of the code): `SELECT DB_NAME()` (UtilitiesDB), and the constant queries of AgendaDB, MinutesDB and UserDB that read sys.parameters (chapter 04 names them); none takes user input.
- Database backup (BMMSBAL/Sql_Backup_Mgr.cs): the one `BACKUP DATABASE` statement is built in C#; the database name comes from the connection and is bracket-escaped (`]` doubled), and the path is a SQL parameter (`@path`), `WITH INIT, CHECKSUM`. Since step SP2 the path is the generated file name alone (SQL Server writes it to its default backup folder) or `Path.Combine` of the backup folder and the file name (since step 72 the System Settings setting BackupFolder, else the Web.config appSetting); nothing is written under the site.
- Accepted exception to the stored-procedures rule (step SP2): `SELECT CAST(SERVERPROPERTY('EngineEdition') AS int)` is fixed text in BMMSBAL/Sql_Backup_Mgr.cs. Editions 1 to 4 allow the backup; any other (5 is Azure SQL Database) disables the button and the page says "Backup is not available on this database. Ask your database administrator or hosting provider about backups."; the click checks again. No input reaches the text.

## Uploads

Every upload goes to a folder under the site. Names are made by `BMMSBAL/SafeFileName.cs` (step N1): only the file name is kept (no folder); letters of any script with their marks, digits, space, dot, hyphen, underscore and round brackets are kept, other white space becomes one space and every other character becomes `_`; repeated dots become one; at most 100 characters with the extension kept; an empty name becomes `file`; a Windows reserved name (CON, PRN, AUX, NUL, COM1 to COM9, LPT1 to LPT9) gets `_` in front. `IsPlainName` (step N2) tests a stored name again where it is read (no folder, no character Windows refuses in a file name, at most 255 characters). `MakeUnique` adds " (2)" and so on when the name exists.

| Upload | Where it is saved | How the name is made | What is checked |
|---|---|---|---|
| Agenda attachment (Master/Agenda.aspx.cs, btnAddFile_Click) | Files/AgendaAttach | `Attach-[Agenda No]-` followed by the cleaned name, made unique | The extension of the made name is .pdf (case ignored); nothing else (not the content). Refused text: "Only PDF files can be attached." Rich text over the limit refuses the post |
| Agenda text file (btnAddAgentaText_Click) | Files/AgendaText | `[Agenda No]-` followed by the cleaned name, made unique | The same: extension .pdf only. Refused text: "Only a PDF file can be uploaded as agenda text." |
| Member photo (Master/Member.aspx.cs) | Files/MemberPhoto | A name made from the member code (easy to guess) | No check of type or size; the file is saved under the .jpg name whatever it holds |
| Member CV (resume) | Files/MemberResume | A name made from the member code (easy to guess) | No check of type or size |
| Send Mail attachment (Report/SendMail.aspx.cs) | Files/Temp | `[a new GUID, 32 hex digits]_` followed by the cleaned name; one attachment per mail, a new file replaces the earlier one | Empty or not received: refused. Since step SP3b1 only the extensions .pdf, .doc, .docx, .xls, .xlsx, .ppt, .pptx, .txt, .jpg and .png (of the cleaned name, case ignored), checked before anything is saved; refused text: "The file was not attached: only these file types can be attached: PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, JPG, PNG. Choose another file." (the earlier attachment of the mail stays). The content is not checked. Files in Temp older than 24 hours are removed by the page when someone attaches a file |
| Organisation logo (Master/SystemSettings.aspx.cs, OrganisationDetails.cs) | Files/Branding/report-logo.png (a fixed name) | The file name and the type the browser sends are ignored; only the bytes are used | Admin only. At most 500 KB; must decode completely as PNG, JPEG or GIF with a sound file structure and be at most 1000 x 300 pixels; it is re-drawn and saved as PNG. The upload is recorded in the database first (spr_RecordOrganisationLogo) |

Uploads over the ASP.NET default of 4 MB (Web.config sets no `maxRequestLength`) are refused before the page runs and show the safe error page.

Files served by the web server:

- Web.config hides three whole path segments from browsers (`requestFiltering/hiddenSegments`): `PDF`, `SqlBackup` and `Log`. A URL with one of them gets 404. These hold generated PDFs, database backups and error logs. `App_Data` (the page access log) is never served by ASP.NET.
- Since step SP3b1 every file under Files (AgendaAttach, AgendaText, MemberPhoto, MemberResume, Temp, Branding and any other folder there) needs a signed-in session. The pages still link to the files directly (for example `../Files/AgendaAttach/[file name]`), and the HTML reports show Files/Branding/report-logo.png as an image; a signed-in user of any role opens them as before.
- How (BMMS/PageAccessModule.cs): in PostMapRequestHandler the module asks for a read-only session for a request under Files, so a file never waits for a page of the same session; in PostAcquireRequestState it checks it. A request counts as under Files by its physical path (`Request.PhysicalPath` against the folder Files, letter case ignored), so the letter case, %-encoded letters, `..` segments and addresses such as `/Images/../Files/...` give the same answer. When the physical path cannot be worked out, the first segment of the address decides, read as Windows reads a folder name (letter case ignored, trailing dots and spaces dropped, nothing from a ":" on), so such a request is still checked (fail closed). Addresses such as `/Files./...` and `/Files%20/...` get 404 from IIS before the application.
- The check: a UserId in the session (`Common.IsLoggedIn`), the session still matching the database (spr_GetUserAccessState, as for the pages: active, the same role, departments and password stamp) and no first password change pending (ChangePasswordFirst, step SP1). The role is not checked and PageAccess.xml is not read. A file request never ends the session (it is read only there); the next page request does.
- A refusal: the "Access denied" page, HTTP 403, no file content and no folder listing, and a DENIED-FILE line in the page access log with one of the reasons "no session state for the request", "not signed in", "the session is waiting for a new password (ChangePasswordFirst)", "the session no longer matches the database: [reason]" or "session check failed (database error, see the error log)". For all but the last the page says "Please sign in again to open this file." instead of the role sentence; a database error keeps "Your role does not have access to this page.", like every page refusal. The link "Back to home" is the same.
- No script under Files: Web.config keeps only the static file handler there (GET and HEAD), refuses .aspx, .ashx, .asmx, .axd, .svc, .asax, .ascx, .master, .cshtml, .vbhtml, .asp, .config, .rem and .soap with 404 (request filtering, before any module, so no DENIED-FILE line), turns the folder listing off and sends `X-Content-Type-Options: nosniff` with every answer there (chapter 06, Web.config). Before step SP3b1 a handler file (.ashx) placed under Files ran without a sign-in.
- Cost: the session module runs for static files too, but loads a session only where one is asked for; CSS, scripts, fonts and images outside Files get no session lookup and no cookie. Each file under Files costs one session read and one database read (spr_GetUserAccessState), as a page does.
- What stays open: a signed-in user of any role may open any file under Files whose address he or she knows; a check by department, role or meeting needs a checked download page (v1.2.0 decision). Backups of before step SP2 stay in Files/SqlBackup (hidden), inside the site folder.

## Audit trail

Four audit tables, the change log of step 56 and three history tables. Which columns each has is in the catalog (columns.txt); who writes each is in chapter 04, "The audit tables" and "History tables". None has a purge procedure; Reset Database clears the audit tables (and the log) and keeps one row of its own.

| Table | What it records | Written by | Read by |
|---|---|---|---|
| Audit_Trial_Login | One sign-in: Login_DateTime, Logout_DateTime, Login_Status (O open, C closed), User_IP_Address (since step SP1 the client's address as the web server saw it, Utilities.GetClientAddress; a forwarded header is not trusted), Server_Url, Login_Name | spr_RecordLoginByUserId at sign-in; spr_AddEditAuditTrialLogin at Logout and Session_End (closes every open row of the user, in every window; a session ended by the session check also shows as a normal sign-out, with the reason only in the page access log) | No page or procedure shows it |
| Audit_Trail_Master | One field change: Audit_Type, Audit_Table, Key_Field, Key_Value, Field_Name, Old_Value, New_Value, Update_By, Update_On | The agenda save and decision procedures, spr_UpdateMinutes (a due date change; since step 71 also a Short Text change), spr_AgendaFinalizeByMeetingId (since step 71, two rows for each item it rejects), the settings procedures, the logo record procedure and Reset Database (chapter 04, "The audit tables") | Report/AuditTrail.aspx (Admin only) through spr_GetAuditTrailMasterByUserId, by user and date range; the last change of a setting |
| Audit_Trail_SendMail | A mail sent: Mail_To, subject, body, attachment path, time, Mail_Send_By | spr_SaveSendMail, called from Mail_Mgr.SendWebEmail after a mail is sent (every mail type that uses it) | No page shows it. The attachment column holds the full server path of the file |
| Sign_In_Failure (step SP1) | One failed sign-in: FailedOn, UserId (NULL for no user), LoginName (copied from Users), ClientAddress, Kind F, L or U | spr_RecordSignInFailure (sign-in, and a wrong old password on the two change-password pages) | No page shows it; rows older than LogRetentionDays are deleted when a row is written |
| Audit_Trail_SqlBackup | One database backup: file name, user, time, IP address (since step SP1 the client's), server URL | spr_AddEditAuditTrailSqlBackup from Backup Database | Master/BackupDatabase.aspx through spr_GetAuditTrailSqlBackup |
| Governance_Change_Log | One change of users, departments or settings: ChangedOn, EffectiveOn, ChangedBy (key to Users), ChangeType, user and department as they were, SettingCode, old and new values, Source (since step 72 also the backup folder, with the login of a script save in Source) | Only the seven procedures that change users, departments and settings, inside their transaction, through spr_WriteGovernanceChange and spr_WriteGovernanceUserChanges. INSERT, UPDATE and DELETE on the table are denied to public, and EXECUTE on the two writing procedures too (step 56), so the application login cannot write it directly | spr_GetGovernanceChangeLog and the Governance Matrix (Admin and Controller); a user who is ChangedBy of a row cannot be deleted |
| User_Role and User_Department | One role or department of a user for a period (EffectiveFrom, EffectiveTo, CreatedBy, ClosedBy, CloseReason C, D or R) | spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId and Reset Database | The session check (department set), the Manager and approver functions, and the Governance Matrix for past dates |
| Action_Item_Status_History | One Confirm or Reopen of a followup: Action, Reason (up to 1000 characters, 500 by the procedure), ActedBy, ActedOn | spr_SaveFollowupConfirmed and spr_ReopenFollowup; no procedure updates or deletes the rows | spr_GetFollowupList, fn_FollowupStatusLatest (the Followup reports and the Dashboard's scope function) |

Gaps recorded in Database/README.md, Known items: Agenda comment changes, the Followup Action Text save and Confirm and Reopen write nothing to Audit_Trail_Master; the Audit Trail page does not show Audit_Trial_Login, SendMail or Action_Item_Status_History.

## Database rights of the application user

Since step 70 (AR1, Database/BMMS-Fix-AppRights-Step70.sql) the application's database user (bmms_app;
bmms_site on BMMS_Quality, the tester's copy) reaches data only through stored procedures. Every data
access of the site is a procedure owned by dbo (step SP3a, A4), and a procedure reaches its tables through
ownership chaining, so the user needs no table right.

| Right | Since step 70 | Before step 70 |
|---|---|---|
| CONNECT; EXECUTE on schema dbo | Kept (a new procedure needs no grant of its own) | The same |
| db_datareader, db_datawriter | Not held: no SELECT, INSERT, UPDATE or DELETE on a table or view (error 229) | Held: every table could be read and changed directly with the connection string |
| db_backupoperator | Kept on SQL Server (Backup Database); on Azure SQL Database step 70 does not touch it (step SP3a's script takes it away there) | The same |
| EXECUTE on the 26 procedures that no page calls | DENY (owner decision D1; they are dropped in a later clean-up step). On a copy made by BACPAC, which has none of the 7 SSMS diagram procedures, 19 are denied | Allowed through the schema grant |
| EXECUTE on spr_GetDashboardApprovals (an object grant of step 44) | Kept; redundant with the schema grant | The same |
| The step 56 DENYs to public (Governance_Change_Log; spr_WriteGovernanceChange, spr_WriteGovernanceUserChanges) | Unchanged | The same |

Fix 70 refuses to install while the user, or public, holds any other right that reaches tables (another
role, a grant on a table, column, schema or the database, or a data right of public on dbo): it names
the right, and the right must be taken away by hand first. It also refuses while a module would need a
table right: dynamic SQL outside spr_sys_ResetDatabase, another owner or schema, or EXECUTE AS outside
the SSMS diagram objects. BMMS-Check-InstalledSteps.sql reads step 70 Partly when a role or grant was
given later or a DENY was removed by hand. Never give the application user db_owner, db_ddladmin or a
table right.

Reset Database does not work as the application user, before or after step 70 (owner decision D2):
DBCC CHECKIDENT needs table ownership, so the reset stops with error 2557 at its first reseed, rolls back
and changes nothing. Since step 70 the table named is Audit_Trail_Master (the user sees no table in the
catalog views, so the procedure's own reseed list is empty and its first fixed reseed fails first).
BMMS-Test-ResetAsApp-Step70.sql proves it on BMMS_Test and BMMS_Quality. The first install runs the
reset once as dbo (chapter 09, "First install"); the fix is the Known item of step GM1a gate B.

The tester's site login bmms_site holds the same set on BMMS_Quality: Tests/_runner/Setup-Quality.ps1 and
Tester.Common.ps1 read the step 70 marker and refuse anything wider (chapter 10).

## Azure SQL Database

The firewall of the Azure server (client IP rules, error 40615) is in chapter 03, "Azure SQL firewall" (under "Redeploying the Azure copy from a local copy").

Local copies (BMMS_Test, BMMS_Quality): the rights of the application's database user are in "Database rights of the application user" above. Before step 70 it held `db_datareader`, `db_datawriter` and EXECUTE on schema dbo (Database/README.md, step GM1a, C5). The step 56 script (Database/BMMS-Fix-GovernanceLog-Step56.sql, lines 227, 1044 and 1045) denies INSERT, UPDATE and DELETE on dbo.Governance_Change_Log, and EXECUTE on spr_WriteGovernanceChange and spr_WriteGovernanceUserChanges, to `public`, not to bmms_app by name; the procedures that change users, departments and settings write the log through ownership chaining (all objects are dbo). bmms_app keeps `db_backupoperator` on the local copies for Backup Database.

Azure copy, before step 70 (the owner's check of 2026-11-28 on the Azure server, database BMMS_Test: a read-only query of sys.database_principals, sys.database_role_members and sys.database_permissions):

- bmms_app is a SQL user (authentication type INSTANCE) with default schema dbo.
- Roles: `db_backupoperator`, `db_datareader`, `db_datawriter`. db_backupoperator has no effect on Azure SQL Database, where BACKUP is not allowed (the Backup Database page cannot work there; Database/README.md, Known items, step AZ1).
- Permissions: GRANT CONNECT on the database; GRANT EXECUTE on schema dbo; GRANT EXECUTE on dbo.spr_GetDashboardApprovals (redundant with the schema grant; a tidy-up item only).
- No permission row with bmms_app as grantee is a DENY.

Once step 70 is installed on the Azure copy (by the owner, in the order of chapter 03, "Installing step 70 on a test database"; not recorded as done when this was written), bmms_app is in neither db_datareader nor db_datawriter there and is denied the 19 no-caller procedures the BACPAC copy has; step 70 does not touch db_backupoperator or the object grant there. A redeploy from a local copy carries the step 70 rights and marker with it, and brings db_backupoperator and the object grant back: run Fix 70 and then the SP3a Change script after each redeploy (owner, AR1).

Scripts for the rights of bmms_app on Azure (step SP3a; not numbered steps, no row in BMMS-Check-InstalledSteps.sql). They are run by the owner only, in this order:

1. `Database/BMMS-Azure-AppUserRights-Report.sql` first: read only (the database and engine edition, the user, its role memberships, its explicit permissions, the object grants its schema grant already covers, the step 56 DENY rows). It also runs on a local copy.
2. `Database/BMMS-Azure-AppUserRights-Change.sql` only after the report's output has been reviewed: it stops on a database whose name does not start with BMMS and on any engine edition other than 5 (Azure SQL Database), so a local SQL Server copy, where Backup Database needs db_backupoperator, is never changed. It takes bmms_app out of db_backupoperator and revokes the object grant on dbo.spr_GetDashboardApprovals (only while bmms_app has EXECUTE on schema dbo). Each part prints "Done" (changed), "Already so" (nothing to change) or, for the object grant, "Kept" (not revoked, because bmms_app has no EXECUTE on schema dbo and still needs the grant; send the output to the developer); the changes are one transaction. A stop ("Stopped: ... Nothing was changed.") changes nothing: put the cause right and run the Report again. db_datareader, db_datawriter, EXECUTE on schema dbo, CONNECT, the step 56 DENY, the login and its password are not changed.
3. `Database/BMMS-Azure-AppUserRights-Rollback.sql` only to undo the Change script. It always runs both parts (it adds whichever right is missing), so run it only when the Change script reported "Done" for both parts. A part reported "Kept" has nothing to undo, and a part reported "Already so" was not there before, so the Rollback would add it; when only one part was "Done", do not run the Rollback: undo that part by hand with the one statement the headers of the Change and Rollback scripts give (`ALTER ROLE db_backupoperator ADD MEMBER bmms_app;` or `GRANT EXECUTE ON dbo.spr_GetDashboardApprovals TO bmms_app;`). Same guards.

The SP3a report on the local BMMS_Test (`.\SQLEXPRESS`, before step 70) listed what this section said then for the local copies: db_backupoperator, db_datareader, db_datawriter, CONNECT, EXECUTE on schema dbo and the object grant on spr_GetDashboardApprovals. Neither the Change nor the Rollback script has been run on Azure yet.

A4 (step SP3a, report only): no code path reads or writes a table directly; every data access goes through a stored procedure (207, all owned by dbo, so EXECUTE on schema dbo is enough). The only text SQL in the code reads the catalog (sys.parameters, OBJECT_ID, `SELECT DB_NAME()`) or runs the backup (BACKUP DATABASE and SERVERPROPERTY, which need db_backupoperator on SQL Server). So bmms_app needs neither db_datareader nor db_datawriter. Step 70 (AR1) took both away ("Database rights of the application user").

The step 56 DENY rows are present on the Azure copy (the owner's check of 2026-11-28, a read-only query of public's DENY rows on the Azure server, database BMMS_Test): 5 rows, all class OBJECT_OR_COLUMN, grantee public: DENY DELETE, INSERT and UPDATE on dbo.Governance_Change_Log, and DENY EXECUTE on dbo.spr_WriteGovernanceChange and dbo.spr_WriteGovernanceUserChanges.

## Recommended hardening

The open items of "Known items for later steps" in Database/README.md, each one line with its step, and one item that is the owner's decision of 2026-11-28 (WF2c2) and not yet in Known items (marked as such under "Azure copy"). Items marked fixed or closed in Known items are left out. This section gives no other advice.

### Before the fresh install (the "pre-install security pass" items)

- Step GM1a (gate B): spr_sys_ResetDatabase fails as bmms_app at its first DBCC CHECKIDENT (error 2557; DBCC CHECKIDENT needs table ownership or db_owner or db_ddladmin, which bmms_app has for no table; proven on BMMS_Test on 2026-11-25). Fix to decide: module signing (certificate), or run the reset only from the install script as dbo. Do not grant db_ddladmin or db_owner to bmms_app. Not fixed in step AR1 (owner decision D2): since step 70 it fails the same way, at the reseed of Audit_Trail_Master.
- Step RA1d: PageAccessModule checks only paths ending in .aspx. The project has no .ashx, .asmx or .svc today; a future handler type must be added to the check (login, role and session checks; a handler without a session counts as not signed in) in the same step that adds it.

### Azure copy (owner's decision of 2026-11-28, WF2c2; scripts since step SP3a)

- Step SP3a: the roles of bmms_app on Azure (db_backupoperator, which has no effect there, and the object grant on spr_GetDashboardApprovals, which the schema grant makes redundant): the owner runs BMMS-Azure-AppUserRights-Report.sql first, then BMMS-Azure-AppUserRights-Change.sql only after the output has been reviewed (see "Azure SQL Database"). Not yet run on Azure. Since step AR1: after each redeploy from a local copy, Fix 70 first, then this Change script.
- Step AR1 (owner decision D1): the 26 procedures that no page calls, denied to the application user since step 70, and fn_diagramobjects are to be dropped in a clean-up step.

### Sign-in and session

- Step SP1 (owner, addition E, accepted): the protected admin is paused like every account, so repeated wrong tries can keep it paused; no Admin may reset its password. Unlock from SSMS as db_owner with spr_sys_UnlockUser (chapter 09, "First install").
- Step SP1: no page shows the failed sign-ins (Sign_In_Failure).
- Step SP1: the one-time sign-in entry lives in the server's memory cache, as the InProc sessions do; a web farm or a second worker process would need a shared store for both.
- Step SP1: Secure is set on the cookies only when the request reaches the site over https; behind a TLS proxy that forwards plain http, set requireSSL="true" in Web.config httpCookies.
- Step SP1 (closed by step SP3b1): the files under BMMS/Files/ were served by IIS without the page access module, so a link to a file worked without a sign-in. Since SP3b1 every file there needs a signed-in session ("Uploads").
- Step SP1 (security-reviewer, Low): Change Password reads the pause without a lock before the save; a pause started in between by a parallel sign-in does not stop a change already under way (it needs the right old password and a live session).

### Page access

- Step SP3a: with the policy file broken, "Back to home" on the "Access denied" page leads to the Dashboard, which is refused too (documented in "Page access"; no change planned).
- Step SP3a (Low, test pack): check 2b of the access-matrix pack strips comments from the page code without skipping string literals; a `//` inside a string could hide a RequireRole call later on the same line (a false failure only, never a false pass).

### Procedures and acting user

- Step GM1a review and step UD1a review (the acting user and the transaction closed by step 66): spr_DeleteDepartmentByDeptId writes no log row.
- Step SP3b3 (condition 5; closed by step 69, PS1): spr_AddEditAuditTrailSqlBackup, the audit row of Backup Database, takes the user id from the page and checks no acting user or role.
- Step SP3b3 documents review (security Medium, found in the documents; closed by step 69, PS1: spr_UpdateAlertByMeetingId checks the Controller, spr_GenerateSubjectNoByMeetingId is covered by the approval, D7): spr_UpdateAlertByMeetingId (after a saved Update Minutes) and spr_GenerateSubjectNoByMeetingId (Dashboard approval) take no acting user and check no role; only the page checks keep another role out.
- Step SP3b3 (condition 5): the older Admin procedures refuse another role with Reason 4, those of steps 65 and 66 with Reason 38; one Reason for "role not allowed" is a later decision.
- Step SP3b3 (Low): Member Master saves the uploaded photo and resume files before the procedure is called, so a refused save leaves the files under Files.
- Step RA2 (owner, addition E): a re-run of an older Fix script that creates one of the 13 procedures of step 67, or Rollback 65 or 66, brings the Admin back on the server side; the Check script then shows step 67 not installed. MD1 and the procedure sweep keep the step 67 role lists.
- Step IU1 review (security Low): spr_GetResetPasswordMail lets any active role read its own address and status (acting user = target); the page is for the Admin only. Add an active-Admin check if the procedure should refuse it.
- Step IU1 review (security Low): the Meeting and Committee Bcc is read again after the save, not from the alert rows of the event; a status or role change in the same moment could make the two differ by that user.
- (Closed by step 65, SP3b2: no rows unless @UserId is an active Manager or User.) Step UD1c review (security Low): spr_GetAgendaByMeetingIdDeptId does not check that @UserId is an active account other than the system account.
- Step UD1b review (security Low, race): spr_AddEditAgenda reads the department's Managers without a lock; a deactivation of the last Manager at the same moment can leave a new item at AC with nobody to approve it.
- Step UD1a review (Low): on Update, a department already mapped but inactive can be made the home department through a direct call of spr_AddEditUser; two Managers leaving one department at the same moment can deadlock in spr_AddEditUser (one save is rolled back).
- Step RA1b review (Low): the step 41 procedures test AccountStatus = 1 but not IsSystem = 0; the protected system account has the Admin role and gets Reason 4.
- Step UN6c1 review (security Low): the four alert and header procedures and the three action item procedures accept every active account as acting user and do not look at IsSystem; the system account is refused by its Admin role (Reason 4 or an empty list).
- Step UN6c1 and review: spr_UpdateAlertByAlertUserId has no owner check and no caller (with spr_GetAlertByUserId and spr_GetActionItemByUserId, to drop in a later database step).
- Step UN6c1 review (security Low): spr_OpenDashboardActionItem checks the scope and then writes the person's own read row in a second statement; an item that leaves the scope in between still gets that read row.
- Step UN6c2a review (security Low): spr_GetAgendaApprovalState tells any active user, for any agenda item id, whether the meeting's agenda is open and whether its date has passed (two yes/no flags); the Agenda Alert panel chooses its fields and the action word from the role in the session (a role changed during a session gives Reason 14, not a bypass).
- Step UN6c2b review (security Low): spr_GetDashboardMeetings and spr_GetDashboardActionItems have no Reason 12 of their own.
- (Closed by step 65, SP3b2: the date rule is in the procedures, with the business date.) Step M4 (Agenda Entry): spr_AddEditAgenda, spr_AddEditAgendaByManager and spr_AddEditAgendaByController do not refuse a new item after the meeting date; only the page checks.
- Step SX7 review (security Low): the guards of Fix 71 and Rollback 71 know a step 71 text by its marker, not by a SHA-1; a procedure changed by hand after step 71 that keeps the marker is overwritten by a re-run of the Fix or by the Rollback without a refusal.
- Step SX7 review (security Low): the rights Rollback 71 writes back on spr_GetTotAmtByMemberId have the same permission and state, but the person who runs the Rollback as grantor; on a case-sensitive database the Rollback would not find the procedure's small-letter "create", would refuse and undo everything.
- Step SX7 review (security Low, the owner's decision): on the Dashboard an action item id that exists (Reason 42) can be told from one that does not (Reason 4) by a person with the Action Items card; nothing of the item is returned or written.
- Step SX7 review (security Low): the sitting-fee rules of Committee Member (whole rupees, a number, 0 or more) are on the page only; spr_AddEditCommitteeMember does not refuse paise or a negative fee.
- Step SX7 (owner Q5): spr_GetMgrControllerByDeptId still names the roles by number (RoleId 2 or 3).
- Step PW1 (known item): the four user-list procedures (spr_GetUser, spr_GetActiveUserList, spr_GetMgrControllerByDeptId, spr_GetUserListForUserPage) still return the Password column; the hashes stay on the server.

### Input and uploads

- Step 27 (known item, narrowed by step SP3b1; v1.2.0 decision): since SP3b1 the files under Files need a sign-in, but every signed-in user may open any of them by its address; a check by department, role or meeting needs a checked download page instead of the direct addresses.
- Step SP3b1 (known item, cleanup to be planned in BK1): a Send Mail attachment stays in Files/Temp after the mail is sent; only the next attachment removes files older than 24 hours.
- Step SP3b1 (known item): the Send Mail file box has no list of the allowed types, so a user learns them only after the file is refused; the server check stays the rule.
- Agenda uploads (known items): only the extension .pdf is checked on the server, any content with that name is stored; files of items never saved, files unticked later and replaced agenda texts stay in Files/AgendaAttach and Files/AgendaText (nothing removes them); the Agenda No goes into the saved file name without cleaning (a committee code with a backslash, a slash or `..` would change the folder); two uploads of the same name at the same moment can overwrite each other.
- Member (known item): the photo and resume paths (hidden text boxes) are stored as posted; the photo and resume uploads have no type or content check, and the file name holds the member code. Since step SP3b1 they are served only to signed-in users, with nosniff, and never run as a script.
- Step CC1 (before the fresh install): spr_SetOrganisationSettings and spr_AddEditMemberType accept the C1 characters 129, 141, 143, 144 and 157; decide whether to refuse 128 to 159 or these five.
- Known item (optional): ViewState encryption on the six pages whose ViewState is still readable (DashBoard, Attendance, Minutes Confirmation, Minutes Finalization, Attendance Details and Notice); none carries a password.
- Step SP2 (security Low), closed in step SX5 (C7, owner G3 and G7): Backup Database refuses a BackupFolder inside the site folder, a device path, a value that cannot be read as a path and a value that is not a full path (chapter 05, "Code and test tidy (step SX5)"). Still open (step SX5 security Low, Known item): the folders are compared as text, so an 8.3 short name, a junction, symlink or mapped drive into the site, or a UNC path to the web server itself is not detected; only the server's administrator sets the folder, and IIS does not serve .bak.
- Step SX8 (security Low, Known item; a rights matter): the login bmms_app can itself read sys.dm_os_file_exists with any path, a network host too, so whoever holds the site's login can make the SQL Server service look up a host. True before step 72, which gives no right; the page never asks for one. Option: DENY SELECT on sys.dm_os_file_exists to bmms_app and look up through a signed procedure (needs the owner's word).
- Step SX8 (security Low, Known item, design note): the site's login must not be a sysadmin. A site that connects as a sysadmin (a development machine with Windows authentication) passes the network-folder rule of spr_SetBackupFolder and the drive-only rule of spr_GetBackupFolderSeen; only the page's own check remains.
- Step SX8 (security Low, Known item): since step SX8 an Admin can type the backup folder on System Settings (before: Web.config only), so the gaps of the inside-the-site check (an 8.3 short name, a junction) can be reached from a page. Option: refuse a path part with "~".
- Step SX8 (security Low, Known item): BMMS-Set-BackupFolder.sql puts the SQLCMD value into the script as text, so a quote mark in it ends the literal and the rest runs with the operator's own sysadmin rights; the header says to type the path, with no quote mark.
- Step SP2 (Low): a malformed uploaded agenda PDF can make a combined PDF fail (PdfReader); only signed-in users who may upload can cause it.
- Step SP2 (ux Low): the request-validation answer does not name the field (the log does).

### Mail

- Step SP2 (owner), changed in step SX5 (C6, owner P2 amended): mail uses TLS 1.2 only; TLS 1.0 and 1.1 are no longer allowed, so the mail server must support TLS 1.2 (chapter 07). TLS 1.3 waits until it is shown that TLS 1.2 | TLS 1.3 still agrees on TLS 1.2 on Windows Server 2016 and Azure App Service (Known item). SSL from the start (port 465) is not supported.
- Step SP2 (owner): DecryptVal and the transitional read of an old (Triple DES) SMTP password stay through v1.1.0.
- Step SP2 (note): the SMTP password is protected with DPAPI LocalMachine; on Azure App Service a move to another worker can make it unreadable (the Admin saves it again).
- Step IU1 owner tests (2026-11-25): an Admin who shares an e-mail address with other users receives their mails; before the fresh install check that every user has an address of his own.

### Audit and logs

- Step RA1d: the Audit Trail shows a session ended by the check as a normal sign-out (status C and the logout time) with no reason; the reason is only in the page access log.
- Step LR1: the error log and the page access log hold personal data (user ids, names, logins, exception texts). BMMS deletes their files after the retention set on System Settings, card "Log files" (LogRetentionDays, 30 to 730 days, default 90; only an Admin may change it, spr_SetLogRetentionDays, and a change writes one Audit_Trail_Master row). The deletion touches only the log files found by their exact names in `Log` and `App_Data`, never a sub-folder or another file; the old `App_Data\PageAccessLog.txt` of before step LR1 is left for removal by hand (chapter 09, "Logs").
- Step RA1d: Session_End closes every open login row of the user, also those of another browser in which the user is still signed in; a second login of the same user closes the first row without a logout time (known item, step UN2).
- Step FU1 and step UN6d (known items): the Confirm and Reopen rows of Action_Item_Status_History are the record of who did it, but no Audit_Trail_Master row is written; the Action Text save and the Submit set no UpdatedOn or UpdatedBy on Action_Item and write no audit row.
- Known item (step UN4): Agenda Entry comment changes are not in the Audit Trail.
- Known item: the Send Mail audit row stores the full server path of the attachment.
- Step GM1a review (security and UX Low): the change log range has no upper limit and no paging; a range of years returns and exports every row in one request (Admin and Controller only).
- Step DA1 (known item): the doc-writer guard has no read rule for protected files (connectionStrings.config, files under Log and App_Data), unlike the doc-auditor's.

### Scripts and rollbacks

- Step AZ2 (pre-install guard audit): BMMS-Fix-OrganisationSettings-Step19.sql, BMMS-Fix-MemberTypes-Step21.sql, BMMS-Fix-RoleAccess-Step40.sql and BMMS-Rollback-RoleAccess-Step40.sql still contain master.dbo.spt_values and do not stop while step 57 is installed; add guards before the fresh install.
- Step AZ2 (security Low): BMMS-Fix-DatabaseLocal-Step57.sql prints "Step 57 installed" also when the count of references to another database or server is above 0.
- Step AZ2: the Azure copy of BMMS_Test has an undocumented hand change of 2026-11-18 (view dbo.vw_spt_values_P, not in git); the redeploy replaces it; check afterwards that the view is gone.
- Step MR1 (pre-install install-all script): audit every Fix script's re-run guard; a Fix script that accepts "already this step's text" by marker can silently replace the text of a later step.
- Step GM1a review and step IU1 review (security Low): the Rollback scripts of steps 54, 55 and 56 check only that the step is installed and compare their texts at the end; a later change to one of the texts would be overwritten. A pre-check per text could refuse instead.
- Step GM1a review (security Low): the page's default As-on date is the web server's date and the "today" of the procedures the database server's; across midnight on two machines the default could be refused (Reason 33) for a moment.
- Step RA1d review (security Low, check 44): BMMS-Test-SystemAccount-Stage3.sql check 44 also passes when spr_GetAlertMailId returns an empty ACA list for any reason; changing the check needs the owner's word.
- Step WF3a1 security review (Low): Update-Baseline.ps1's scan does not see USE inside dynamic SQL or a three-part name (the wall is that bmms_tester can open no other database); linked servers are not checked; new error-log lines of the site copy are copied to Tests/_results, so confirm that the error log never carries connection details; the restore sets SINGLE_USER from a connection on master, so another connection can take the single slot; a pack is Node code with the owner's rights and must be reviewed as code.

## Change record (SX9)

- New section "Step 73 (SX9): the report sort and the approved-only filter" (@SortBy checked in C# and in the
  procedure, Reason 47, the filter in the database, IsSystem in spr_GetMinutesReportAllStatus, the extra ViewState entry removed).
- The step 54 decision-rules bullet: one sentence on step 73.

## Change record (SX8)

- New section "Step 72 (SX8): the master order and the backup folder" (the move procedures, the generated code, the
  backup folder save, network folders, the folder lookup).
- Audit trail: the Governance_Change_Log cell (the backup folder, the login of a script save).
- Recommended hardening, Input and uploads: four Step SX8 items (the site's login not a sysadmin, the login's own reach to sys.dm_os_file_exists, the
  inside-the-site check now reachable from a page, the quote mark in BMMS-Set-BackupFolder.sql).

## Change record (SX7)

- New section "Step 71 (SX7): the procedure fixes".
- The Dashboard action item refusals in the paragraphs of steps 43 and 48: annotated (Reasons 38, 4 and 42 since step 71).
- "Audit trail": the Short Text row of spr_UpdateMinutes and the rejection rows of spr_AgendaFinalizeByMeetingId.
- "Procedures and acting user": five open items of step SX7.

## Change record (AR1)

- New section "Database rights of the application user" (step 70: the rights before and after, the refusals of
  Fix 70, Reset Database as the application user (D2), bmms_site on BMMS_Quality).
- "Azure SQL Database": the local copies point to the new section; the Azure copy before and since step 70 and after
  a redeploy; the A4 paragraph closed; the SP3b3 scripts for db_datareader and db_datawriter removed (retired by AR1;
  their history is in the CHANGELOG).
- The governance log paragraph and "Procedures that rely on page access only": the rights since step 70.
- "Dynamic SQL and SQL text in the code": the dynamic-SQL refusal of Fix 70.
- Recommended hardening: GM1a gate B (not fixed in AR1); the SP3a Azure item (Fix 70 first after a redeploy); the A4
  item replaced by the clean-up item of AR1.

## Change record (PS1)

- "Procedures that rely on page access only": the 10 procedures of step 69; 9 check the acting user and the role, and
  spr_GenerateSubjectNoByMeetingId is covered by the approval (D7).
- "Procedures and acting user": the two SP3b3 items closed by step 69.

## Change record (RA2)

- "Page access": who may use what (the six functional masters Controller only since RA2); the table of the roles written in
  the page (the six pages moved to the controller row, with the new handler checks).
- The role columns of the step 65 and step 66 tables, and the system account lines under them.
- New section "Step 67 (RA2): the six functional masters Controller only".
- Recommended hardening: the step RA2 re-run item.

## Change record (SP3b3)

- New section "Step 66 (SP3b3): the master and SMTP procedures", with the acting-user column.
- "Procedures that rely on page access only": the table is gone; every row is now checked (steps 65 and 66).
- "Azure SQL Database": the rights scripts of item 7 (Report, Change and Rollback, local and Azure).
- Recommended hardening: the RA1a, IU1 G6 and SP2 SMTP items closed; the GM1a review item narrowed to the log row; four SP3b3 items added.
- "Procedures that rely on page access only": the two procedures found in the documents review and the backup audit row are named as still open.

## Change record (WF2f)

- "Procedures that rely on page access only": the lead sentence names the export of 2026-11-29 (step 59) for the new rows and the Known items pointers (step RA1a, step GM1a C7 and review, step IU1 G6; no Known item yet for the Meeting, Member, Committee delete and Committee Member rows).
- Row of spr_UpdateMinutes: @CreatedBy is taken but never read, @UpdatedBy is written as given and not checked. (Since step 65 (SP3b2) the procedure checks @UpdatedBy as the acting user; the table that held this row was removed in SP3b3.)
- Row of spr_MinutesFinalizeByMeetingId: the map rows cover every action item of the meeting for which a user has no row yet, not only the new items.
- New rows: spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_UpdateAttendance, spr_UpdateAgendaShortText, spr_AddEditMember, spr_DeleteMemberByMemberId, spr_DeleteCommitteeByCommitteeId, spr_AddEditCommitteeMember, spr_DeleteCommitteeMemberByCommitteeMemberId, the three type save procedures (one row) and the three type delete procedures (one row).
- The paragraph under the table no longer repeats the Designation, Subject Type and Decision Type remark, which the rows now carry.
- The missing Known item for the Meeting, Member, Committee delete and Committee Member rows (an open point for the owner) is stated once, in the lead sentence; the paragraph under the table points to it.
- The Recommended hardening line of the connection-string item (O2) also says that a folder Publish copied to a client's IIS server carries the developer's file unless it is deleted before the copy.
- The sentence on the summary cards (MD Secretariat and Admin get Reason 4 and no counts) was re-checked against the step 59 export and is unchanged.
