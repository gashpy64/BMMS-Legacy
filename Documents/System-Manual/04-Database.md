# Database

- Title: Database
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX11 (database step 74: the new section "Step 74 (SX11)"; the part 2 rows of spr_AddEditUser, spr_AddEditDepartment and spr_AddEditDesignation; the two indexes in "Which script added a key or table"; the new Reason codes 48, 49 and 50; the Reason range); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX9 (database step 73: the new section "Step 73 (SX9)"; the step 54 rows of spr_GetAgendaReport and spr_GetMinutesReportByUser and the part 2 row of spr_GetMinutesReportAllStatus; "Report queries built in the code"; the new Reason code 47 and the Reason 8 row of the three report procedures); SX8 (database step 72: the new section "Step 72 (SX8)"; the Department, Subject_Type and Member_Type rows; the rows of the replaced and new procedures in part 2; the new Reason codes 44, 45 and 46; the settings row BackupFolder); SX7 (database step 71: the new section "Step 71 (SX7)"; the rows of the 11 replaced procedures in part 2; Reason codes 1, 4, 18, 38 and the new 41, 42 and 43; the Result-only bullet); SX5 (code only: the seven procedures named by the data layer and missing from the catalog, closed (C4: the methods removed); the CommonDB rethrow (C2)); SX3 (code only: the callers of spr_CheckAgendaFinalizeByMeetingId, one table row); SX1 (code only: the delete success text in the Meeting diagram, the delete error handling of seven masters under Errors); AR1 (database step 70: the new section "Step 70 (AR1)"; the grants line of step 56; the Reset Database lines (D2); the change record); PS1 (database step 69: the new section "Step 69 (PS1)"; the rows of the 10 procedures in parts 1 and 2; the AMN note on spr_UpdateAlertByMeetingId; the Reason 4 and 8 rows of the step 43 Dashboard alert procedures and the Reason 8 and 38 rows of fn_ActingUserRefusal; the change record); MD1 (database step 68: the new section "Step 68 (MD1)"; the rows of the 7 replaced and 2 new list procedures in part 2; the change record); RA2 (database step 67: the new section "Step 67 (RA2)"; the spr_GetMeetingCommitteeMailId row; the Step column of the 12 save and delete rows in part 2; the step 67 rows of Reasons 8 and 38; the change record); SP3b3 (database step 66: the new section "Step 66 (SP3b3)"; the rows of the 14 replaced procedures in part 2 ("Masters", "SMTP"); the step 66 rows of Reasons 8, 21 and 38; two limitation rows closed; the change record); SP3b2 (database step 65: the new section "Step 65 (SP3b2)"; the rows of the 16 replaced procedures in part 2; Reasons 38, 39 and 40; the settings row BusinessUtcOffsetMinutes; the change record); SP2 (database step 64: the new section "Step 64 (SP2)"; SMTP_Master.EnableSsl; the spr_UpdateSMTPMaster row; the backup line of "Reset Database and backup"; the change record); SP1 (database step 63: the new section "Step 63 (SP1)"; the Users columns and index, the table Sign_In_Failure; the rows of the replaced and new procedures; Reasons 36 and 37; Reset Database; the audit tables); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; the new section "Step 62 (RN1)"; history kept); RD1 (step 61: spr_sys_ResetDatabase replaced; the new section "Step 61 (RD1)", the row and the list "What spr_sys_ResetDatabase does" (the seed rows, the error raised again with RAISERROR), the THROW remarks); LR1 (step 60: the new section "Step 60 (LR1): the log retention setting", the rows of spr_SetLogRetentionDays in "Settings" and of LogRetentionDays in "Settings rows", the Admin-only setting group and the Reason 3 row; the counts are not re-baselined); WF2g (documents only: one sentence on the AMN rows of step 59 corrected, one note on spr_UpdateAlertByMeetingId); WF2f (documents only: the counts of "Source of this chapter" and "Stored procedures and functions" re-baselined to the catalog export of 2026-11-29 at step 59; the finalisation rows of ActionItem_User_Map (Step 55 paragraph and the row of spr_MinutesFinalizeByMeetingId); "What spr_sys_ResetDatabase does" (29 tables, Governance_Change_Log); the highest Reason code; the THROW note); UD1d (step 59: the alert type AMN, the column Alert_User_Map.RowAlertTypeCode, spr_GetManagerItemCreationMailId new, spr_AddEditAgendaByManager, spr_AddEditAgendaByController, fn_DashboardAlerts and spr_sys_ResetDatabase replaced; the new section "Step 59 (UD1d)", the rows of the agenda entry tables, Alert_Type, the step 54 recipient line and the Reason 4, 8 row); FU3 (step 58: spr_UpdateMinutes replaced, spr_GetConfirmedFollowupMinutes new; the new section "Step 58 (FU3)", the rows of spr_UpdateMinutes and spr_GetConfirmedFollowupMinutes in "Minutes: update, finalise, confirm", the paragraph on the decision type, Reason 35 and the two Reason 22 and 4, 8 rows); WF2c (documents only: the source counts of "Source of this chapter" and of "Stored procedures and functions" re-baselined to the catalog export of 2026-11-28 at step 57; the Reason range in "Reason codes"; the THROW count in "A refusal is not a database error" and in "Known database limitations"; the Agenda index limitation closed by step 50); AZ2 (step 57: spr_SetOrganisationSettings and spr_AddEditMemberType replaced, no reference to another database; the new section "Step 57 (AZ2)" and the two procedure rows); GM1a (step 56: the table Governance_Change_Log, the setting GovernanceLogFrom, 19 new functions and procedures, 7 procedures replaced; the new section "Step 56 (GM1a)", the Audit table list, Reason codes 32 to 34 and the Settings row); IU1 (step 55: fn_FunctionalUsers, spr_GetMeetingCommitteeMailId and spr_GetResetPasswordMail new, spr_AddEditMeeting, spr_AddEditCommittee and spr_MinutesFinalizeByMeetingId replaced; the new section "Step 55 (IU1)", the function table and the rows of the committee, minutes finalisation and spr_GetUserStatusByUserId); UD1c (step 54: the new section "Step 54 (UD1c)", the sections "Reports", "In the database, not called by the code" and "Report queries built in the code", the Reason codes 30 and 31); UD1b (step 53: fn_DepartmentManagers and spr_SetManagerAlertRows new, 18 objects replaced, the columns Alert_User_Map.HandledReason, HandledBy, HandledOn and Agenda.RouteNote, Reason 29; the new section "Step 53 (UD1b)" and the rows of the routing, approval, meeting, committee and alert tables); MR1 (step 52: fn_ManagerReleaseRefusal, spr_AddEditUser, spr_SetUserStatusByUserId and spr_UpdateAgendaByAgendaId replaced; Reason 24 changed, Reason 28 added; the new section "Step 52 (MR1)" after the step 51 paragraphs); RA1d (step 51: the new procedure spr_GetUserAccessState in the table "Login and session" of part 1); UN6e (step 50: the new section "Indexes added by step 50 (UN6e)" under "Tables and keys" and a row of "Which script added a key or table"); FU2b (step 49: fn_FollowupStatusLatest, spr_GetFollowupReport, spr_GetFollowupByDepartmentReport, spr_GetFollowupList and spr_ReopenFollowup replaced, Reason 4 and 8 on the report procedures, the report queries no longer built in the code); FU2a (step 48: Action items and follow-up (fn_DashboardActionItemScope, the three Dashboard action item procedures and fn_DashboardActionItems replaced), the function table, Reason 26 on the Dashboard); FU1 (step 47: the table Action_Item_Status_History, the two Followup save procedures replaced, spr_ReopenFollowup and spr_GetFollowupList, Reason 26 and 27, Reason 4, 8, 12 and 6 extended); UN6d (step 46: Action items and follow-up (the two Followup save procedures, spr_UpdateActionItem without a caller), Reason 4, 8 and 12); UN6c2b (step 45: Alerts and the dashboard (spr_GetDashboardSummary, the changed Action Items and Approvals procedures), Meeting (spr_GetDashboardMeetings), the functions, Reason 4, 8 and 12); UN6c2a (step 44: Approval, Meeting (spr_GetDashboardMeetings), Alerts and the dashboard, functions, Reason 4, 8, 12 and 14); UN6c1 (step 43: Alerts and the dashboard, Action items and follow-up, the two mail procedures, functions, Reason 4 and 8, not-called procedures); UN6b (step 42: the Meeting, Alerts and the dashboard, functions, Reason codes and not-called tables); the rest RA1b (step 41)
- Commit: 469651e
- Last updated by: SX11, based on 469651e (one section, three procedure rows, one key row, three reason rows, one sentence, one change record); SX10, based on 7dd5b74 (the quoted message texts); SX9, based on af57f45 (one section, three procedure rows, two reason rows, three sentences, one change record); SX8, based on 304cf8b (one section, three table rows, eight procedure rows, three reason rows, one sentence, one settings row, one change record); SX7, based on 264c608 (one section, eleven procedure rows, eight reason rows, two sentences, one change record); SX5, based on 6d3f579 (four table rows, one open point, one section intro, one bullet); SX3, based on bb500ff (one table row); SX1, based on 7f10511 (one diagram line, one paragraph); AR1, based on 4cad2bd (the parts named under Applies to); PS1, based on c3a45bb (the parts named under Applies to); MD1, based on a8d8ab4 (the parts named under Applies to); RA2, based on 24dfa31 (the parts named under Applies to); SP3b3, based on 7bd3b94 (the parts named under Applies to); SP3b2, based on 5dd7f0e (the parts named under Applies to); SP2, based on a18336e (the parts named under Applies to); SP1, based on 86bdaf8 (the parts named under Applies to); RN1, based on 59d93af (the role name and code); RD1, based on 4b97448 (the parts named under Applies to); LR1, based on 32a068b (the parts named under Applies to); WF2g, based on 553677c (the AMN sentence and the note on spr_UpdateAlertByMeetingId); WF2f, based on 3cd5e12 (counts, the finalisation rows, the Reset Database list); UD1d, based on 871901c (earlier: FU3, based on ae9fbb8; WF2c, based on 3172059)
- Status: Draft
- Verified against: for SX11: Database/BMMS-Fix-InactiveInUse-Step74.sql (the header, the guards and the three procedure texts), BMMS-Rollback-InactiveInUse-Step74.sql (header), BMMS-Test-InactiveInUse-Step74.sql (header), BMMS-Check-InstalledSteps.sql (the step 74 rows), Database/README.md section Step SX11 and the runs on BMMS_Test of 2026-12-13 (Test 74 35 PASS); for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX9: Database/BMMS-Fix-ReportSort-Step73.sql (the header, the guards, the comment, parameter, WHERE and ORDER BY lines of the 3 procedures, the install check), BMMS-Rollback-ReportSort-Step73.sql (header), BMMS-Test-ReportSort-Step73.sql (header), BMMS-Check-InstalledSteps.sql (the step 73 rows), BMMSBAL/ReportsMgr.cs (TryGetReportSort, Reason 47 text), BMMSDAL/AgendaDB.cs (GetAgendaReport); for SX8: Database/BMMS-Fix-MasterOrder-Step72.sql (the header, the data batch, the comment and parameter lines of the 14 objects, the install check), BMMS-Rollback-MasterOrder-Step72.sql (header), BMMS-Test-MasterOrder-Step72.sql (header), BMMS-Set-BackupFolder.sql (header), BMMS-Check-InstalledSteps.sql (step 72), BMMSBAL/MeetingMgr.cs (Reasons 44 to 46), BMMSBAL/Common.cs (GridMove.RefusalMessage), Database/README.md section Step SX8; for SX7: Database/BMMS-Fix-ProcedureFixes-Step71.sql (the header and the comment and parameter lines of the 11 procedures), BMMS-Rollback-ProcedureFixes-Step71.sql (header), BMMS-Test-ProcedureFixes-Step71.sql (header), BMMS-Check-InstalledSteps.sql (step 71), git diff against 264c608 of BMMSBAL/MeetingMgr.cs (the Reason constants and texts), BMMS/DashBoard/DashBoard.aspx.cs, BMMS/Master/AgendaFinalization.aspx.cs, Attendance.aspx.cs and MinutesConfirmation.aspx.cs, Database/README.md section Step SX7; the procedure bodies were not read line by line; for SX5: git diff against 6d3f579 of BMMSDAL (AgendaDB, CommitteeMemberDB, MeetingMemberDB, RoleDB, CommonDB) and BMMSBAL (AgendaMgr, CommitteeMemberMgr, MeetingMemberMgr, RoleMgr); the search of the seven method names (0 hits); for SX3: git grep of CheckAgendaFinalizeByMeetingId in BMMS/ and git diff against bb500ff of BMMS/Master/AgendaFinalization.aspx.cs; for SX1: git diff against 7f10511 of the Master pages (.aspx.cs) and BMMSBAL/Common.cs (GridDelete.FailedMessage); for AR1: Database/BMMS-Fix-AppRights-Step70.sql and BMMS-Rollback-AppRights-Step70.sql (headers, guards, the list of 26), BMMS-Test-AppRights-Step70.sql and BMMS-Test-ResetAsApp-Step70.sql (headers), BMMS-Check-InstalledSteps.sql (the step 70 rows), Database/README.md (section Step AR1, Known items) and the results on BMMS_Quality and the owner's tests on BMMS_Test of 2026-12-11; for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (header, guards, the 10 procedures), BMMS-Rollback-ProcedureSweep-Step69.sql (header), BMMS-Test-ProcedureSweep-Step69.sql (46 checks), BMMS-Check-InstalledSteps.sql (the 10 step 69 rows), the C# callers (git diff against c3a45bb), Database/README.md (section Step PS1, Known items) and the result on BMMS_Test of 2026-12-11; for MD1: Database/BMMS-Fix-MastersInUse-Step68.sql (header, guards, the 9 procedures), BMMS-Rollback-MastersInUse-Step68.sql (header), BMMS-Test-MastersInUse-Step68.sql (49 checks), BMMS-Check-InstalledSteps.sql (the 9 step 68 rows), Database/README.md (section Step MD1, Known items) and the owner's tests of 2026-12-10 as given; Database/BMMS-Fix-ControllerMasters-Step67.sql (header, guards, the role line of the 13 procedures), BMMS-Rollback-ControllerMasters-Step67.sql (header), BMMS-Test-ControllerMasters-Step67.sql (47 checks), BMMS-Check-InstalledSteps.sql (the 13 step 67 rows), Database/README.md (section Step RA2, Known items) and the owner's tests of 2026-12-10 as given;
  for SP3b3: Database/BMMS-Fix-MastersActingUser-Step66.sql (header, guards, the role, acting-user and result lines of the 14 procedures), BMMS-Rollback-MastersActingUser-Step66.sql (header), BMMS-Test-MastersActingUser-Step66.sql (66 checks), BMMS-Check-InstalledSteps.sql (the 14 rows of step 66), the C# callers (git diff against 7bd3b94: BMMSDAL MemberDB, CommitteeDB, CommitteeMemberDB, DesignationDB, SubjectTypeDB, DecisionTypeDB, DepartmentDB, UtilitiesDB), Database/README.md (section Step SP3b3); the result on BMMS_Test of 2026-12-10; for SP3b2: Database/BMMS-Fix-ActingUser-Step65.sql (header, guards, the four new objects, the role and date lines of the 16 procedures), BMMS-Rollback-ActingUser-Step65.sql (header), BMMS-Test-ActingUser-Step65.sql (46 checks), BMMS-Check-InstalledSteps.sql (the 21 rows of step 65), BMMSBAL/MeetingMgr.cs (Reasons 38 to 40 and their texts), Database/README.md (section Step SP3b2); the result on BMMS_Test of 2026-12-10;
  for SP2: Database/BMMS-Fix-SmtpTls-Step64.sql and BMMS-Rollback-SmtpTls-Step64.sql (headers and batches), BMMS-Test-SmtpTls-Step64.sql (13 checks), BMMS-Check-InstalledSteps.sql (the step 64 rows), BMMSBAL/Sql_Backup_Mgr.cs (diff), Database/README.md (section Step SP2);
  for SP1: Database/BMMS-Fix-SignIn-Step63.sql (header R1 to R5, the guards, the column and index block, Sign_In_Failure, the headers of the nine procedures), BMMS-Rollback-SignIn-Step63.sql (header), BMMS-Test-SignIn-Step63.sql (33 checks), BMMS-Check-InstalledSteps.sql (the 15 rows of step 63), BMMSBAL/UserMgr.cs (Reasons 36 and 37), Database/README.md (section Step SP1); the counts of the catalog export are not redone; for RD1: Database/BMMS-Fix-DefaultLogins-Step61.sql (the header, the guards, the seed block and the CATCH block read; the values of the seed rows not copied), BMMS-Rollback-DefaultLogins-Step61.sql and BMMS-Test-DefaultLogins-Step61.sql (guards and checks), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step RD1 and Known items), the build checks of 2026-12-03 on BMMS_Test (Test 61: 26 of 26; Rollback with the SHA-1 compare; the Check script) and the owner's tests of 2026-12-04 on a throw-away copy; for LR1: Database/BMMS-Fix-LogRetention-Step60.sql, BMMS-Rollback-LogRetention-Step60.sql and BMMS-Test-LogRetention-Step60.sql (read in full), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/UtilitiesDB.cs and BMMSBAL/Utilities.cs (diff), BMMSBAL/LogRetention.cs, the build checks of 2026-12-03 on BMMS_Test (Test 60: 19 of 19; the Check script: step 60 Installed, Partly 1 of 2 after the Rollback); for WF2g: BMMS/Master/MinutesUpdate.aspx.cs (the only caller), BMMS/Master/AgendaFinalization.aspx.cs, Database/README.md (Known items); for WF2f: the catalog export of BMMS_Test of 2026-11-29 at commit 3cd5e12, step 59, all 55 rows of the Check script Installed (kept outside the repository): catalog.txt (object counts), columns.txt, keys.txt, foreign-keys.txt, constraints.txt, indexes.txt and parameters.txt (rows counted, header lines left out), installed-steps.txt, the modules folder (245 files; Grep for THROW and for the Reason 35 line of spr_UpdateMinutes; spr_MinutesFinalizeByMeetingId), Database/BMMS-Fix-InactiveUsers-Step55.sql (the two INSERTs of spr_MinutesFinalizeByMeetingId), Database/BMMS-Fix-GovernanceLog-Step56.sql and BMMS-Fix-ManagerNewItem-Step59.sql (the delete list and the identity list of Reset Database, read as lines only, the procedure not quoted); for step 59 (UD1d): Database/BMMS-Fix-ManagerNewItem-Step59.sql (the header, the guards, the Alert_User_Map insert of spr_AddEditAgendaByManager, the move in spr_AddEditAgendaByController, fn_DashboardAlerts, spr_GetManagerItemCreationMailId and the clean-up read; the rest of the replaced texts not read), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/AgendaDB.cs, BMMSBAL/AgendaMgr.cs and BMMS/Master/Agenda.aspx.cs (diff), Database/README.md (section Step UD1d and Known items), the owner's test result as given; the Rollback and Test scripts of step 59 were not read line by line (taken from Database/README.md); for step 58 (FU3): Database/BMMS-Fix-ConfirmedDecision-Step58.sql (the header, the guards, spr_UpdateMinutes from the lock reads to the CATCH block and spr_GetConfirmedFollowupMinutes read), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/MinutesDB.cs, CommonDB.cs and BMMSBAL/MinutesMgr.cs and MeetingMgr.cs (diff: the message texts), Database/README.md (section Step FU3, What each code path writes, Results), the owner's test result as given; the Rollback and Test scripts of step 58 were not read line by line (taken from Database/README.md); for WF2c: the catalog export of BMMS_Test of 2026-11-28 at commit 3172059, step 57 with every step Installed (kept outside the repository): catalog.txt (object counts), columns.txt, keys.txt, foreign-keys.txt, constraints.txt, indexes.txt (IX_Agenda_MeetingId), parameters.txt (line counts), and the modules folder (Grep for THROW, RAISERROR and the Reason numbers 26 to 34 and above); the Reason table of this chapter compared with those Reason numbers; Documents/Audit/DA-20261119-5f8c4fe/Drift-Register.md and Gap-Register.md (DA-G-039); for step 57 (AZ2): Database/BMMS-Fix-DatabaseLocal-Step57.sql (guards, the fill of the list, the closing count), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step AZ2 and Known items), the Test results as given (the Rollback and Test scripts of step 57 read at their header lines and guards only); for step 56 (GM1a): Database/BMMS-Fix-GovernanceLog-Step56.sql (the table, the setting row, fn_GovernanceHistoryStart header, fn_GovernanceRefusal, fn_GovernanceDeptList, the five read procedures and the Reason lines of the seven replaced procedures read; the other new functions and the long texts of the replaced procedures read at their comment blocks only), BMMS-Check-InstalledSteps.sql (diff), the Fix and Rollback guards of steps 47 and 54 (diff), BMMSDAL/GovernanceDB.cs and DepartmentDB.cs and BMMSBAL/GovernanceMgr.cs and DepartmentMgr.cs, Database/README.md (section Step GM1a and Known items), the Test results as given (the Rollback and Test scripts of step 56 not read line by line); for step 55 (IU1): Database/BMMS-Fix-InactiveUsers-Step55.sql (the three new objects read in full; the alert and action item row inserts of the three replaced procedures read, the rest of their texts not read), the diff of BMMS-Check-InstalledSteps.sql and of the Fix and Rollback guards of steps 23 and 53, BMMSDAL/UserDB.cs, BMMSBAL/UserMgr.cs and AlertMgr.cs (diff), Database/README.md (section Step IU1), the Test results as given; for step 54 (UD1c): Database/BMMS-Fix-ManagerScope-Step54.sql (the seven new objects and spr_GetAgendaByMeetingIdDeptId read in full; spr_AddEditAgendaByManager and spr_AddEditUser read at their comment blocks and the Reason 30 and 31 checks, the rest of both texts not read), Database/BMMS-Check-InstalledSteps.sql, the Fix and Rollback guards of steps 33 and 53 (diff), BMMSDAL/MinutesDB.cs, BMMSBAL/ReportsMgr.cs, MeetingMgr.cs and UserMgr.cs, Database/README.md (section Step UD1c and Known items), the Test results as given; the catalog of this chapter (BMMS_Test of 2026-11-09) was not re-exported, so the tables of the other sections do not show step 54; for step 53 (UD1b): Database/BMMS-Fix-DepartmentApprovers-Step53.sql (the header and the texts of fn_DepartmentManagers, fn_AgendaRoute, fn_AgendaWaitingFor, fn_ManagerReleaseRefusal, fn_DashboardAlerts, spr_SetManagerAlertRows, spr_GetDashboardAlerts, spr_GetAlertCount, spr_GetAlertMailId, spr_GetAgendaUpdateMailId, spr_GetAgendaCreationMailId, the alert inserts of the save procedures and the comment blocks of the others read; the long texts of the save and user procedures not read line by line), BMMS-Check-InstalledSteps.sql (diff), BMMSBAL/UserMgr.cs and MeetingMgr.cs and AgendaMgr.cs, BMMSDAL/AgendaDB.cs (diff), Database/README.md (section Step UD1b), the Test result (70 of 70) as given; the Rollback and Test scripts of step 53 were not read line by line; for step 52 (MR1): Database/BMMS-Fix-ManagerRelease-Step52.sql, BMMS-Rollback-ManagerRelease-Step52.sql and BMMS-Test-ManagerRelease-Step52.sql (listed as new files; their content taken from Database/README.md, section Step MR1 and its Known items, not read line by line), BMMS-Check-InstalledSteps.sql (diff), the Fix scripts of steps 39 and 44 (diff: the guards), BMMSBAL/UserMgr.cs and MeetingMgr.cs (diff: the message texts), the Test results as given; for step 51 (RA1d): Database/BMMS-Fix-SessionCheck-Step51.sql (read in full), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/UserDB.cs and BMMSBAL/UserMgr.cs (diff), Database/README.md (section Step RA1d), the Test result (51: 18 of 18) as given; the Rollback and Test scripts of step 51 were not read line by line; for step 50 (UN6e): Database/BMMS-Fix-Indexes-Step50.sql (header and the start of the script), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6e: the table of reads, the scripts, the results), the Test results as given; the Rollback and Test scripts of step 50 were not read line by line; for step 49 (FU2b): Database/BMMS-Fix-FollowupReports-Step49.sql (read in full for the three new objects and spr_ReopenFollowup; the SHA-1 guards in the header part), BMMS-Check-InstalledSteps.sql (diff), BMMS-Rollback-FollowupFinal-Step47.sql (diff), BMMSDAL/ActionItemDB.cs and BMMSBAL/ReportsMgr.cs and ActionItemMgr.cs (diff), Database/README.md (section Step FU2b), the Test result (49: 33 of 33) as given; the Rollback and Test scripts of step 49 were not read line by line;
  for step 48 (FU2a): Database/BMMS-Fix-DashboardFollowupFinal-Step48.sql (the Reason lines of the three procedures, the header comments), Database/README.md (section Step FU2a: the objects, the Rollback guards, the changed expected values), BMMS-Check-InstalledSteps.sql (diff), the Test result (48: 43 of 43; 43: 128; 44: 120; 45: 66; 47: 95) as given;
  for step 47 (FU1): Database/BMMS-Fix-FollowupFinal-Step47.sql, BMMS-Rollback-FollowupFinal-Step47.sql and BMMS-Test-FollowupFinal-Step47.sql (as described in Database/README.md, section Step FU1, and its Known items; the scripts themselves were not read line by line), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/ActionItemDB.cs and BMMSBAL/ActionItemMgr.cs (diff), BMMS/Master/Followup.aspx and .aspx.cs (message texts), the Test result (95 of 95) and the tester run of 2026-11-16 as given;
  for step 46 (UN6d): Database/BMMS-Fix-FollowupSave-Step46.sql (both procedures, read in full), BMMS-Rollback-FollowupSave-Step46.sql, BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/ActionItemDB.cs and BMMSBAL/ActionItemMgr.cs (diff), BMMS/Master/Followup.aspx.cs (message texts), Database/README.md (section Step UN6d and its Known items), the Test script result (56 of 56) as given;
  for step 45 (UN6c2b): Database/BMMS-Fix-DashboardSummary-Step45.sql (fn_DashboardCommitteeFilter, spr_GetDashboardSummary, the header comments and Reason checks of the three replaced procedures), BMMS-Rollback-AgendaWaitingFor-Step44.sql and BMMS-Rollback-DashboardSummary-Step45.sql (via Database/README.md), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/AgendaDB.cs (diff), BMMSBAL/AgendaMgr.cs (diff), BMMS/DashBoard/DashBoard.aspx.cs and BMMS/UserControl/MeetingSummary.ascx.cs (message texts), Database/README.md (section Step UN6c2b and its Known items), the tester run of 2026-11-15 and the owner's tests as given;
  for step 44 (UN6c2a): Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (all five objects, read in full), BMMS-Rollback-AgendaWaitingFor-Step44.sql, BMMS-Test-AgendaWaitingFor-Step44.sql (header and the comparison part), BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/AgendaDB.cs and MeetingDB.cs (diff), BMMSBAL/AgendaMgr.cs and MeetingMgr.cs (diff), BMMS/DashBoard/DashBoard.aspx.cs (message texts), Database/README.md (section Step UN6c2a and Known items), the tester run of 2026-11-14 and the owner's tests as given;
  for step 43 (UN6c1): Database/BMMS-Fix-DashboardAlerts-Step43.sql (the procedures and the text read from the file: the listing and scope rules, parameters and Reasons), BMMS-Rollback-DashboardAlerts-Step43.sql (messages),
  BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/AlertDB.cs and ActionItemDB.cs (diff), BMMSBAL/AlertMgr.cs and ActionItemMgr.cs (diff),
  BMMS/DashBoard/DashBoard.aspx.cs and BMMS/MasterPage/Main.Master.cs (message texts), Database/README.md (section Step UN6c1);
  for step 42 (UN6b): Database/BMMS-Fix-DashboardMeetings-Step42.sql (all five objects),
  BMMS-Rollback-DashboardMeetings-Step42.sql, BMMS-Check-InstalledSteps.sql (diff), BMMSDAL/MeetingDB.cs and
  DepartmentDB.cs (diff), BMMSBAL/MeetingMgr.cs and DepartmentMgr.cs (diff), BMMS/UserControl/MeetingSummary.ascx.cs
  (message texts), Grep of BMMS, BMMSBAL and BMMSDAL for GetScheduleMeet, Database/README.md (section Step UN6b);
  for step 41 (RA1b): Database/BMMS-Fix-ReportAccess-Step41.sql (header and the first
  procedure), BMMS-Rollback-ReportAccess-Step41.sql (messages), BMMS-Check-InstalledSteps.sql (diff),
  BMMSDAL/MinutesDB.cs and ActionItemDB.cs (the three calls), BMMSBAL/ReportsMgr.cs (diff), Database/README.md
  (section RA1b); the BMMS_Test catalog export of 2026-11-09 (kept outside the repository): README.txt,
  02-tables-columns.txt, 03-keys.txt, 04-indexes.txt, 05-constraints.txt, 07-database.txt, and
  01-modules.sql.txt (searched for how the tables are used); Database/BMMS-Add-PrimaryKeys.sql,
  BMMS-Add-ForeignKeys-Safe.sql, BMMS-Add-ForeignKeys-Step3.sql, -Step4.sql, -Step5.sql (headers),
  BMMS-Fix-MeetingLocks-Step16.sql, BMMS-Fix-MemberTypes-Step21.sql, BMMS-Fix-UserHistory-Step39.sql,
  BMMS-Fix-UserStatus-Stage2a.sql, BMMS-Fix-LoginName-Step34.sql, BMMS-Fix-SystemAccount-Stage3.sql,
  BMMS-Fix-MinutesDueDate-Step38.sql (headers); Documents/Data-Flow/00-Notation.md (UD1a lines).
  For "Stored procedures and functions" part 1: 01-modules.sql.txt (header, marker and text of the
  procedures and functions of the part 1 areas, and the INSERT, UPDATE and DELETE statements);
  BMMSDAL/CommonDB.cs, UserDB.cs, UtilitiesDB.cs, DepartmentDB.cs, DesignationDB.cs, MemberDB.cs,
  MemberTypeDB.cs, SubjectTypeDB.cs, DecisionTypeDB.cs, CommitteeDB.cs, CommitteeMemberDB.cs, RoleDB.cs,
  SysCodeDB.cs, AuditTrail_DB.cs (procedure names, method names); BMMSBAL/Common.cs (SaveSendMail);
  Database/BMMS-Check-InstalledSteps.sql (marker names); Database/README.md, step 29 and step 30
  sections.
  For "Stored procedures and functions" part 2: 01-modules.sql.txt (header, marker, text and the
  INSERT, UPDATE and DELETE statements of the agenda, approval, finalisation, meeting, meeting member,
  attendance, chairman, minutes, action item, alert and report procedures, the three table functions
  fn_AgendaChangeRefusal, fn_AgendaRoute and fn_WorkflowState, and the eight views of part 2; the
  scans for EXEC, EXECUTE, sp_executesql and EXEC @); BMMSDAL/AgendaDB.cs, MeetingDB.cs,
  MeetingMemberDB.cs, AttendanceDB.cs, MinutesDB.cs, ActionItemDB.cs, AlertDB.cs, UserDB.cs (method and
  procedure names, the queries built in the code), CommitteeMemberDB.cs, RoleDB.cs, UtilitiesDB.cs,
  CommonDB.cs; BMMSBAL/ReportsMgr.cs, Sql_Backup_Mgr.cs, AgendaMgr.cs, RoleMgr.cs, MeetingMemberMgr.cs,
  CommitteeMemberMgr.cs, AlertMgr.cs (the methods that pass through to the data layer); Grep of
  BMMS/*.cs, BMMS/DashBoard/DashBoard.aspx.cs and BMMS/Report/Reports.aspx.cs for the callers named in
  the part 2 tables; Database/BMMS-Check-InstalledSteps.sql (marker names and step 12, 22, 33 to 38 and
  D1 rows); Database/BMMS-Fix-UnicodeText-Step31.sql (the view refresh); Database/BMMS-Fix-AgendaRouting-Step20.sql
  and BMMS-Test-AgendaRouting-Step20.sql (callers of spr_RerouteWaitingAgendas).
  For "Result, Reason and ReasonDetail", "Reason codes", "History tables" and "Settings rows":
  01-modules.sql.txt (the SET @Reason statements, the final SELECT and the CATCH blocks of the procedures
  that return Reason, fn_UserChangeRefusal, fn_AgendaChangeRefusal, spr_AddEditUser,
  spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_DeleteDepartmentByDeptId,
  spr_DeleteMeetingByMeetingId, spr_AddEditMeetingMember, spr_AddEditMemberType,
  spr_DeleteMemberTypeByMemberTypeId, spr_UpdateAgendaByAgendaId, spr_UpdateMeetingChairman,
  spr_sys_ResetDatabase, spr_sys_SetSmtpDefault, the setting procedures, spr_RecordLoginByUserId,
  spr_AddEditAuditTrialLogin, spr_AddEditAuditTrailSqlBackup, spr_SaveSendMail; the Grep for THROW, RAISERROR and
  every INSERT, UPDATE and DELETE on the four audit tables and on App_Setting); 02-tables-columns.txt,
  04-indexes.txt, 05-constraints.txt and 06-parameters.txt (the history tables, the audit tables, App_Setting,
  spr_UpdateSMTPMaster); BMMSDAL/CommonDB.cs; BMMSBAL/MeetingMgr.cs, UserMgr.cs, MemberTypeMgr.cs,
  DepartmentMgr.cs, AgendaMgr.cs, OrganisationDetails.cs, Utilities.cs, Common.cs (GetAppSetting);
  Grep of BMMSDAL and BMMSBAL for Reason; BMMS/Master/Meeting.aspx.cs, User.aspx.cs, MemberType.aspx.cs,
  SystemSettings.aspx.cs, ResetDatabase.aspx.cs, BMMS/DashBoard/DashBoard.aspx.cs (the Reason handling) and a
  Grep of BMMS/**/*.cs for Reason and RefusalMessage; BMMS/XML/AppSettings.xml (delete_reference);
  Database/BMMS-Fix-UserHistory-Step39.sql (header), BMMS-Fix-MeetingLocks-Step16.sql,
  BMMS-Fix-OrganisationSettings-Step19.sql, BMMS-Fix-WorkflowOrder-Step23.sql, BMMS-Fix-UpdateMail-Step37.sql
  (the App_Setting inserts); Database/BMMS-Check-InstalledSteps.sql (MailSenderUserId lines);
  Database/README.md (run order, the step 10, 13 and UD1a sections, Known items for later steps);
  Documentation/Architecture/BMMS-Architecture.md sections 7 and 9 (leads only);
  Documents/Data-Flow/00-Notation.md (UD1a lines); for the open known items added in the third
  fix run: BMMS-Rollback-UserHistory-Step39.sql and BMMS-Check-InstalledSteps.sql (headers).
  For step 40 (RA1a): Database/BMMS-Fix-RoleAccess-Step40.sql (header, fn_UserChangeRefusal text),
  BMMS-Rollback-RoleAccess-Step40.sql and BMMS-Test-RoleAccess-Step40.sql (headers),
  BMMSBAL/UserMgr.cs and MemberTypeMgr.cs (the Reason 4 texts); the catalog text of these three
  objects was not re-exported, so their rows state the step 40 script.
- To confirm: the section "Step 56 (GM1a)" is written from the Fix script and Database/README.md; the dated functions (fn_UserRoleOn, fn_UserDepartmentsOn, fn_DepartmentManagersOn, fn_ReportingPersonOn, fn_SettingOn, fn_DepartmentActiveOn, fn_GovernanceRoleHolders, fn_GovernanceMatrixPeople) and the two internal writers are described from their comment blocks and Database/README.md, not read line by line, and the counts of this chapter come from the catalog export of 2026-11-29, but the tables and lists of the other sections were not re-checked against it (they show the state of the earlier export and the step sections); the catalog is BMMS_Test, so what the installed BMMS database holds is not confirmed (see "Source of
  this chapter"); the meaning of Attendance.MemberOf values other than 'C' and of the numeric Status
  columns is not stated here because no source read for this chapter defines it; whether the seven
  data-layer methods that name procedures missing from the catalog are reached by a route the Grep did
  not cover (see "Called by the code, not in the database"); whether the installed BMMS database has
  those seven procedures; the views carry no marker, so the Step column of the views table is the
  rebuild date, not a step number; only the methods named in "Called by the code, not in the database"
  were searched for page callers, not every data-layer method; how the id of a deleted user comes to be
  given to a new user (see "Known database limitations"); the Step column of "Reason codes" for the user
  rules (codes 1 to 9) is taken from the run order of Database/README.md, which names step 13 for the Reason
  column of those procedures, and the first appearance of a code in an older script was not checked in the
  script texts; the pages were searched for Reason handling with a Grep of .cs files only, so a mapping
  in an .aspx file or in a user control is not covered; the minimum SQL Server version, because 23
  procedures use THROW (24 statements; counted in the export of 2026-11-28; the export of 2026-11-29 has no text of spr_sys_ResetDatabase, so its two statements were not recounted, the 22 modules outside it were; step 61 replaced those two by RAISERROR, so 22 statements in 22 modules remain) against the house rule for compatibility level 100 (see "Known database
  limitations"); the step 39 status after its rollback (Missing against Partly, 3 of 11); the five step 42 objects are described from the Fix
  script, not from a catalog export (the export of 2026-11-09 predates them); that the data-layer and BAL
  methods GetScheduleMeet are unused is from a Grep of .cs files only (a caller in an .aspx file is not covered)

## Source of this chapter (BMMS_Test catalog)

The counts in this section and in "Stored procedures and functions" come from a read-only export of
the catalog views of the BMMS_Test database, taken on 2026-11-29 from the code at commit 3cd5e12 (branch
modernization), with every step up to step 59 Installed. The export of 2026-11-28 (commit 3172059, step 57)
was made the same way; the 2026-11-29 export leaves out the module text of spr_sys_ResetDatabase (its object is in
the counts and its parameters are in parameters.txt). The detailed sections of this chapter (the
tables, the procedure tables, the "catalog lines" and the file names 01-modules.sql.txt to
07-database.txt that they cite) were written from the earlier export of 2026-11-09 (commit 3dd0eec) and
from the step Fix scripts; that export has other file names and other line numbers, and the sections
were not re-checked line by line against the new one. Both exports are kept outside the repository,
because the procedure texts in them include the seeded default accounts; "the catalog export" in this
chapter means the one a section names. Both reflect BMMS_Test. The installed BMMS database may
differ: where a table or key below was added by a numbered step, check the installed database with
Database/BMMS-Check-InstalledSteps.sql before you rely on it. [[CONFIRM: the state of the installed
BMMS database was not read; run the check script on it]]

What the export of 2026-11-29 covers (catalog views only; the rows are counted with the header lines left out):

| File | Content |
|---|---|
| modules/ | One text file per module: 245 files (246 modules, 203 stored procedures, 5 scalar functions, 27 inline table-valued functions, 11 views, less the left-out text of spr_sys_ResetDatabase) |
| columns.txt | 35 user tables (sysdiagrams among them), 341 columns |
| keys.txt | 34 primary keys, 1 unique constraint (UK_principal_name on sysdiagrams, 2 key-column rows) |
| foreign-keys.txt | 63 foreign keys, each with one key column (63 rows) |
| indexes.txt | 64 index-column rows |
| constraints.txt | 16 check and 26 default constraints (42 rows) |
| parameters.txt | 804 procedure and function parameters |
| catalog.txt | Compatibility level, version, edition, object counts |
| installed-steps.txt | The Check script's result: 55 step rows, all Installed |

The key-column rows of keys.txt and foreign-keys.txt together are 99 (the export of 2026-11-28 gave 98, the earlier export 92). Counted in this step (WF2f): the lines of columns.txt, foreign-keys.txt, constraints.txt, indexes.txt, parameters.txt and keys.txt less the two header lines of each (341, 63, 42, 64, 804 and 36), and the object counts of catalog.txt; the module files were taken from the stated 245, not counted by file.

What it does not cover: no user table was read, so there are no row contents and no row counts; no
permissions, logins, jobs or server settings.

Object counts (catalog.txt, export of 2026-11-29): 35 user tables, 11 views, 203 stored procedures,
5 scalar functions, 27 inline table-valued functions, 34 primary key constraints, 1 unique constraint,
63 foreign key constraints, 16 check constraints, 26 default constraints. The user tables include
sysdiagrams, which the Management Studio diagram objects use (as in the earlier counts).

BMMS_Test runs at compatibility level 100 (catalog.txt), on SQL Server 17.0 (product version
17.0.1000.7, Express Edition in the exports of 2026-11-28 and 2026-11-29; the export of 2026-11-09 gave Developer
Edition and the collation SQL_Latin1_General_CP1_CI_AS, which catalog.txt does not state). Compatibility level 100 is also the rule for every script in
Database/ (no THROW, TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET in a script).

## Tables and keys

The full column list of every table (name, type, length, nullability, identity) is in the catalog
export, file 02-tables-columns.txt, not in this chapter. Below, each table lists its purpose, primary
key (PK), the foreign keys it holds (FK out), the tables that point to it (Referenced by), the
unique and check constraints, the defaults worth knowing, and the indexes other than the primary
key. Every primary key is a clustered index. Every key table has a single-column primary key, and
every foreign key is a single-column key (03-keys.txt). Most tables have an identity key named after
the table (for example `MeetingId`); the code tables Agenda_Status, Alert_Type, App_Setting and
Source_Type are keyed on a code value instead.

"Users" is the target of many keys: the audit columns CreatedBy, UpdatedBy, ClosedBy and similar
point to Users.UserId in most tables. These are listed as "audit keys to Users" and not repeated
for every table.

### Users, roles and history

```mermaid
erDiagram
    Roles ||--o{ Users : "RoleId"
    Department ||--o{ Users : "DepartmentId"
    Designation ||--o{ Users : "DesignationId"
    Users ||--o{ Users : "ManagerId, UpdatedBy"
    Users ||--o{ User_Role : "UserId"
    Roles ||--o{ User_Role : "RoleId"
    Users ||--o{ User_Department : "UserId"
    Department ||--o{ User_Department : "DepartmentId"
```

| Table | Purpose | PK | FK out | Constraints, defaults, indexes |
|---|---|---|---|---|
| Users | One row per user: login name, user name, current role, home department, designation, manager, account status, system-account flag; since step 63 also MustChangePassword, FailedSignInCount, LockedUntil and SignInStamp (see "Step 63 (SP1)") | UserId | RoleId to Roles, DepartmentId to Department, DesignationId to Designation (these three also ON UPDATE CASCADE), ManagerId to Users, UpdatedBy to Users | AccountStatus NOT NULL, default 1, check 0 or 1 (CK_Users_AccountStatus); IsSystem bit NOT NULL, default 0, check 0 or 1 (CK_Users_IsSystem). No key on Users.CreatedBy |
| Roles | The role list (RoleCode, RoleName, RoleDescription, OrderNo) | RoleId | none | Referenced by Users.RoleId and User_Role.RoleId |
| User_Role | Role history of a user (step 39): one row per period, EffectiveFrom, EffectiveTo (NULL means current), CreatedOn/CreatedBy, ClosedOn/ClosedBy/CloseReason | UserRoleId | UserId to Users, RoleId to Roles, CreatedBy to Users, ClosedBy to Users | CK_User_Role_Dates (EffectiveTo is NULL or not before EffectiveFrom); CK_User_Role_Closed (the four close columns are all empty on an open row, and on a closed row EffectiveTo, ClosedOn and ClosedBy are set and CloseReason is R, D or C); default CreatedOn getdate(); unique filtered index UX_User_Role_Open on UserId where EffectiveTo is NULL (one open role per user); index IX_User_Role_UserId on (UserId, EffectiveFrom) |
| User_Department | Department history of a user (step 39), same period and close columns as User_Role, plus IsHome | UserDepartmentId | UserId, CreatedBy and ClosedBy to Users, DepartmentId to Department | CK_User_Department_Dates and CK_User_Department_Closed (as for User_Role); defaults IsHome 0 and CreatedOn getdate(); unique filtered index UX_User_Department_Open on (UserId, DepartmentId) where EffectiveTo is NULL; unique filtered index UX_User_Department_OpenHome on UserId where EffectiveTo is NULL and IsHome = 1 (one open home department per user); indexes IX_User_Department_UserId (UserId, EffectiveFrom) and IX_User_Department_Department (DepartmentId, EffectiveTo) |

Users is also referenced by the audit keys of almost every other table (Action_Item,
ActionItem_User_Map, Agenda, Alert_Master, Alert_User_Map, Attendance, Audit_Trail_Master,
Audit_Trail_SqlBackup, Committee, Committee_Member, Meeting, Meeting_Member, Member, User_Role and
User_Department), and by Users.ManagerId and Users.UpdatedBy on itself.

Users keeps the current RoleId and DepartmentId; User_Role and User_Department hold the history
(Fix script header BMMS-Fix-UserHistory-Step39.sql: "Users keeps the current RoleId and
DepartmentId"). The history tables are described further in the section "History tables".

Since step 63 (SP1) the unique index UX_Users_LoginName (not filtered) keeps two users from having the same User ID; the
collation of the column makes it ignore capitals.

### Masters

| Table | Purpose | PK | Notes |
|---|---|---|---|
| Department | Departments (DepartmentCode, DepartmentName, OrderNo, StatusId) | DepartmentId | Referenced by Agenda, User_Department and Users. CreatedBy and UpdatedBy have no key. Since step 72 OrderNo is kept at 1..n by the procedures (no gaps, no duplicates; not typed) |
| Designation | Designations (DesignationCode, DesignationName, StatusId) | DesignationId | Referenced by Member and Users. CreatedBy and UpdatedBy have no key |
| Subject_Type | Agenda subject types (SubjectTypeCode, SubjectTypeName, OrderNo) | SubjectTypeId | Referenced by Agenda.SubjectTypeId (ON UPDATE CASCADE). Default IsDelete 0. Since step 72 OrderNo is kept at 1..n by the procedures |
| Decision_Type | Minutes decision types (DecisionTypeCode, DecisionTypeName) | DecisionTypeId | Referenced by Minutes.DecisionTypeId. Default IsDelete 0. DecisionTypeId 1 is the Followup decision (the procedure that finalizes the minutes creates an Action_Item for each minute with DecisionTypeId = 1) |
| Member_Type | Member types, each with a scope: C committee role or M meeting role (step 21) | MemberTypeId | Referenced by Committee_Member and Meeting_Member. Columns added by step 21: IsReserved (bit NOT NULL, default 0) and MemberScope (char(1) NOT NULL, default 'C'). CK_Member_Type_MemberScope (C or M); CK_Member_Type_Reserved (a reserved type must have StatusId 1); unique indexes UX_Member_Type_Code on MemberTypeCode and UX_Member_Type_Name on MemberTypeName. Defaults DisplayOrder 0, IsDelete 0. Since step 72 DisplayOrder is one sequence 1..n over the whole table (committee and meeting types together) kept by the procedures, and a new MemberTypeCode is generated (MT and three digits, fn_NextMemberTypeCode) |
| State_Master | States (State_Code, State_Name) | State_Id | Referenced by Member.State_Id |
| Agenda_Status | Agenda status codes (AgendaStatusCode, AgendaStatusName) | AgendaStatusCode | Code table keyed on a varchar code (the reset procedure seeds AC "Agenda Creation", AMA "Manager Approved", ACA "Controller Approved", AMR "Manager Rejected" and more). Referenced by Agenda.AgendaStatusCode |
| Alert_Type | Alert types (AlertTypeCode, AlertTypeName, AlertTypeDescription, OrderNo, StatusId) | AlertTypeCode | Referenced by Alert_Master.AlertTypeCode and, since step 59, by Alert_User_Map.RowAlertTypeCode (FK_Alert_User_Map_RowAlertType). CreatedBy and UpdatedBy have no key. Since step 59 the type AMN "New item by another Manager" (order 12), also seeded by Reset Database |
| Source_Type | Source types (SourceTypeCode, SourceTypeName) | SourceTypeCode | PK added by BMMS-Add-PrimaryKeys.sql. No foreign key points to it: Alert_Master.SourceType holds a code but has no key to it |

Roles, the other master, is in "Users, roles and history". The masters have no foreign keys between
them, so there is no diagram for this area. The master tables Department, Designation, Roles,
Alert_Type, Decision_Type, Member_Type and Subject_Type have CreatedBy and UpdatedBy columns without
a foreign key to Users (see "Missing keys" below).

### Committees and members

```mermaid
erDiagram
    Committee ||--o{ Committee_Member : "CommitteeId"
    Member ||--o{ Committee_Member : "MemberId"
    Member_Type ||--o{ Committee_Member : "MemberTypeId"
    Designation ||--o{ Member : "DesignationId"
    State_Master ||--o{ Member : "State_Id"
```

| Table | Purpose | PK | FK out | Constraints, defaults, indexes |
|---|---|---|---|---|
| Committee | A committee or board: code, name, incorporation and cessation date, colour code, Board flag, MeetingStartNo | CommitteeId | audit keys (CreatedBy, UpdatedBy) to Users | Referenced by Agenda, Attendance, Committee_Member and Meeting. Defaults: Board 0, MeetingStartNo 1, IsDelete 0. CessationDate is varchar(50) |
| Member | A person who sits on committees or attends meetings: code, name, designation, address, state, contact fields, DOB, DOJ, relieving date, photo and resume paths | MemberId | DesignationId to Designation (ON UPDATE CASCADE), State_Id to State_Master, audit keys to Users | Referenced by Attendance, Committee_Member, Meeting (ChairmanNameId) and Meeting_Member. Default RelievingDate '' (empty string). DOB, DOJ and RelievingDate are varchar(50). SexId has no key |
| Committee_Member | A member's membership of a committee: member type, appointment date, cessation date, fee settings | CommitteeMemberId | CommitteeId to Committee (ON DELETE CASCADE), MemberId to Member (ON DELETE CASCADE), MemberTypeId to Member_Type, audit keys to Users | CessationDate is varchar(50) and NOT NULL |

### Meetings and attendance

```mermaid
erDiagram
    Committee ||--o{ Meeting : "CommitteeId"
    Member ||--o{ Meeting : "ChairmanNameId"
    Meeting ||--o{ Meeting_Member : "MeetingId"
    Member ||--o{ Meeting_Member : "MemberId"
    Member_Type ||--o{ Meeting_Member : "MemberTypeId"
    Meeting ||--o{ Attendance : "MeetingId"
    Committee ||--o{ Attendance : "CommitteeId"
    Member ||--o{ Attendance : "MemberId"
```

| Table | Purpose | PK | FK out | Constraints, defaults, indexes |
|---|---|---|---|---|
| Meeting | A meeting: number, committee, venue, place, date, time, chairman, agenda submission date, colour code, and the three status columns AgendaStatus, MinutesStatus, SubjectStatus | MeetingId | CommitteeId to Committee (ON DELETE CASCADE), ChairmanNameId to Member, audit keys to Users | Defaults: AgendaStatus 'Open', MinutesStatus 'Open', SubjectStatus 'Open', Place ''. The status columns drive the locks and the workflow (Fix script header BMMS-Fix-MeetingLocks-Step16.sql: AgendaStatus 'Open' to 'Close', MinutesStatus 'Open' to 'F' and then 'C') |
| Meeting_Member | A member tagged to one meeting with a meeting-scope member type (invitee, in attendance and the like) | MeetingMemberId | MeetingId to Meeting (ON DELETE CASCADE), MemberId to Member (ON DELETE CASCADE), MemberTypeId to Member_Type, audit keys to Users | |
| Attendance | One row per member per meeting: MemberOf, Attendance value, SittingFees | AttendanceId | MeetingId to Meeting (ON DELETE CASCADE), MemberId to Member (ON DELETE CASCADE), CommitteeId to Committee, UpdatedBy to Users | Default SittingFees 0. MemberOf = 'C' is read as the committee members in the procedures read for this chapter |

### Agenda

```mermaid
erDiagram
    Meeting ||--o{ Agenda : "MeetingId"
    Committee ||--o{ Agenda : "CommitteeId"
    Department ||--o{ Agenda : "DepartmentId"
    Subject_Type ||--o{ Agenda : "SubjectTypeId"
    Agenda_Status ||--o{ Agenda : "AgendaStatusCode"
```

| Table | Purpose | PK | FK out | Constraints, defaults, indexes |
|---|---|---|---|---|
| Agenda | An agenda item: AgendaNo, committee, meeting, department, subject type, short text, agenda text and path, proposed resolution, file path, the Manager and Controller approval columns (approver, date, comments, status), AgendaStatusCode, SubjectNo | AgendaId | MeetingId to Meeting (ON DELETE CASCADE), CommitteeId to Committee, DepartmentId to Department (ON UPDATE CASCADE), SubjectTypeId to Subject_Type (ON UPDATE CASCADE), AgendaStatusCode to Agenda_Status, MgrApprovedBy, ControllerApprovedBy, CreatedBy, UpdatedBy to Users | Referenced by Minutes. In 02-tables-columns.txt the column numbers 6 and 7 are absent (the numbering goes from 5 to 8). Since step 53 (UD1b) the column RouteNote CHAR(1) (NULL or 'N', CK_Agenda_RouteNote): 'N' = a User's new item was sent to the Controller because its department had no active Manager |

### Minutes and action items

```mermaid
erDiagram
    Agenda ||--o{ Minutes : "AgendaId"
    Decision_Type ||--o{ Minutes : "DecisionTypeId"
    Minutes ||--o{ Action_Item : "MinutesId"
    Action_Item ||--o{ ActionItem_User_Map : "ActionItemId"
    Users ||--o{ ActionItem_User_Map : "UserId"
    Action_Item ||--o{ Action_Item_Status_History : "ActionItemId"
    Users ||--o{ Action_Item_Status_History : "ActedBy"
```

| Table | Purpose | PK | FK out | Constraints, defaults, indexes |
|---|---|---|---|---|
| Minutes | The minute of one agenda item: decision type, DueDate (optional, used for a Followup decision, step 38), Directions, ActualResolution | MinutesId | AgendaId to Agenda (ON DELETE CASCADE), DecisionTypeId to Decision_Type | Default StatusId 0. CreatedBy and UpdatedBy have no key |
| Action_Item | A follow-up created when the minutes are finalized, for each minute whose DecisionTypeId is 1: ActionText, ActionStatus ('Pending' when created), IsComplied, IsConfirmed | ActionItemId | MinutesId to Minutes, UpdatedBy to Users | Defaults IsComplied 0 and IsConfirmed 0 |
| ActionItem_User_Map | The read state of an action item per user (ReadStatus, StatusId). Since step 43 it no longer decides who sees an item; a person with no row sees the item unread, and opening it creates the row | ActionItemUserMapId (constraint named PK_Alert_ActionItem_Map) | ActionItemId to Action_Item (ON DELETE CASCADE), UserId to Users | |
| Action_Item_Status_History | Step 47 (FU1): one row for each confirm and each reopen of an action item: [Action] ('Confirm' or 'Reopen'), Reason (NVARCHAR(500); NULL for Confirm, not blank for Reopen), ActedBy, ActedOn. Only inserted into; an item confirmed before step 47 has no row | StatusHistoryId (identity) | ActionItemId to Action_Item (ON DELETE CASCADE), ActedBy to Users | Two check constraints (the action is Confirm or Reopen; the reason is NULL for Confirm and not blank for Reopen); ActedOn defaults to GETDATE(); index IX_Action_Item_Status_History_ActionItemId (ActionItemId, StatusHistoryId) |

### Alerts

```mermaid
erDiagram
    Alert_Type ||--o{ Alert_Master : "AlertTypeCode"
    Alert_Master ||--o{ Alert_User_Map : "AlertId"
    Users ||--o{ Alert_User_Map : "UserId"
```

| Table | Purpose | PK | FK out | Constraints, defaults, indexes |
|---|---|---|---|---|
| Alert_Master | One alert: SourceType, SourceTypeId (the id of the agenda, committee or meeting it is about), DepartmentId, CommitteeId, DisplayText, AlertTypeCode, AlertSendOption | AlertId | AlertTypeCode to Alert_Type, CreatedBy to Users | DepartmentId and CommitteeId hold 0 for "none" in the insert statements read, and have no key (see "Missing keys") |
| Alert_User_Map | Which users receive an alert, with ReadStatus and StatusId. Since step 53 (UD1b) also HandledReason, HandledBy and HandledOn: a row marked as handled (see "Step 53 (UD1b)") | AlertUserId | AlertId to Alert_Master (ON DELETE CASCADE), UserId to Users, HandledBy to Users (FK_Alert_User_Map_HandledBy, step 53) | CK_Alert_User_Map_HandledReason (NULL, 'H', 'N' or 'M'); CK_Alert_User_Map_Handled (the three columns are all NULL or all set) |

### Settings and mail

These tables have no foreign keys to or from other tables.

| Table | Purpose | PK | Notes |
|---|---|---|---|
| App_Setting | Name and value settings (SettingCode, SettingValue, Description), for example AgendaControllerBypass and DeptNoManagerAction | SettingCode | Created by BMMS-Fix-MeetingLocks-Step16.sql (step 16). A change is written to Audit_Trail_Master with Audit_Table 'App_Setting' (Fix script header BMMS-Fix-UserHistory-Step39.sql). The rows are described in "Settings rows" |
| SysCodeSetting | Display-name lookup for status and sex values (MainCode, SubCode, DisplayName, DisplayOrder, IsActive) | SysCodeId (not an identity column) | Defaults DisplayOrder 0 and IsActive 1. The procedures read the status name with SubCode = StatusId. The reset procedure seeds the main codes Status and Sex |
| SMTP_Master | The mail server settings (server, port, user name, password, from address, Bcc, and since step 64 EnableSsl, the secure connection) | none | The only table without a primary key (see below). The Password column is varchar(max). The text of its use is in the procedures spr_GetSMTPMaster and the reset and default-setting procedures |

### Audit

| Table | Purpose | PK | FK out | Notes |
|---|---|---|---|---|
| Audit_Trail_Master | Field-level change log: Audit_Type, Audit_Table, Key_Field, Key_Value, Field_Name, Old_Value, New_Value, Update_By, Update_On | Audit_Trail_Maser_Id (spelled so in the catalog) | Update_By to Users | |
| Audit_Trail_SendMail | Mail log: Mail_To, Mail_Subject, Mail_Body_Text, Mail_Attachment_Path, Mail_Send_On, Mail_Send_By | Audit_Trail_SendMail_Id | none | PK added by BMMS-Add-PrimaryKeys.sql. Mail_Send_By has no key |
| Audit_Trail_SqlBackup | Database backup log: Backup_File_Name, User_Id, Backup_Date_Time, User_IP_Address, Server_Url | Audit_Trail_SqlBackup_Id | User_Id to Users | |
| Audit_Trial_Login | Login log (the table name is spelled Trial in the catalog): User_Id, Login_DateTime, Logout_DateTime, Login_Status, User_IP_Address, Server_Url, Login_Name | Audit_Trial_Login_Id | none | Login_Name added by step 34 (BMMS-Fix-LoginName-Step34.sql). User_Id has no key |

Since step 56 (GM1a) and step 63 (SP1) two more tables belong to this area; they are not part of the catalog export of this chapter:

| Table | Purpose | PK | FK out | Notes |
|---|---|---|---|---|
| Sign_In_Failure | One failed sign-in (step 63): SignInFailureId, FailedOn, UserId (NULL for a name that is no user), LoginName (copied from Users; "(not a user)" otherwise), ClientAddress, Kind (F wrong password, L a try while paused, U no such user) | SignInFailureId | none (a failure never blocks User Delete) | Index on FailedOn. Rows older than LogRetentionDays are deleted by spr_RecordSignInFailure |
| Governance_Change_Log | The governance change log: GovChangeId, ChangedOn, EffectiveOn (date), ChangedBy, ChangeType (UA, RC, HC, DA, DR, RP, UV, UD, UX, KA, KD, ST; a check constraint), UserId, UserLogin, UserName, DepartmentId, DepartmentName, SettingCode, OldId, NewId, OldValue, NewValue, Source | GovChangeId (identity), PK_Governance_Change_Log | ChangedBy to Users (FK_Governance_Change_Log_ChangedBy) | Indexes IX_Governance_Change_Log_EffectiveOn and IX_Governance_Change_Log_UserId. UserId and DepartmentId have no key, so the rows about a deleted user stay. Source is the procedure that wrote the row, 'History' or 'AuditTrail' (back-fill). DENY INSERT, UPDATE and DELETE to public: only the procedures write it, inside their transaction. See "Step 56 (GM1a)" |

The audit tables hold no foreign key to each other. The one other table in the catalog is
`sysdiagrams`, the database-diagram table of SQL Server Management Studio: PK diagram_id and a unique
key UK_principal_name on (principal_id, name). No procedure read for this chapter uses it.

### Keys that cross areas

- The audit keys to Users (CreatedBy, UpdatedBy, ClosedBy, ManagerId) tie every area to the users
  area.
- Meeting.ChairmanNameId, Attendance.MemberId and Meeting_Member.MemberId tie the meeting area to
  Member (committees and members area); Attendance.CommitteeId and Meeting.CommitteeId tie it to
  Committee.
- Agenda.MeetingId, CommitteeId and DepartmentId tie the agenda area to the meeting, committee and
  users/masters areas; Minutes.AgendaId ties minutes to Agenda.
- Alert_Master.SourceTypeId (the id of an agenda, committee or meeting), DepartmentId and CommitteeId
  point to those rows without a key.

### Delete and update actions

Eleven foreign keys have ON DELETE CASCADE (03-keys.txt; from step 47 a twelfth, Action_Item_Status_History to
Action_Item, so the history rows go with their item): ActionItem_User_Map to Action_Item,
Agenda to Meeting, Alert_User_Map to Alert_Master, Attendance to Meeting and to Member,
Committee_Member to Committee and to Member, Meeting to Committee, Meeting_Member to Meeting and to
Member, and Minutes to Agenda. All other foreign keys have no delete action, so a parent row cannot
be deleted while a child row points to it; the delete procedures check or remove the child rows
themselves (Fix script headers BMMS-Add-ForeignKeys-Step3.sql and -Step4.sql). The keys from Agenda to
Department and Subject_Type, from Member to Designation, and from Users to Department, Designation
and Roles also have ON UPDATE CASCADE.

### Tables without a primary key, and columns without a foreign key

Tables with no primary key today (03-keys.txt): one, SMTP_Master. Source_Type and
Audit_Trail_SendMail had none until BMMS-Add-PrimaryKeys.sql added them; the catalog shows both now
have one. The old notes also list SMTP_Master as keyless; the catalog confirms it.

Columns that look like keys but have no foreign key in the catalog (checked one by one against
03-keys.txt):

| Column | Catalog today | Why, where a script says so |
|---|---|---|
| Minutes.CreatedBy, Minutes.UpdatedBy | No key | BMMS-Add-ForeignKeys-Step5.sql header: two procedures insert Minutes rows with CreatedBy = 1 and UpdatedBy = 1 hard-coded, and user 1 does not exist in the live data; "Logged as a defect; not changed here" |
| Users.CreatedBy | No key | Same header: 2 rows hold 1 (seed data) and user 1 does not exist |
| CreatedBy, UpdatedBy of Department, Designation, Roles, Alert_Type, Decision_Type, Member_Type, Subject_Type | No key | Same header: seed rows hold 1, and a key back to Users would make a circle that the reset procedure cannot delete its way out of |
| Audit_Trial_Login.User_Id, Audit_Trail_SendMail.Mail_Send_By | No key | Same header: they hold ids of users deleted long ago (login and mail history) |
| Alert_Master.DepartmentId, Alert_Master.CommitteeId | No key | Same header: 0 is stored for "none" |
| Alert_Master.SourceTypeId, Alert_Master.SourceType | No key | The id refers to an agenda, committee or meeting depending on SourceType (insert statements in the alert procedures); no script adds a key and none to Source_Type exists |
| Member.SexId | No key | No Fix script read states a reason. The old notes say it holds a SysCodeSetting id [[CONFIRM: what Member.SexId stores; read the member procedures and the Member page code]] |
| StatusId columns (for example Member.StatusId, Meeting_Member.StatusId, Committee.StatusId) | No key | The procedures read the name from SysCodeSetting with SubCode = StatusId, which has no unique key on SubCode |

Keys that the older notes and script headers list as missing and that the catalog now shows as
present: Agenda.MgrApprovedBy and Agenda.ControllerApprovedBy (FK_Agenda_MgrApprovedBy and
FK_Agenda_ControllerApprovedBy, added by BMMS-Add-ForeignKeys-Step5.sql although the headers of the
earlier scripts say they were left without a key), Alert_User_Map.UserId (FK_Alert_User_Map_Users,
same script), and Users.ManagerId (FK_Users_ManagerId, BMMS-Add-ForeignKeys-Step4.sql).

### Which script added a key or table

The script headers use their own "step" numbers for the key series ("Critical fix #5, step N"),
which are not the numbered database steps; the file names are given here.

| Object | Added by | Header says |
|---|---|---|
| Source_Type and Audit_Trail_SendMail primary keys | Database/BMMS-Add-PrimaryKeys.sql | "Critical fix #6: add primary keys to the two tables that have none" |
| FK_Agenda_Committee, FK_Attendance_Committee | Database/BMMS-Add-ForeignKeys-Safe.sql | "Critical fix #5, step 2" |
| FK_Action_Item_Minutes, FK_ActionItem_User_Map_Users, FK_Meeting_Chairman, FK_Member_State_Master | Database/BMMS-Add-ForeignKeys-Step3.sql (run BMMS-Fix-FK-Procedures.sql first) | "Critical fix #5, step 4" |
| FK_Users_ManagerId | Database/BMMS-Add-ForeignKeys-Step4.sql | "Critical fix #5, step 5" |
| 21 keys to Users.UserId (the audit columns of Agenda, Meeting, Committee, Committee_Member, Meeting_Member, Member, Attendance, Action_Item, Alert_Master, Alert_User_Map, Audit_Trail_Master, Audit_Trail_SqlBackup and Users.UpdatedBy) | Database/BMMS-Add-ForeignKeys-Step5.sql (run BMMS-Fix-UserDelete-Procedure.sql first) | "Critical fix #5, step 7" |
| Users.AccountStatus (NOT NULL, default 1, check 0 or 1) | Database/BMMS-Fix-UserStatus-Stage2a.sql | "Users.AccountStatus NOT NULL, DEFAULT 1 ..., CHECK IN (0, 1)" |
| Users.IsSystem | Database/BMMS-Fix-SystemAccount-Stage3.sql | adds the bit column with default 0 |
| App_Setting table | Database/BMMS-Fix-MeetingLocks-Step16.sql (step 16) | creates the table |
| Member_Type.IsReserved, MemberScope, the two checks and the two unique indexes | Database/BMMS-Fix-MemberTypes-Step21.sql (step 21) | "Table Member_Type, new columns" |
| Audit_Trial_Login.Login_Name | Database/BMMS-Fix-LoginName-Step34.sql (step 34) | adds the column |
| User_Role and User_Department with their checks, defaults and indexes | Database/BMMS-Fix-UserHistory-Step39.sql (step 39, UD1a) | "Role and department history" |
| IX_Users_DepartmentId and IX_Users_DesignationId on Users | Database/BMMS-Fix-InactiveInUse-Step74.sql (step 74, SX11) | "two indexes so that the locked reads take the rows of one department or designation only"; see "Step 74 (SX11)" |
| Three nonclustered indexes on Alert_User_Map, Alert_Master and Agenda | Database/BMMS-Fix-Indexes-Step50.sql (step 50, UN6e) | "Indexes for the Dashboard lists"; see "Indexes added by step 50" below |
| Alert_User_Map.HandledReason, HandledBy, HandledOn with their two checks and the key FK_Alert_User_Map_HandledBy (the 31st key to Users); Agenda.RouteNote with its check | Database/BMMS-Fix-DepartmentApprovers-Step53.sql (step 53, UD1b); kept by its Rollback | see "Step 53 (UD1b)" |

The keys on the master and code tables (for example Agenda to Agenda_Status, Users to Department,
Minutes to Agenda) are not added by any script read for this chapter; they come from the original
database design. [[CONFIRM: that these keys belong to the original database; no script or history
for them was read]]

### Indexes added by step 50 (UN6e)

Before step 50 these tables had only their clustered primary keys: Alert_User_Map, Alert_Master, ActionItem_User_Map, Agenda,
Minutes, Meeting, Users and Action_Item. Two indexes already served the latest-row reads:
IX_Action_Item_Status_History_ActionItemId (ActionItemId, StatusHistoryId; step 47; fn_FollowupStatusLatest,
fn_DashboardActionItemScope, spr_GetFollowupList) and IX_User_Department_UserId (UserId, EffectiveFrom; step 39;
fn_UserDepartmentScope). Neither got a new index.

Step 50 adds three nonclustered indexes and changes no primary key, table, procedure or function. Nothing in a procedure text
changes, so there is no procedure marker; one marker per index in BMMS-Check-InstalledSteps.sql (name, table, key and included
columns in order) is present only when the index has exactly that definition.

| Index | Key and included columns | Serves | Reads of its table, before to after (worst role) |
|---|---|---|---|
| IX_Alert_User_Map_UserId_StatusId | (UserId, StatusId) INCLUDE (ReadStatus, AlertId) | fn_DashboardAlerts (step 43), fn_AgendaWaitingFor (step 44) | Alerts 102 to 30 (every role); My approvals and Meetings, Manager, 553 to 73 |
| IX_Alert_Master_SourceType_SourceTypeId | (SourceType, SourceTypeId) | spr_GetDashboardApprovals, fn_AgendaWaitingFor (step 44) | My approvals, Manager, 414 to 42; Meetings, Manager, 352 to 32 |
| IX_Agenda_MeetingId | (MeetingId) INCLUDE (DepartmentId, AgendaStatusCode) | spr_GetDashboardMeetings, spr_GetDashboardSummary (steps 42, 45) | Meetings, Manager, 6,229 to 315, User 6,136 to 222; Summary 93 to 7 |

How they were chosen. Logical reads (SET STATISTICS IO) of the Dashboard procedures and spr_GetFollowupList, as a Controller, a
Manager and a User, on a copy of BMMS_Test filled to about one year of use (317 meetings, 1,570 agenda items, 1,380 minutes, 455
action items, 1,914 alerts, 10,634 Alert_User_Map rows), one candidate at a time after a warm-up. Rule: a candidate is kept when
it at least halves the reads of its table in a path the Dashboard or the Followup page calls. Total reads with the three kept:
Meetings Manager 7,577 to 863, User 6,536 to 622; My approvals Manager 1,171 to 319; Alerts 381 to 309; Summary 177 to 91; the
other calls unchanged.

Measured and not kept (no index made):

| Candidate | Why dropped |
|---|---|
| Agenda (AgendaStatusCode) INCLUDE (MeetingId, DepartmentId) | Alone 6,229 to 576; with the three kept, no change |
| ActionItem_User_Map (UserId) | Serves procedures that are not a Dashboard path (spr_UpdateActionItemByUserId, spr_DeleteUserByUserId); 7 to 2 |
| ActionItem_User_Map (ActionItemId, UserId) INCLUDE (ReadStatus) | Worse: Controller 7 to 681 |
| Minutes (AgendaId) | Worse: 26 to 749 (the Followup list) |
| Meeting (MeetingDate) | 242 to 237 (fn_MeetingDashboardState reads every meeting) |
| Users (ManagerId) | No change |
| Action_Item (MinutesId) | Worse: 67 to 3,897 |

Scripts. BMMS-Fix-Indexes-Step50.sql stops, creating nothing, when an index of the same name on that table has another
definition (key columns and their order, included columns, unique, filtered, clustered, disabled; the script never drops it) or
when another index on that table has the same first key column; a second gate (a temporary table) lets the creates run only when
those checks ran to their end. An index already there with the same definition is left alone ("already present"), so the Fix is
re-runnable. It stops unless step 49 is installed, uses no ONLINE option, compression or filter (Express, compatibility level
100) and changes no data. BMMS-Rollback-Indexes-Step50.sql drops the three, each only when it has the step 50 definition (it
refuses otherwise and drops nothing); a second run is skipped. BMMS-Test-Indexes-Step50.sql (BMMS_Test only, read only) has 9
numbered checks: each index with exactly its definition, no other index on its table with the same first key column, the
clustered primary keys of the three tables unchanged. Re-running an earlier step's Fix script does not remove the indexes.

Drawn from: Database/BMMS-Fix-Indexes-Step50.sql (header and first part), BMMS-Check-InstalledSteps.sql (diff), Database/README.md
(section Step UN6e). The Rollback and Test scripts were not read line by line.

### UD1a statements in Documents/Data-Flow/00-Notation.md, checked against the catalog

The statements in the notation file about User_Role and User_Department (written by the user save,
a role history row that closes the old row and opens the new one, department history rows with a
home department) match the catalog: both tables exist with EffectiveFrom, EffectiveTo, ClosedOn,
ClosedBy, CloseReason (and IsHome on User_Department), CK_User_Role_Closed and
CK_User_Department_Closed allow the closing values R, D and C, and the filtered unique indexes allow
one open role per user and one open home department per user. No correction was needed in that file.

## Stored procedures and functions

The BMMS_Test catalog export of 2026-11-29 holds 203 stored procedures, 5 scalar functions, 27 inline
table-valued functions and 11 views (catalog.txt). The part 1 and part 2 lists below were written
before that export and were not re-baselined against it. This section lists them in two parts. Part 1 covers
login and session, users and roles, the user-protection functions, the masters, settings, SMTP, Reset
Database and backup, and the audit trail. Part 2 (from "Part 2: agenda, meetings, minutes, action items,
alerts and reports") covers agenda entry and routing, approval, agenda finalisation, meeting, meeting
members, attendance, chairman, minutes, action items and follow-up, alerts and the dashboard, reports,
the views and functions not covered by part 1, and the cross-check between the code and the catalog.

### How procedures are named

| Prefix or pattern | Meaning (as the catalog shows it) |
|---|---|
| `spr_AddEdit<Thing>` | Insert or update. Most take `@Code` with the value 'Save' or 'Update' (read in spr_AddEditCommittee, spr_AddEditDecisionType, spr_AddEditMember, spr_AddEditUser) |
| `spr_Delete<Thing>By<Key>` | Delete one row, after a check of the rows that point to it |
| `spr_Get<Thing>`, `spr_Get<Thing>By<Key>` | Read; no INSERT, UPDATE or DELETE in the text |
| `spr_GetNext<Thing>Code` | The next code for a master (for example C01 for a committee, D001 for a department, M001 for a member, as the text of the procedure builds it) |
| `spr_Set<Thing>`, `spr_Update<Thing>`, `spr_Record<Thing>`, `spr_Check<Thing>` | Change a setting or a status, write an audit row, check a condition without changing anything |
| `spr_sys_<Thing>` | System procedures run by an Admin or by script: spr_sys_ResetDatabase and spr_sys_SetSmtpDefault |
| `fn_<Thing>` | Functions called from inside procedures |
| `View_<Thing>` | Views that join the tables for the lists and reports |
| `sp_*diagram*`, `fn_diagramobjects` | SQL Server Management Studio database-diagram objects (they read and write sysdiagrams) |

One procedure, `dbo.GetCommitteeMemberByMeetingId`, has no prefix; it is described with the committee
members below.

### How the data layer calls them

The data layer is the project BMMSDAL, one class per area named after the area (UserDB,
CommitteeDB, DepartmentDB and so on; AuditTrail_DB for the audit trail). A method builds an array of
SqlParameter and calls one of two helpers in BMMSDAL/CommonDB.cs, each with the procedure name as a
string (CommandType StoredProcedure):

- `CommonDB.GetDataTable(name, parameters)` runs the procedure and fills a DataTable with the rows it
  returns.
- `CommonDB.ExecuteProcedure(name, parameters)` runs it with ExecuteNonQuery and returns the row count.

Both open a connection from `ConnectDB.GetConnectionString()` and close it afterwards (the connection
string itself is not in this chapter). The business layer (BMMSBAL, classes named `<Area>Mgr`) calls the
data layer. Two exceptions are in the code read for this part: `UtilitiesDB.ResetDatabase` builds its
own command with a 300-second timeout, and spr_SaveSendMail is called from BMMSBAL/Common.cs, not from
BMMSDAL. A few procedures also have OUTPUT parameters next to the result row (@OutResult and @OutReason
on spr_AddEditUser, spr_SetUserStatusByUserId and spr_ResetPasswordByUserId, plus @OutReasonDetail on
spr_DeleteUserByUserId, @Result and @Reason on spr_sys_ResetDatabase and spr_sys_SetSmtpDefault); the
data-layer methods read the row.

### The Result contract in one sentence

A procedure that can refuse a request returns one row with the columns Result (1 done, 0 not done),
Reason (0 when nothing refused, otherwise a code) and ReasonDetail (text, often empty); the data layer
hands that row to the page as a DataTable. The codes and the wording are in the section "Result,
Reason and ReasonDetail" and "Reason codes", and are not repeated here.

### How to read the tables

- Data layer: the class and method in BMMSDAL that name the procedure (Grep of BMMSDAL/*.cs). "Not
  called from the code" means no BMMSDAL, BMMSBAL or page file names it.
- Writes: tables with an INSERT, UPDATE or DELETE in the procedure text in 01-modules.sql.txt. "none"
  means the text has none.
- Returns: "Full" is Result, Reason and ReasonDetail; "Result" is the column Result only (1 done,
  0 blocked); "No" is rows of data, or nothing.
- Step: the numbered database step that last replaced the procedure, from the marker in its text (the
  marker names are listed in Database/BMMS-Check-InstalledSteps.sql); "baseline" when the text carries
  no marker and the catalog shows the modified date of the first import (2026-10-01). Markers of
  earlier stages are read as: UserProtection-Stage1 is step 13, UserStatus-Stage2a is step 14,
  UserStatus2b-Step17 is step 17, SystemAccount3-Step18 is step 18.

The step column shows what BMMS_Test holds. A later re-run of an earlier script can replace a
procedure; the installed database may differ (see "Source of this chapter").

### Login and session

The application checks the password in C#, not in SQL: spr_GetUserByLoginName looks the user up by
login name (a case-sensitive comparison) and ignores its @Password, @User_IP_Address and @Server_Url
parameters (header of the procedure, step 1). After the password is verified, the application calls
spr_RecordLoginByUserId. The login log table is Audit_Trial_Login.

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetUserByLoginName | UserDB.GetUserByLoginName | none | No (the user row with DesignationName, RoleCode and RoleName; since step 63 also IsLocked, 1 while LockedUntil is later than now) | 1, 63 |
| spr_RecordLoginByUserId | UserDB.RecordLogin (UserMgr.RecordLogin returns true on Result 1) | Audit_Trial_Login (UPDATE every earlier row of the user to status 'C', INSERT one open row 'O' with the login name); since step 63 Users (FailedSignInCount 0, an ended pause cleared), read under UPDLOCK, HOLDLOCK: while a pause lasts it writes only one Sign_In_Failure row of kind L | Since step 63 one row: Result (1 written, 0 paused) | 34, 63 |
| spr_RecordSignInFailure(@UserId, @ClientAddress) | UserDB.RecordSignInFailure, UserMgr.RecordSignInFailure | Sign_In_Failure (INSERT; DELETE of rows older than LogRetentionDays); Users (FailedSignInCount, LockedUntil); Audit_Trail_Master (one row Users / SignInLock when a pause starts) | One row: Kind, IsLocked | 63 |
| spr_SetMustChangePassword(@UserId) | UserDB.SetMustChangePassword, UserMgr.SetMustChangePassword | Users (MustChangePassword 1) | No row | 63 |
| spr_AddEditAuditTrialLogin | UtilitiesDB.AddEditAuditTrialLogin | Audit_Trial_Login (UPDATE: closes the open rows of the user, sets Logout_DateTime) | No | baseline |
| spr_GetUserStatusByUserId | UserDB.GetUserStatusByUserId | none | No (AccountStatus; the header says it is read on every page request; since step 51 the page-access module reads spr_GetUserAccessState instead, and ResetPassword.aspx used this one until step 55, when the page began to read spr_GetResetPasswordMail instead; since step 55 only the wrappers UserMgr.GetUserStatusByUserId and UserDB.GetUserStatusByUserId name it and no .cs file calls the wrapper) | 14 |
| spr_GetUserAccessState | UserDB.GetUserAccessState, UserMgr.GetUserAccessState (class UserAccessState) | none | No: no row when the user is not in View_Users; otherwise one row: UserId, RoleCode, RoleName, AccountStatus, IsSystem, DepartmentSet and, since step 63, MustChangePassword and SignInStamp at the end (Users.DepartmentId, a vertical bar, the open User_Department rows by DepartmentId, comma separated, the home row marked "h"; example: department 4 as home, rows 4 and 5, gives 4, bar, 4h,5; digits, the bar, commas and "h" only). No password, no e-mail. Parameter @UserId INT | 51 |

Step 51 (RA1d) adds spr_GetUserAccessState only: no table, view, index or data changes, and nothing is granted (the
application login holds EXECUTE on the schema dbo). It is read at sign-in (Default.aspx) and on every signed-in page request
(PageAccessModule), and the answer is compared with what the session took at sign-in (chapter 08, "Page access"). It needs
steps 18 (View_Users.IsSystem), 39 (User_Department, marker UserHistory-Step39) and 40 (marker RoleAccess-Step40) and stops
without them; the marker is SessionCheck-Step51, and BMMS-Check-InstalledSteps.sql has one row for it. No earlier script
contains the procedure, so a re-run of an earlier step leaves step 51 Installed. The build of step RA1d needs step 51:
without it every signed-in request fails closed. BMMS-Rollback-SessionCheck-Step51.sql drops the procedure and refuses when it
is not installed; roll back the build first. The Test script BMMS-Test-SessionCheck-Step51.sql has 18 numbered checks.

### Step 52 (MR1): a Manager stays needed while items routed to him wait

Step 52 replaces four objects: fn_ManagerReleaseRefusal, spr_AddEditUser, spr_SetUserStatusByUserId (all from step 39) and
spr_UpdateAgendaByAgendaId (step 44). No table, column, index or data changes; nothing is granted. Marker
ManagerRelease-Step52 (four markers in BMMS-Check-InstalledSteps.sql). It needs steps 39, 44 and 51 and stops without them,
and for a database not named like BMMS%.

- Rule 12, the personal part: fn_ManagerReleaseRefusal no longer keeps its own copy of the routing condition. It reads
  fn_AgendaWaitingFor (the one rule of who may decide an item) for items at AC that the Manager may approve on a meeting whose
  agenda is still open, and counts them as Kind 'P' (open: the meeting date has not passed, or the meeting has no date) and
  Kind 'Q' (past: the meeting date has passed and the agenda was never finalized). Kind 'D' (the department part: last active
  Manager of a department with items waiting) and the parameters are unchanged.
- Reason 24 now carries ReasonDetail `open:<n>|past:<n>|<department part>`; the department part is empty or reads as in step 39
  ('last active Manager of' the department names with their counts).
- spr_AddEditUser (role change away from Manager, department removal) and, new, spr_SetUserStatusByUserId (Deactivate of an
  active Manager, under the same lock) refuse with Reason 24 and that detail. Before step 52 Deactivate had no such check.
- spr_UpdateAgendaByAgendaId: a Manager's approve or reject is refused with Reason 28 when fn_AgendaWaitingFor gives DateOpen 0
  for the item (the meeting date has passed). It is checked after Reason 14, so a Manager to whom the item is not routed still
  gets 14. Nothing is saved and no alert row is written. The Controller branch is unchanged: a Controller may still reject at AC
  and AMA after the meeting date (Agenda Finalization rejects every item not yet approved). The THROW of the CATCH block is kept.
- The date is the database server's date (CAST(GETDATE() AS DATE)); on Azure SQL Database that is UTC (Known item in
  Database/README.md).
- The Fix script was built from the four texts as installed and stops, changing nothing, when one is neither that text nor
  already the step 52 text (SHA-1 of the text without carriage returns). BMMS-Rollback-ManagerRelease-Step52.sql puts the four
  texts of steps 39 and 44 back letter for letter (SHA-1 compared) and refuses when step 52 is not installed; roll back the build
  first.
- Re-run rule: the Fix scripts of steps 39 and 44 now stop while step 52 is installed. Re-running a Fix script of another step
  that holds one of the four objects (2, 3, 6, 10, 13, 14, 16, 17, 18, 20, 21, 29, 30, 31, 35, 42) brings back an older text:
  step 52 then reads Partly; run step 52 again. The step 44 Fix script did not stop before this guard (its text check accepts any
  text carrying its own marker); a re-run on BMMS_Test put step 44 texts back and was repaired (see 10-Testing-and-Release). An
  audit of every Fix script's re-run guard is a backlog item before an install-all script (Database/README.md, Known items).
- Test script BMMS-Test-ManagerRelease-Step52.sql: 28 numbered checks on BMMS_Test, in one transaction rolled back.

### Step 53 (UD1b): any Manager of the item's department approves

Step 53 creates two objects, replaces 18, adds four columns and one key, and back-fills alert rows. Marker
DepartmentApprovers-Step53 (21 markers in BMMS-Check-InstalledSteps.sql: the 20 objects and one for the columns). It needs
steps 39, 44 and 52 and stops without them, and for a database not named like BMMS%. Nothing is granted. Written for
compatibility level 100.

| Object | New or replaced (earlier step) | What changed |
|---|---|---|
| fn_DepartmentManagers(@DepartmentId) | New | The one definition of "active Manager of department D": the current role in Users is Manager, the account is active and not the system account, and an open User_Department row (EffectiveTo NULL) for the department; a user with no User_Department row at all counts as mapped to Users.DepartmentId (the rule of step 39) |
| spr_SetManagerAlertRows | New, internal | Refuses a direct call (@@NESTLEVEL 1) and an acting user who is unknown or inactive (the protected system account is allowed). @Release 0: gives each Manager of the item's department (the creator left out) who has no row on the item's alert one unread row, and opens his own 'N' or 'M' row again; an 'H' row never. @Release 1: marks the @UserId's unmarked rows on the alerts of items at AC (of @DepartmentId when given) 'N' with HandledBy the acting user |
| fn_AgendaRoute(@UserId, @DepartmentId) | Replaced (20) | Order: I (Reporting Person set but inactive), C (Reporting Person an active Controller), M (the department has an active Manager other than the creator), then by the setting DeptNoManagerAction: 'controller' gives C with RouteNote 'N', otherwise R. Extra columns DepartmentManagers, RouteNote, DepartmentName |
| fn_AgendaWaitingFor | Replaced (44) | A Manager may decide an item at AC when he is an active Manager of its department (fn_DepartmentManagers) and not its creator; the Reporting Person (Users.ManagerId) and the alert rows no longer decide. The Controller rule, columns and parameters are unchanged |
| fn_ManagerReleaseRefusal | Replaced (52) | A Manager is stopped only by the items on open agendas that no other Manager of the department could decide; Kinds 'P', 'Q' and 'D' as before; @Personal no longer changes the result |
| fn_DashboardAlerts | Replaced (43) | Lists a marked row whatever the alert type; EventOn and the acting person of a marked row are HandledOn and HandledBy; extra columns HandledReason, HandledOn, HandledByName, HandledByLogin |
| spr_GetDashboardAlerts, spr_GetAlertCount | Replaced (43) | A marked row is listed under All (@Mode 'A') only, and is never counted as unread; the four handled columns are returned after the others |
| spr_GetAlertMailId | Replaced (43) | AMA and AMR also go to the other active Managers of the item's department (the Manager who decided is left out); ACA and ACR leave out marked rows; the Admin role is never in a list |
| spr_GetAgendaUpdateMailId | Replaced (37, 43) | Marked rows are left out |
| spr_GetAgendaCreationMailId(@UserId, @DepartmentId = NULL) | Replaced (20) | The route of fn_AgendaRoute for the department; route M returns every active Manager of the department other than the creator, route C the active Controllers, routes I and R none; extra columns DepartmentManagers, RouteNote, DepartmentName |
| spr_RerouteWaitingAgendas | Replaced (20) | Only its call of fn_AgendaRoute (two parameters) |
| spr_AddEditCommittee, spr_AddEditMeeting | Replaced (18, 24; again in 55) | The alerts CC, CU, MC and MU no longer go to users of the Admin role; since step 55 the rows come from fn_FunctionalUsers (see "Step 55 (IU1)") |
| spr_AddEditAgenda | Replaced (37) | The route is fn_AgendaRoute for the item's department; route R is refused with Reason 29; route C by the setting is saved with Agenda.RouteNote 'N' and returns ReasonDetail 'SentToController'; route M writes the rows through spr_SetManagerAlertRows; no Admin row. The refresh of an Update leaves marked rows and rows of inactive users as they are |
| spr_AddEditAgendaByManager, spr_AddEditAgendaByController | Replaced (37) | No Admin row; the same refresh rule. An Update by the Controller that moves an item waiting at AC to another department gives every active Manager of the new department his row and marks the unmarked rows of Managers who are not Managers of the new department 'M' (HandledBy the Controller); a move back opens those rows again |
| spr_UpdateAgendaByAgendaId | Replaced (52) | The checks and their order are unchanged (12, 8, 4, 5, 14, 28). When a Manager approves or rejects, the other Managers' unmarked rows on the item's alert are marked 'H' (HandledBy the deciding Manager, HandledOn now, read) in the same transaction; the item is locked first, so the first decision wins and a second Manager gets Reason 14. A marked row is never made unread again. No Admin row |
| spr_AddEditUser, spr_SetUserStatusByUserId | Replaced (52) | When rule 12 allows a role change away from Manager, a Deactivate or a removed department, the Manager's unmarked rows on items at AC of the departments he leaves are marked 'N' (spr_SetManagerAlertRows, @Release 1) and the success detail ends with `\|Released:<n>:<departments>`; a new Manager, an added department, a role changed to Manager and Activate give him his rows (his own 'N' or 'M' row is opened again) |

- New columns (kept by the Rollback): Alert_User_Map.HandledReason CHAR(1) ('H' another Manager of the department decided the
  item, 'N' no longer Manager of the item's department, 'M' the Controller moved the item to another department), HandledBy INT
  (key FK_Alert_User_Map_HandledBy to Users: the 31st key to Users), HandledOn DATETIME; the checks CK_Alert_User_Map_HandledReason
  and CK_Alert_User_Map_Handled (the three are set together); Agenda.RouteNote CHAR(1) with CK_Agenda_RouteNote ('N' only). StatusId
  keeps its meaning (removed from my list). A user who handled a row cannot be deleted (the delete procedure's safe refusal).
- Reason 29 is new (Reason 11 and 15 are unchanged); Reason 24 keeps its detail and message, but is raised only for the items no
  other Manager of the department could decide.
- Back-fill in the Fix: items at AC on a meeting whose agenda is open and whose date is today or later (or not set) that have an
  alert: each Manager of the department without a row gets an unread row (a second run adds nothing). It prints the counts and the
  number of those items that have no alert (reported only, nothing created). It runs as the first active Admin other than the
  system account; with none it does not run and the closing line says so (an error, so the run cannot be mistaken for a complete one).
- The Fix was built from the 18 texts as installed (identical in BMMS_Test and BMMS_Quality on 2026-11-23; SHA-1 of the text without
  carriage returns) and stops, changing nothing, when one is neither that text nor already the step 53 text.
- Rollback: BMMS-Rollback-DepartmentApprovers-Step53.sql puts the 18 texts back letter for letter (SHA-1 compared) and drops
  fn_DepartmentManagers and spr_SetManagerAlertRows; it keeps the columns, their checks, the key and the rows. The older texts read
  a marked row as an ordinary row, so it ends with two counts: the alert rows of items at AC held by active Managers who are not
  Managers of the item's department (each lets that Manager decide the item again under the step 20 rule), and the items at AC that
  no active Manager could decide (only the Controller can reject them). The Check script then reads step 53 at 1 of 21.
- Re-run rule: the Fix scripts of steps 20, 24, 36, 37, 43 and 52 and the Rollback scripts of steps 36, 37, 39, 43, 44 and 52 stop
  while step 53 is installed. A re-run of the Fix script of 13, 16, 17, 18, 31 or 35 brings back an older text: step 53 reads Partly;
  run step 53 again.
- Test script BMMS-Test-DepartmentApprovers-Step53.sql: 70 numbered checks on BMMS_Test, in one transaction rolled back (made-up
  data with the prefix ZZ53; every identity counter put back). The older Test scripts follow step 53 (their step 53 expectations;
  Tests 16, 31, 36 and 37 date their one meeting 10 days ahead).
- Known items of step 53 (races, the Rollback's second count in a PRINT) are in Database/README.md, not here.

### Step 54 (UD1c): a Manager's departments, the Reporting Person list, the reports by the acting user

Step 54 (BMMS-Fix-ManagerScope-Step54.sql, marker ManagerScope-Step54) creates seven objects and replaces three; it needs
steps 33, 39, 52 and 53. A Manager's departments are one rule in one function: every department D of which the user is an
active Manager by fn_DepartmentManagers(D) of step 53.

| Object | Kind | What it does |
|---|---|---|
| fn_ManagerDepartments(@UserId) | Inline table function | The DepartmentId of every department of which the user is an active Manager; inactive departments included (callers decide); no rows for a user who is not an active Manager |
| fn_ReportingPersonAllowed(@DepartmentId, @UserId) | Inline table function | The UserId of every active Controller (not the system account) and every active Manager of the department (fn_DepartmentManagers), each without the user himself |
| spr_GetManagerDepartments(@ActingUserId; OUTPUT @Result, @Reason) | Procedure, read only | DepartmentId, DepartmentName, IsHome, IsActive of the acting Manager's departments, home first, then by name. Reason 8: acting user missing, inactive or the system account; Reason 4: not a Manager; then no rows |
| spr_GetReportingPersonList(@ActingUserId, @DepartmentId, @UserId, @CurrentManagerId; OUTPUT @Result, @Reason) | Procedure, read only | UserId, UserName, LoginName, AccountStatus, RoleCode, Allowed: the allowed rows (Allowed 1) and the current Reporting Person with Allowed 0 when outside them. Reason 8: acting user missing or inactive; Reason 4: not an Admin. Replaces the call of spr_GetMgrControllerByDeptId |
| spr_GetAgendaReport(@ActingUserId, @CommitteeId, @DepartmentId, @MeetingNoSearch, @MeetingId, @FromMeetingId, @ToMeetingId, @SubjectNoSearch, @FromSubjectNo, @ToSubjectNo, @OrderBy; OUTPUT @Result, @Reason; since step 73 also @SortBy after @OrderBy) | Procedure, read only | Since step 73 the filter and the order are those of "Step 73 (SX9)". Until step 73: the approved items (AgendaStatusCode 'ACA') of View_Agenda for Agenda Summary and Agenda Details, in the filters and order the code built before (@OrderBy 1 committee, meeting, subject number; 2 department, meeting, subject number). Controller: every department; Manager: his departments, and a department outside them is Reason 4. Reason 8 as above; another role Reason 4 |
| spr_GetMinutesReportByUser(the same without @OrderBy) | Procedure, read only | The rows of spr_GetMinutesReport (finalized or confirmed minutes, View_Minute) limited the same way, for the Manager's Minutes and for Minutes Extract (Controller and Manager). Since step 73 only items with AgendaStatusCode 'ACA' and a Subject No, see "Step 73 (SX9)" |
| spr_GetReportSubjectNos(@ActingUserId, @MeetingId, @DepartmentId; OUTPUT @Result, @Reason) | Procedure, read only | The View_Minute rows (StatusId 1) of the meeting for the From / To subject number lists; controller and mgmt: every department; Manager: his departments (-1 = all of them; a department outside them Reason 4) |

Replaced (each keeps the marker of its earlier step and adds ManagerScope-Step54): spr_GetAgendaByMeetingIdDeptId (step 33; a
Manager's list now holds the items of fn_ManagerDepartments and the items he entered; a new optional last parameter
@DepartmentId, 0 or less = all, narrows it to one department); spr_AddEditAgendaByManager (step 53; a new item only in an active
department of his, an Update only of an item he entered or of one of his departments, otherwise Reason 30 and nothing saved; the new
item's alert also goes to the other active Managers of the department by fn_DepartmentManagers, the creator included; since step 59 the
creator is left out and the other Managers' rows are marked AMN, see "Step 59 (UD1d)"); spr_AddEditUser (step 53; the
Reporting Person must be one of fn_ReportingPersonAllowed for the user's department, otherwise Reason 31, on Create and on every
Update; none stays allowed).

Kept unchanged: spr_GetMgrControllerByDeptId (no longer called), spr_GetMinutesReport (no longer called), spr_GetMinutesByMeetingId,
spr_GetMinutesReportMeetings, fn_UserDepartmentScope (the Dashboard; for every active Manager it gives the departments of
fn_ManagerDepartments, proved by check 6 of the Test script).

- Reasons 30 and 31 are new; see "Reason codes". No new table, column or key (the keys to Users stay 31).
- The Fix was built from the three texts as installed (identical in BMMS_Test and BMMS_Quality on 2026-11-24; SHA-1 of the text
  without carriage returns) and stops, changing nothing, when one is neither that text nor already the step 54 text; it can be
  run again. Guards: the database name like BMMS% and steps 33, 39, 52 and 53.
- Rollback: BMMS-Rollback-ManagerScope-Step54.sql puts the three texts back letter for letter (SHA-1 compared at its end) and drops
  the seven new objects; it refuses when step 54 is not installed. No data to undo. Roll back the build first.
- Re-run rule: the Fix and Rollback scripts of steps 33 and 53 stop while step 54 is installed (guards added in step 54). The
  Fix scripts of steps 36, 37 and 52 and the Rollback scripts of steps 36, 37, 39 and 52 already stop while step 53 is installed;
  the Fix script of step 39 stops while step 52 is installed. A re-run of the Fix script of 13, 16, 17, 18, 31 or 35 brings back an
  older text of spr_AddEditAgendaByManager or spr_AddEditUser: steps 53 and 54 read Partly; roll step 54 back, redo the step 53
  notes, then run step 54 again.
- Check script: 10 markers for step 54 (BMMS-Check-InstalledSteps.sql); after the Rollback it reads Missing.
- Test script BMMS-Test-ManagerScope-Step54.sql: 42 numbered checks on BMMS_Test (markers, parameters, compatibility level, the
  objects kept, R6 for every active Manager of the database; the Controller's reports against the queries they replace; in one
  transaction rolled back, made-up data with the prefix ZZ54). The older Test scripts of step 33 (check 3 follows
  fn_ManagerDepartments) and step 44 (check 15 compares the function rows with the rule written out) were changed.
- Known items of step 54 are in Database/README.md, not here.

### Step 55 (IU1): one rule for the users of alert rows, mails and action item rows; the Reset Password mail by the database

Step 55 (BMMS-Fix-InactiveUsers-Step55.sql, marker InactiveUsers-Step55) creates three objects and replaces three; it needs
steps 23, 53 and 54 (the guards).

| Object | Kind | What it does |
|---|---|---|
| fn_FunctionalUsers() | Inline table function | UserId and EmailId of every user who is active (AccountStatus 1), not the protected system account (IsSystem 0) and not of the Admin role. It is the filter that steps 17, 18 and 53 wrote into each procedure, kept in one place |
| spr_GetMeetingCommitteeMailId(@ActingUserId; OUTPUT @Reason) | Procedure, read only | The EmailId of fn_FunctionalUsers other than the acting user and not blank, one row per user, by UserId. Reason 0 and the rows when allowed; Reason 8: acting user missing, 0 or inactive; Reason 4: a role other than Controller (the role of the Meeting and Committee pages since step 67; until then Admin and Controller); then no rows. Since step 67 the Admin and the protected system account (it has the Admin role) get Reason 4 |
| spr_GetResetPasswordMail(@ActingUserId, @UserId; OUTPUT @Reason) | Procedure, read only | The stored EmailId and IsActive of @UserId under the rule of the reset itself (fn_UserChangeRefusal, action 'ResetPassword', as spr_ResetPasswordByUserId): Reason 8 acting user missing, 0 or inactive; 4 another role than Admin for another user's account; 7 the protected system account; 4 for a user that does not exist; then no row. It has no address parameter: the page never sends one |

Replaced (each keeps the markers of its earlier steps and adds InactiveUsers-Step55): spr_AddEditMeeting and
spr_AddEditCommittee (step 53 texts; the MC, MU, CC and CU alert rows are written for fn_FunctionalUsers other than the person who
saved, the same users as before); spr_MinutesFinalizeByMeetingId (step 23 text; the finalisation gives each user of
fn_FunctionalUsers a row in ActionItem_User_Map on every action item of the meeting for which that user has no row yet, not only
on the items it creates in that run; so the Admin role gets no row any more; no back-fill for a user made active later).

- Why: the Meeting and Committee Created and Updated mails go to exactly the users who have the alert row of the event (the
  Bcc comes from spr_GetMeetingCommitteeMailId after the save); the To stays the person who saved. A user without an address keeps
  the alert and gets no mail. Existing action item rows of the Admin role and of users now inactive are kept; no page or count
  shows them (the Action Items card reads fn_DashboardActionItemScope).
- Reasons: no new code. The keys to Users stay 31. No new table, column or key.
- The Fix was built from the three texts as installed (identical in BMMS_Test and BMMS_Quality on 2026-11-25; SHA-1 of the text
  without carriage returns, in pieces of 4,000 characters) and stops, changing nothing, when one is neither that text nor already
  the step 55 text; it can be run again. Guards: the database name like BMMS% and steps 23, 53 and 54.
- Rollback: BMMS-Rollback-InactiveUsers-Step55.sql puts the three texts back letter for letter (SHA-1 compared at its end) and drops
  the three new objects; it refuses when step 55 is not installed. No data to undo. Run it only after the build is rolled back: the
  new Meeting, Committee and Reset Password code calls spr_GetMeetingCommitteeMailId and spr_GetResetPasswordMail.
- Re-run rule: the Fix scripts of steps 23 and 53 and the Rollback script of step 53 stop while step 55 is installed (guards added
  in step 55). The Fix script of step 24 already stops while step 53 is installed. A re-run of the Fix script of step 8, 15, 16, 17,
  18 or 21 brings back an older text: step 55 reads Partly; tell the Consultant.
- Check script: 6 markers for step 55 (BMMS-Check-InstalledSteps.sql); after the Rollback it reads Missing.
- Test script BMMS-Test-InactiveUsers-Step55.sql: 48 numbered checks on BMMS_Test (markers, parameters, compatibility level,
  fn_FunctionalUsers against the step 53 filter over the whole database; in one transaction rolled back, made-up data with the prefix
  ZZ55). Three older expected values were changed with the owner's approval because the Admin role no longer gets an action item row:
  BMMS-Test-SystemAccount-Stage3.sql check 45, BMMS-Test-FK-Procedures.sql check 17 and BMMS-Test-UserStatus-Stage2b.sql check 51
  (each reads the step 55 value only while step 55 is installed).
- Known items of step 55 are in Database/README.md, not here.

### Step 56 (GM1a): the Governance Matrix reads and the governance change log

Step 56 (BMMS-Fix-GovernanceLog-Step56.sql, marker GovernanceLog-Step56) creates the table Governance_Change_Log (see "Audit"
under "Tables and keys"), the setting row GovernanceLogFrom, 12 functions and 7 procedures, and replaces 7 procedures. It needs
steps 39, 53, 54 and 55 (the guards).

| Object | Kind | What it does |
|---|---|---|
| fn_GovernanceHistoryStart() | Inline table function | HistoryStart: the first day of the role history (the first User_Role row: step 39 or the last Reset Database). LogFrom: the later of App_Setting GovernanceLogFrom and the last Reset Database (its audit row); NULL when unknown |
| fn_UserRoleOn, fn_UserDepartmentsOn, fn_DepartmentManagersOn | Dated functions | The role, the departments and the Managers of a department at the end of a day, over User_Role and User_Department |
| fn_ReportingPersonOn, fn_SettingOn, fn_DepartmentActiveOn | Dated functions | The Reporting Person, a setting and the status of a department on a day, read back from Governance_Change_Log (from LogFrom on) |
| fn_GovernanceRoleHolders(@AsOn, @Live), fn_GovernanceMatrixPeople(@AsOn, @Live) | Table functions | The people of every role, and the people of each rule of the matrix (transaction, department, column). One function gives today and an earlier day: today it reads the functions the software uses (fn_DepartmentManagers, fn_AgendaRoute, fn_FunctionalUsers, fn_UserDepartmentScope, Users), an earlier day the dated functions |
| fn_GovernanceRefusal(@ActingUserId, @AsOn) | Inline table function | Reason, HistoryStart (yyyy-mm-dd) and IsLive: 8 acting user missing, 0 or inactive; 4 a role other than Admin and Controller; 33 @AsOn missing or after today; 32 @AsOn before the history start (or no start known); else 0. IsLive is 1 when @AsOn is today. The protected system account has the Admin role and is allowed |
| fn_GovernanceDeptList(@UserId), fn_GovernanceUserSummary | Scalar functions | A user's open department ids as a list, and "role; departments" as text; the log compares or stores them for a save, an Activate, a Deactivate and a delete |
| spr_WriteGovernanceChange, spr_WriteGovernanceUserChanges | Internal procedures | Write the log rows. EXECUTE is denied to public, and a call at nesting level 1 (not from another procedure) is refused. They are called by the seven replaced procedures inside their transaction |
| spr_GetGovernanceMatrix(@ActingUserId, @AsOn; OUTPUT @Result, @Reason, @Detail) | Procedure, read only | Rows Kind 'P' (the people of a rule: TransactionCode, DepartmentId, Col E enters, A approves, C Controller, R route to the Controller, I refused) and Kind 'H' (the people of every role, with IsSystem and ActiveNow); no rows when refused. @Detail is the history start |
| spr_GetGovernanceSettings, spr_GetGovernanceDepartments | Procedures, read only | The same refusals. One row of Today, HistoryStart, LogFrom, IsLive and the settings DeptNoManagerAction and AgendaControllerBypass as on the day; the departments with IsActive as on the day |
| spr_GetGovernanceChangeLog(@ActingUserId, @From, @To, @UserId, @DepartmentId, @ChangeType; OUTPUT @Result, @Reason) | Procedure, read only | Reason 8 and 4 as above; Reason 34 when @From or @To is missing, @From is after @To or @To is after today; the rows of the days @From to @To (EffectiveOn), newest first, filtered by user, department and type (NULL or 0 = all); ChangedBy as name and login (empty when the person no longer exists) |
| spr_GetGovernanceLogUsers(@ActingUserId; OUTPUT @Result, @Reason) | Procedure, read only | Every user in Users and every user named in the log who no longer exists, with IsActive and Deleted. Reason 8 and 4 |

Replaced (each keeps the markers of its earlier steps and adds GovernanceLog-Step56): spr_AddEditUser (step 54 text),
spr_SetUserStatusByUserId (step 53), spr_DeleteUserByUserId (step 47), spr_AddEditDepartment (baseline), spr_SetDepartmentManagerRule
(step 39), spr_SetAppSetting (step 16), spr_sys_ResetDatabase (step 39). They write the log rows of what changed in the same
transaction, and only when something changed: UA user added, RC role changed, HC home department changed, DA and DR Manager department
added and removed, RP Reporting Person changed, UV activated, UD deactivated, UX deleted (OldValue the role, the home department and
the Manager's departments held at the delete), KA and KD department activated and deactivated, ST setting changed. Audit_Trail_Master is
written as before. spr_AddEditDepartment takes @ActingUserId (optional for the call shape) and refuses before any change: Reason 8 for a
missing, 0 or inactive acting user, Reason 4 for a role other than Admin; it now runs in one transaction. spr_DeleteUserByUserId refuses
a user who is ChangedBy of a log row (Reason 6, group "user changes"). spr_sys_ResetDatabase clears the log before Users and starts its
counter again; it does not touch App_Setting.

- Reasons: 32, 33 and 34 are new (see "Reason codes"); 8 and 4 are used as everywhere. The keys to Users are 32 (the new one is
  FK_Governance_Change_Log_ChangedBy). No other table or column changes.
- Back-fill at the first install, only while the log is empty: the calls of the step 39 history after its first migration, grouped by
  user and time stamp (Source 'History'), and the Audit_Trail_Master rows of the two settings (Source 'AuditTrail'). On BMMS_Test on
  2026-11-25: 79 rows from the history and 6 from the audit trail (Database/README.md).
- Grants: the application's database users had db_datareader, db_datawriter and EXECUTE on schema dbo (since step 70 EXECUTE on schema
  dbo and no table right, "Step 70 (AR1)"). The Fix denies INSERT, UPDATE and
  DELETE on the log and EXECUTE on the two internal procedures to public; the seven procedures write the log through ownership chaining
  (all objects are dbo).
- The Fix was built from the seven texts as installed (identical in BMMS_Test and BMMS_Quality on 2026-11-25; SHA-1 of the text without
  carriage returns, in pieces of 4,000 characters) and stops, changing nothing, when one is neither that text nor already the step 56
  text. Guards: the database name like BMMS% and steps 39, 53, 54 and 55. Safe to re-run (the back-fill runs only while the log is
  empty).
- Rollback: BMMS-Rollback-GovernanceLog-Step56.sql puts the seven texts back letter for letter (SHA-1 compared at its end) and drops the
  19 new functions and procedures; it keeps the table, its rows, its key, the DENY and the setting row (the Check then reads step 56
  Partly, 1 of 27). While rolled back with rows in the log, a user who is recorded there cannot be deleted (Reason 9) and Reset Database
  fails and changes nothing: install step 56 again first. Changes made while rolled back are not recorded. Roll back the build first.
- Re-run rule: the Fix and Rollback scripts of steps 47 and 54 stop while step 56 is installed (guards added in step 56); those of steps
  39, 52 and 53 already stop. A re-run of the Fix script of step 2, 3, 6, 10, 13, 16, 18, 21, 29 or 30 brings back an older text: step 56
  reads Partly; tell the Consultant.
- Check script: 27 markers for step 56 (BMMS-Check-InstalledSteps.sql): 26 objects and one for the table, its key and the setting.
- Test script BMMS-Test-GovernanceLog-Step56.sql: 49 numbered checks on BMMS_Test (markers, parameters, compatibility level, the table,
  its keys, the DENY, the matrix over the whole database against today's functions, the back-fill; in one transaction rolled back,
  made-up data with the prefix ZZ56: each change type once, no row for a save that changes nothing, the refusals, the internal
  procedures refused directly and as the application user, past days). BMMS-Test-ResetDatabase.sql was changed with the owner's approval
  (keys to Users 31 to 32).
- Known items of step 56 are in Database/README.md, not here.

### Step 57 (AZ2): no reference to another database in two procedures

Step 57 (BMMS-Fix-DatabaseLocal-Step57.sql, marker DatabaseLocal-Step57) replaces spr_SetOrganisationSettings and spr_AddEditMemberType.
Both refused a control character in their text parameters (Reason 3) and filled the list of those characters from
master.dbo.spt_values. A database that names another database cannot be deployed to Azure SQL Database (SSMS error SQL71562). Each
procedure now makes the list itself, in a common table expression (a numbers list of 0 to 255 from two lists of 16 values), and keeps the
characters 0 to 31 and 127: the same 33 characters.

- Unchanged: parameters, result sets, Reasons, ReasonDetail and message texts, the roles that may call them; no table, column or data
  change; no C# change. spr_SetOrganisationSettings keeps its THROW and spr_AddEditMemberType its RAISERROR.
- Markers: DatabaseLocal-Step57 is added in a comment line; the markers of step 19 (OrganisationSettings-Step19), step 21
  (MemberTypes-Step21) and step 40 (RoleAccess-Step40) stay in the texts, because the Check rows and the guards of other steps read them.
- Guards: the database name like BMMS%; step 56 installed; the two markers of steps 19 and 40 present (so a re-run is safe).
- The Fix ends with the count of references to another database or server in the database (sys.sql_expression_dependencies), 0
  expected. The row of spr_SaveFollowupConfirmed with the three-part name x.n.value (an XML method call, no database) is left out of the
  count and of the Check row; every other reference counts.
- Rollback: BMMS-Rollback-DatabaseLocal-Step57.sql puts the step 19 and step 40 texts back and prints their SHA-256; it refuses on Azure SQL
  Database. On BMMS_Test the restored texts had the same SHA-256 as before step 57.
- Re-run rule: the Fix scripts of steps 19, 21 and 40 and the Rollback script of step 40 still contain master.dbo.spt_values. Run after
  step 57 they bring the reference back: step 57 reads Partly; run step 57 again (after step 56).
- Check script: three markers for step 57: the two procedures and "no procedure, function, view or trigger names another database or
  server".
- Test script BMMS-Test-DatabaseLocal-Step57.sql: 30 checks on a test database (also runs on Azure SQL Database); the 33 characters are
  checked inside three of them.
- Known items of step 57 are in Database/README.md, not here.

### Step 58 (FU3): a confirmed Followup keeps its action item through Update Minutes

Step 58 (BMMS-Fix-ConfirmedDecision-Step58.sql, marker ConfirmedDecision-Step58) replaces spr_UpdateMinutes and adds
spr_GetConfirmedFollowupMinutes. Before it, a Save minutes (Code 'All') that changed the decision of a minute away from Followup deleted
its Action_Item, and the keys deleted its mapping and history rows with it, also for a confirmed item (the requirement of FU1 is that a
confirmed followup is final).

- spr_UpdateMinutes: the text of step 38 with every line kept (so the markers of steps 6 (FK #5), 16, 17, 18, 23, 31 and 38 stay and
  those steps still read Installed), plus the marker ConfirmedDecision-Step58. Parameters unchanged (nine); the CATCH block and its THROW
  unchanged. For Code 'All' the procedure reads the minute's action item inside the save's transaction (its own, or the caller's when
  the caller has opened one), so a Confirm made after the page was loaded is seen, and a Confirm made at the same time waits for the
  save. The rules, in order: Reason 4, 7, 17, 18 as before; then Reason 35 (a decision other than Followup, also NULL, for a minute whose
  item is confirmed: Result 0, ReasonDetail the AgendaNo, nothing written); then Reason 22 as before. A minute that stays Followup and
  whose item is confirmed saves its Minutes row (decision, status, due date with its audit row) and Agenda.ShortText as before and
  writes nothing to Action_Item or ActionItem_User_Map (before: the Directions copied into the item, its UpdatedOn set, ReadStatus 1 on
  every mapping row on every Save minutes). A Pending item, a reopened item (IsConfirmed 0) and a minute without an item behave as
  before. Codes 'Directions' and 'ActualResolution' are unchanged (they never write the item).
- spr_GetConfirmedFollowupMinutes: read only; @ActingUserId, @MeetingId; OUTPUT @Result, @Reason. Reason 8 for an acting user who is
  missing, inactive or the system account, 4 for a role other than Controller; then no rows. Otherwise MinutesId and AgendaNo of the
  minutes of the meeting whose item is confirmed (ordered by MinutesId). Update Minutes reads it when it shows the minutes, to grey the
  Decision of those rows.
- Guards of the Fix: the database name like BMMS%; step 38 (both markers on spr_UpdateMinutes); step 47 (spr_ReopenFollowup with
  FollowupFinal-Step47, Action_Item_Status_History, Action_Item.IsConfirmed). Nothing is granted (EXECUTE on the schema dbo, as steps 42
  to 57). No data change. Safe to re-run.
- Rollback: BMMS-Rollback-ConfirmedDecision-Step58.sql restores the step 38 text letter for letter (SHA-1 compared) and drops
  spr_GetConfirmedFollowupMinutes; refuses when step 58 is not installed. Roll the FU3 build back with it.
- Re-run rule: running step 6, 16, 17, 18, 23, 31 or 38 after step 58 brings back an older spr_UpdateMinutes; step 58 reads Partly
  (1 of 2): run step 58 again.
- Check script: two markers for step 58 (the two procedures).
- spr_UpdateMinutes still has no acting-user check (it trusts @UpdatedBy; owner decision D3, a later step).
- Test script BMMS-Test-ConfirmedDecision-Step58.sql: 36 checks on BMMS_Test; Test 47 changed (with the step 58 marker the confirmed K 18
  is first refused with Reason 35, then reopened, then the delete check runs as before: 96 checks with step 58, 95 without). See chapter 10.
- Known items of step 58 are in Database/README.md, not here.

### Step 59 (UD1d): who is alerted and mailed when a Manager enters a new agenda item

Step 59 (BMMS-Fix-ManagerNewItem-Step59.sql, marker ManagerNewItem-Step59) adds one alert type, one column and one procedure and
replaces four objects. Before it, the new item's alert gave the creator and every other Manager of the department an AMA row, but the
Dashboard hides an unmarked AMA row from the Manager role and the update mail leaves Managers out at AMA, so those rows were never seen; the
Created mail went to the creator and his Reporting Person only.

| Object | Kind | What it does |
|---|---|---|
| Alert_Type row AMN | Data | "New item by another Manager", description "Agenda entered by another Manager of the department", order 12; also in the seed of spr_sys_ResetDatabase |
| Alert_User_Map.RowAlertTypeCode | Column | VARCHAR(10) NULL; CK_Alert_User_Map_RowAlertTypeCode (NULL or 'AMN'); FK_Alert_User_Map_RowAlertType to Alert_Type. The type is on the row, not on Alert_Master: the item keeps one alert (a second Alert_Master row would break the single-row lookups of spr_UpdateAgendaByAgendaId and spr_GetAlertMailId). It counts only while the item's alert is AMA |
| spr_GetManagerItemCreationMailId(@ActingUserId; OUTPUT @Result, @Reason) | Procedure, read only | One column EmailId: the active, non-system Controllers with an address, one row each, by UserId. Reason 8: the acting user is missing or inactive; Reason 4: any role other than Manager, or the system account; a refused call returns no rows |

Replaced (each keeps every line and marker of its earlier steps, so those steps read Installed; parameters unchanged):

- spr_AddEditAgendaByManager (the step 54 text): in the Save branch the Alert_User_Map insert leaves out the creator (UserId <> CreatedBy) and marks the
  row 'AMN' for each user of fn_DepartmentManagers for the item's department; the Controllers (RoleId 2; since step 71 read by the role code 'controller') and the users of the item's home department get
  their rows as before, unmarked; inactive users, the system account and the Admin role get none.
- spr_AddEditAgendaByController (the step 53 text): an Update that moves an item at AMA, whose creator held the Manager role on the day he entered it
  (fn_UserRoleOn of step 56), to another department marks the unhandled AMN rows of users who are not Managers of the new department 'M'
  (HandledBy the Controller) and gives every other active Manager of the new department an unread AMN row (an 'M' or unmarked row is used again;
  'H' and 'N' rows are left).
- fn_DashboardAlerts (the step 53 text): a row with RowAlertTypeCode 'AMN' is listed as type AMN while the alert is AMA (AlertTypeCode and AlertTypeName are
  the type shown; the event and the acting person are those of the AMA alert, the creator); a Manager sees it; the Admin filter tests the type shown. Once
  the alert is ACA, ACR or AF the row shows that type, as every row does.
- spr_sys_ResetDatabase (the step 56 text): seeds the type AMN.

A Manager's new item is an item at AMA whose creator held the Manager role on the day he entered it (fn_UserRoleOn(CAST(CreatedOn AS DATE))): a
comment edit by another Manager rewrites Agenda.MgrApprovedBy (step 35), so that column does not identify it.

- Unchanged on purpose: spr_UpdateAgendaByAgendaId (the Controller's decision gives the row type ACA or ACR, unread, with the decision mail),
  spr_GetAgendaUpdateMailId (the AMN holders get no Update mail), fn_AgendaWaitingFor (the item waits for the Controller, so the panel has no
  Approve or Reject for the Manager), the refresh of steps 36 and 37 (an edit makes the AMN rows unread again), spr_DeleteAgendaByAgendaId and
  spr_UpdateAlertByMeetingId (delete removes the rows; a committed Save minutes on Update Minutes hides them through spr_UpdateAlertByMeetingId (held by step 69 since PS1; before, no Database/ script created it); Agenda Finalisation does not).
- Clean-up in the Fix (re-runnable): the creator's own unhandled rows on a Manager's new item at AMA are deleted; on such items of an open agenda whose
  meeting date has not passed the other Managers' unmarked rows become AMN, unread; rows of past or finalised meetings are left.
- Guards of the Fix: the database name like BMMS%; every replaced object carries the markers of the steps it holds (spr_AddEditAgendaByManager 16, 17, 18,
  31, 35, 36, 37, 53, 54; spr_AddEditAgendaByController 16, 17, 18, 31, 35, 36, 37, 53; fn_DashboardAlerts 43, 53; spr_sys_ResetDatabase 18, 21, 29, 30, 39, 56);
  spr_UpdateMinutes carries ConfirmedDecision-Step58; Alert_User_Map.HandledReason and fn_DepartmentManagers exist. The guard does not test fn_UserRoleOn
  itself (Known items, Database/README.md). Nothing is granted (EXECUTE on the schema dbo, as steps 42 to 58).
- Rollback: BMMS-Rollback-ManagerNewItem-Step59.sql puts the four texts back letter for letter (SHA-1 compared) and drops spr_GetManagerItemCreationMailId; it keeps the
  column, its check and key, the alert type and the AMN rows (the older texts never read the column) and refuses when step 59 is not installed. Roll the UD1d build back with it.
- Re-run rule: running an earlier step that holds one of the four replaced objects after step 59 brings back an older text; step 59 reads Partly: run step 59
  again (after step 58). The Fix scripts of steps 53 and 54 stop by themselves.
- Check script: six markers for step 59 (the five objects, and one for the column with its check and key and the alert type); after the Rollback it reads Partly, 1 of 6.
- Test script BMMS-Test-ManagerNewItem-Step59.sql: 40 checks on BMMS_Test (read-only part and, in one transaction rolled back, made-up data with the prefix ZZ59).
  Two older Test scripts changed: Stage2b ("Agenda by Manager AMA: active test users" reads 5 0 with step 59, 6 0 without) and Step 54 ("Answer 6" without the creator
  with step 59). See chapter 10.
- Known items of step 59 are in Database/README.md, not here.

### Step 60 (LR1): the log retention setting

Step 60 (BMMS-Fix-LogRetention-Step60.sql, marker LogRetention-Step60) adds one App_Setting row and one procedure. The site
uses the row to delete its old log files (chapter 09, "Logs"); nothing in the database reads it.

| Object | Kind | What it does |
|---|---|---|
| App_Setting row LogRetentionDays | Row, inserted with '90' only when missing (a re-run keeps the Admin's value) | The days the error log and the page access log files are kept, 30 to 730 |
| spr_SetLogRetentionDays(@Days INT, @ActingUserId INT) | Procedure, new | Reason 8 when the acting user is missing, inactive or NULL; Reason 4 when the user is not an Admin; Reason 3 when @Days is NULL or outside 30 to 730 (ReasonDetail the value, or 'NULL'). Otherwise, in a transaction (own, or a savepoint inside the caller's) and under UPDLOCK, HOLDLOCK, it adds the row when missing or updates it; a changed value writes one Audit_Trail_Master row (UP, 'App_Setting', 'SettingCode', 'LogRetentionDays', 'SettingValue', old and new value); the same value writes none. No governance change log row. An error is raised again with RAISERROR (no THROW) |

- Guards of the Fix: the database name like BMMS%; step 59 installed (the marker ManagerNewItem-Step59 in spr_sys_ResetDatabase);
  App_Setting exists and spr_GetAppSetting carries MeetingLocks-Step16. spr_GetAppSetting is not changed: it returns the new row
  with its last change, as for the other settings.
- Rollback: BMMS-Rollback-LogRetention-Step60.sql drops spr_SetLogRetentionDays and keeps the row with its value (owner decision);
  it refuses when the procedure with its marker is missing. Roll the LR1 build back with it: a build of LR1 left in place still
  shows the card "Log files" and its Save then goes to the error page.
- Check script: two markers for step 60 (the procedure; the row with a whole number from 30 to 730); after the Rollback, or with a
  value outside 30 to 730, it reads Partly, 1 of 2.
- Test script BMMS-Test-LogRetention-Step60.sql: 19 checks on BMMS_Test (read-only part and, in one transaction rolled back, made-up
  users with the prefix ZZ60). See chapter 10.
- The counts of "Source of this chapter" and "Stored procedures and functions" are those of step 59; step 60 adds one procedure
  and no table, column, key or constraint.
- Known items of step 60 are in Database/README.md, not here.

### Step 61 (RD1): Reset Database for a first install

Step 61 (BMMS-Fix-DefaultLogins-Step61.sql, marker DefaultLogins-Step61) replaces spr_sys_ResetDatabase. Nothing else
changes and no data is changed by the script.

| Object | Kind | What changed |
|---|---|---|
| spr_sys_ResetDatabase | Procedure, replaced | The step 59 text with a smaller seed: the protected system account and one default login for each of the other five roles (Controller, Manager, User, Management, MD Secretariat; IsSystem = 0, each with the hash of the application's default password and a placeholder mail address), all in the one seeded department Admin (code D001); the seeded User has the seeded Manager as Reporting Person. One committee is seeded (Board of Directors); the second committee of the earlier seed is no longer seeded. Roles, designations, member, decision, subject and alert types are seeded as before. The two THROW statements are replaced by RAISERROR (see "What spr_sys_ResetDatabase does", point 6) |

- Guards of the Fix: the database name like BMMS%; the markers of steps 18, 21, 29, 30, 39, 56 and 59 in spr_sys_ResetDatabase
  (skipped when step 61 is already installed, so a re-run is safe); spr_sys_SetSmtpDefault, Governance_Change_Log and the alert
  type AMN exist. At the end it checks every marker and that no THROW is left in the text.
- Rollback: BMMS-Rollback-DefaultLogins-Step61.sql restores the step 59 text letter for letter and compares it by SHA-1; it refuses
  when step 61 is not installed.
- Check script: one marker for step 61.
- Test script BMMS-Test-DefaultLogins-Step61.sql: 26 checks on BMMS_Test. It runs the reset inside a transaction that is always
  rolled back, puts the identity counters back and checks that row counts and counters are as before; it refuses the database
  named BMMS. See chapter 10.
- The seeded ids that the code relies on stay: the Controller role is RoleId 2, the Followup decision type is DecisionTypeId 1, the
  reserved member types are 2, 3 and 6, and the seeded Controller login is UserId 2.
- As the application login the reset still stops at its first DBCC CHECKIDENT; a first install runs it once as dbo from SQL Server
  Management Studio (chapter 09, "Reset Database").
- The counts of "Source of this chapter" and "Stored procedures and functions" stay those of step 59.
- Known items of step 61 are in Database/README.md, not here.

### Step 62 (RN1): the role MD Secretariat is named Executive, role code executive

Step 62 (BMMS-Fix-RoleExecutive-Step62.sql, marker RoleExecutive-Step62) renames the role of RoleId 6. RoleId stays 6 and
the role keeps exactly the rights it had.

| Object | Kind | What changed |
|---|---|---|
| Roles, RoleId 6 | Data | RoleCode executive (was md_sect), RoleName and RoleDescription Executive (were MD Secretariat); UpdatedOn the time of the install, UpdatedBy the system account (the first user with IsSystem = 1). Not written again on a re-run |
| Users, UserId 6 | Data | Only the seeded login of step 61, while it is exactly as the reset left it (RoleId 6, login mdsect, user name MD Secretariat, compared letter for letter) and no other user has the login executive: login executive, user name Executive, and its placeholder mail address of the seed follows (only while it is exactly the old placeholder); the password is not touched. Every other user row is left alone |
| Audit_Trail_Master | Data | One 'UP' row by the system account for each value the step changes (Roles: RoleCode, RoleName, RoleDescription, key RoleId 6; Users: LoginName, UserName, EmailId, key UserId 6), in the same transaction; none on a run that changes nothing |
| spr_GetDashboardMeetings, spr_GetFollowupList | Procedures, replaced | The step 45 and step 49 texts with the role code executive |
| spr_sys_ResetDatabase | Procedure, replaced | The step 61 text with the Roles seed executive / Executive and the sixth seed login executive, user name Executive, with its placeholder mail address (same hash) |
| spr_GetDashboardSummary, spr_GetDashboardActionItems, spr_OpenDashboardActionItem, fn_DashboardActionItemScope | Procedures and function, replaced | The step 45 and step 48 texts with the role name in comments only |

- Guards of the Fix: the database name like BMMS%; the 22 earlier markers of the seven objects; RoleId 6 has the code md_sect or
  executive; no other role is executive or Executive; a system account exists. It grants nothing. At the end it checks the seven
  markers, that no procedure, function or view names the old role, and the Roles row.
- History is not rewritten: Governance_Change_Log, the audit rows written before and the log files keep the old name and code. The
  Governance Matrix reads role names as they are today, so it shows Executive for earlier dates too.
- Install it together with the RN1 build in one maintenance window: the build before RN1 knows only md_sect and the RN1 build knows
  only executive (either mix gives the role less access, never more). An open session that holds md_sect is ended by the session
  check of step 51 ("Your access has changed. Please sign in again."). A re-run of an earlier Fix that replaces one of the seven
  objects brings back md_sect there (the Check shows step 62 Partly): run step 62 again.
- Rollback: BMMS-Rollback-RoleExecutive-Step62.sql restores the seven earlier texts letter for letter (SHA-1 compared), the Roles
  row and the seeded login only where it is exactly as step 62 left it, with the matching audit rows; it refuses when step 62 is
  not installed.
- Check script: seven markers and one data row (the Roles row of RoleId 6).
- Test script BMMS-Test-RoleExecutive-Step62.sql: 17 checks on BMMS_Test (two NOTE cases: a rename blocked by another user's login
  executive, and Reset Database run after step 62). See chapter 10.
- Known items of step 62 are in Database/README.md, not here.

### Step 63 (SP1): sign-in, passwords and session

Step 63 (BMMS-Fix-SignIn-Step63.sql, marker SignIn-Step63; 15 rows in BMMS-Check-InstalledSteps.sql: 9 procedures, 4
columns, the index, the table) closes the sign-in gaps before release 1.1.0. The application side is in chapter 08,
"Sign-in and passwords" and "Session".

| Object | Kind | What changed |
|---|---|---|
| Users.MustChangePassword | Column, new | BIT NOT NULL, default 0. 1: the user must choose a new password before any other page. Set by a sign-in with the default password (spr_SetMustChangePassword), by an Admin's Reset Password, by a new user's Save and for the six seed users of Reset Database; cleared by the user's own change |
| Users.FailedSignInCount | Column, new | INT NOT NULL, default 0: wrong passwords in a row |
| Users.LockedUntil | Column, new | DATETIME NULL: the end of a sign-in pause |
| Users.SignInStamp | Column, new | UNIQUEIDENTIFIER NOT NULL, default NEWID(): a new value at every password change or reset and for the seed users of Reset Database; the session check compares it |
| UX_Users_LoginName | Index, new | Unique, on Users(LoginName), not filtered; ignores capitals through the column's collation |
| Sign_In_Failure | Table, new | One row per failed sign-in (see "Audit" under "Tables and keys") |
| spr_GetUserByLoginName | Procedure, replaced | Step 1 text, plus IsLocked |
| spr_RecordLoginByUserId | Procedure, replaced | Step 34 text; the user read under a lock; refuses (Result 0, one Sign_In_Failure row of kind L) while a pause lasts; a success sets the count to 0 and clears an ended pause |
| spr_GetUserAccessState | Procedure, replaced | Step 51 text, plus MustChangePassword and SignInStamp at the end |
| spr_ResetPasswordByUserId | Procedure, replaced | Stage 1 text. An own change: mark 0. An Admin's reset of another user: mark 1, count 0, pause cleared, one Audit_Trail_Master row "Unlocked by password reset" when a pause was running. Both: a new SignInStamp. In a transaction (a savepoint inside a caller's) |
| spr_AddEditUser | Procedure, replaced | Step 56 text. On Save the User ID must have 1 to 12 characters with no space (also at either end), full stop, semicolon or control character (Reason 36) and must not be another user's, whatever the capitals or the status (Reason 37, also from the unique index); a new user gets mark 1. On Update the stored User ID is kept (LoginName is no longer written) |
| spr_sys_ResetDatabase | Procedure, replaced | Step 62 text; Sign_In_Failure is cleared with the login audit; the six seed users get mark 1 and new stamps |
| spr_RecordSignInFailure | Procedure, new | @UserId (NULL or no user: kind U, LoginName "(not a user)"), @ClientAddress (first 50 characters). A user whose pause still runs: kind L, not counted. Otherwise kind F and the count goes up; at 5 LockedUntil = now + 15 minutes, the count back to 0 and one Audit_Trail_Master row (Users, SignInLock, by the user). Then rows older than LogRetentionDays (30 to 730; 90 when missing or not valid) are deleted. One row: Kind, IsLocked |
| spr_SetMustChangePassword | Procedure, new | Sets MustChangePassword to 1; nothing else |
| spr_sys_UnlockUser | Procedure, new | @LoginName. Only a member of db_owner (from SSMS; the application login is not one). Ends the pause and sets the count to 0; one Audit_Trail_Master row by the protected system account when a pause was running. One transaction (a savepoint inside a caller's) with TRY/CATCH: the unlock is never saved without its audit row. One row: the message |

- Existing users get MustChangePassword 0, FailedSignInCount 0, LockedUntil NULL and a new stamp: no existing user is asked to
  change the password, but a sign-in with the default password asks.
- Guards of the Fix: the database name like BMMS%; the markers of the six replaced objects; Users.IsSystem and App_Setting exist;
  a duplicate login, or more than one NULL login, stops the script and lists them; an index of the same name with another
  definition, or a Sign_In_Failure with other columns, stops it. A re-run changes nothing.
- Install it BEFORE the SP1 build: the SP1 build fails closed without the new columns (the sign-in shows "Database not
  connected"). The build before SP1 keeps working on step 63 (the columns have defaults; the replaced procedures keep their
  parameters).
- Rollback: BMMS-Rollback-SignIn-Step63.sql puts the six texts back letter for letter, drops the three new procedures, the
  index, the table, the defaults and the four columns; the Check then reads step 63 Missing.
- Test script BMMS-Test-SignIn-Step63.sql: 33 checks on BMMS_Test; the checks with made-up users run in one transaction that is rolled back. See chapter 10.
- Known items of step 63 are in Database/README.md, not here.


### Step 64 (SP2): mail over a secure connection (STARTTLS)

Step 64 (BMMS-Fix-SmtpTls-Step64.sql, marker SmtpTls-Step64; 2 rows in BMMS-Check-InstalledSteps.sql: the procedure and the
column) lets the mail settings ask for a secure connection. The application side is in chapter 07, "Secure connection
(STARTTLS)".

| Object | Kind | What changed |
|---|---|---|
| SMTP_Master.EnableSsl | Column, new | BIT NOT NULL, default 0 (constraint DF_SMTP_Master_EnableSsl); added only when it is missing. Existing rows get 0: mail goes on as before until an Admin ticks "Use secure connection (STARTTLS)" |
| spr_UpdateSMTPMaster | Procedure, replaced | The step 30 text (marker SmtpDefault-Step30 kept) with a new last parameter @EnableSsl BIT = NULL: NULL keeps the stored value, so a save from a build before SP2 never changes it; a new row gets ISNULL(@EnableSsl, 0) |

- Not changed: spr_GetSMTPMaster (SELECT *, so it returns the new column), spr_sys_SetSmtpDefault (its INSERT names the six
  old columns, so the default row of a reset gets 0) and spr_sys_ResetDatabase.
- Guards of the Fix: the database name like BMMS%; step 30 (spr_UpdateSMTPMaster with SmtpDefault-Step30) and step 63
  (spr_sys_ResetDatabase with SignIn-Step63). It grants nothing. A re-run keeps the saved values.
- Install it BEFORE the SP2 build: the SP2 SMTP Configuration passes @EnableSsl, which the step 30 procedure refuses. The
  build before SP2 keeps working on step 64. The SP2 build reads the column defensively (no row, no column or NULL means
  off), so mail is still sent on a database without step 64.
- Re-run rule: a re-run of step 30 replaces spr_UpdateSMTPMaster with its own text; the column stays and the Check script
  reads step 64 Partly (1 of 2 markers): run step 64 again.
- Rollback: BMMS-Rollback-SmtpTls-Step64.sql puts back the step 30 text letter for letter (the same SHA-256 as before the Fix)
  and drops the default and the column; a saved setting is lost. It refuses when step 64 is not installed.
- Test script BMMS-Test-SmtpTls-Step64.sql: 13 checks on BMMS_Test. See chapter 10.
- Known items of step 64 are in Database/README.md, not here.
### Step 65 (SP3b2): the acting user and the role in 16 procedures; the business date

Step 65 (BMMS-Fix-ActingUser-Step65.sql, marker ActingUser-Step65; 21 rows in BMMS-Check-InstalledSteps.sql: 16 procedures,
4 new objects, the setting row) puts the role checks of the meeting, agenda and minutes pages into the procedures, and the
meeting-date rules of Agenda Entry and Meeting Master on the server. Before it these procedures took the user id the page
sent (or none) and checked no role; only the page check kept another role out. The application side is in chapter 08,
"Step 65 (SP3b2): the meeting, agenda and minutes procedures".

| Object | Kind | What changed |
|---|---|---|
| App_Setting BusinessUtcOffsetMinutes | Settings row, new | '330' (India time); added only when missing. The minutes added to UTC to give "today" (see "Settings rows") |
| fn_BusinessToday | Function, new (scalar) | CAST(DATEADD(MINUTE, offset, GETUTCDATE()) AS DATE). A value that is not a whole number from -840 to 840, or no row, counts as 330 |
| spr_GetBusinessToday | Procedure, new | One row, one column: fn_BusinessToday(). Read by the pages through UtilitiesDB.GetBusinessToday and Common.BusinessToday (once per request) |
| fn_ActingUserRefusal | Function, new (inline) | @ActingUserId, @Roles (a comma list of role codes). Reason 8 when the user is missing, NULL or inactive; 38 when the user's role code is not in the list (an exact match); 0 otherwise. The protected system account has the role admin, so it passes only where the list holds admin |
| fn_AgendaItemRefusal | Function, new (inline) | The Agenda Entry rules for one item and the acting user's role: 40 a User's Update of an item another user entered; 20 the saved meeting date is before the business date (a meeting with no date is open); 39 for the User and the Manager once the Manager or the Controller approved or rejected the item, ReasonDetail Manager:Approved, Manager:Rejected, Controller:Approved or Controller:Rejected (the Manager is refused on a Controller decision only). The Controller gets the date rule only |
| spr_AgendaFinalizeByMeetingId | Procedure, replaced | New @ActingUserId (no default); Controller |
| spr_UpdateMinutes | Procedure, replaced | @UpdatedBy is the acting user; Controller |
| spr_MinutesFinalizeByMeetingId, spr_MinutesConfirmByMeetingId | Procedures, replaced | @UserId is the acting user; Controller |
| spr_UpdateAgendaShortText | Procedure, replaced | @UpdatedBy is the acting user; Controller |
| spr_AddEditMeeting | Procedure, replaced | @CreatedBy (Save) or @UpdatedBy (Update) is the acting user; Admin or Controller. The date rules use the business date. An Update of a meeting whose saved date is before the business date is refused with Reason 20, before Reasons 6, 10 and 16 (Reason 4, an unknown meeting, still comes first) |
| spr_DeleteMeetingByMeetingId | Procedure, replaced | New @ActingUserId (no default); Admin or Controller; the date rule (Reason 20) uses the business date |
| spr_AddEditMeetingMember | Procedure, replaced | @CreatedBy or @UpdatedBy is the acting user; Admin or Controller |
| spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman | Procedures, replaced | New @ActingUserId (no default); Admin or Controller. The chairman save now records nothing more than before (the meeting row still gets no UpdatedBy) |
| spr_UpdateAttendance | Procedure, replaced | @UpdatedBy is the acting user; Admin or Controller. The result row is now Result, Reason, ReasonDetail (Reason 8 or 38; the other refusals keep Result 0 with Reason 0). Its rule "no attendance for a meeting not yet held" keeps the database server date (Database/README.md, Known items) |
| spr_GetAgendaByMeetingIdDeptId | Procedure, replaced | No rows unless @UserId is an active Manager or User |
| spr_AddEditAgenda | Procedure, replaced | User only; fn_AgendaItemRefusal on an Update, the date rule on a Save |
| spr_AddEditAgendaByManager | Procedure, replaced | Manager only; fn_AgendaItemRefusal (after the department checks of Reason 30) |
| spr_AddEditAgendaByController | Procedure, replaced | Controller only; the date rule only (no owner or approval-status rule) |
| spr_DeleteAgendaByAgendaId | Procedure, replaced | Controller only; the date rule |

- The role check runs after the procedure has taken its locks, inside its transaction, and before every other refusal of the
  procedure; a refusal writes nothing. The texts of the pages are under "Reason codes" (38, 39, 40).
- Guards of the Fix: the database name like BMMS%; step 64 installed; each of the 16 procedures carries the marker of its
  latest earlier step. It grants nothing (the new procedure is covered by EXECUTE on schema dbo). A re-run changes nothing.
- THROW: 14 of the 16 procedures keep the one THROW in their CATCH block that their earlier step had; step 65 adds none
  (Database/README.md, Known items).
- Install Fix 65 and the SP3b2 build together, the database first: the build before SP3b2 fails on the procedures that got a
  new @ActingUserId and on the attendance result row; the SP3b2 build fails on a database without step 65 (no
  spr_GetBusinessToday).
- Re-run rule: a re-run of an earlier Fix that creates one of the 16 procedures brings back the text without the checks; the
  Check script then reads step 65 Partly: run step 65 again (the list of steps is in the header of the Fix script).
- Rollback: BMMS-Rollback-ActingUser-Step65.sql puts back the earlier text of the 16 procedures, drops the four new objects and
  deletes the setting row; the Check then reads step 65 Missing.
- Test script BMMS-Test-ActingUser-Step65.sql: 46 checks on BMMS_Test; the checks with made-up users run in one transaction
  that is rolled back. See chapter 10.
- Since step 67 (RA2) the six Meeting, Meeting Member, chairman and Attendance procedures above allow the Controller only
  ("Step 67 (RA2)").
- Known items of step 65 are in Database/README.md, not here.
### Step 66 (SP3b3): the acting user and the role in 14 master and SMTP procedures

Step 66 (BMMS-Fix-MastersActingUser-Step66.sql, marker MastersActingUser-Step66; 14 rows in BMMS-Check-InstalledSteps.sql)
puts the role checks of Member Master, Committee Master, Committee Member Tag / UnTag, Designation Master, Subject Type,
Decision Type, the Department delete and SMTP Configuration into the procedures, with fn_ActingUserRefusal of step 65. Before
it these procedures took the user id the page sent (or none) and checked no role. The application side is in chapter 08,
"Step 66 (SP3b3): the master and SMTP procedures".

| Object | Kind | What changed |
|---|---|---|
| spr_AddEditMember | Procedure, replaced | @CreatedBy (Save) or @UpdatedBy (Update) is the acting user; Admin or Controller. Returns Result, Reason, ReasonDetail (before: nothing) |
| spr_DeleteMemberByMemberId | Procedure, replaced | New @ActingUserId (no default); Admin or Controller; the row locked; in use (committee, meeting member, chairman) is Reason 21 |
| spr_AddEditCommittee | Procedure, replaced | @CreatedBy or @UpdatedBy is the acting user; Admin or Controller. Returns Result, Reason, ReasonDetail; the CU alert only when the Update found the row; the CC and CU alert rows are written by the checked user and leave that user out |
| spr_DeleteCommitteeByCommitteeId | Procedure, replaced | New @ActingUserId; Admin or Controller; in use (meeting, committee member) is Reason 21 |
| spr_AddEditCommitteeMember | Procedure, replaced | @CreatedBy or @UpdatedBy is the acting user; Admin or Controller; Reasons 4 and 13 as before, after the role check |
| spr_DeleteCommitteeMemberByCommitteeMemberId | Procedure, replaced | New @ActingUserId; Admin or Controller; attendance rows for the committee and member are Reason 21 |
| spr_AddEditDesignation, spr_AddEditSubjectType, spr_AddEditDecisionType | Procedures, replaced | @CreatedBy or @UpdatedBy is the acting user; Admin. Return Result, Reason, ReasonDetail (before: nothing). These three had no script before; the Rollback holds their text as read from BMMS_Test |
| spr_DeleteDesignationByDesignationId, spr_DeleteSubjectTypeBySubjectTypeId, spr_DeleteDecisionTypeByDecisionTypeId | Procedures, replaced | New @ActingUserId; Admin; in use is Reason 21 |
| spr_DeleteDepartmentByDeptId | Procedure, replaced | New @ActingUserId; Admin; one transaction with the row locked (before: none); Reasons 5 and 25 as before, after the role check; still no log row |
| spr_UpdateSMTPMaster | Procedure, replaced | New @ActingUserId (last parameter, no default); Admin; the table locked first; returns Result, Reason, ReasonDetail (before: nothing) |

- Since step 67 (RA2) the six Member, Committee and Committee Member procedures above allow the Controller only ("Step 67
  (RA2)").
- The role list is one line in each procedure (`DECLARE @AllowedRoles VARCHAR(100) = '...'`). The check runs after the locks,
  inside the procedure's transaction, before every other refusal; a refusal writes nothing.
- Guards of the Fix: the database name like BMMS%; step 65 installed (fn_ActingUserRefusal); each of the 14 procedures is
  recognised by a phrase of its code (not by a comment). It grants nothing. A re-run changes nothing.
- THROW: spr_AddEditCommitteeMember keeps the THROW of step 21; step 66 adds none (Database/README.md, Known items).
- Install Fix 66 and the SP3b3 build together, the database first, with step 65 already installed: the build before SP3b3
  fails on the deletes and the SMTP save (no @ActingUserId); the SP3b3 build fails on a database without step 66 (the saves
  return no Reason). Azure: Fix 66 right before the publish.
- Re-run rule: a re-run of an earlier Fix that creates one of the 14 procedures brings back the text without the checks; the
  Check script then reads step 66 Partly: run step 66 again.
- Rollback: BMMS-Rollback-MastersActingUser-Step66.sql puts back the earlier text of the 14 procedures; the Check then reads
  step 66 Missing.
- Test script BMMS-Test-MastersActingUser-Step66.sql: 66 checks on BMMS_Test, in one transaction that is rolled back. See
  chapter 10.
- Known items of step 66 are in Database/README.md, not here.

### Step 67 (RA2): the six functional masters Controller only

Step 67 (BMMS-Fix-ControllerMasters-Step67.sql, marker ControllerMasters-Step67; 13 rows in BMMS-Check-InstalledSteps.sql)
takes the Admin out of Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag /
UnTag and Attendance (owner, 2026-12-10). It changes only the role list of 13 procedures; no parameter, no table and no
message changes. The application side (PageAccess.xml, the menu, the page checks) is in chapter 08, "Step 67 (RA2)".

| Object | Kind | What changed |
|---|---|---|
| spr_AddEditMeeting, spr_DeleteMeetingByMeetingId, spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman, spr_UpdateAttendance | Procedures, replaced (step 65 text) | Controller only: the literal 'admin,controller' in the fn_ActingUserRefusal call becomes the line `DECLARE @AllowedRoles VARCHAR(100) = 'controller';` (the step 66 pattern) |
| spr_AddEditMember, spr_DeleteMemberByMemberId, spr_AddEditCommittee, spr_DeleteCommitteeByCommitteeId, spr_AddEditCommitteeMember, spr_DeleteCommitteeMemberByCommitteeMemberId | Procedures, replaced (step 66 text) | Controller only: the @AllowedRoles line becomes 'controller' |
| spr_GetMeetingCommitteeMailId | Procedure, replaced (step 55 text) | The Bcc list after a Committee or Meeting save: Controller only (`@Role <> 'controller'`, was `NOT IN ('admin', 'controller')`); its own Reason 4 |

- The Admin and the protected system account (it has the Admin role) are refused on the twelve saves and deletes with
  Reason 38, as every other role is; the existing text "Nothing was saved: ..." / "Nothing was deleted: ..." is kept. An
  inactive user, 0, NULL or an unknown id still gets Reason 8.
- Guards of the Fix: the database name like BMMS%; steps 65 and 66 installed; each procedure at its earlier text (its step
  65, 66 or 55 marker). It grants nothing. A re-run changes nothing.
- Install Fix 67 before the RA2 build, on every database (BMMS_Test, BMMS_Quality through Update-Baseline, the Base Laptop
  restore, Azure after Fix 65 and Fix 66). The build before RA2 still runs on a step 67 database, but an Admin who opens
  one of the six pages there gets "Nothing was saved" or "Nothing was deleted" (Reason 38) on every save and delete.
- Re-run rule: a re-run of an older Fix that creates one of the 13 procedures, or Rollback 65 or 66, brings the Admin back;
  the Check script then reads step 67 not installed. Roll back step 67 before step 66 or 65.
- Rollback: BMMS-Rollback-ControllerMasters-Step67.sql puts back the step 66 texts of the 13 procedures; the Check then reads
  step 67 Missing.
- Test script BMMS-Test-ControllerMasters-Step67.sql: 47 checks on BMMS_Test. See chapter 10.
- Known items of step 67 are in Database/README.md, not here.

### Step 68 (MD1): the in-use flag in the master lists

Step 68 (BMMS-Fix-MastersInUse-Step68.sql, marker MastersInUse-Step68; 9 rows in BMMS-Check-InstalledSteps.sql) gives
each master list, at the end of its result, the use counts and CanDelete (1 when the matching delete procedure would not
refuse the row for a reference), so that the pages grey out Delete on a row in use (owner, 2026-12-10; option B: only list
procedures change, one query per grid). The columns before them are unchanged. No delete or save procedure, no table and
no message changes: each delete procedure keeps its reference check and its in-use refusal, because a row can become in
use between listing and clicking. CanDelete is visual only; the delete procedure stays the check. The application side
is in chapter 05, "Delete greyed on a row in use (MD1)".

| Object | Kind | Columns added at the end | Same rule as |
|---|---|---|---|
| spr_GetDepartment | Procedure, replaced (baseline text) | AgendaUseCount, UserUseCount, MappingUseCount (User_Department rows, open or closed), CanDelete | spr_DeleteDepartmentByDeptId (Reason 5: agenda items, users; Reason 25: mapping rows) |
| spr_GetDesignation | Procedure, replaced (baseline text) | UserUseCount, MemberUseCount, CanDelete | spr_DeleteDesignationByDesignationId (Reason 21) |
| spr_GetSubjectType | Procedure, replaced (baseline text) | AgendaUseCount, CanDelete | spr_DeleteSubjectTypeBySubjectTypeId (Reason 21) |
| spr_GetDecisionType | Procedure, replaced (baseline text) | MinutesUseCount, CanDelete | spr_DeleteDecisionTypeByDecisionTypeId (Reason 21) |
| spr_GetMember | Procedure, replaced (baseline text) | CommitteeUseCount, MeetingUseCount, ChairmanUseCount (Meeting.ChairmanNameId), CanDelete | spr_DeleteMemberByMemberId (Reason 21) |
| spr_GetCommittee | Procedure, replaced (baseline text) | MeetingUseCount, CommitteeMemberUseCount, CanDelete | spr_DeleteCommitteeByCommitteeId (Reason 21) |
| spr_GetMeetingMemberByMeetingId | Procedure, replaced (baseline text) | AttendanceUseCount, CanDelete (0 also while the minutes are finalized or confirmed) | spr_DeleteMeetingMemberByMeetingMemberId (Reasons 1 and 2) |
| spr_GetCommitteeMemberForUnTag(@CommitteeId) | Procedure, new | The rows of View_Committee_Member for the committee, then AttendanceUseCount (Attendance with the same committee and member), CanDelete | spr_DeleteCommitteeMemberByCommitteeMemberId (Reason 21) |
| spr_GetMeetingListForMaster(@CommitteeId) | Procedure, new | The rows of View_Meeting for the committee by MeetingNo, then MeetingMemberUseCount, AgendaUseCount, AttendanceUseCount, IsPastMeeting (the meeting date before dbo.fn_BusinessToday()), CanDelete | spr_DeleteMeetingByMeetingId (Reason 20 first, then 21) |

- The two new procedures exist so that spr_GetCommitteeMemberByCommitteeId and spr_GetMeetingByCommitteeId, with their
  other callers and the fixed-layout tables of Tests 16 and 22, stay unchanged. They repeat the list logic of those two; a
  later change to one must go to the other (Known item).
- The procedures with @StatusId keep the old behaviour: no result set below -1.
- Guards of the Fix: the database name like BMMS%; no open transaction; step 67 installed and dbo.fn_BusinessToday present;
  each of the 7 at its baseline text (SHA-1) or already at step 68; no other procedure under the two new names. It grants
  nothing: bmms_app runs the new procedures through EXECUTE on schema dbo. A re-run changes nothing.
- Install Fix 68 before the MD1 build. The build before MD1 runs on a step 68 database unchanged (it ignores the new
  columns). The MD1 build on a database without step 68 shows Delete on every row as before, except Committee Member Tag /
  UnTag and Meeting Master, which need the two new procedures.
- Rollback: BMMS-Rollback-MastersInUse-Step68.sql carries the 7 baseline texts, puts them back and drops the two new
  procedures in one transaction, and stops with nothing changed unless the SHA-1 of the 7 equal the baseline afterwards; the
  Check then reads step 68 Missing. Roll back step 68 before step 67.
- Test script BMMS-Test-MastersInUse-Step68.sql: 49 checks on BMMS_Test. See chapter 10.
- Known items of step 68 are in Database/README.md, not here.

### Step 69 (PS1): the acting user and the role in the procedures the pages still called without them

Step 69 (BMMS-Fix-ProcedureSweep-Step69.sql, marker ProcedureSweep-Step69; 10 rows in BMMS-Check-InstalledSteps.sql)
replaces the 10 procedures that a page called with no acting user, or with one it did not check (owner, 2026-12-11; an
inventory of the 210 procedures of BMMS_Test). Nine of them now check the acting user and the role as in steps 65 and
66: a new @ActingUserId without a default (or the @UserId the page already sent as the session user), one @AllowedRoles
line with the roles of the procedure's pages (BMMS/XML/PageAccess.xml), dbo.fn_ActingUserRefusal after the lock and
inside the transaction, nothing written on a refusal (Reason 8 for a missing, 0, NULL or inactive acting user, Reason 38
for another role), and the result row Result, Reason, ReasonDetail. The protected system account has the Admin role, so
it is allowed only where the Admin is. Another user's row counts as not found (Reason 4). A read gives no rows to a
refused user, with the same columns.

| Procedure | Pages | Roles allowed | What changed |
|---|---|---|---|
| spr_UpdateAlertByMeetingId(@MeetingId, @ActingUserId) | Update Minutes, after a saved Submit | controller | Meeting row locked; a missing meeting is Reason 4; result row. No Database/ script held it before |
| spr_AddEditAuditTrailSqlBackup(@Backup_File_Name, @User_IP_Address, @Server_Url, @ActingUserId) | Backup Database | admin | @User_Id removed: the row carries the acting user; result row |
| spr_UpdateAlertByUserId(@AlertId, @ActingUserId) | Dashboard, an alert opened | every role | @UserId removed: only the acting user's own rows of the alert are marked read; none is Reason 4; result row |
| spr_RemoveAlertForUser(@ActingUserId, @AlertUserId) | Dashboard, Remove from my list | every role | The OUTPUT parameters @Result and @Reason replaced by the result row; @ActingUserId without a default; another user's row or none is Reason 4 |
| spr_SaveSendMail(@Mail_To, @Mail_Subject, @Mail_Body_Text, @Mail_Attachment_Path, @ActingUserId) | The mail log row of the nine pages that send mail | every role | @Mail_Send_By removed: the row carries the acting user; result row |
| spr_GetAuditTrailMasterByUserId(@UserId, @FromDate, @ToDate, @ActingUserId) | Audit Trail | admin | New @ActingUserId; @UserId stays the user whose changes are listed; no rows when refused |
| spr_GetAlertMailId(@Code, @UserId, @AgendaId) | Dashboard and Agenda Finalisation, the Bcc of the approve and reject mails | every role | @UserId (the session user) is the acting user; no rows when refused; recipient rules unchanged |
| spr_GetAgendaCreationMailId(@UserId, @DepartmentId) | Agenda Entry, the route and Bcc of a new item | controller, manager, user | @UserId (the session user) is the acting user; no row at all when refused, not even the route row |
| spr_GetAgendaUpdateMailId(@AgendaId, @ActingUserId) | Agenda Entry, the Bcc of the update mail | controller, manager, user | Its @ActingUserId is now checked; no rows when refused |

- spr_GenerateSubjectNoByMeetingId(@MeetingId, @AgendaId) is covered by the approval (owner decision D7): it has no
  acting-user check and returns no row, as before. The Dashboard calls it only after spr_UpdateAgendaByAgendaId has saved
  the approval, which checks the same session user in the same click. Step 69 adds the lock of the meeting row (UPDLOCK,
  HOLDLOCK) before MAX + 1, in one transaction, and numbers only an item the Controller approved that has no SubjectNo
  (NULL or 0), so a second call does not number it again. A Manager's approval numbers nothing, as before.
- Guards of the Fix: the database name like BMMS%; no open transaction; step 68 installed (its 9 markers) and
  dbo.fn_ActingUserRefusal present; each of the 10 at its known text (SHA-1) or already at step 69. It grants nothing.
  A re-run changes nothing.
- Re-running Fix 43 (spr_RemoveAlertForUser) or Fix 53 (the three mail reads), or the older scripts of the mail reads
  (Stage 2b, Stage 3, steps 20 and 37), after step 69 puts back an old text; run Fix 69 again (the Check script reads
  step 69 Partly). For Fix 43 the Dashboard Remove from my list fails until then.
- Install Fix 69 before the PS1 build: the PS1 build passes the new parameters and reads the result rows, and the build
  before PS1 fails on a step 69 database at the same calls, so the two go together.
- Rollback: BMMS-Rollback-ProcedureSweep-Step69.sql puts back the 10 texts of before the Fix in one transaction and stops
  with nothing changed unless their SHA-1 equal the old ones afterwards. Roll back the build first, and step 69 before
  step 68.
- Test script BMMS-Test-ProcedureSweep-Step69.sql: 46 checks on BMMS_Test. See chapter 10.
- Known items of step 69 are in Database/README.md, not here.
### Step 70 (AR1): the application user reaches data only through procedures

Step 70 (BMMS-Fix-AppRights-Step70.sql) changes no procedure, table or data: it changes the rights of the application's
database user bmms_app (and, on BMMS_Quality, of the tester's site user bmms_site). Its marker is the database extended
property BMMS-Step70 with the value AppRights-Step70; BMMS-Check-InstalledSteps.sql has 4 rows for it (the property,
bmms_app not in db_datareader, not in db_datawriter, and EXECUTE on schema dbo with every DENY of the list and nothing
else that reaches tables).

- In one transaction: bmms_app leaves db_datareader and db_datawriter; DENY EXECUTE to bmms_app on the 26 procedures that
  no page calls (owner decision D1; the list is in Database/README.md, section Step AR1); the marker. Kept: CONNECT, EXECUTE
  on schema dbo, db_backupoperator on SQL Server, the object grant on spr_GetDashboardApprovals and the step 56 DENYs to
  public. On Azure SQL Database (engine edition 5) db_backupoperator is not touched.
- A copy made by BACPAC (the SSMS task "Deploy Database to Microsoft Azure SQL Database") has none of the 7 SSMS diagram
  procedures, nor sysdiagrams and fn_diagramobjects. The 19 application procedures of the list are always required and
  denied, the 7 diagram procedures where they exist: on the Azure copy Fix 70 denies 19.
- The procedures reach their tables through ownership chaining (every object is owned by dbo), so the pages work as before.
  The two procedures of step 68 (spr_GetCommitteeMemberForUnTag, spr_GetMeetingListForMaster) are not on the list and run
  through the schema grant.
- Guards of the Fix (it stops, changing nothing): the database name like BMMS% and not exactly BMMS; no open transaction;
  step 69 installed (its 10 markers); bmms_app exists and, on SQL Server, is linked to its login; EXECUTE on schema dbo; no
  role but db_backupoperator, db_datareader and db_datawriter; no other grant that reaches tables, and no data right of
  public on the database, schema dbo or a dbo object; the 19 application procedures of the list exist and none of the 26
  has an explicit GRANT; no dynamic SQL outside spr_sys_ResetDatabase and the diagram objects, no module with another
  owner or schema, no EXECUTE AS outside the diagram objects. Each part prints Done or Already so after the commit; a re-run
  changes nothing.
- Reset Database (owner decision D2, not fixed): as bmms_app it fails before and after step 70 with error 2557 and changes
  nothing. Before step 70 the first reseed that fails is one of the dynamic reseed list (ActionItem_User_Map on the
  databases seen so far); after it bmms_app sees no table in sys.identity_columns, the dynamic list is empty, and the
  first fixed reseed fails, Audit_Trail_Master. BMMS-Test-ResetAsApp-Step70.sql (8 checks, BMMS_Test and BMMS_Quality
  only) proves it.
- Re-run: Fix 70 replaces no procedure text, so re-running an earlier Fix that alters a procedure in place keeps it. A Fix
  that drops and creates one of the 26 again loses its DENY; the Check script then reads step 70 Partly: run Fix 70 again.
- Rollback: BMMS-Rollback-AppRights-Step70.sql puts back the standard rights from before step 70 (the two roles, the
  DENYs revoked, the marker dropped; bmms_site on BMMS_Quality too). It refuses when step 70 is not installed. Roll back
  step 70 before step 69. No build goes with step 70 in either direction.
- Test scripts BMMS-Test-AppRights-Step70.sql (33 rows; the bmms_site row is SKIPPED off BMMS_Quality, and on Azure the
  db_backupoperator and BACKUP DATABASE rows too) and BMMS-Test-ResetAsApp-Step70.sql. See chapter 10.
- Known items of step 70 are in Database/README.md, not here.

### Step 71 (SX7): the procedure fixes held back from SX2 to SX6

Step 71 (BMMS-Fix-ProcedureFixes-Step71.sql, marker ProcedureFixes-Step71) replaces 11 procedures; each keeps its earlier
markers. No table, view, function or right changes. BMMS-Check-InstalledSteps.sql has 11 rows for it, one per procedure.

| Procedure | Last written by | What step 71 changes |
|---|---|---|
| spr_AgendaFinalizeByMeetingId | 65 | All or nothing. In one transaction it locks the meeting's pending items (AgendaStatusCode AC or AMA), then the meeting row, checks the acting user, reads the pending and the approved items again, rejects every pending item as the Controller's reject of spr_UpdateAgendaByAgendaId writes it, and finalises; or it refuses and writes nothing. New, optional: @ShownPendingIds and @ShownApprovedIds (the item ids the page showed, digits and commas; '' = none shown, NULL = not passed) and @RejectedIds OUTPUT (the ids rejected). New Reason 41 (ReasonDetail List, NoList, Pending or Approved) |
| spr_UpdateMinutes | 65 | Code 'ActualResolution' no longer writes Agenda.ProposedResolution. Code 'All' writes one audit row when the Short Text changes (the old value read under the lock). @CreatedBy is optional and ignored (the acting user is @UpdatedBy) |
| spr_OpenDashboardActionItem, spr_SaveDashboardActionText | 62, 48 | One reason per refusal: 8 the acting user; 38 a role without the right (was 4); 4 only for an action item that does not exist; new Reason 42 for an item that exists but is outside the acting user's scope (was 4); 26 (save, a confirmed followup) as before |
| spr_UpdateAgendaByAgendaId, spr_GetAlertMailId, spr_AddEditAgendaByManager | 53, 69, 65 | The Controllers are read by the role code 'controller' (was RoleId = 2) |
| spr_UpdateAttendance | 67 | The sitting fee: one tagging row of the committee and the member (a row valid on the meeting date first, of two the highest CommitteeMemberId), and its fee only when IsFeeApplicable is 1; no tagging row gives 0. A member already stored as present keeps the stored fee; a member saved present for the first time, or after being stored absent, takes the tagging's fee then; absent stores 0. The stored row is found by committee, meeting and member (one row for a member in both grids). Attendance can be saved until the minutes are confirmed (before: until they were finalized); once confirmed: new Reason 43, nothing written |
| spr_UpdateMeetingChairman | 67 | The chairman can be saved until the minutes are confirmed; once confirmed: Reason 43, nothing written (before: Reason 1 from finalized minutes on) |
| spr_MinutesConfirmByMeetingId | 65 | The attendance rule of Minutes Finalisation again (fn_WorkflowState: a chairman set and one member present; only a meeting created after step 23). Not met: Reason 18, nothing written. Checked after the acting user (8, 38), Reason 4 and Reason 3 |
| spr_GetTotAmtByMemberId | baseline | The total counts committee-member rows only (MemberOf = 'C'), as the tables of the certificate do |

- Unchanged on purpose: tagging and untagging the meeting's members stays frozen from Minutes Finalisation
  (spr_AddEditMeetingMember, spr_DeleteMeetingMemberByMeetingMemberId, Reason 1). The THROW of the replaced texts stays
  as it was.
- Guards of the Fix (it stops, changing nothing): the database name like BMMS%; no open transaction in the window; step 70
  installed; the four functions it uses exist (fn_ActingUserRefusal, fn_DashboardActionItemScope,
  fn_CommitteeMemberDateCheck, fn_WorkflowState); each of the 11 is at its step 70 text or carries the step 71 marker.
  Texts are compared by SHA-1 with CR, the spaces and tabs at the end of every line and the blank lines at the end of the
  text removed. Safe to run again.
- Order: after step 70 and before the SX7 build is put in place (the build passes the new parameters of
  spr_AgendaFinalizeByMeetingId). The SX6 pages still work against a step 71 database; the SX7 pages do not work against
  a step 70 database.
- Re-run rule: running step 48, 53, 62, 65, 67 or 69 (or an older script or Rollback that holds one of the 11) after step
  71 puts back a text without the fixes; the Check script reads step 71 Partly: run Fix 71 again.
- Rollback: BMMS-Rollback-ProcedureFixes-Step71.sql puts back the 11 step 70 texts in one transaction and checks each by
  SHA-1. Ten are put back with ALTER PROCEDURE; spr_GetTotAmtByMemberId, whose baseline text spells "create" in small
  letters (an ALTER would store "CREATE"), is dropped and created inside the transaction and the rights given or denied on
  the procedure itself are written again. It refuses when no procedure carries the marker (a second Rollback is refused)
  and when a text neither carries the marker nor is the step 70 text. Put back the SX6 build first. Data written while
  step 71 was installed stays.
- Test script BMMS-Test-ProcedureFixes-Step71.sql (122 rows, BMMS_Test only). See chapter 10.
- Known items of step 71 are in Database/README.md, not here.

### Step 72 (SX8): the print order of three masters, the Member Type Code, the backup folder setting

Step 72 (BMMS-Fix-MasterOrder-Step72.sql, marker MasterOrder-Step72) replaces eight procedures, each keeping its
earlier markers, and adds four procedures, one function, one table and one App_Setting row. No right changes: the new
procedures are reached through EXECUTE on schema dbo (step 70). BMMS-Check-InstalledSteps.sql has 16 rows for it: the
14 objects, the table Step72_Order_Keep and the setting row BackupFolder.

| Object | Kind | What step 72 does |
|---|---|---|
| Step72_Order_Keep | Table, new | Written on the first run only: the order number of every Department, Subject_Type and Member_Type row before the step (TableName, RowId, OldOrder, KeptOn). The Rollback reads it and drops it |
| Department.OrderNo, Subject_Type.OrderNo, Member_Type.DisplayOrder | Data | Renumbered once to 1..n in their order before the step (NULL last, then name, then id); a table already at 1..n keeps its numbers. Member_Type has one sequence over the whole table, committee and meeting types together |
| App_Setting row BackupFolder | Row | Inserted with '' when missing; a value already set is kept. See "Settings rows" |
| fn_NextMemberTypeCode | Function, new | The next code: MT and three digits, one more than the highest code of that form (none: MT001); after MT999 it returns '' |
| spr_GetNextMemberTypeCode | Procedure, replaced (baseline) | Returns fn_NextMemberTypeCode; the page shows it as a preview |
| spr_AddEditMemberType | Procedure, replaced (step 57) | Save: the table is locked (UPDLOCK, HOLDLOCK), the code is generated under the lock and a posted code is ignored (ReasonDetail CodesUsedUp when none is left), the new row gets the last DisplayOrder + 1. @DisplayOrder is kept for older callers and ignored; an Update does not write the order |
| spr_AddEditDepartment, spr_AddEditSubjectType | Procedures, replaced (steps 56 and 66) | Save: the table is locked and the new row gets the last OrderNo + 1. @OrderNo is kept and ignored; an Update does not write the order |
| spr_DeleteDepartmentByDeptId, spr_DeleteSubjectTypeBySubjectTypeId, spr_DeleteMemberTypeByMemberTypeId | Procedures, replaced (steps 66, 66 and 40) | The table is locked first; after the delete every row below moves up one place |
| spr_GetMemberType | Procedure, replaced (step 21) | The list is in DisplayOrder (was: Used On, then the order) |
| spr_MoveDepartment, spr_MoveSubjectType, spr_MoveMemberType | Procedures, new | One row moves one place up ('U') or down ('D') past the neighbour the page showed (@NeighbourId). The acting-user check of that master's save procedure (Reason 8; 4 not an Admin for Department and Member Type, 38 for Subject Type), the table lock of Add and Delete, one UPDATE that swaps the two numbers, one transaction. Reasons 44 (already first or last), 45 (the neighbour is not the one the page showed) and 46 (the row no longer exists); nothing is written on a refusal. A move writes no audit row and no governance row, as an Edit of these masters writes none |
| spr_SetBackupFolder | Procedure, new | Saves (or with @CheckOnly = 1 only checks) the backup folder; only an active Admin (Reason 8 or 4). Checks in order: at most 200 characters ('Length'), no control character, < > " pipe ? * or character the database cannot store ('Characters'), not a network folder unless @FromScript = 1 and the login is a sysadmin ('Network'), a full drive or network path without "." or ".." parts ('NotFullPath'), a folder SQL Server sees ('NotFound'; 'NotChecked' when no answer comes). Reason 3 with that ReasonDetail, nothing written. A changed value writes App_Setting, one Audit_Trail_Master row and one Governance_Change_Log row (ChangeType ST; Source 'spr_SetBackupFolder/page', or 'spr_SetBackupFolder/script:' and ORIGINAL_LOGIN() cut to 64 characters) |
| spr_GetBackupFolderSeen | Procedure, new, internal | Only spr_SetBackupFolder calls it (a call at nest level 1 is refused). The acting user must be an active Admin; for a login that is not a sysadmin only a drive path is looked up (an allow-list). Reads sys.dm_os_file_exists, which answers as the SQL Server service, the same for every login. Kept apart so that a missing function (before SQL Server 2017, Azure SQL Database) raises its error here and spr_SetBackupFolder catches it as 'NotChecked' |

- Why not xp_fileexist: it answers "no folder" to a login that is not a sysadmin, without looking (the site's login,
  proved with a real connection in the owner's test D, Database/README.md section Step SX8). No object calls it.
- Check folder therefore needs SQL Server 2017 or later. On an older server or Azure SQL Database every folder gets
  'NotChecked' and nothing is saved, from the page and from BMMS-Set-BackupFolder.sql alike.
- Guards of the Fix (it stops, changing nothing): the database name like BMMS%; no open transaction in the window; step 71
  installed; each of the eight replaced procedures at its step 71 text or carrying the step 72 marker (SHA-1 with CR,
  trailing spaces and tabs and trailing blank lines removed). Safe to run again: a second run changes 0 rows and keeps
  the setting row.
- Order: after step 71 and before the SX8 build is put in place.
- Re-run rule: running step 21, 39, 40, 56, 57 or 66, or BMMS-Fix-Delete-Procedures.sql (or an older script or Rollback
  that holds one of the eight) after step 72 puts back a text without this step; the Check script reads step 72 Partly:
  run Fix 72 again.
- Rollback: BMMS-Rollback-MasterOrder-Step72.sql puts back the eight step 71 texts (checked by SHA-1), the order numbers
  of Step72_Order_Keep for the rows that still exist (a row added while step 72 was installed keeps its number), drops
  the new objects and the keep table and deletes the setting row BackupFolder, in one transaction. A second Rollback is
  refused. Put back the SX7 build first.
- BMMS-Set-BackupFolder.sql: the installer's way to set the folder through spr_SetBackupFolder as the protected system
  account; the only way to set a network folder. See chapter 09, "The backup folder".
- Test script BMMS-Test-MasterOrder-Step72.sql (217 rows, BMMS_Test only). See chapter 10.
- Known items of step 72 are in Database/README.md, not here.

### Step 73 (SX9): report order and Controller-approved items only

Step 73 (BMMS-Fix-ReportSort-Step73.sql, marker ReportSort-Step73) replaces three procedures, each keeping its earlier
marker (ManagerScope-Step54, ReportAccess-Step41). No table, view, right or data changes; the columns returned are
unchanged. BMMS-Check-InstalledSteps.sql has 3 rows for it.

| Object | Kind | What step 73 does |
|---|---|---|
| spr_GetAgendaReport | Procedure, replaced (step 54) | New parameter @SortBy INT = 1 after @OrderBy: 1 Agenda No, 2 Subject No, 3 Department, 4 Subject Type. A value other than 1 to 4, or NULL, gives Reason 47 and no rows, checked after Reason 8 and Reason 4. Filter: AgendaStatusCode 'ACA' and SubjectNo greater than 0 (before: 'ACA' only). Order: with @OrderBy 2 first the department (Department.OrderNo, then DepartmentName, then DepartmentId; before: DepartmentId), else the committee; then MeetingId; then the sort (Subject No; Department.OrderNo then DepartmentId; Subject_Type.OrderNo then SubjectTypeId); then Agenda No, then AgendaId. Department and Subject_Type are joined (LEFT JOIN); View_Agenda is unchanged |
| spr_GetMinutesReportByUser | Procedure, replaced (step 54) | Joined to Agenda: only AgendaStatusCode 'ACA' and SubjectNo greater than 0. Order: CommitteeId, MeetingId, SubjectNo, then Agenda No, then MinutesId. The finalised / confirmed rule and the Manager scope unchanged |
| spr_GetMinutesReportAllStatus | Procedure, replaced (step 41) | The same filter and order. The acting user is read with AccountStatus 1 and IsSystem 0, as in the other two (before: no IsSystem test), so the protected system account gets Reason 8 |

- Agenda No order: the text after the last "-" of AgendaNo (the whole value when it has none), as a BIGINT when it is all
  digits and at most 18 long, otherwise after every number; then AgendaNo with COLLATE Latin1_General_BIN2. So
  C08-00003-9 comes before C08-00003-10. Every tie ends in Agenda No order.
- The page checks the posted Sort by value against a fixed map (BMMSBAL/ReportsMgr.cs, TryGetReportSort: AgendaNo 1,
  SubjectNo 2, Department 3, SubjectType 4, ordinal) before it calls the procedure; the procedure checks 1 to 4 again.
  No dynamic SQL.
- An item approved by the Controller with no Subject No is in none of the four reports since this step. Test 73 prints
  the count as an INFO row; Database/README.md (section Step SX9) says what to do when it is not 0, and its Known items
  how such an item can arise.
- Guards of the Fix (it stops, changing nothing): the database name like BMMS%; no open transaction in the window; step 72
  installed; fn_ManagerDepartments, View_Agenda and View_Minute present; each of the three at its step 54 / step 41 text
  or carrying the step 73 marker (SHA-1 with CR, trailing spaces and tabs and trailing blank lines and whitespace
  removed). Safe to run again.
- Order: after step 72 and before the SX9 build (the SX9 pages pass @SortBy; the SX8 pages still work against step 73,
  @SortBy has a default). On Azure SQL Database: Fix 71, Fix 72, Fix 73, then the publish.
- Re-run rule: the Fix and Rollback scripts of steps 41 and 54 stop while step 73 is installed. An older script that
  holds one of the three texts puts back a text without this step; the Check script reads step 73 Partly: run Fix 73
  again.
- Rollback: BMMS-Rollback-ReportSort-Step73.sql puts back the three step 72 texts with ALTER, each checked by SHA-1, in one
  transaction. It refuses when step 73 is not installed or a text is neither the step 73 nor the step 72 one. Put back
  the SX8 build first.
- Test script BMMS-Test-ReportSort-Step73.sql (40 rows, BMMS_Test only). See chapter 10.
- Known items of step 73 are in Database/README.md, not here.

### Step 74 (SX11): a department or designation in use stays active

Step 74 (BMMS-Fix-InactiveInUse-Step74.sql, marker InactiveInUse-Step74) replaces three procedures, each keeping its
earlier markers as comments, and adds two indexes. No table, right or data changes; the parameters and the result row
of the three procedures are unchanged. BMMS-Check-InstalledSteps.sql has 5 rows for it (3 markers, 2 indexes).

| Object | Kind | What step 74 does |
|---|---|---|
| spr_AddEditDepartment | Procedure, replaced (step 72) | An Update that makes an active department inactive is refused with Reason 48 while any user, active or inactive, has it as home department (Users.DepartmentId) or has an open Departments managed row for it (User_Department, EffectiveTo empty). ReasonDetail is "[number of users]\|[the first five user names, by name, joined with ", "]". Nothing is saved and no governance row is written. An Update of a department that is already inactive, and a change to active, are not checked (owner E) |
| spr_AddEditDesignation | Procedure, replaced (step 66) | The same for a designation any user has (Users.DesignationId): Reason 49 |
| spr_AddEditUser | Procedure, replaced (step 63) | Reason 50 when the designation is inactive, on Save and on an Update that changes the designation (a stored designation is kept as it is, active or not). Save also checks again under the lock that the home department and the posted departments are active (Reason 23, DepartmentInactive; the home department now also when @DepartmentIds is NULL) |
| IX_Users_DepartmentId | Index, new | Users (DepartmentId) (owner F) |
| IX_Users_DesignationId | Index, new | Users (DesignationId) (owner F) |

- Locks: each master save locks its own row (UPDLOCK, HOLDLOCK), then reads the user rows with UPDLOCK, HOLDLOCK.
  spr_AddEditUser locks the department, the posted departments and the designation rows before the user rows. The order
  is the same in all three, so a user save and a status change wait for each other. On Update spr_AddEditUser checks
  again under the lock only a changed designation and newly posted departments, not a changed home department (the page
  checks that, outside the lock); this gap is in the Known items of Database/README.md. The two indexes keep the locked
  reads to the rows of one department or designation.
- The pages build the messages from ReasonDetail (BMMSBAL/MeetingMgr.cs, MeetingChangeReason.InUseMessage); the User
  Master page also checks an inactive department or designation itself before the call (chapter 05, "Inactive department
  or designation in User Master (step SX11)").
- Guards of the Fix (it stops, changing nothing): the database name like BMMS%; no open transaction in the window; step 73
  installed; each of the three procedures at its earlier text or carrying the step 74 marker (SHA-1 with CR, trailing
  spaces and tabs and trailing blank lines and whitespace removed). Safe to run again: the second run says the indexes
  are already there.
- Order: after step 73 and before the SX11 build (the SX11 pages map Reasons 48, 49 and 50).
- Re-run rule (owner G: no guard is added to the older scripts): re-running an older Fix or Rollback that holds one of
  the three texts (spr_AddEditDepartment steps 56 and 72; spr_AddEditDesignation step 66; spr_AddEditUser steps Stage1,
  39, 52, 53, 54, 56 and 63) puts back a text without this step; the Check script reads step 74 Partly: run Fix 74 again.
- Rollback: BMMS-Rollback-InactiveInUse-Step74.sql puts back the three step 73 texts with ALTER and drops the two
  indexes, each text checked by SHA-1, in one transaction. It refuses when step 74 is not installed or a text is neither
  the step 74 nor the step 73 one. The SX10 pages work on a step 74 database; there a refused Department Update shows
  "Record Not Saved" and a refused Designation Update its general refusal text.
- Test script BMMS-Test-InactiveInUse-Step74.sql (35 checks, BMMS_Test only; part 2 works on ZZ74 rows in one
  transaction that is rolled back). See chapter 10.
- Known items of step 74 are in Database/README.md, not here.

### Users, roles and the user history

User_Role and User_Department (the history, step 39) are written only by spr_AddEditUser,
spr_SetUserStatusByUserId, spr_DeleteUserByUserId and spr_sys_ResetDatabase; no other procedure in the
catalog has an INSERT, UPDATE or DELETE on them. The Roles table has no write procedure in the
catalog (see the open point on the role procedures below). The tables are described in "Users, roles and
history"; the section "History tables" will describe how the periods are opened and closed.

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_AddEditUser | UserDB.AddEditUser (15th parameter @DepartmentIds only when the caller passes a list) | Users, User_Role, User_Department (INSERT and UPDATE) | Full (also OUTPUT @OutResult, @OutReason) | 39 (replaced in 52: Reason 24 detail open/past/department; in 63: the User ID rule, Reasons 36 and 37, a new user marked to change the password; in 74: Reason 50 and the locks, see "Step 74 (SX11)") |
| spr_DeleteUserByUserId | UserDB.DeleteUserByUserId | Users, User_Role, User_Department, Alert_User_Map, ActionItem_User_Map (DELETE) | Full (also OUTPUT) | 39 |
| spr_SetUserStatusByUserId | UserDB.SetUserStatusByUserId | Users, User_Role, User_Department (deactivate closes the open rows; activate opens them again) | Full (also OUTPUT) | 39 (replaced in 52: Deactivate of an active Manager runs rule 12) |
| spr_ResetPasswordByUserId | UserDB.ResetPasswordByUserId | Users (Password, UpdatedOn, UpdatedBy; since step 63 MustChangePassword, SignInStamp, and on an Admin's reset FailedSignInCount and LockedUntil); Audit_Trail_Master (one row when a reset ends a pause) | Full (also OUTPUT) | 13, 63 |
| spr_CheckUserChange | UserDB.CheckUserChange | none (checks a planned change without making it) | Full (Result 1 when Reason is 0) | 13 |
| spr_LockUserByUserId | UserDB.LockUserByUserId (BMMSBAL UserMgr.LockUserByUserId passes through; the one call in BMMS/Default.aspx.cs is commented out) | none | No: retired, raises error 50002 and points to spr_SetUserStatusByUserId | 14 |
| spr_GetUser | UserDB.GetUserList | none | No (reads View_Users) | 18 |
| spr_GetActiveUserList | UserDB.GetActiveUserList | none | No (same rows as spr_GetUser, active users only) | 18 |
| spr_GetUserByUserId | UserDB.GetUserByUserId, UserDB.GetUserDataTableByUserId | none | No | baseline |
| spr_GetUserListForUserPage | UserDB.GetUserListForUserPage | none | No (View_Users rows plus CanEdit, CanChangeRole, CanDelete, CanDeactivate, CanActivate, ManagedCount; the Can columns call fn_UserChangeRefusal) | 18 |
| spr_GetUserDepartmentMap | UserDB.GetUserDepartmentMap | none | No (the open departments, home department first; @UserId NULL means every user) | 39 |
| spr_GetRole | RoleDB.GetRoleList | none | No | baseline |

Notes on these rows, from the procedure headers:

- spr_AddEditUser: Save is checked as Create (acting user = CreatedBy), Update as Edit and, when the
  role really changes, as RoleChange (acting user = UpdatedBy). @DepartmentIds is the comma list of the
  user's departments (digits and commas, at most 2000 characters). Only a Manager may have several
  departments, and the home department must be in the list. A role change away from Manager closes the
  other departments and is refused when the user is the last active Manager of a department with items
  waiting, or items waiting at AC are routed to him. On success ReasonDetail names the departments
  closed (written in the text as `MappingsClosed:` followed by the names).
- spr_SetUserStatusByUserId: Deactivate closes every open role and department row; Activate is refused
  while the home department is inactive, otherwise opens the role row and the home department, and for a
  Manager the other departments closed by the last deactivation (an inactive one is skipped and named in
  ReasonDetail).
- spr_DeleteUserByUserId: rows the user wrote in another user's history (CreatedBy, ClosedBy) are kept as
  history and refuse the delete; the user's own User_Role and User_Department rows are removed with an
  otherwise unused user.
- spr_ResetPasswordByUserId: the data-layer method returns the Result value; if the procedure returns no
  row (the version from before step 13) it returns 1, as its comment says.

### User-protection functions

These decide who may change which account. They are called inside procedures, not from the data layer.

| Function | Type | Called from (catalog text) | Writes | Returns | Step |
|---|---|---|---|---|---|
| fn_UserChangeRefusal(@ActingUserId, @TargetUserId, @Action, @NewRoleId) | Scalar, returns INT: 0 when the change is allowed, otherwise the refusal code | spr_AddEditUser, spr_CheckUserChange, spr_DeleteUserByUserId, spr_GetUserListForUserPage, spr_ResetPasswordByUserId, spr_SetUserStatusByUserId | none (a function cannot write) | A Reason code, not the Result columns. Since step 40 (RA1a) the Controller has no branch of its own: it has the rule of every role other than Admin, so it may only Edit and ResetPassword its own account, and Create or any action on another account gives code 4 (the Admin rule and codes 1, 2, 3, 7 and 8 are unchanged) | 18, 40 (text replaced; the markers of steps 13, 14 and 18 are kept) |
| fn_ManagerReleaseRefusal(@UserId, @DepartmentId, @Personal) | Inline table function: one row per finding (Kind 'D' last active Manager of a department with items waiting at AC; Kind 'P' and Kind 'Q', when @Personal is 1, items routed to the user himself: since step 52 read from fn_AgendaWaitingFor, P with the meeting date not passed or no date, Q with it passed, the agenda never finalized), none when nothing stops it | spr_AddEditUser; since step 52 also spr_SetUserStatusByUserId | none | Rows (Kind, DepartmentId, DepartmentName, Items) | 39 (replaced in 52) |

Actions the first function knows (from its text): Create, Edit, Delete, Deactivate, Activate,
RoleChange and ResetPassword. It treats the protected system account (Users.IsSystem = 1) as untouchable
except that the account may change its own password. The recommended hardening that rests on it is in
the Security chapter.

### Masters

All masters follow one pattern: a list, a read by key, a next-code procedure, one AddEdit and one Delete.
The Delete procedures count the rows in the tables that point to the master and delete only when every
count is zero (header of BMMS-Fix-Delete-Procedures.sql, as it appears in the catalog text of
spr_DeleteCommitteeByCommitteeId). The AddEdit procedures of the plain masters returned nothing until step 66, so a
refusal was not reported by them; since step 66 the save and delete procedures of the masters return Result, Reason and
ReasonDetail and check the acting user (see "Step 66 (SP3b3)").

#### Department

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetDepartment | DepartmentDB.GetDepartmentList | none | No | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetDepartmentByDeptId | DepartmentDB.GetDepartmentByDeptId | none | No | baseline |
| spr_GetNextDeptCode | DepartmentDB.GetNextDeptCode | none | No | baseline |
| spr_AddEditDepartment | DepartmentDB.AddEditDepartment (since SX11 it also returns ReasonDetail) | Department | No | baseline (replaced in 56 and 72: the order, see "Step 72 (SX8)"; in 74: Reason 48, see "Step 74 (SX11)") |
| spr_MoveDepartment | DepartmentDB.MoveDepartment | Department (OrderNo of two rows) | Full (Reasons 8, 4, 44, 45, 46) | 72 |
| spr_DeleteDepartmentByDeptId | DepartmentDB.DeleteDepartmentByDeptId and DepartmentDB.DeleteDepartment | Department (DELETE) | Full (Result as before step 39, Reason and ReasonDetail added; refused while a user has an open mapping to the department or only closed mappings exist) | 39 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; in 72: the gap closed, see "Step 72 (SX8)") |

#### Designation

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetDesignation | DesignationDB.GetDesignationList | none | No | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetDesignationByDesignationId | DesignationDB.GetDesignationByDesignationId | none | No | baseline |
| spr_GetNextDesignationCode | DesignationDB.GetNextDesignationCode | none | No | baseline |
| spr_AddEditDesignation | DesignationDB.AddEditDesignation | Designation | Full | baseline (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; in 74: Reason 49, see "Step 74 (SX11)") |
| spr_DeleteDesignationByDesignationId | DesignationDB.DeleteDesignationByDesignationId | Designation (DELETE) | Full | 2 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)") |

#### Member

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetMember | MemberDB.GetMemberList | none | No | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetMemberByMemberId | MemberDB.GetMemberByMemberId, MemberDB.GetMemberDTbyMemberId | none | No | baseline |
| spr_GetMemberByMemberType | MemberDB.GetMemberByMemberType | none | No | baseline |
| spr_GetUnTagMemberByCommitteeId | MemberDB.GetUnTagMemberByCommitteeId | none | No | baseline |
| spr_GetUnTagMemberByMeetingId | MemberDB.GetUnTagMemberByMeetingId | none | No | baseline |
| spr_GetNextMemberCode | MemberDB.GetNextMemberCode | none | No | baseline |
| spr_AddEditMember | MemberDB.AddEditMember | Member; Committee_Member (an edit that sets a relieving date copies it into CessationDate of the member's committee rows that have none); a State_Id of 0 or blank is stored as NULL | Full | 6 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_DeleteMemberByMemberId | MemberDB.DeleteMemberByMemberId | Member (DELETE) | Full | 6 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; replaced in 67: Controller only, see "Step 67 (RA2)") |

#### Member type

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetMemberType | MemberTypeDB.GetMemberTypeList | none | No | 21 (replaced in 72: in display order) |
| spr_GetMemberTypeByMemberTypeId | MemberTypeDB.GetMemberTypeByMemberTypeId | none | No | 21 |
| spr_GetMemberTypeForTagging | MemberTypeDB.GetMemberTypeForTagging | none | No | 21 |
| spr_GetNextMemberTypeCode | MemberTypeDB.GetNextMemberTypeCode | none | No | baseline (replaced in 72: fn_NextMemberTypeCode) |
| spr_MoveMemberType | MemberTypeDB.MoveMemberType | Member_Type (DisplayOrder of two rows) | Full (Reasons 8, 4, 44, 45, 46) | 72 |
| spr_AddEditMemberType | MemberTypeDB.AddEditMemberType | Member_Type | Full (an active Admin only since step 40, RA1a: a Controller gets Reason 4; a reserved type cannot be edited; the acting user and server time are stored, the CreatedOn, CreatedBy, UpdatedOn and UpdatedBy parameters are kept for the older build and not used; an error is re-raised with RAISERROR instead of THROW since step 40; the list of control characters is made inside the procedure since step 57, no read of master) | 21, 40, 57 |
| spr_DeleteMemberTypeByMemberTypeId | MemberTypeDB.DeleteMemberTypeByMemberTypeId | Member_Type (DELETE) | Full (an active Admin only since step 40: a Controller gets Reason 4; not a reserved type, not a type in use; RAISERROR instead of THROW since step 40) | 21, 40 |

#### Subject type

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetSubjectType | SubjectTypeDB.GetSubjectTypeList | none | No | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetSubjectTypeBySubjectTypeId | SubjectTypeDB.GetSubjectTypeBySubjectTypeId | none | No | baseline |
| spr_GetNextSubjectTypeCode | SubjectTypeDB.GetNextSubjectTypeCode | none | No | baseline |
| spr_AddEditSubjectType | SubjectTypeDB.AddEditSubjectType | Subject_Type | Full | baseline (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; in 72: the order) |
| spr_MoveSubjectType | SubjectTypeDB.MoveSubjectType | Subject_Type (OrderNo of two rows) | Full (Reasons 8, 38, 44, 45, 46) | 72 |
| spr_DeleteSubjectTypeBySubjectTypeId | SubjectTypeDB.DeleteSubjectTypeBySubjectTypeId | Subject_Type (DELETE) | Full | 2 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; in 72: the gap closed) |

#### Decision type

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetDecisionType | DecisionTypeDB.GetDecisionTypeList | none | No | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetDecisionTypeByDecisionTypeId | DecisionTypeDB.GetDecisionTypeByDecisionTypeId | none | No | baseline |
| spr_GetNextDecisionTypeCode | DecisionTypeDB.GetNextDecisionTypeCode | none | No | baseline |
| spr_AddEditDecisionType | DecisionTypeDB.AddEditDecisionType | Decision_Type | Full | baseline (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)") |
| spr_DeleteDecisionTypeByDecisionTypeId | DecisionTypeDB.DeleteDecisionTypeByDecisionTypeId | Decision_Type (DELETE; blocked while Minutes use the type) | Full | 2 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)") |

#### Committee

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetCommittee | CommitteeDB.GetCommitteeList | none | No | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetCommitteeByCommitteeId | CommitteeDB.GetCommitteeByCommitteeId | none | No | baseline |
| spr_GetNextCommitteeCode | CommitteeDB.GetNextCommitteeCode | none | No | baseline |
| spr_AddEditCommittee | CommitteeDB.AddEditCommittee | Committee; Alert_Master and Alert_User_Map (an alert of type CC on Save and CU on Update, to the active users other than the creator, the system account and, since step 53, the Admin role; since step 55 the users of fn_FunctionalUsers) | Full | 18 (replaced in 53 and 55) (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_DeleteCommitteeByCommitteeId | CommitteeDB.DeleteCommitteeByCommitteeId | Committee (DELETE; blocked while a Meeting or Committee_Member row points to it) | Full | 2 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; replaced in 67: Controller only, see "Step 67 (RA2)") |

#### Committee member

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetCommitteeMember | CommitteeMemberDB.GetCommitteeMemberList | none | No | baseline |
| spr_GetCommitteeMemberByCommitteeId | CommitteeMemberDB.GetCommitteeMemberByCommitteeId (uses fn_CommitteeMemberDateCheck) | none | No | 16 |
| spr_GetCommitteeMemberForUnTag | CommitteeMemberDB.GetCommitteeMemberForUnTag (Committee Member Tag / UnTag) | none | No | 68 (new, see "Step 68 (MD1)") |
| spr_GetCommitteeMemberByCommitteeMemberId | CommitteeMemberDB.GetCommitteeMemberByCommitteeMemberId | none | No | baseline |
| spr_GetCommitteeMemberByMeetingId | CommitteeMemberDB.GetCommitteeMemberByMeetingId (uses fn_CommitteeMemberDateCheck) | none | No | 16 |
| dbo.GetCommitteeMemberByMeetingId (no spr_ prefix) | Not called from the code (the data-layer method of that name calls spr_GetCommitteeMemberByMeetingId) | none | No (View_Committee_Member joined to Meeting and Attendance) | baseline |
| spr_GetNextCommitteeMemberCode | None since step SX5 (C4: CommitteeMemberDB.GetNextCommitteeMemberCode removed); not in the catalog (see "Called by the code, not in the database") | not applicable | not applicable | not applicable |
| spr_AddEditCommitteeMember | CommitteeMemberDB.AddEditCommitteeMember | Committee_Member | Full (the type must be an active committee type, unless an edit keeps the row's current type) | 21 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_DeleteCommitteeMemberByCommitteeMemberId | CommitteeMemberDB.DeleteCommitteeMemberByCommitteeMemberId | Committee_Member (DELETE; blocked while Attendance holds the same committee and member) | Full | 2 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)"; replaced in 67: Controller only, see "Step 67 (RA2)") |

The two attendance procedures that CommitteeMemberDB also calls (spr_GetPresentCommitteeMemberByCommitteeId
and spr_GetSittingFeesApplicable) belong to part 2.

#### State and code lookups

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetStateMaster | UtilitiesDB.GetStateMaster | none | No | baseline |
| spr_GetSysCodeSetting | SysCodeDB.GetSysCodeSetting | none | No | baseline |

State_Master has no write procedure in the catalog.

### Settings

Settings are rows of App_Setting. A change goes through a procedure that checks the acting user is an
active Admin and writes one Audit_Trail_Master row (Audit_Table 'App_Setting') when the value changed.

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetAppSetting | UtilitiesDB.GetAppSetting | none | No (one setting with the last change taken from Audit_Trail_Master) | 16 |
| spr_SetAppSetting | UtilitiesDB.SetAppSetting | App_Setting, Audit_Trail_Master; in a transaction (own, or a savepoint inside the caller's) | Full; only the setting AgendaControllerBypass with the value 0 or 1 is accepted | 16 |
| spr_SetDepartmentManagerRule | UtilitiesDB.SetDepartmentManagerRule | App_Setting, Audit_Trail_Master | Full; the setting DeptNoManagerAction, values 'refuse' and 'controller'; the header says it was stored only; since step 53 fn_AgendaRoute reads it | 39 |
| spr_SetLogRetentionDays | UtilitiesDB.SetLogRetentionDays | App_Setting (the row added when missing), Audit_Trail_Master; in a transaction (own, or a savepoint inside the caller's) | Full; the setting LogRetentionDays, a whole number from 30 to 730 | 60 |
| spr_GetOrganisationSettings | UtilitiesDB.GetOrganisationSettings | none | No (always the 12 organisation settings in a fixed order, with the last change) | 19 |
| spr_SetOrganisationSettings | UtilitiesDB.SetOrganisationSettings | App_Setting, Audit_Trail_Master (all 12 saved, or none) | Full | 19, 57 |
| spr_RecordOrganisationLogo | UtilitiesDB.RecordOrganisationLogo | Audit_Trail_Master (one row for an Upload or Remove; the file itself is kept by the application, which writes or deletes it only after Result = 1) | Full | 19 |

The rows of App_Setting are described in "Settings rows".

### SMTP

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetSMTPMaster | UtilitiesDB.GetSMTPMaster | none | No | baseline |
| spr_UpdateSMTPMaster | UtilitiesDB.UpdateSMTPMaster | SMTP_Master (UPDATE every row; INSERT when the table is empty; the table is locked until commit; @EnableSsl NULL keeps the stored value) | Full | 30, 64 (replaced in 66: the acting user and the role, see "Step 66 (SP3b3)") |
| spr_sys_SetSmtpDefault | Not called from the code; called by spr_sys_ResetDatabase and run by hand on a new database (Database/README.md, step 30) | SMTP_Master (DELETE all rows, INSERT one safe default row) | Full when @ReturnRow = 1 (the default), also OUTPUT @Result, @Reason; Reason 3 when the named database is not the current one | 30 |

The default row cannot send real mail: server localhost, port 25, no user name or password, no Bcc
(header of spr_sys_SetSmtpDefault). The parameter sizes of spr_UpdateSMTPMaster are unchanged: a From
or Bcc address longer than 50 characters is cut (its header calls this a known item).

### Reset Database and backup

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_sys_ResetDatabase | UtilitiesDB.ResetDatabase (own command, 300-second timeout); UtilitiesDB.GetDatabaseName reads DB_NAME() for the confirm text | See below | Full (also OUTPUT @Result, @Reason) | 39, 61, 63 |
| spr_AddEditAuditTrailSqlBackup | AuditTrail_DB.AddEditAuditTrailSqlBackup (through AuditTrail_Mgr; the session user as @ActingUserId) | Audit_Trail_SqlBackup (INSERT: file name, the acting user, time, IP address, server URL) | Full (Reason 8, 38; Admin only) | 69 |
| spr_GetAuditTrailSqlBackup | AuditTrail_DB.GetAuditTrailSqlBackup | none | No | baseline |

The backup itself is not a procedure: BMMSBAL/Sql_Backup_Mgr.cs runs `BACKUP DATABASE` with the path as a parameter (the
file name alone, so SQL Server's default backup folder, or the backup folder and the file name: since step 72 the setting
BackupFolder of System Settings, else the Web.config appSetting BackupFolder; `WITH
INIT, CHECKSUM`), and, since step SP2, reads `SERVERPROPERTY('EngineEdition')` as fixed text (an accepted exception to the
stored-procedures rule, chapter 08): editions other than 1 to 4 (5 is Azure SQL Database) get no backup.

What spr_sys_ResetDatabase does (its text as of step 61, BMMS-Fix-DefaultLogins-Step61.sql; the delete list is that of step 56, BMMS-Fix-GovernanceLog-Step56.sql, kept by step 59, which seeds the alert type AMN, and by step 61, which changes the seed and the error; and Database/README.md, steps 29, 30, 56 and RD1):

1. Prechecks, changing nothing: the acting user exists and is active (Reason 8), is an Admin (Reason 4),
   and the typed database name is the current database, compared without regard to case (Reason 3,
   ReasonDetail DatabaseName).
2. It saves every identity counter, then in one transaction (XACT_ABORT ON) deletes the rows of 29
   tables, child tables first: ActionItem_User_Map, Alert_User_Map, Meeting_Member, Committee_Member,
   Attendance, SysCodeSetting, the four audit tables (Audit_Trail_Master, Audit_Trail_SqlBackup,
   Audit_Trial_Login, Audit_Trail_SendMail), Action_Item, Alert_Master, Minutes, Agenda, Agenda_Status,
   Meeting, Committee, Member, Member_Type, Alert_Type, Decision_Type, Governance_Change_Log (cleared
   before the users, because its ChangedBy refers to Users), User_Department, User_Role, Users,
   Department, Designation, Subject_Type and Roles. It does not touch App_Setting, so the organisation
   settings and the other settings are kept.
3. It resets the identity counters after all clearing: the five tables that TRUNCATE used to clear
   (before step 29) and the two history tables start again at their seed, and since step 56 the counter of
   Governance_Change_Log does too; the other tables get RESEED 0.
4. It replaces the mail settings by the safe default (spr_sys_SetSmtpDefault, inside the transaction).
5. It seeds the default rows: the status and sex lookups in SysCodeSetting, Agenda_Status, Alert_Type,
   Member_Type (with scope and the reserved flag), Decision_Type, Subject_Type, Designation, Roles,
   one department (Admin), six default user accounts (the protected system account, Users.IsSystem = 1,
   and one login for each of the other five roles, since step 61), one open User_Role and
   User_Department row for each of those users, and one committee (Board of Directors). The values, the password hashes and the login names of the seeded accounts are in the
   procedure text and are deliberately not copied into this manual. The seeded passwords are hashes of
   the application's default password, which is kept in one place in the application code (the header
   names Common.DefaultPassword in BMMSBAL/Common.cs).
6. It writes one Audit_Trail_Master row (Audit_Table 'Database', Field_Name 'Reset', "Reset by" and
   the acting user's login name, Update_By 1), commits and returns Result 1. Since step 63 it also clears Sign_In_Failure
   with the login audit, and the six seed users must choose a new password at the first sign-in (MustChangePassword 1); each
   gets a new SignInStamp, so a session opened before the reset ends at its next request. On any error it rolls back,
   puts the identity counters back to their saved values and raises the error again. Since step 61 that is
   RAISERROR: error 50000, "Reset Database failed; nothing was changed (all rolled back): error [n]:
   [message]", with the original error number and message in the text (before, THROW kept the original
   number).

The Reset page types the database name first and the browser, the page and the procedure each compare it
(Database/README.md, step 29). Run the real reset only on a throw-away database, never on BMMS_Test or
BMMS (the same README section). A first install runs it once as dbo from SQL Server Management Studio,
because as the application login it stops at its first DBCC CHECKIDENT (chapter 09, "Reset Database"); since
step 70 that is the reseed of Audit_Trail_Master ("Step 70 (AR1)", owner decision D2).

### Audit trail

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetAuditTrailMasterByUserId | AuditTrail_DB.GetAuditTrailMasterByUserId (arguments: user, from date, to date, acting user) | none | No (no rows unless the acting user is an active Admin) | 69 |
| spr_SaveSendMail | Not in BMMSDAL: BMMSBAL/Common.cs SaveSendMail (called from BMMSBAL/Mail_Mgr.cs with the session user) | Audit_Trail_SendMail (INSERT: To, subject, body, attachment path, time, sender = the acting user) | Full (Reason 8, 38; every role) | 69 |
| spr_AddEditAuditTrialLogin, spr_RecordLoginByUserId | See "Login and session" | Audit_Trial_Login | No | baseline, 34 |
| spr_AddEditAuditTrailSqlBackup, spr_GetAuditTrailSqlBackup | See "Reset Database and backup" | Audit_Trail_SqlBackup | No | baseline |

Audit_Trail_Master is written by the procedures that change a setting, by spr_RecordOrganisationLogo,
by spr_sys_ResetDatabase and by procedures of part 2 (the agenda, minutes and re-route procedures).

### Views and functions of the areas in part 1

| Object | Type | What it does | Called from | Step |
|---|---|---|---|---|
| View_Users | View | Users joined to Department, Designation and Roles, with IsSystem and AccountStatus; it includes the Password column (the stored value) | spr_GetUser, spr_GetUserListForUserPage | 18 |
| View_Member | View | Member joined to Designation and State_Master (left join) | spr_GetMember, spr_GetMemberByMemberId, spr_GetUnTagMemberByCommitteeId, spr_GetUnTagMemberByMeetingId, spr_GetMeetingFullMember, spr_GetCommitteeMemberByMeetingId (Grep of 01-modules.sql.txt) | baseline |
| View_Committee_Member | View | Committee_Member joined to Committee, Member, Designation and Member_Type | dbo.GetCommitteeMemberByMeetingId, spr_GetCommitteeMember and the other committee member readers, spr_GetMeetingFullMember, spr_GetMemberByMemberType, spr_GetSittingFeesApplicable (Grep of 01-modules.sql.txt) | baseline |
| fn_CommitteeMemberDateCheck(@AppointmentDate, @CessationDate, @MeetingDate, @Check) | Scalar function, returns INT 1 or 0 | 'A' appointed on or before the meeting date, 'C' not ceased before it, 'B' both; equal dates are allowed; an empty or not-a-date cessation counts as not ceased | spr_GetCommitteeMemberByCommitteeId, spr_GetCommitteeMemberByMeetingId, spr_UpdateAttendance, spr_UpdateMeetingChairman | 16 |
| fn_diagramobjects | Scalar function | Counts the installed SSMS diagram objects (sp_upgraddiagrams, sysdiagrams and six other diagram procedures) | Not called from the code | baseline |
| sp_alterdiagram, sp_creatediagram, sp_dropdiagram, sp_helpdiagramdefinition, sp_helpdiagrams, sp_renamediagram, sp_upgraddiagrams | Procedures | SQL Server Management Studio diagram support; they insert, update and delete rows of sysdiagrams | Not called from the code | baseline |

The other views and functions are in "Views and functions of the areas in part 2".

### Open points in part 1

- Closed in step SX5 (C4): the data layer named seven procedures that are not in the catalog export
  (spr_GetAgenda, spr_GetNextCommitteeMemberCode, spr_GetNextMeetingMemberCode, spr_GetNextRoleCode,
  spr_GetRoleByRoleId, spr_AddEditRole, spr_DeleteRoleByRoleId). No page called them; their BMMSDAL and
  BMMSBAL methods were removed. See "Called by the code, not in the database".
- spr_GetCommittee and similar baseline procedures were not read in full; their "Writes: none" rests on
  the absence of INSERT, UPDATE and DELETE in the text, and "Returns: No" on the absence of the three
  columns.

### Part 2: agenda, meetings, minutes, action items, alerts and reports

This is part 2 of "Stored procedures and functions". The tables have the same columns as in part 1 and
are read as described in "How to read the tables". The areas that follow, down to "Report queries built in
the code", belong to part 2.

Two things apply to the procedures below that change data and return the Full result. Each one runs in
its own transaction, or in a savepoint when the caller already has one, takes update locks (UPDLOCK,
HOLDLOCK) on the meeting row and on the agenda or member row it starts from, and raises the error again
after rolling back. And the meeting carries the state that the rules read: Meeting.AgendaStatus ('Open'
or 'Close'), Meeting.MinutesStatus ('Open', 'F' finalized, 'C' confirmed) and Meeting.SubjectStatus
('Open' or 'Close'). The agenda status codes on Agenda are AC (Agenda Creation: waiting for the
Manager), AMA (Manager Approved, or sent straight to the Controllers), ACA (Controller Approved) and AMR
(Manager Rejected), as the reset procedure seeds them; ACR is named in the alert filters
(spr_GetAlertByUserId, spr_GetAlertMailId).

### Agenda entry and routing

New items are numbered by the procedure (committee code, meeting number and a three-digit counter,
built from the highest AgendaNo of the meeting). Which stage a new item starts at depends on who saves it:

| Saved by | Procedure | Starts at | Alert recipients (active users, system account left out) |
|---|---|---|---|
| A user | spr_AddEditAgenda, using fn_AgendaRoute for the creator and the item's department (since step 53) | In this order: refused when the Reporting Person (Users.ManagerId) is set but inactive (Reason 11); AMA when the Reporting Person is an active Controller (route C); AC when the department has an active Manager other than the creator (route M); otherwise by the setting DeptNoManagerAction: refused with Reason 29 (route R), or AMA with Agenda.RouteNote 'N' (route C, "sent to the Controller"); route C with no active Controller is refused (Reason 15). Before step 53: AC when the creator's manager is active and a Manager, otherwise AMA | Route M: one unread row for every active Manager of the department (spr_SetManagerAlertRows). Route C: the active Controllers. No row for the Admin role (before step 53: the Admins too) |
| A Manager | spr_AddEditAgendaByManager | AMA, MgrApprovedStatus 'Approved', MgrApprovedBy and MgrApprovedDate set to the acting user and the time | Controllers (RoleId 2; since step 71 read by the role code 'controller') and the users of the item's department; since step 53 no Admin role (before: Admins too); since step 54 also the other active Managers of the item's department (fn_DepartmentManagers), and the item is saved only in an active department of the acting Manager (fn_ManagerDepartments; Reason 30); since step 59 the creator gets no row and the row of every other active Manager of the department is marked RowAlertTypeCode 'AMN' (alert type AMN, "New item by another Manager") |
| A Controller | spr_AddEditAgendaByController | ACA, ControllerApprovedStatus 'Approved', ControllerApprovedBy and ControllerApprovedDate set; the next SubjectNo is given; if the meeting's agenda is already finalized the item also gets its Minutes row | The users of the item's department; since step 53 no Admin role (before: RoleId 1 too) |

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_AddEditAgenda | AgendaDB.AddEditAgenda (through the private SaveAgendaRow, which asks sys.parameters whether the procedure has @ChangedFields) | Agenda; Alert_Master and Alert_User_Map (new item; an Update marks the alert unread again for everyone but the acting user); Audit_Trail_Master (field changes); Minutes (an Update sets ActualResolution of the item's minute to the proposed resolution) | Full (also OUTPUT @ChangedFields, the comma list of changed fields, used for the update mail) | 37 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_AddEditAgendaByManager | AgendaDB.AddEditAgendaByManager | Agenda, Alert_Master, Alert_User_Map, Audit_Trail_Master, Minutes (UPDATE on edit) | Full (also OUTPUT @ChangedFields) | 37 (replaced in 53, 54 and 59) (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_AddEditAgendaByController | AgendaDB.AddEditAgendaByController | Agenda, Alert_Master, Alert_User_Map, Audit_Trail_Master, Minutes (INSERT for an item added after the finalisation; UPDATE on edit) | Full (also OUTPUT @ChangedFields) | 37 (replaced in 59: the move of a Manager's new item) (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_GetManagerItemCreationMailId | AgendaDB.GetManagerItemCreationMailId, through AgendaMgr.GetManagerItemCreationMailId (Agenda.aspx.cs GenerateMail, a Manager's new item) | none | The EmailId (one column) of the active, non-system Controllers with an address, one row each, by UserId. Parameters @ActingUserId; OUTPUT @Result, @Reason. Reason 8: the acting user is missing or inactive; Reason 4: a role other than Manager, or the system account; then no rows | 59 |
| spr_DeleteAgendaByAgendaId | AgendaDB.DeleteAgendaByAgendaId | Action_Item, Minutes, Agenda, Alert_Master (DELETE; its Alert_User_Map rows go with it through the cascade key) | Full | 16 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_UpdateAgendaShortText | AgendaDB.UpdateAgendaShortText (the short text edited on the minutes page) | Agenda (ShortText); Audit_Trail_Master when the text changed | Full | 31 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_GetNextAgendaNo | AgendaDB.GetNextAgendaNo | none | No (the number the next item would get; the save procedures build the number themselves) | baseline |
| spr_GetAgenda | None since step SX5 (C4: AgendaDB.GetAgenda removed); not in the catalog (see "Called by the code, not in the database") | not applicable | not applicable | not applicable |
| spr_GetAgendaByAgendaId | AgendaDB.GetAgendaByAgendaId | none | No (View_Agenda row) | baseline |
| spr_GetAgendaByMeetingId | AgendaDB.GetAgendaByMeetingId | none | No (View_Agenda) | 33 |
| spr_GetAgendaByMeetingIdDeptId | AgendaDB.GetAgendaByMeetingIdDeptId (second argument is a user id; the page header comment names the Manager's department and the items the Manager entered) | none | No (View_Agenda). Replaced in step 54: a Manager's departments are those of fn_ManagerDepartments, new optional parameter @DepartmentId | 33 (replaced in 54) (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_GetAgendaBySubjectNo | AgendaDB.GetAgendaBySubjectNo | none | No (View_Agenda) | baseline |
| spr_GetAgendaLockByMeetingId | AgendaDB.GetAgendaLockByMeetingId (BMMSBAL AgendaMgr throws if no row comes back) | none | No (AllowChange, Reason, ReasonDetail, from fn_AgendaChangeRefusal with the bypass allowed) | 16 |
| spr_GetAgendaCreationMailId | AgendaDB.GetAgendaCreationMailId (BMMSBAL AgendaMgr throws if no row comes back, except since step 69 when the Route column is there: then no row is a refusal) | none | No (Route, ManagerName, ActiveControllers, EmailId; at least one row for an allowed acting user (@UserId; Controller, Manager, User), none when refused (step 69); since step 53 also DepartmentManagers, RouteNote and DepartmentName, and the parameter @DepartmentId; route M returns the department's Managers, R none) | 20 (replaced in 53, 69) |
| spr_GetAgendaUpdateMailId | AgendaDB.GetAgendaUpdateMailId | none | No (the addresses of the users the refreshed alert is shown to, active, not the system account, not the Admin role, with an address; no rows unless the acting user is an active Controller, Manager or User, step 69) | 37 (replaced in 43: the Admin role is left out; replaced in 53: rows marked as handled are left out; replaced in 69) |
| spr_RerouteWaitingAgendas | Not called from the code; run once by Database/BMMS-Fix-AgendaRouting-Step20.sql (INSERT ... EXEC) and by BMMS-Test-AgendaRouting-Step20.sql | Agenda, Alert_Master, Alert_User_Map, Audit_Trail_Master (items waiting at AC whose creator now goes straight to the Controllers move to AMA; one audit row per item, written for the system account) | No (one row, Rerouted, the count) | 20 |

The agenda change refusal (fn_AgendaChangeRefusal) is the rule that the three save procedures, the
delete procedure, spr_UpdateSubjectNoByAgendaId and spr_GetAgendaLockByMeetingId share; it is described
under "Views and functions of the areas in part 2".

### Approval (Manager, Controller)

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_UpdateAgendaByAgendaId | AgendaDB.UpdateAgendaByAgendaId (a Manager or Controller approves or rejects) | Agenda (comments, approved status, who and when, AgendaStatusCode); Alert_Master (AlertTypeCode); Alert_User_Map (marked unread, the creator added; since step 53 the other Managers' rows marked 'H' and unmarked rows only marked unread); Audit_Trail_Master | Full | 35 (replaced in 44: the test "may this user act" reads fn_AgendaWaitingFor; replaced in 52: a Manager's decision after the meeting date is refused, Reason 28; replaced in 53: every Manager of the item's department may decide, the other Managers' rows are marked handled) |
| spr_GetAgendaApprovalState | AgendaDB.GetAgendaApprovalState, through AgendaMgr (the Agenda Alert panel and the check before Approve and Reject, BMMS/DashBoard/DashBoard.aspx.cs) | none | What the acting user may do with one agenda item. Parameters @ActingUserId, @AgendaId; OUTPUT @Result, @Reason, @CanApprove, @CanReject, @AgendaOpen, @DateOpen (each flag 0 or 1). Reason 12 the system account, 8 the acting user missing or inactive, 4 the item does not exist; then every flag is 0. @AgendaOpen: the meeting's agenda is Open (NULL counts as Open). @DateOpen: the meeting has no date or its date is today or later by the database server's date. @CanApprove and @CanReject come from fn_AgendaWaitingFor | 44 |
| spr_GetDashboardApprovals | AgendaDB.GetDashboardApprovals, through AgendaMgr (the My approvals panel) | none | The items that wait for the acting user (fn_AgendaWaitingFor, IsWaiting = 1), newest meeting first (MeetingDate, MeetingId descending, then AgendaNo), a page of 10. Parameters @ActingUserId, @CommitteeId (0 = every committee), @DepartmentId (0 = no department filter), @PageNo; OUTPUT @Result, @Reason, @TotalRows, @PageShown (a page after the last gives the last). Columns RowNo, AgendaId, AgendaNo, SubjectNo, ShortText, AgendaStatusCode, CommitteeId, CommitteeCode, CommitteeName, MeetingId, MeetingNo, MeetingDate, DepartmentId, DepartmentName, AlertId (the item's first alert). Reason 12 the system account (checked before the role), 8 acting user missing or inactive, 4 a role other than Controller and Manager, an unknown or negative committee, a department for a Controller or one that is not the Manager's, a page below 1; a refused call returns the same columns with no rows | 44 |
| spr_GetAgendaApprovedByMeetingId | AgendaDB.GetAgendaApprovedByMeetingId | none | No (View_Agenda) | baseline |
| spr_GetMgrControllerByDeptId | UserDB.GetMgrControllerByDeptId (one overload with the department only, one with an extra user id passed as @IncludeUserId) | none | No (active Managers and Controllers of the department, plus the named user; View_Users columns and ManagerText). Since step 54 no code calls it (spr_GetReportingPersonList replaces it in User Master) | 14 |
| spr_GetAlertMailId | AlertDB.GetAlertMailId (BMMSBAL AlertMgr; the dashboard calls it for the approve and reject mails) | none | No (addresses, by @Code AMR, AMA or ACA/ACR; since step 43 the Admin role is left out in every branch: AMR the creator, AMA the Controllers and the creator, ACA and ACR the users of the item's alert; since step 69 no rows unless @UserId, the acting user, is active) | 18 (replaced in 43; in 53 AMA and AMR also go to the other Managers of the item's department, ACA and ACR leave out marked rows; replaced in 69) |

Since step 53 (UD1b) the Manager rule below is changed: every active Manager of the item's department
(fn_DepartmentManagers) may approve or reject an item at AC, never its creator; the creator's Reporting Person and
the alert rows no longer decide (see "Step 53 (UD1b)"). The text that follows describes the rule as it was in steps 20 to 52.

Who may act at which stage is decided by one rule, the function fn_AgendaWaitingFor (step 44; the rule is that
of step 20, unchanged), and spr_UpdateAgendaByAgendaId reads it: a Manager
approves or rejects at AC an item routed to them or of whom they are the creator's manager (the department plays
no part); a
Controller approves at AMA and rejects at AC or AMA; anything else is refused (Reason 14); the protected
system account is refused (Reason 12); an inactive or unknown acting user is refused (Reason 8); once the
agenda is finalized every role is refused (Reason 5, ReasonDetail Finalized). From step 35, an approve or
reject records who decided and when, also with an empty comment. A Manager's reject sets AMR and
re-shows the item's alert to its recipients and the creator.

Step 44 (UN6c2a) made that rule one function so that the My approvals panel, the Waiting for me column, the
Approve and Reject buttons and the approval itself always agree. fn_AgendaWaitingFor(@UserId, @Today) returns
the items the user may decide with CanApprove, CanReject, AgendaOpen, DateOpen and IsWaiting (CanApprove and
AgendaOpen and DateOpen); it returns no rows for a role other than Manager and Controller, an inactive user and
the protected system account. For a Manager CanApprove and CanReject are 1 on an item at AC that is routed to
him (he is the creator's manager, Users.ManagerId, or he has any row in Alert_User_Map for the item's alert,
also one he removed from his list). For a Controller CanReject is 1 on an item at AC or AMA and CanApprove is 1
only at AMA. Every caller passes the database server's date as @Today. The order of the refusals in
spr_UpdateAgendaByAgendaId (12, 8, 4, 5, 14), everything it writes and its eight parameters are unchanged, and it
still does not look at the meeting date: the date rule of step M6a is checked by the page only, through
spr_GetAgendaApprovalState (a known item in Database/README.md). BMMS-Test-AgendaWaitingFor-Step44.sql installs the
earlier text under a temporary name inside a transaction that is rolled back and runs both on 1352 cases (13
kinds of acting user, 13 items, 8 action words); Result, Reason, ReasonDetail and every row written must be the
same in every case (32 cases are allowed, 688 are refused with Reason 14, 104 with Reason 12, 312 with Reason 8,
144 with Reason 5 and 72 with Reason 4, as the script expects). BMMS-Rollback-AgendaWaitingFor-Step44.sql puts
the earlier texts of spr_UpdateAgendaByAgendaId and spr_GetDashboardMeetings back letter for letter (SHA-1,
carriage returns left out, in pieces of 4,000 characters) and drops the three new objects.

### Agenda finalisation

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_AgendaFinalizeByMeetingId | AgendaDB.AgendaFinalizeByMeetingId | Action_Item and Minutes (DELETE the meeting's rows), Minutes (INSERT one row for every Controller-approved item, DecisionTypeId 3, CreatedBy and UpdatedBy 1), Meeting (AgendaStatus 'Close'); since step 71 also, in the same transaction, every pending item rejected (Agenda, Alert_Master, Alert_User_Map, Audit_Trail_Master, as the Controller's reject writes them) | Full (only from AgendaStatus 'Open': Reason 3 with the current status, Reason 4 when the meeting does not exist; since step 71 Reason 41 when the items differ from the lists the page showed) and, since step 71, OUTPUT @RejectedIds | 15 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 71: all or nothing, see "Step 71 (SX7)") |
| spr_GenerateSubjectNoByMeetingId | AgendaDB.GenerateSubjectNoByMeetingId (called by BMMS/DashBoard/DashBoard.aspx.cs after a saved approval) | Agenda (SubjectNo, the next number for a Controller-approved item without one; since step 69 under a lock of the meeting row), Meeting (SubjectStatus 'Close') | No (no acting user: covered by the approval, D7) | 69 |
| spr_UpdateSubjectNoByAgendaId | AgendaDB.UpdateSubjectNoByAgendaId; the BMMSBAL method exists and the only mention in a page is a commented line (BMMS/Master/Agenda.aspx.cs); the procedure's header says "no page calls it today" | Agenda (SubjectNo) | Full | 16 |
| spr_CheckAgendaFinalizeByMeetingId | AgendaDB.CheckAgendaFinalizeByMeetingId (called by Master/MinutesUpdate.aspx.cs for older meetings and by DashBoard/DashBoard.aspx.cs; since step SX3 no longer by Master/AgendaFinalization.aspx.cs, which reads spr_GetMeetingByMeetingId and treats a NULL AgendaStatus as Open, as spr_AgendaFinalizeByMeetingId does) | none | No (the Meeting row when AgendaStatus is 'Open') | baseline |
| spr_CheckAgendaByMeetingId | AgendaDB.CheckAgendaByMeetingId | none | No (the meeting's Agenda rows) | baseline |
| spr_CheckAgendaApprovedByMeetingId | AgendaDB.CheckAgendaApprovedByMeetingId | none | No (View_Agenda rows still at AC or AMA) | baseline |
| spr_CheckSubjectNoByMeetingId | AgendaDB.CheckSubjectNoByMeetingId | none | No (the Meeting row when SubjectStatus is 'Open') | baseline |

The Minutes rows that spr_AgendaFinalizeByMeetingId and spr_AddEditAgendaByController insert carry
CreatedBy 1 and UpdatedBy 1 written into the text; this is the hard-coded value the section "Tables
without a primary key, and columns without a foreign key" refers to (Minutes.CreatedBy has no key).

### Meeting

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_AddEditMeeting | MeetingDB.AddEditMeeting | Meeting; Alert_Master and Alert_User_Map (an alert MC on Save, MU on Update, to the active users other than the creator, the system account and, since step 53, the Admin role) | Full (Reason 16 for a bad date, with ReasonDetail Missing, MeetingBeforeToday, SubmissionBeforeToday or SubmissionAfterMeeting; Reason 6 when attendance exists and the date or committee changes; Reason 10 when agenda items exist and the committee changes; Reason 4 not found) | 24 (replaced in 53) (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_DeleteMeetingByMeetingId | MeetingDB.DeleteMeetingByMeetingId | Alert_User_Map and Alert_Master (the meeting's own MC and MU alerts), Meeting | Full (Reason 4 not found, 20 meeting date before today, 21 members, agenda items or attendance exist, named in ReasonDetail) | D1 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_GetMeeting | MeetingDB.GetMeetingList | none | No (View_Meeting) | baseline |
| spr_GetMeetingByCommitteeId | MeetingDB.GetMeetingByCommitteeId | none | No (View_Meeting) | baseline |
| spr_GetMeetingListForMaster | MeetingDB.GetMeetingListForMaster (Meeting Master) | none | No (View_Meeting) | 68 (new, see "Step 68 (MD1)") |
| spr_GetMeetingByMeetingId | MeetingDB.GetMeetingByMeetingId | none | No (View_Meeting) | baseline |
| spr_GetMeetingByMeetingNoFromTo | MeetingDB.GetMeetingByMeetingNoFromTo | none | No (View_Meeting) | baseline |
| spr_GetMeetingByFromToDate | MeetingDB.GetMeetingByFromToDate (BMMS/Report/SittingFees.aspx.cs calls the BAL method) | none | No (View_Meeting) | baseline |
| spr_GetMeetingForController | MeetingDB.GetMeetingForController | none | No (View_Meeting) | baseline |
| spr_GetMeetingForUsers | MeetingDB.GetMeetingForUsers | none | No (View_Meeting) | baseline |
| spr_GetLastMeetingByCommitteeId | MeetingDB.GetLastMeetingByCommitteeId | none | No (View_Meeting) | baseline |
| spr_GetScheduleMeet | MeetingDB.GetScheduleMeet (@Code 'Scheduled' or 'Completed', by MeetingDate against the server time). Since step 42 (UN6b) no page calls it: the Dashboard reads spr_GetDashboardMeetings; it is unchanged and left for a later step to drop | none | No (View_Meeting) | baseline |
| spr_GetDashboardMeetings | MeetingDB.GetDashboardMeetings, through MeetingMgr.GetDashboardMeetings (called by BMMS/UserControl/MeetingSummary.ascx.cs) | none | The Dashboard Meetings card, all six roles. Parameters @ActingUserId, @CommitteeId (0 = all committees), @DepartmentId (0 = all of the user's departments); OUTPUT @Result, @Reason, @StatisticsShown, @ActingRoleCode and, since step 44, @WaitingShown (last, 1 for a Controller and a Manager, else 0). Since step 44 a last column WaitingForMe holds, for a Controller and a Manager and on a Scheduled meeting only, the number of items of the meeting that wait for him (fn_AgendaWaitingFor, IsWaiting; for a Manager within the chosen department), and is NULL on Completed meetings and for every other role. Reason 8: the acting user is missing, 0 or inactive; Reason 4: a role outside admin, controller, manager, user, mgmt and executive, a committee that is not active or does not exist (since step 45, by fn_DashboardCommitteeFilter; before, any committee that existed), a department that is not one of a Manager's or a User's, or any department for another role; a refused call returns the same columns with no rows. Rows: every scheduled meeting (no cap) then the last 10 completed meetings, newest first, for every role (a Manager or a User gets only completed meetings with an item of the chosen department or departments); columns MeetingId, CommitteeId, CommitteeCode, CommitteeName, MeetingNo, MeetingDate, MeetingTime, AgendaSubmissionDate, ListCode (S or C), StateCode, StateLabel, Items, Approved, Rejected, Pending. The counts are NULL and @StatisticsShown is 0 for admin only since step 45 (before, also executive); for the others @StatisticsShown is 1 (executive read-only as mgmt, with no WaitingForMe) and Pending (the column name is unchanged; the page heads it "In progress") is AC plus AMA, over the chosen department or departments for a Manager and a User. "Today" is the database server's date | 42 (replaced in 44 and 45) |
| spr_GetDashboardDepartments | DepartmentDB.GetDashboardDepartments, through DepartmentMgr.GetDashboardDepartments | none | The departments of a Manager or a User for the Dashboard: DepartmentId, DepartmentName, IsHome, the home department first, then by name. Parameters @ActingUserId; OUTPUT @Result, @Reason (8 acting user missing or inactive, 4 another role; then no rows) | 42 |
| spr_GetNextMeetingNo | MeetingDB.GetNextMeetingNo | none | No (the next number, five digits, from the committee's MeetingStartNo for the first) | baseline |
| spr_GetMeetingStatusByMeetingId | MeetingDB.GetMeetingStatusByMeetingId | none | No (AgendaStatus, MinutesStatus, IsHeld, IsMinutesFinalized) | 15 |
| spr_GetMeetingEditLockByMeetingId | MeetingDB.GetMeetingEditLockByMeetingId | none | No (HasAttendance, HasAgenda; no row when the meeting does not exist) | 16 |
| spr_GetMeetingWorkflowState | MeetingDB.GetMeetingWorkflowState (reads fn_WorkflowState) | none | No (IsNew, AgendaFinalized, AttendanceRecorded, MinutesTotal, MinutesUpdated) | 23 |

### Meeting members

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_AddEditMeetingMember | MeetingMemberDB.AddEditMeetingMember | Meeting_Member | Full (refused once the minutes are finalized, Reason 1; the type must be an active meeting-scope type, unless an edit keeps the row's type, Reason 13) | 21 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_DeleteMeetingMemberByMeetingMemberId | MeetingMemberDB.DeleteMeetingMemberByMeetingMemberId | Meeting_Member (DELETE) | Full (Reason 1 minutes finalized; Reason 2 the member's attendance is recorded; Reason 4 not found) | 15 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 67: Controller only, see "Step 67 (RA2)") |
| spr_GetMeetingMemberByMeetingId | MeetingMemberDB.GetMeetingMemberByMeetingId | none | No (View_Meeting_Member) | baseline; replaced in 68: the use counts and CanDelete at the end, see "Step 68 (MD1)" |
| spr_GetMeetingMemberByMeetingIdMemberTypeId | MeetingMemberDB.GetMeetingMemberByMeetingIdMemberTypeId | none | No | 20 |
| spr_GetMeetingMemberByMeetingMemberId | MeetingMemberDB.GetMeetingMemberByMeetingMemberId | none | No (View_Meeting_Member) | baseline |
| spr_GetMeetingFullMember | MeetingDB.GetMeetingFullMember | none | No (reads View_Member, View_Committee_Member and View_Meeting_Member) | baseline |
| spr_GetCompanySecretary | UserDB.GetCompanySecretary | none | No (the In Attendance members, MemberTypeId 3, of the meeting in the order they were tagged; callers take the first as the signer) | 20 |
| spr_GetNextMeetingMemberCode | None since step SX5 (C4: MeetingMemberDB.GetNextMeetingMemberCode removed); not in the catalog (see "Called by the code, not in the database") | not applicable | not applicable | not applicable |

### Attendance

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_UpdateAttendance | AttendanceDB.UpdateAttendance | Attendance (INSERT or UPDATE one member's row; SittingFees: until step 71 Committee_Member.ApplicableFee when the member is present 'P', otherwise 0; since step 71 the fee rule of "Step 71 (SX7)": the stored fee kept for a member already present, the tagging's fee at the first save as present and only when IsFeeApplicable is 1, 0 when absent) | Result, and since step 65 Reason and ReasonDetail (Reason 8 or 38 for the acting user; since step 71 Reason 43 once the minutes are confirmed; otherwise Result 1 saved, 0 not saved with no Reason: a future meeting, an agenda not finalized on a meeting created after step 23, or a member not on the committee on the meeting date, all give 0; until step 71 finalized minutes gave 0 too) | 23 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 67: Controller only, see "Step 67 (RA2)"; replaced in 71: the fee rule, open until Minutes Confirmation, see "Step 71 (SX7)") |
| spr_CheckMeetingHeldByMeetingId | AttendanceDB.IsMeetingHeld | none | Result (1 when the meeting date is today or earlier, by the server date) | 12 |
| spr_GetAttendanceByMeetingId | AttendanceDB.GetAttendanceByMeetingId (arguments: meeting, MemberOf) | none | No (View_Attendance) | baseline |
| spr_GetAttendanceByMemberId | AttendanceDB.GetAttendanceByMemberId (member, from date, to date) | none | No (View_Attendance) | baseline |
| spr_GetAttendanceMembersByDesignId | AttendanceDB.GetAttendanceMembersByDesignId (designation, from date, to date) | none | No (View_Attendance) | baseline |
| spr_GetTotAmtByMemberId | AttendanceDB.GetTotAmtByMemberId (member, from date, to date) | none | No (View_Attendance; since step 71 the total counts the rows with MemberOf 'C' only) | baseline (replaced in 71, see "Step 71 (SX7)") |
| spr_GetPresentCommitteeMemberByCommitteeId | CommitteeMemberDB.GetPresentCommitteeMemberByCommitteeId | none | No (View_Attendance) | baseline |
| spr_GetSittingFeesApplicable | CommitteeMemberDB.GetSittingFeesApplicable | none | No (View_Attendance rows with MemberOf 'C' for the meeting and committee, with the member type name) | baseline |

### Chairman

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_UpdateMeetingChairman | MeetingDB.UpdateMeetingChairman | Meeting (ChairmanNameId) | Full (until step 71 Reason 1 minutes finalized; since step 71 Reason 43 minutes confirmed, and finalized minutes no longer refuse; 17 agenda not finalized on a meeting created after step 23, 4 meeting or member not found, 9 the new chairman is not on the committee on the meeting date, ReasonDetail the member's name; uses fn_CommitteeMemberDateCheck and fn_WorkflowState) | 23 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 67: Controller only, see "Step 67 (RA2)"; replaced in 71: open until Minutes Confirmation, see "Step 71 (SX7)") |
| spr_GetMeetingChairman | MeetingDB.GetMeetingChairman | none | No | baseline |

### Minutes: update, finalise, confirm

Minutes rows are created by the agenda finalisation (one per Controller-approved item) and by the
Controller's save after it. From step 23 a meeting created after the step was installed (fn_WorkflowState,
IsNew, read from the setting WorkflowOrderFrom) must have its agenda finalized, attendance entered and
every minute updated before the order lets the next step run.

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_UpdateMinutes | MinutesDB.UpdateMinutes (MinutesDB.HasDueDateParameter asks sys.parameters whether @DueDate exists) | Code 'All': Minutes (DueDate, DecisionTypeId, StatusId 1), Agenda (ShortText), Action_Item and ActionItem_User_Map (see below), Audit_Trail_Master (one row when the due date changes; since step 71 also one row when the Short Text changes). Code 'Directions': Minutes (Directions). Code 'ActualResolution': Minutes (ActualResolution); until step 71 also Agenda (ProposedResolution), which it no longer writes | Full (Reason 7 minutes confirmed, 17 agenda not finalized, 18 attendance not entered, 35 decision of a confirmed followup changed, ReasonDetail the agenda number, 22 due date before the meeting date, ReasonDetail the meeting date, 4 not found); since step 58 the page calls it for every row of a Submit in one transaction (MinutesDB.UpdateMinutesAll) | 38, 58 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 71: see "Step 71 (SX7)"; @CreatedBy is optional and ignored) |
| spr_GetConfirmedFollowupMinutes | MinutesDB.GetConfirmedFollowupMinutes | none | Result and Reason in OUTPUT parameters (8 acting user missing, inactive or the system account; 4 a role other than Controller); the rows MinutesId, AgendaNo of the minutes of the meeting whose action item is confirmed; no rows when refused | 58 |
| spr_MinutesFinalizeByMeetingId | AgendaDB.MinutesFinalizeByMeetingId | Meeting (MinutesStatus 'F'), Action_Item (one 'Pending' row for each minute with DecisionTypeId 1 that has none), ActionItem_User_Map (since step 55 each user of fn_FunctionalUsers, active, not the system account, not the Admin role, gets a row on every action item of the meeting for which he has no row yet, so also on the items it did not create in that run; before step 55: every active user other than the system account; rows not duplicated) | Full (only from 'Open': Reason 3 with the status; Reason 17 agenda not finalized, 18 attendance not entered, 19 minutes not all updated, ReasonDetail "not updated/total", for a meeting created after step 23; Reason 4 not found) | 23 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |
| spr_MinutesConfirmByMeetingId | AgendaDB.MinutesConfirmByMeetingId | Meeting (MinutesStatus 'C', UpdatedOn, UpdatedBy) | Full (only from 'F': Reason 3 with the status; Reason 4 not found; since step 71 Reason 18 when, on a meeting created after step 23, no chairman is set or no member is present) | 15 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)"; replaced in 71: the attendance rule, see "Step 71 (SX7)") |
| spr_CheckMinutesByMeetingId | AgendaDB.CheckMinutesByMeetingId | none | No (the Minutes rows of the meeting) | baseline |
| spr_CheckMinutesFinalizeByMeetingId | AgendaDB.CheckMinutesFinalizeByMeetingId | none | No (the Meeting row when MinutesStatus is 'F') | baseline |
| spr_CheckMinutesConfirmByMeetingId | AgendaDB.CheckMinutesConfirmByMeetingId | none | No (the Meeting row when MinutesStatus is 'C') | baseline |
| spr_GetMinutesByMeetingId | MinutesDB.GetMinutesByMeetingId | none | No (View_Minute) | baseline |
| spr_GetMinutesByMeetingIdAgendaId | MinutesDB.GetMinutesByMeetingIdAgendaId | none | No (View_Minute) | baseline |
| spr_GetMinutesByMeetingNoFromTo | MinutesDB.GetMinutesByMeetingNoFromTo | none | No (View_Minute) | baseline |
| spr_GetMinutesByMinutesId | MinutesDB.GetMinutesByMinutesId | none | No (View_Minute) | baseline |
| spr_UpdateAgendaShortText | See "Agenda entry and routing" | Agenda | Full | 31 (replaced in 65: the acting user and the role, see "Step 65 (SP3b2)") |

What spr_UpdateMinutes does for the decision type (Code 'All'): a decision other than Followup
(DecisionTypeId 1) deletes the minute's Action_Item row when it is not confirmed (since step 58 a confirmed item
refuses the save with Reason 35, see "Step 58 (FU3)"); a Followup updates the Directions of the existing
row and marks its map rows read when the item is not confirmed (a confirmed item is not written since step 58), or inserts a new Action_Item and maps it to the agenda's creator when
that user is active and not the system account, or to the active Controllers when the creator is inactive
or the system account (the text; a creator who no longer exists gets no row). The inserted
Action_Item has ActionStatus empty, whereas the finalisation creates it with 'Pending'.

### Action items and follow-up

An action item is created by the minutes finalisation, or by spr_UpdateMinutes for a Followup decision. The
due date (step 38) is Minutes.DueDate, not a column of Action_Item: View_Action_Item and
View_Action_Item_Users carry it from Minutes. spr_UpdateMinutes (above) is the only procedure that
writes it: for Code 'All' a Followup stores a passed date without its time, an explicit NULL clears it, a
date not passed (the default 9999-12-31, DueDateKeep-Step38) keeps the stored date, any other decision type
stores NULL, and a date before the meeting date is refused (Reason 22); a change writes one audit row
(Audit_Table 'Minutes', Field_Name 'DueDate'). MinutesDB.HasDueDateParameter asks the database whether
spr_UpdateMinutes has @DueDate; the comments in BMMSBAL/MinutesMgr.cs (line 151) and
BMMS/Master/MinutesUpdate.aspx.cs (line 433) say the page uses that answer, so that a database without
step 38 still works.

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_UpdateActionItem | No caller since step UN6d (the wrappers ActionItemMgr.UpdateActionItem and ActionItemDB.UpdateActionItem were removed); on the drop list ("Known items for later steps" in Database/README.md) | Code 'All': Action_Item (IsComplied, IsConfirmed) and ActionItem_User_Map (StatusId 0 when confirmed). Code 'ActionText': Action_Item. Code 'ActualResolution': Minutes. The text has no transaction, no lock check and no result | No | 31 |
| spr_SaveFollowupActionText | ActionItemDB.SaveFollowupActionText, through ActionItemMgr (the text is cleaned with HtmlCleaner.Clean first) | Action_Item.ActionText of the item, nothing else (no UpdatedOn, no UpdatedBy). Since step 47 only for an item that is not confirmed (the item is read under UPDLOCK) | Parameters @ActingUserId, @ActionItemId, @ActionText; OUTPUT @Result, @Reason (12 the system account; 8 acting user missing, 0, NULL or inactive; 4 a role other than Controller, or an item that does not exist; since step 47, 26 the item is confirmed, nothing saved). Only an active Controller may save. Markers FollowupSave-Step46 (kept) and FollowupFinal-Step47 | 46, 47 |
| spr_SaveFollowupConfirmed | ActionItemDB.SaveFollowupConfirmed, through ActionItemMgr (the list built with XmlWriter) | Step 47 text: in one transaction (its own when the caller has none, never a rollback of the caller's), under UPDLOCK and HOLDLOCK, for every row of the list that is still not confirmed: Action_Item.IsComplied 0 and IsConfirmed 1, StatusId 0 on every ActionItem_User_Map row of the item, and one 'Confirm' row in Action_Item_Status_History (ActedBy the acting user). A row already confirmed is skipped and counted. (Step 46 text: every row of the list with the tick it carried) | Parameters @ActingUserId, @Items XML `<items><i id=".."/>...</items>` (since step 47 the attribute id only; the c of step 46 is refused); OUTPUT @Result, @Reason, @Saved (rows confirmed now), @Skipped (rows already confirmed). Reasons 12 and 8 as above; 4 for a role other than Controller, an item that does not exist, or a list that cannot be read (another root, an element other than i, an attribute other than id, an id that is not a whole number of at most 10 digits that fits an INT, an id given twice, no list): the whole Submit is refused and nothing is written. An empty list: Result 1, Saved 0, nothing written. Markers FollowupSave-Step46 (kept) and FollowupFinal-Step47 | 46, 47 |
| spr_ReopenFollowup | ActionItemDB / ActionItemMgr.ReopenFollowup (the business layer trims the reason and never sends a blank one or one over 500 characters) | In one transaction, under UPDLOCK, for an item that is confirmed: Action_Item.IsConfirmed 0 and one 'Reopen' row in Action_Item_Status_History (the reason trimmed of spaces, ActedBy the acting user). IsComplied and the ActionItem_User_Map rows are left as they are | Parameters @ActingUserId, @ActionItemId, @ReopenReason NVARCHAR(500); OUTPUT @Result, @Reason (12 the system account; 8 acting user missing, 0, NULL or inactive; 4 a role other than Controller, a NULL or blank reason, or an item that does not exist; 27 the item is not confirmed). Since step 49 a reason is blank when nothing is left after the 27 characters of one list are taken out (U+0009 to U+000D, U+0020, U+0085, U+00A0, U+1680, U+2000 to U+200B, U+2028, U+2029, U+202F, U+205F, U+3000, U+FEFF; compared by code point, the same list as ActionItemMgr.ReopenBlankCharacters); what is stored is unchanged. A text longer than 500 characters is cut by the parameter type, without a refusal. Markers FollowupFinal-Step47 and FollowupReports-Step49 | 47, 49 |
| fn_FollowupStatusLatest | called by spr_GetFollowupReport and spr_GetFollowupByDepartmentReport (OUTER APPLY) | none | Inline table function: the latest Action_Item_Status_History row of @ActionItemId (highest StatusHistoryId) and the user who acted: StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin, StatusByActive; no row for an item without history. Marker FollowupReports-Step49 | 49 |
| spr_GetFollowupReport | ActionItemDB.GetFollowupReport, through ReportsMgr (Report/Followup.aspx: View, Generate, Export) | none | The View_Action_Item rows with the filters of the query the code built before (@CommitteeId, @MeetingNoSearch, @MeetingId, @FromMeetingId, @ToMeetingId, @DepartmentId, @ConfirmStatus: IsConfirmed equal to it, a NULL flag left out) joined to Meeting, plus MinutesStatus and MinutesStatusMark (Management only; NULL for the Controller) and the six status columns of fn_FollowupStatusLatest. ORDER BY CommitteeId, MeetingId, DepartmentId, IsConfirmed, AgendaNo, ActionItemId. Parameters @ActingUserId and the filters; OUTPUT @Result, @Reason (8 acting user missing, 0, NULL, inactive or the system account; 4 a role other than Controller and Management; then the same columns with no rows). The role is read from Users and Roles. Marker FollowupReports-Step49 | 49 |
| spr_GetFollowupByDepartmentReport | ActionItemDB.GetFollowupByDepartmentReport, through ActionItemMgr (Report/FollowupActionTaken.aspx: the grid, the subject lists, Generate Report) | none | The View_Action_Item rows of the committee with MeetingNo between @MeetingNoFrom and @MeetingNoTo (compared as spr_GetActionItemByMeetingIdDeptId did), @DepartmentId (-1 every department) and, when given, SubjectNo from @SubjectNoFrom to @SubjectNoTo (whole numbers; NULL no range), plus the six status columns. ORDER BY SubjectNo, AgendaNo, ActionItemId. Parameters @ActingUserId, @CommitteeId, @MeetingNoFrom, @MeetingNoTo, @DepartmentId, @SubjectNoFrom, @SubjectNoTo; OUTPUT @Result, @Reason (8 as above; 4 every role but the Controller, Management included; no rows). Marker FollowupReports-Step49 | 49 |
| spr_GetFollowupList | ActionItemDB.GetFollowupList, through ActionItemMgr (the Followup page only; the Followup reports read spr_GetFollowupReport since step 49) | none | The View_Action_Item rows with the page's filters (committee, meeting number or range, department, confirmed status as INTs) in the order of the earlier query (since step 49 AgendaNo before ActionItemId as the last tie-breakers), plus StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin and StatusByActive of the latest history row of each item (none for an item confirmed before step 47). Parameters @ActingUserId and the filters; OUTPUT @Result, @Reason (12 the system account; 8 acting user missing, 0, NULL or inactive; 4 a role other than Controller and Executive; always one result set, empty when refused). Marker FollowupFinal-Step47 | 47 |
| spr_UpdateActionItemByUserId | ActionItemDB.UpdateActionItemByUserId | ActionItem_User_Map (ReadStatus 1 for the user's row) | No | baseline |
| spr_GetActionItemByUserId | ActionItemDB.GetActionItemByUserId | none | No (View_Action_Item_Users) | baseline |
| spr_GetActionItemByActionItemId | ActionItemDB.GetActionItemByActionItemId | none | No (View_Action_Item) | baseline |
| spr_GetActionItemByActionItemIdUserId | ActionItemDB.GetActionItemByActionItemIdUserId | none | No (View_Action_Item_Users) | baseline |
| spr_GetActionItemByMeetingId | ActionItemDB.GetActionItemByMeetingId (meeting, IsConfirmed) | none | No (View_Action_Item) | baseline |
| spr_GetActionItemByMeetingIdDeptId | none since step 49 (ActionItemDB.GetActionItemByMeetingIdDeptId was removed; spr_GetFollowupByDepartmentReport takes its place) | none | No (View_Action_Item) | baseline |
| spr_GetDashboardActionItems | ActionItemDB.GetDashboardActionItems, through ActionItemMgr | none | The Dashboard's Action Items card: the rows of fn_DashboardActionItems for the acting user, newest meeting first (MeetingDate descending, AgendaNo, ActionItemId), with DueDate, ReadStatus, IsComplied, IsConfirmed and IsOverdue. Parameter @ActingUserId; OUTPUT @Result, @Reason (8 acting user missing, 0 or inactive; 4 role without the card; then no rows). Since step 48 also IsReopened, StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin, StatusByActive (35 columns; parameters, order and Reasons unchanged; the rows are the same: no confirmed item) | 43 (replaced in 45 and 48) |
| spr_OpenDashboardActionItem | ActionItemDB.OpenDashboardActionItem, through ActionItemMgr | ActionItem_User_Map: the acting user's own row, ReadStatus 1; the row is created when the person has none (one statement under a held update lock, never a second row). Nothing of the action item is changed. Since step 48 a row it creates gets StatusId 1, or 0 for a confirmed item (as a Confirm writes) | The item's row (the columns of the list). Parameters @ActingUserId, @ActionItemId; OUTPUT @Result, @Reason (8; until step 71: 4 role without the card, or an item outside the acting user's scope; since step 71: 38 a role without the card, 4 the item does not exist, 42 the item is outside the acting user's scope; then no row and nothing written). Since step 48 an item of the person's scope that is confirmed is returned too, with IsConfirmed 1 (and marked read), and the seven status columns | 43 (replaced in 48, 62 and 71) |
| spr_SaveDashboardActionText | ActionItemDB.SaveDashboardActionText, through ActionItemMgr | Action_Item (ActionText only), only for an item in the acting user's scope | Parameters @ActingUserId, @ActionItemId, @ActionText; OUTPUT @Result, @Reason (8; 4 for Management, Executive, Admin, or an item outside the scope or unknown; since step 48, 26 the item is confirmed, nothing saved, for every role that may save). Only a Controller, a Manager and a User may save. Since step 48 the order is: the role checks (Reason 8, then 4), then in one transaction (its own only when the caller has none; XACT_ABORT ON) the item read under UPDLOCK, HOLDLOCK together with the scope rule (outside the scope or unknown: Reason 4; confirmed: Reason 26), then the UPDATE. Since step 71 one reason per refusal: 8, then 38 (Management, Executive, Admin; was 4), then under the lock 4 (the item does not exist), 42 (outside the scope; was 4), 26 (confirmed) | 43 (replaced in 48 and 71) |

Since step 43 (UN6c1) the Dashboard's Action Items card no longer lists the items mapped to the user. The scope
is one rule on the server, fn_DashboardActionItems, from the acting user id alone (the role is read from Users
and Roles, nothing comes from the page): an item is an Action_Item with IsConfirmed 0, tied to a department by
its agenda item. A Controller and Management get all of them whatever the minutes status; a Manager and a User
get those of their departments (fn_UserDepartmentScope as of today) whose minutes are finalised (F) or confirmed
(C); Executive and Admin have no card. ActionItem_User_Map keeps each person's read state only; a person
without a row sees the item unread. IsOverdue is 1 when the due date (Minutes.DueDate) is set, its date is
before the database server's date and the item is neither complied (IsComplied 0) nor confirmed (IsConfirmed 0).

Since step 46 (UN6d) the two saves of the Followup page (Master/Followup.aspx) go through spr_SaveFollowupActionText
and spr_SaveFollowupConfirmed, which decide from the acting user id alone: the role is read from Users and Roles (an
active Controller that is not the system account), nothing comes from the page or the session. Before, the page
called spr_UpdateActionItem with no acting user and any session that reached the page could save. What a save writes
is the same as spr_UpdateActionItem wrote for its codes 'ActionText' and 'All' (the Test script of step 46 compares
them row by row). The step replaces nothing, so a re-run of step 31 does not touch it; step 46 has 2 markers in
BMMS-Check-InstalledSteps.sql and its Rollback drops the two procedures only. Nothing in the application sets
Action_Item.IsComplied to 1: the Submit writes 0 on every listed row.

Since step 47 (FU1) a confirmed followup is final. Action_Item_Status_History records every confirm and every
reopen (who, when, the reason of a reopen). The Followup page reads its list through spr_GetFollowupList (only an
active Controller or Executive), the Submit sends only the ids changed to Confirmed to spr_SaveFollowupConfirmed
(rows confirmed in between are skipped and counted), the Action Text of a confirmed item is refused (Reason 26), and
spr_ReopenFollowup (Controller only, reason mandatory) is the only way back to not confirmed (Reason 27 when the item
is no longer confirmed). A reopened item has IsConfirmed 0, so everything that reads that column counts it as not
confirmed: fn_DashboardActionItems (the Dashboard card and its Overdue mark), View_Action_Item (the Followup reports) and
spr_GetFollowupReportForManagement; none of them is changed. spr_DeleteUserByUserId (step 39 text with one added line)
adds the group 'minutes' to its Reason 6 for a user who has history rows. The step 47 texts keep the markers
FollowupSave-Step46 and UserHistory-Step39, so steps 46 and 39 still read Installed; a re-run of step 46 removes step 47
from the two Followup procedures and a re-run of step 2, 6, 10, 13 or 39 removes it from spr_DeleteUserByUserId (Partly
in BMMS-Check-InstalledSteps.sql): run step 47 again. Step 47 has 5 markers and the table (6 rows in the Check script);
its Rollback restores the step 46 and step 39 texts, drops spr_ReopenFollowup and spr_GetFollowupList and keeps the
table with its rows. spr_sys_ResetDatabase (step 39 text) clears the history table through the cascading key but does
not restart its identity counter.

Since step 48 (FU2a) the Dashboard follows the finality of a confirmed followup. The scope rule is split: the new
fn_DashboardActionItemScope is the rule of step 43 without the filter on confirmed items and with the status columns
of the latest history row; fn_DashboardActionItems is that function without the confirmed items, so the card lists
the same rows as before (every Dashboard count agrees; the Dashboard has no count of action items). The step
replaces fn_DashboardActionItems, spr_GetDashboardActionItems, spr_OpenDashboardActionItem and
spr_SaveDashboardActionText (the texts keep the markers of steps 43 and 45, and only spr_GetDashboardActionItems
keeps that of step 45; they carry no marker of steps 46 and 47). Opening a confirmed item of the person's scope
works for every role (read-only on the page); saving it is refused with Reason 26 for every role. Step 48 has 5
markers in BMMS-Check-InstalledSteps.sql, stops unless steps 43, 45 and 47 are installed, and stops when one of the
four replaced texts is neither the text it was built from (SHA-1) nor the step 48 text. Its Rollback puts the step 43
and 45 texts back letter for letter (SHA-1 checked) and drops fn_DashboardActionItemScope; the Rollbacks of steps 43
and 45 refuse while step 48 is installed; a re-run of step 43 or 45 removes step 48 (Partly in the Check script): run
step 48 again. The result sets of the three read procedures have 35 columns instead of 28: a caller that reads them
with INSERT ... EXEC into a fixed table (the Test scripts of steps 43 and 45 do) needs the seven columns.

Since step 49 (FU2b) the Followup reports read procedures with the acting user. The new function
fn_FollowupStatusLatest(@ActionItemId) returns the latest Action_Item_Status_History row of an item (the highest
StatusHistoryId) with the user who acted (Users, left join): StatusAction, StatusReason, StatusOn, StatusByName,
StatusByLogin, StatusByActive; no row for an item without history. spr_GetFollowupReport (Followup and Followup
Summary) and spr_GetFollowupByDepartmentReport (Followup by Department) are described in the procedure table
above. The step replaces spr_GetFollowupList and spr_ReopenFollowup (they keep the marker of step 47 and add that of
step 49, so step 47 still reads Installed), and has 5 markers in BMMS-Check-InstalledSteps.sql. It stops unless steps
41, 47 and 48 are installed and when one of the two replaced texts is neither the step 47 text (SHA-1) nor the step
49 text. Its Rollback checks the two texts, puts the step 47 texts back letter for letter (SHA-1 checked) and drops
the three new objects; the Rollback of step 47 refuses while step 49 is installed; a re-run of step 47 removes step
49 (Partly, 3 of 5): run step 49 again. The step changes no data. spr_GetFollowupReportForManagement (step 41) and
spr_GetActionItemByMeetingIdDeptId (in no numbered script) have no caller since step 49 (drop list in Database/README.md,
"Known items for later steps").

### Alerts and the dashboard

Alerts are rows of Alert_Master with one Alert_User_Map row per recipient. They are written by the save
procedures of the other areas (agenda, meeting, committee and the approval procedure); the procedures
below only read and mark them. Since step 43 (UN6c1) the dashboard page (BMMS/DashBoard/DashBoard.aspx.cs) reads
the alerts with AlertMgr.GetDashboardAlerts, removes one with AlertMgr.RemoveAlertForUser, reads the action items
with ActionItemMgr.GetDashboardActionItems, opens one with ActionItemMgr.OpenDashboardActionItem and saves its
text with ActionItemMgr.SaveDashboardActionText; the header (BMMS/MasterPage/Main.Master.cs) reads the count with
AlertMgr.GetAlertCount. The page still marks an opened alert read with AlertMgr.UpdateAlertByUserId and makes the
approval calls (AgendaMgr.UpdateAgendaByAgendaId, GenerateSubjectNoByMeetingId, AlertMgr.GetAlertMailId). Since
step 44 (UN6c2a) it also reads the My approvals panel with AgendaMgr.GetDashboardApprovals and asks what the person
may do with an opened item with AgendaMgr.GetAgendaApprovalState (both in "Approval (Manager, Controller)"). The
older readers spr_GetAlertByUserId, spr_UpdateAlertByAlertUserId and spr_GetActionItemByUserId have no caller since
step 43. The Meetings card
of the Dashboard is a user control, BMMS/UserControl/MeetingSummary.ascx, that reads spr_GetDashboardMeetings and
spr_GetDashboardDepartments since step 42 (listed in "Meeting"; the three functions they use are in "Views and
functions of the areas in part 2"). Since step 45 (UN6c2b) the same control reads spr_GetDashboardSummary with
AgendaMgr.GetDashboardSummary for the summary cards, and the page sends the Committee and Department filters to
ActionItemMgr.GetDashboardActionItems. Both read only.

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetAlertByUserId | AlertDB.GetAlertByUserId (role name, user) | none | No (View_Alert rows of the user with StatusId 1, newest first; a controller does not see the types ACA and ACR, a manager does not see AMA and AMR) | baseline |
| spr_UpdateAlertByUserId | AlertDB.UpdateAlertByUserId (acting user, alert) | Alert_User_Map (ReadStatus 1 on the acting user's own rows of the alert) | Full (Reason 8, 38; 4 when the acting user has no row of the alert) | 69 |
| spr_UpdateAlertByAlertUserId | AlertDB.UpdateAlertByAlertUserId | Alert_User_Map (StatusId 0: the alert is no longer shown) | No | baseline |
| spr_UpdateAlertByMeetingId | AlertDB.UpdateAlertByMeetingId (BMMS/Master/MinutesUpdate.aspx.cs calls the BAL method) | Alert_User_Map (StatusId 0 for the agenda alerts of the meeting) | Full (Reason 8, 38; Controller only; 4 for a missing meeting) | 69 (before, in no Database/ script) |
| spr_GetAlertMailId | See "Approval (Manager, Controller)" | none | No | 18 (replaced in 43: the Admin role is left out; in 53 and 69) |
| spr_GetDashboardAlerts | AlertDB.GetDashboardAlerts, through AlertMgr | none | One page of 10 alerts of the acting user (ROW_NUMBER, compatibility level 100), newest event first, with EventOn, ActorUserId, ActorName and ActorLogin. Parameters @ActingUserId, @Mode (R recent, U unread, A all), @PageNo; OUTPUT @Result, @Reason (8 acting user missing or inactive; 4 another mode or a page number below 1), @TotalRows, @UnreadCount, @PageShown (a page after the last gives the last). Recent: every unread alert and the read ones whose event date is today or in the seven days before (database server date). Since step 53 the columns HandledReason, HandledOn, HandledByName and HandledByLogin come last; a row marked as handled is listed under All only and is never counted in @UnreadCount | 43 (replaced in 53) |
| spr_GetAlertCount | AlertDB.GetAlertCount, through AlertMgr (the header, Main.Master.cs) | none | The unread alerts of the acting user by fn_DashboardAlerts, marked rows left out since step 53. OUTPUT @Result, @Reason (8), @UnreadCount | 43 (replaced in 53) |
| spr_RemoveAlertForUser | AlertDB.RemoveAlertForUser, through AlertMgr | Alert_User_Map (StatusId 0 on one row, only when it is the acting user's own; nothing is deleted) | Full (8, 38; 4 for another user's row or an unknown one; the OUTPUT parameters of step 43 removed in step 69). Step 36 shows a removed alert again, unread, on an edit | 69 |
| spr_GetDashboardSummary | AgendaDB.GetDashboardSummary, through AgendaMgr.GetDashboardSummary (called by BMMS/UserControl/MeetingSummary.ascx.cs) | none | The two item cards of the Dashboard. Parameters @ActingUserId, @CommitteeId (0 = all committees, else an active committee), @DepartmentId (0 = all of the user's departments); OUTPUT @Result, @Reason, @InProgress, @Rejected (both NULL unless the Reason is 0). The items of Scheduled meetings (fn_MeetingDashboardState.IsScheduled) by fn_AgendaStatusGroup: in progress AC and AMA, rejected AMR and ACR; for the Controller and Management every department, for a Manager and a User the chosen department(s) of fn_UserDepartmentScope. Each count equals the total of its column in the Scheduled list of spr_GetDashboardMeetings for the same filters. Reason 12 the system account, 8 the acting user missing, 0 or inactive, 4 a role without the cards (Executive, Admin), a committee that is not active, unknown or below 0, or a department below 0, given for a Controller or Management, or not one of the user's. The Unread alerts card has no procedure of its own: the page uses @UnreadCount of spr_GetDashboardAlerts | 45 |
| spr_GetDashboardActionItems | See "Action items and follow-up" | none | Since step 45 two more optional parameters, last: @CommitteeId INT = 0 and @DepartmentId INT = 0 (the filters at the top of the Dashboard); Reason 4 for a committee that is not active, a department outside the user's scope or any department for the Controller and Management. Called without them it gives the rows of step 43 | 43 (replaced in 45) |
| spr_GetDashboardApprovals | See "Approval (Manager, Controller)" | none | Since step 45 it reads fn_DashboardCommitteeFilter: a committee that is not active is refused with Reason 4. Parameters and columns unchanged | 44 (replaced in 45) |

### Reports

The report procedures read only; none of them has an INSERT, UPDATE or DELETE in its text. The list and
filter procedures of the other areas (the meeting, attendance, minutes and action item readers above, and
spr_GetAuditTrailMasterByUserId in part 1) feed the report pages the same way. The two procedures written
for the minutes reports (step 22, BMMS-Fix-MinutesGating-Step22.sql) replace a query that was built in the
code:

| Procedure | Data layer | Writes | Returns | Step |
|---|---|---|---|---|
| spr_GetMinutesReport | MinutesDB.GetMinutesReport, called through ReportsMgr.GetMinutesReport and ReportsMgr.GetMinutesExtractReport (the minutes report and the minutes extract read the same procedure) | none | No (View_Minute rows of the committee, only for meetings whose MinutesStatus is 'F' or 'C'; filters: department, one meeting or a range of meetings, a range of subject numbers; a committee id of 0 or less returns no rows). Since step 54 the code calls spr_GetMinutesReportByUser instead; this procedure is kept and not called | 22 |
| spr_GetMinutesReportMeetings | MinutesDB.GetMinutesReportMeetings | none | No (View_Meeting rows of the committee with MinutesStatus 'F' or 'C', by MeetingNo) | 22 |
| spr_GetMinutesReportMeetingsAllStatus | MinutesDB.GetMinutesReportMeetingsAllStatus, through ReportsMgr | none | Reports.aspx?rc=minutes for the Controller and Management: the View_Meeting columns of spr_GetMinutesReportMeetings plus MinutesStatusMark, for the meetings of the committee with at least one View_Minute row, in every status, by MeetingNo. Parameters @CommitteeId, @ActingUserId; OUTPUT @Result, @Reason (8 acting user missing or inactive, 4 another role; then no rows) | 41 |
| spr_GetMinutesReportAllStatus | MinutesDB.GetMinutesReportAllStatus, through ReportsMgr | none | The nine parameters of spr_GetMinutesReport and the same View_Minute columns, filters and order without the F or C filter, plus MinutesStatus and MinutesStatusMark; @ActingUserId, OUTPUT @Result, @Reason as above. Controller and Management. Since step 73 only items with AgendaStatusCode 'ACA' and a Subject No, in Subject No order, and the protected system account is refused (Reason 8), see "Step 73 (SX9)" | 41, 73 |
| spr_GetFollowupReportForManagement | ActionItemDB.GetFollowupReportForManagement, through ReportsMgr | none | Followup.aspx for Management only: the View_Action_Item rows with the filters and order of the query ReportsMgr.GetFollowupReport builds for the Controller (committee; one meeting or a range; department; IsConfirmed; the From and To dates are not used), plus MinutesStatus and MinutesStatusMark. Parameters @CommitteeId, @MeetingNoSearch, @MeetingId, @FromMeetingId, @ToMeetingId, @DepartmentId, @ConfirmStatus, @ActingUserId; OUTPUT @Result, @Reason | 41 |

The mark in the step 41 procedures: MinutesStatus 'F' gives "Finalised", 'C' gives "Confirmed", anything else
(NULL, 'Open' or any other value) gives "Draft (not finalised)". A refused call returns an empty result with
the same columns. The three procedures change no data and replace nothing (marker ReportAccess-Step41,
BMMS-Fix-ReportAccess-Step41.sql). Until step 53 the Manager, the User and every other role kept spr_GetMinutesReport and
spr_GetMinutesReportMeetings (finalised and confirmed only); the Controller's Followup keeps the query built in
the code and shows no mark.

Since step 54 (UD1c) the agenda summary, full summary and details reports read spr_GetAgendaReport, the Manager's minutes report
and the minutes extract read spr_GetMinutesReportByUser, and the From / To subject number lists read spr_GetReportSubjectNos, all
with the acting user (see "Step 54 (UD1c)"); spr_GetMinutesReport is kept and no longer called. Since step 73 (SX9) the
three report procedures list only items approved by the Controller that have a Subject No, in the order of "Step 73 (SX9)". Nothing in the reports is built
as SQL text in the code any more; see "Report queries built in the code".

### Views and functions of the areas in part 2

| Object | Type | What it does | Called from | Step |
|---|---|---|---|---|
| fn_AgendaChangeRefusal(@MeetingId, @ActingUserId, @BypassAllowed) | Inline table function: one row, Reason and ReasonDetail | Reason 8 acting user missing or inactive; 4 meeting not found; 1 minutes finalized or confirmed; 0 agenda open; 0 when @BypassAllowed is 1, the user is a Controller and the setting AgendaControllerBypass is '1' (the default when the row is missing); otherwise 5 (ReasonDetail Finalized, or BypassOff for a Controller with the option off) | spr_AddEditAgenda (bypass not allowed), spr_AddEditAgendaByManager (not allowed), spr_AddEditAgendaByController (allowed), spr_DeleteAgendaByAgendaId, spr_UpdateSubjectNoByAgendaId, spr_GetAgendaLockByMeetingId (bypass allowed) | 16 |
| fn_AgendaRoute(@UserId) | Inline table function: one row, Route, ManagerId, ManagerName, ActiveControllers | Route M (the creator's manager is active and has the Manager role), C (no manager, or the manager is a Controller or has another role), I (the manager is set but inactive); ActiveControllers counts active Controllers other than the system account | spr_AddEditAgenda, spr_GetAgendaCreationMailId, spr_RerouteWaitingAgendas | 20 |
| fn_MeetingDashboardState(@Today) | Inline table function: one row per meeting: MeetingId, IsScheduled, StateCode, StateLabel | IsScheduled is 1 when the meeting date is @Today or later, or there is no date. The state is the first rule that fits: grey "Minutes finalised" or "Minutes confirmed" (MinutesStatus F or C), red "Minutes pending" (the meeting date is before @Today), green "Agenda finalised" (AgendaStatus not Open; NULL counts as Open), orange "Submission closed" (the agenda submission date is before @Today), blue "Open for submission" | spr_GetDashboardMeetings | 42 |
| fn_UserDepartmentScope(@UserId, @Today) | Inline table function: DepartmentId rows | The User_Department rows open on @Today (EffectiveFrom on or before it, EffectiveTo empty or after it) together with the home department Users.DepartmentId | spr_GetDashboardMeetings, spr_GetDashboardDepartments | 42 |
| fn_AgendaStatusGroup() | Inline table function: every agenda item with AgendaId, MeetingId, CommitteeId, DepartmentId, AgendaStatusCode, StatusGroup | The one definition of the groups: approved ACA, rejected AMR and ACR, in progress AC and AMA, other (AF and any other code; counted in Items only). Since step 45 spr_GetDashboardSummary uses it too (the summary cards) | spr_GetDashboardMeetings, spr_GetDashboardSummary | 42 |
| fn_DashboardCommitteeFilter(@CommitteeId) | Inline table function: one row, Allowed | The one rule for the Committee filter of the Dashboard: Allowed 1 for @CommitteeId 0 (every committee) or the id of an active committee (Committee.StatusId 1); Allowed 0 for an inactive, unknown, negative or NULL id. "Every committee" still lists the meetings of inactive committees | spr_GetDashboardMeetings, spr_GetDashboardSummary, spr_GetDashboardApprovals, spr_GetDashboardActionItems | 45 |
| fn_AgendaWaitingFor(@UserId, @Today) | Inline table function: the agenda items one user may decide: AgendaId, MeetingId, CommitteeId, DepartmentId, AgendaStatusCode, UserId, CanApprove, CanReject, AgendaOpen, DateOpen, IsWaiting | The one rule for who may approve or reject an item (see "Approval (Manager, Controller)"). Manager: an item at AC for which he is the creator's manager or has an Alert_User_Map row of the item's alert (CanApprove and CanReject 1). Controller: an item at AC or AMA (CanReject 1; CanApprove 1 at AMA only). No rows for any other role, an inactive user and the protected system account. AgendaOpen: the meeting exists and its agenda is Open (NULL counts as Open); DateOpen: the meeting exists and has no date or a date on or after @Today; IsWaiting: CanApprove and AgendaOpen and DateOpen. Step UD1b is to change the Manager rule here and nowhere else | spr_UpdateAgendaByAgendaId, spr_GetAgendaApprovalState, spr_GetDashboardApprovals, spr_GetDashboardMeetings | 44 |
| fn_DashboardAlerts(@UserId) | Inline table function: the alerts of one user | The one listing rule of the Alerts card and the header count, from the user id alone (the role is read from the database): rows of Alert_User_Map with StatusId 1 joined to Alert_Master, Committee and the agenda item (inner join on Committee, as View_Alert); a Controller does not get ACA and ACR, a Manager does not get AMA and AMR, the Admin role gets nothing. Adds EventOn and the person by type: CC, CU, MC, MU and an alert whose item is gone use Alert_Master.CreatedOn and CreatedBy; AC uses Agenda.UpdatedOn, else CreatedOn, and UpdatedBy, else CreatedBy; AMA and AMR use MgrApprovedDate and MgrApprovedBy; ACA and ACR use ControllerApprovedDate and ControllerApprovedBy; an approval edited more than one minute after the decision date uses UpdatedOn and UpdatedBy; an approval with no recorded approver (before step 35) uses UpdatedOn, else Alert_Master.CreatedOn, and no person | spr_GetDashboardAlerts, spr_GetAlertCount | 43 |
| fn_DashboardActionItems(@UserId, @Today) | Inline table function: the action items of one user | The one scope rule of the Action Items card (see "Action items and follow-up"): the columns of the list plus ReadStatus (that of the user's own row, 0 for a person with no row), UserId (the acting user) and IsOverdue. Since step 48 it is fn_DashboardActionItemScope without the confirmed items: the same rows, 35 columns (the seven status columns added) | spr_GetDashboardActionItems | 43 (replaced in 48; markers of steps 43 and 45 kept) |
| fn_DashboardActionItemScope(@UserId, @Today) | Inline table function: the action items of one user, confirmed ones included | The scope rule of step 43 without the filter on confirmed items, with the status columns of the latest Action_Item_Status_History row (OUTER APPLY, TOP 1 by StatusHistoryId): IsReopened (1 when that row is a Reopen and the item is not confirmed), StatusAction, StatusReason, StatusOn, StatusByName, StatusByLogin, StatusByActive | fn_DashboardActionItems, spr_OpenDashboardActionItem, spr_SaveDashboardActionText | 48 |
| fn_FunctionalUsers() | Inline table function: UserId, EmailId | The one list of users for the functional alert rows, mails and action item rows: AccountStatus 1, IsSystem 0, not of the Admin role (a user without a role row counts). EmailId as stored, may be empty | spr_AddEditMeeting, spr_AddEditCommittee, spr_GetMeetingCommitteeMailId, spr_MinutesFinalizeByMeetingId | 55 |
| fn_WorkflowState(@MeetingId) | Inline table function: one row, none when the meeting does not exist | IsNew (created on or after the setting WorkflowOrderFrom), AgendaFinalized, AttendanceRecorded (chairman set and one member present 'P'), MinutesTotal, MinutesUpdated (StatusId 1) | spr_GetMeetingWorkflowState, spr_MinutesFinalizeByMeetingId, spr_UpdateAgendaShortText, spr_UpdateAttendance, spr_UpdateMeetingChairman, spr_UpdateMinutes | 23 |
| View_Agenda | View | Agenda joined to Committee, Meeting, Subject_Type, Agenda_Status and Department (left join) | spr_CheckAgendaApprovedByMeetingId, spr_GetAgendaApprovedByMeetingId, spr_GetAgendaByAgendaId, spr_GetAgendaByMeetingId, spr_GetAgendaByMeetingIdDeptId, spr_GetAgendaBySubjectNo; the report queries in ReportsMgr | 31 (refreshed) |
| View_Minute | View | Minutes joined to Agenda, Decision_Type, Committee, Meeting and Department; carries DueDate | spr_AddEditAgenda, spr_AddEditAgendaByController, spr_AddEditAgendaByManager, spr_UpdateMinutes, the minutes readers, spr_GetMinutesReport | 31 (refreshed) |
| View_Action_Item | View | Action_Item joined to Minutes, Agenda, Decision_Type, Meeting, Committee, Department and Subject_Type; carries DueDate | the action item readers by id and by meeting; the follow-up report query in ReportsMgr | 31 (refreshed) |
| View_Action_Item_Users | View | The same joined to ActionItem_User_Map (UserId, ReadStatus); no Subject_Type | spr_GetActionItemByUserId, spr_GetActionItemByActionItemIdUserId | 31 (refreshed) |
| View_Alert | View | Alert_User_Map joined to Alert_Master, Users, Alert_Type and Committee | spr_GetAlertByUserId | baseline |
| View_Attendance | View | Attendance joined to Member, Designation, Meeting and Committee | the attendance readers, spr_GetPresentCommitteeMemberByCommitteeId, spr_GetSittingFeesApplicable | baseline |
| View_Meeting | View | Meeting joined to Committee, with the chairman's name and designation (left join) | the meeting readers, spr_GetScheduleMeet, spr_GetMinutesReportMeetings | baseline |
| View_Meeting_Member | View | Meeting_Member joined to Meeting, Member, Designation, Member_Type, Committee and State_Master (left join) | spr_GetCompanySecretary, spr_GetMeetingFullMember, the meeting member readers | baseline |

The step shown for the views is the date of the last rebuild in the catalog, not a marker: the views carry
no marker. The four views marked "31 (refreshed)" have the modified date 2026-10-28, and the header of
Database/BMMS-Fix-UnicodeText-Step31.sql says it refreshes View_Agenda, View_Minute, View_Action_Item and
View_Action_Item_Users; the other views of part 2 show the date of the first import, 2026-10-01.

### Called by the code, not in the database

Closed in step SX5 (C4): the seven data-layer methods below and the BAL methods that passed them through
were removed (RoleMgr.GetRoleList and RoleDB.GetRoleList stay). A search of the .cs, .aspx, .ascx, .master,
.js, .sql and .xml files of BMMS, BMMSBAL, BMMSDAL, Database, Tests and Tools finds none of the seven method
names after the change. The rest of this section is the record of what was removed.

Method of the data layer (BMMSDAL) that names a procedure with no `-- ==== dbo.[name]` header in
01-modules.sql.txt, so the call would fail on a database like BMMS_Test. The Errata (section 3.3 of the old
modernization notes) was a lead; every row below was checked against the code. Seven procedures, not six:
spr_GetAgenda is the seventh. Each is named once in BMMSDAL, and the BAL method that passes it through is
never called from a page or from another BAL method (Grep of BMMS, BMMSBAL and BMMSDAL for the method
names, 2026-11-09):

| Procedure the code names | Class and method | BAL method that passes it through | Called by a page or another BAL method |
|---|---|---|---|
| spr_GetAgenda | AgendaDB.GetAgenda | AgendaMgr.GetAgenda | No: no call of AgendaMgr.GetAgenda in BMMS or BMMSBAL |
| spr_GetNextCommitteeMemberCode | CommitteeMemberDB.GetNextCommitteeMemberCode | CommitteeMemberMgr.GetNextCommitteeMemberCode | No |
| spr_GetNextMeetingMemberCode | MeetingMemberDB.GetNextMeetingMemberCode | MeetingMemberMgr.GetNextMeetingMemberCode | No |
| spr_GetNextRoleCode | RoleDB.GetNextRoleCode | RoleMgr.GetNextRoleCode | No |
| spr_GetRoleByRoleId | RoleDB.GetRoleByRoleId | RoleMgr.GetRoleByRoleId | No |
| spr_AddEditRole | RoleDB.AddEditRole | RoleMgr.AddEditRole | No |
| spr_DeleteRoleByRoleId | RoleDB.DeleteRoleByRoleId | RoleMgr.DeleteRoleByRoleId | No |

The only RoleMgr method that a page calls is RoleMgr.GetRoleList (BMMS/Master/User.aspx.cs line 71 and
BMMS/Master/Member.aspx.cs line 71), which reads spr_GetRole, a procedure that is in the catalog. The
Grep covered .cs, .aspx, .ascx and .master files of the whole repository and found only the definitions
of the other six methods and of their BAL wrappers. [[CONFIRM: that no page reaches these methods by a
route the Grep does not show, such as a file type other than those four]]

No other procedure name in BMMSBAL or BMMSDAL is missing from the catalog. The names in BMMSDAL are the
strings passed to CommonDB.GetDataTable, CommonDB.ExecuteProcedure and, in UtilitiesDB.ResetDatabase,
to SqlCommand; BMMSBAL names one procedure in code, spr_SaveSendMail in BMMSBAL/Common.cs (it has a
header in the catalog). The other matches of spr_ in BMMSBAL are comments, exception texts and the two
procedure names that MemberTypeMgr passes as labels to its result helper (both are in the catalog); the
view names in ReportsMgr are in "Report queries built in the code". The comparison of the names with the
catalog was made by hand from the Grep result.

### In the database, not called by the code

Procedures in the catalog that no .cs file names and that no other procedure calls (EXEC inside
01-modules.sql.txt; the only EXEC of a stored procedure in the whole export is
spr_sys_ResetDatabase calling spr_sys_SetSmtpDefault):

| Object | Who uses it |
|---|---|
| spr_RerouteWaitingAgendas | Only the step 20 script (BMMS-Fix-AgendaRouting-Step20.sql runs it once) and its Test script |
| spr_sys_SetSmtpDefault | Called by spr_sys_ResetDatabase; also run by hand on a new database (see "SMTP"); no .cs file names it |
| spr_GetMgrControllerByDeptId | Since step 54 (UD1c) no .cs file names it: User Master reads spr_GetReportingPersonList. Kept; BMMS-Test-UserStatus-Stage2a.sql still tests it; remove it with its test in a later clean-up step |
| spr_GetMinutesReport | Since step 54 no .cs file calls it: the minutes report and the extract call MinutesDB.GetMinutesReportByUser (spr_GetMinutesReportByUser); the comment in BMMSDAL/MinutesDB.cs says "spr_GetMinutesReport is no longer called". Kept unchanged |
| dbo.GetCommitteeMemberByMeetingId | Nothing: the data-layer method of that name calls spr_GetCommitteeMemberByMeetingId |
| sp_alterdiagram, sp_creatediagram, sp_dropdiagram, sp_helpdiagramdefinition, sp_helpdiagrams, sp_renamediagram, sp_upgraddiagrams, fn_diagramobjects | SQL Server Management Studio diagram support |

Procedures that a .cs file names, so they are not in the table above, but that no page calls (the
data-layer and BAL methods exist; checked for these only):

| Procedure | Class and method | What the search found |
|---|---|---|
| spr_UpdateSubjectNoByAgendaId | AgendaDB.UpdateSubjectNoByAgendaId, AgendaMgr.UpdateSubjectNoByAgendaId | Only a commented-out line in BMMS/Master/Agenda.aspx.cs; the procedure header agrees ("no page calls it today") |
| spr_GetAgendaApprovedByMeetingId | AgendaDB.GetAgendaApprovedByMeetingId, AgendaMgr.GetAgendaApprovedByMeetingId | Only a commented-out line in BMMS/Master/Agenda.aspx.cs |
| spr_GetAgendaBySubjectNo | AgendaDB.GetAgendaBySubjectNo, AgendaMgr.GetAgendaBySubjectNo | No page |
| spr_CheckSubjectNoByMeetingId | AgendaDB.CheckSubjectNoByMeetingId, AgendaMgr.CheckSubjectNoByMeetingId | No page |
| spr_LockUserByUserId | See "Users, roles and the user history" in part 1 | The one call is commented out |
| spr_GetScheduleMeet | MeetingDB.GetScheduleMeet, MeetingMgr.GetScheduleMeet | No page since step 42 (UN6b): the Dashboard's Meetings card reads spr_GetDashboardMeetings. The procedure is unchanged (the Step 42 Test script checks that it still carries the GETDATE() rule). Drop it in a later database step (Database/README.md, Known items) |

Not every data-layer method was searched for callers; the six rows above are the ones searched.

### Dynamic SQL in the stored procedures

Scan of 01-modules.sql.txt, the BMMS_Test catalog export of 2026-11-09, for EXEC(, EXECUTE(,
sp_executesql and EXEC @: no EXEC( or EXECUTE( with a string, and no EXEC @variable. The only dynamic SQL
is two calls of `EXEC sp_executesql @Sql` in spr_sys_ResetDatabase (both reset an identity counter: the
first, in a loop over seven table names, after the clearing; the second in the error handler's
best-effort restore of the saved counters). The text of both is `DBCC CHECKIDENT` built with QUOTENAME of a
table name taken from a list inside the procedure and a number cast to NVARCHAR; no parameter of the
procedure reaches the string. The other
matches of EXECUTE are `WITH EXECUTE AS` clauses and `EXECUTE AS CALLER` statements inside the SQL Server
Management Studio diagram procedures (sp_alterdiagram, sp_creatediagram, sp_dropdiagram,
sp_helpdiagramdefinition, sp_helpdiagrams, sp_renamediagram) and fn_diagramobjects. The errata's
section 3.2 was a lead; the scan above is the result. The check script
Database/BMMS-Check-InstalledSteps.sql also uses sp_executesql, but it is not a module of the catalog.

### Report queries built in the code

Since step 54 (UD1c) no report query is built in the code. Before it, three queries in BMMSBAL/ReportsMgr.cs
(GetAgendaSummaryReport, GetAgendaSummaryFullReport, GetAgendaDetailsReport) were text built in C# and run with
CommonDB.GetDataTableFromQuery, with the filter values written into the text with +; they read View_Agenda where
AgendaStatusCode is 'ACA'. They now call spr_GetAgendaReport with the acting user (order 1: committee, meeting, subject number;
order 2: department, meeting, subject number, used by the full summary). Since step 73 (SX9) they also pass @SortBy from
the page's Sort by, mapped in ReportsMgr.TryGetReportSort; see "Step 73 (SX9)".

The minutes report and the minutes extract (ReportsMgr.GetMinutesReport and GetMinutesExtractReport) read
spr_GetMinutesReport from step 22 to step 53, and spr_GetMinutesReportByUser since step 54. The pages that call ReportsMgr are BMMS/Report/Reports.aspx.cs (all of
the above except the follow-up). The follow-up reports are no longer built in the code: since step 49 (FU2b)
ReportsMgr.GetFollowupReport, which built the text and ran it through ActionItemDB.GetFollowup, calls
spr_GetFollowupReport with parameters only, and ActionItemDB.GetFollowup(string) is removed.

Other SQL text in BMMSDAL and BMMSBAL, not report queries and not a procedure call: the checks of
sys.parameters for a parameter of a procedure (AgendaDB.HasChangedFieldsParameter for @ChangedFields,
MinutesDB.HasDueDateParameter for @DueDate, UserDB at the line that checks @DepartmentIds on
spr_AddEditUser), `SELECT DB_NAME()` (UtilitiesDB.GetDatabaseName) and the `BACKUP DATABASE` statement of
BMMSBAL/Sql_Backup_Mgr.cs (the database name is bracket-escaped and the path is a parameter).

## Result, Reason and ReasonDetail

Every procedure that can refuse a request answers with one row of three columns, whether it did the
work or not. The sentence in "The Result contract in one sentence" (part 1) is the short form; this
section is the full contract, read from the procedure texts in the catalog export and from the code
that receives the row. The codes are in "Reason codes".

### The row

| Column | Type | Meaning |
|---|---|---|
| Result | INT | 1 done, 0 not done. |
| Reason | INT | 0 when nothing refused the request, otherwise the code of the first rule that refused it. |
| ReasonDetail | NVARCHAR(2000) in most procedures | Text that completes the code: a name, a list, a status, or a short word such as `Finalized`; empty when there is nothing to add. On a success it can carry a note (spr_AddEditUser returns `MappingsClosed:` followed by department names, spr_SetUserStatusByUserId returns `NotRestored:` followed by department names). |

How a procedure of this kind is built (read in spr_AddEditMeetingMember, spr_SetAppSetting,
spr_DeleteMeetingByMeetingId and spr_DeleteUserByUserId):

1. `@Result` starts at 0, `@Reason` at 0 and `@Detail` at an empty string.
2. The checks run before anything is changed, one after the other (`IF ... SET @Reason = n ELSE IF ...`).
   The first rule that fails sets the code and the rest are skipped.
3. The work (INSERT, UPDATE or DELETE) runs only when `@Reason` is still 0, and sets `@Result` to 1. A
   refusal therefore changes nothing; the comment in spr_DeleteUserByUserId says so: "A refusal
   changed nothing, so there is nothing to roll back".
4. The last statement of the procedure is the SELECT of the three columns, for example
   `SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail`.

Variants seen in the catalog:

- Result can be 0 with Reason 0: an UPDATE that touched no row sets `@Result` from `@@ROWCOUNT`
  (spr_AddEditUser, spr_AddEditMeetingMember). spr_AddEditUser then clears the detail
  (`IF (@Result <> 1 AND @Reason = 0) SET @Detail = N''`), and the User Master page shows "Record Not Saved".
- spr_CheckUserChange changes nothing: Result is 1 when Reason is 0 (`CASE WHEN @Reason = 0 THEN 1 ELSE 0 END`).
- spr_GetAgendaLockByMeetingId returns `AllowChange` instead of `Result` (1 when `Reason = 0`), with
  Reason and ReasonDetail from fn_AgendaChangeRefusal; BMMSBAL/AgendaMgr.cs (GetAgendaLock, line 479)
  copies AllowChange into the Result field of the BAL class.
- Some procedures return Result only (spr_CheckMeetingHeldByMeetingId and the delete procedures of step 2: see the
  Returns column in "Stored procedures and functions"). They give no reason, so the page shows one general message.
  spr_UpdateAttendance returns Reason and ReasonDetail since step 65 (8, 38, and 43 since step 71), but still Result 0
  with Reason 0 for a future meeting, an agenda not finalized or a member not on the committee on the meeting date.
- Some procedures also copy Result and Reason into OUTPUT parameters (spr_AddEditUser,
  spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_sys_ResetDatabase); the data layer reads the row,
  not the parameters (part 1, "How the data layer calls them").
- The user-protection and agenda-lock rules are shared functions that return the code
  (fn_UserChangeRefusal returns the code as an INT, fn_AgendaChangeRefusal returns a row of Reason and
  ReasonDetail); the procedure copies it into `@Reason`.

### A refusal is not a database error

| | Refusal | Database error |
|---|---|---|
| What the caller receives | One row with Result 0 and a Reason other than 0 | No row: SQL Server raises an error and the call fails |
| Database state | Unchanged: the checks ran before any change | The procedure's CATCH block rolls back its own transaction (or its savepoint when the caller already had a transaction), then raises the error again |
| How it is raised | `SELECT` of the row | `THROW;` (raise the caught error again) in 22 procedures (spr_sys_ResetDatabase among them); or `RAISERROR('%s', 16, 1, @ErrMsg)` in spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId and spr_SetDepartmentManagerRule, and a RAISERROR with its own text in spr_DeleteMeetingByMeetingId. Two more THROW statements carry a number: `THROW 50002` in the retired spr_LockUserByUserId and `THROW 50030` in spr_sys_ResetDatabase (besides its `THROW;`) |
| What the page does | Shows a message built from the Reason | Catches the exception, writes the error log and shows the error page or a fixed text |

Points that the texts show:

- A refusal is never reported by RAISERROR or THROW, and a database error is never reported as Result 0.
  The one place where an error is turned into a refusal is spr_DeleteUserByUserId: in its CATCH block,
  error 547 (a foreign key the checks do not know) becomes Result 0, Reason 9, ReasonDetail the SQL
  Server message; every other error is raised again with RAISERROR (catalog lines 4454 to 4464).
- A call with a value that no caller should send is an error, not a refusal: spr_SetUserStatusByUserId
  raises "@AccountStatus must be 0 (inactive) or 1 (active)" before it looks at anything else, and the
  retired spr_LockUserByUserId raises error 50002 (`THROW 50002`).
- spr_sys_ResetDatabase refuses (Reasons 8, 4, 3) before it clears anything. After that it runs in one
  transaction (`SET XACT_ABORT ON`); on an error it rolls back, puts the identity counters back and
  raises the error again, since step 61 with RAISERROR (error 50000, the original number and message in
  the text; `THROW;` before), so Result 1 is returned only after the commit.
- The text of the catalog uses `THROW` in the procedures listed above although the house rule for the
  scripts in Database/ is no THROW at compatibility level 100. BMMS_Test has these procedures at level
  100 (catalog.txt), so they compile there. In the export of 2026-11-28, 24 THROW statements stand in 23 modules (22 plain `THROW;`, `THROW 50002` and `THROW 50030`; spr_sys_ResetDatabase holds two). The export of 2026-11-29 has no text of spr_sys_ResetDatabase, so the figure is not recounted; the 22 modules outside it hold one THROW each in that export too, the same set as on 2026-11-28. Step 61 (RD1) replaced the two THROW statements of spr_sys_ResetDatabase by RAISERROR. Database/README.md, step 39, records that the new texts of
  the three step 13 procedures use RAISERROR instead and that the Reset Database text keeps the THROW lines
  of step 30. The error numbers differ: RAISERROR with a message text gives error 50000, THROW keeps the
  original number.
- The data layer does not turn an error into a result. BMMSDAL/CommonDB.cs catches the exception,
  closes the connection in `finally` and lets the exception pass (since step SX5, C2: no catch block, so the
  stack trace still starts at the procedure call), so the SqlException reaches the BAL and the page unchanged.

### How the data layer and the pages read the row

```mermaid
sequenceDiagram
    participant P as Meeting.aspx.cs
    participant B as MeetingMgr
    participant D as MeetingDB
    participant C as CommonDB
    participant S as spr_DeleteMeetingByMeetingId
    P->>B: DeleteMeetingByMeetingId(MeetingId)
    B->>D: DeleteMeetingByMeetingId(MeetingId)
    D->>C: GetDataTable(procedure name, parameters)
    C->>S: execute
    alt refused (Reason 4, 20 or 21)
        S-->>C: one row, Result 0, Reason, ReasonDetail
    else database error
        S-->>C: error raised again after the rollback
    else done
        S-->>C: one row, Result 1, Reason 0
    end
    C-->>D: DataTable (an error passes up as SqlException)
    D-->>B: DataTable
    B-->>P: MeetingChangeResult (FromTable)
    P->>P: Result 1 gives "[Item] [name] was deleted." (GridDelete.DeletedMessage, step SX10), otherwise RefusalMessage()
```

| From | To | Data | Notes |
|---|---|---|---|
| Meeting.aspx.cs | MeetingMgr.DeleteMeetingByMeetingId | Meeting id | Meeting.aspx.cs lines 197 to 202 |
| MeetingMgr | MeetingDB.DeleteMeetingByMeetingId | Meeting id | MeetingMgr.cs lines 587 to 592 |
| MeetingDB | CommonDB.GetDataTable | Procedure name, one SqlParameter | MeetingDB.cs lines 321 to 329 |
| CommonDB | spr_DeleteMeetingByMeetingId | Execute | CommonDB.cs lines 53 to 91 |
| spr_DeleteMeetingByMeetingId | CommonDB | The row (Reasons 4, 20, 21 are set at catalog lines 3998, 4002, 4018; the SELECT is line 4063) | The error handler is lines 4040 to 4061 |
| CommonDB to MeetingMgr | MeetingChangeResult.FromTable | Result, Reason, ReasonDetail | MeetingMgr.cs lines 27 to 39 |
| MeetingChangeResult | Meeting.aspx.cs | Message text | `RefusalMessage()`, MeetingMgr.cs lines 42 to 99 |

Drawn from: 01-modules.sql.txt (spr_DeleteMeetingByMeetingId), BMMSDAL/CommonDB.cs, BMMSDAL/MeetingDB.cs,
BMMSBAL/MeetingMgr.cs, BMMS/Master/Meeting.aspx.cs.

What the layers do:

- **Data layer.** A BMMSDAL method calls `CommonDB.GetDataTable` and returns the DataTable of the
  procedure (the comment "One row: Result, Reason, ReasonDetail" is repeated above the methods in
  AgendaDB.cs, MeetingDB.cs, MeetingMemberDB.cs, CommitteeMemberDB.cs, MemberTypeDB.cs, MinutesDB.cs,
  UserDB.cs and UtilitiesDB.cs). It does not read the columns.
- **Business layer.** BMMSBAL turns the row into an object. There are two result classes:
  `MeetingChangeResult` (BMMSBAL/MeetingMgr.cs, lines 17 to 99) is used by the meeting, agenda, minutes,
  member, member type, settings, Reset Database and logo procedures, in spite of its name;
  `UserChangeResult` (BMMSBAL/UserMgr.cs, lines 16 to 113) is used by the user procedures. Each has a static
  `FromTable` and a `RefusalMessage` method. `FromTable` throws `InvalidOperationException` when there is no
  row or no Reason column, with a text that names the Fix script to run (for example "Run
  Database/BMMS-Fix-MeetingLocks.sql and BMMS-Fix-MeetingLocks-Step16.sql"): a build that is ahead of
  its database fails with that text and not with an empty message. Reason numbers are named in
  `MeetingChangeReason` (MeetingMgr.cs, lines 102 to 126) and `UserChangeReason` (UserMgr.cs, lines 115 to 128).
- **Page.** The page chooses the message. Most pages show `result.RefusalMessage()` (for example
  Meeting.aspx.cs line 202, MeetingMember.aspx.cs lines 352 and 481, CommitteeMember.aspx.cs line 299,
  AgendaFinalization.aspx.cs line 223, MinutesFinalization.aspx.cs line 150, MinutesConfirmation.aspx.cs
  line 133, MinutesUpdate.aspx.cs lines 531 and 602, User.aspx.cs lines 488, 574, 628 and 648,
  ResetPassword.aspx.cs line 110). Pages that need a different wording for some Reasons test them first:
  DashBoard.aspx.cs (lines 725 and 814: Reason 4 on Approve and Reject calls `ShowItemGone()` instead of the general message),
  MemberType.aspx.cs (line 228, through `MemberTypeMgr.RefusalMessage`), SystemSettings.aspx.cs (lines 96 to
  101, 196 to 201, 231 to 238), ResetDatabase.aspx.cs (lines 135 to 140), and Department.aspx.cs (through
  `DepartmentMgr.DeleteDepartment`, DepartmentMgr.cs lines 160 to 181).
- **Fallbacks.** An unknown Reason in `MeetingChangeResult` shows "Record Not Saved"; in `UserChangeResult` it
  shows the text "You cannot delete this record, because it has references." That text is the key
  `delete_reference` of BMMS/XML/AppSettings.xml, read by `Common.GetAppSetting` (BMMSBAL/Common.cs, line
  202); it is not a row of the App_Setting table (see "Settings rows").
- **Errors.** The page catches the exception around the call. Examples: User.aspx.cs line 494
  (`Utilities.GoToErrPage`), Meeting.aspx.cs lines 204 to 208 (`WriteErrorLog`, then a fixed
  "delete failed" text), the delete handlers of Member, Committee, Committee Member, Designation, Subject Type,
  Decision Type and Department since step SX1 (`WriteErrorLog`; a foreign-key error, SqlException 547, shows
  `delete_reference`, any other error `GridDelete.FailedMessage`, "Nothing was deleted. The [master] could not be
  deleted because of an error. Try again. If it happens again, tell your Admin." (for the Admin: "... contact BMMS
  support.", step SX10)), the Agenda Entry delete since step SX10 (547 `delete_reference`, otherwise
  `GridDelete.FailedMessage("agenda item")`) and ResetDatabase.aspx.cs ("Nothing was changed. The reset did not run
  because of an error. Try again. If it happens again, contact BMMS support.").

The same number can mean different things for different procedures, so the page must read the Reason
with the class that belongs to the procedure it called (Reason 5 for spr_DeleteUserByUserId is "other users
point at this user"; for the agenda procedures it is "agenda finalized"). The next section lists the codes
per family for this reason.

## Reason codes

Source of the table: the `SET @Reason = n` statements and the `Reason` columns of 01-modules.sql.txt
(searched for `SET @Reason`, `RETURN n` in fn_UserChangeRefusal and `AS Reason`), the Reason constants in
BMMSBAL/MeetingMgr.cs and BMMSBAL/UserMgr.cs, and the messages in the BAL and page code named in the
previous section. The Step column is the numbered database step that first gave a procedure of that family
the code, from the comments in the code (MeetingChangeReason, UserChangeReason), the procedure headers and
the run order in Database/README.md; "Reason column" means the step that added the Reason column to
the result. Every number from 1 to 34 appears in the catalog export of 2026-11-28 (the table below has a row for each); no procedure in that export returns a number above 34 (the highest, 34, is set in spr_GetGovernanceChangeLog; 32 and 33 are returned by fn_GovernanceRefusal). Since step 58 spr_UpdateMinutes also returns 35 (the export of 2026-11-29); since step 63 spr_AddEditUser returns 36 and 37; step 65 added 38 to 40; since step 71 the highest is 43 (41 Agenda Finalisation, 42 the Dashboard action item, 43 attendance and chairman); step 72 added 44 to 46 (the move procedures); step 73 added 47 (spr_GetAgendaReport, the sort); step 74 added 48 to 50 (a department or designation in use, an inactive designation on a user save), so the highest is 50.

Messages are the texts of the page code. A name, list or status that the screen fills in is written in
square brackets.

Procedure families used in the table:

- **Agenda lock**: the procedures that call fn_AgendaChangeRefusal: spr_AddEditAgenda and
  spr_AddEditAgendaByManager (Controller bypass not allowed), spr_AddEditAgendaByController,
  spr_DeleteAgendaByAgendaId and spr_UpdateSubjectNoByAgendaId (Controller bypass allowed), and the read
  procedure spr_GetAgendaLockByMeetingId (bypass allowed).
- **User rules**: the procedures that call fn_UserChangeRefusal: spr_AddEditUser, spr_CheckUserChange,
  spr_DeleteUserByUserId, spr_SetUserStatusByUserId, spr_ResetPasswordByUserId.
- **Admin-only setting**: spr_SetAppSetting, spr_SetDepartmentManagerRule, spr_SetOrganisationSettings,
  spr_RecordOrganisationLogo, spr_SetLogRetentionDays.

| Code | Procedures that return it | Meaning | Step | Message the page shows |
|---|---|---|---|---|
| 1 | Agenda lock (through fn_AgendaChangeRefusal); spr_AddEditMeetingMember; spr_DeleteMeetingMemberByMeetingMemberId; spr_UpdateMeetingChairman | The minutes are finalized or confirmed (Meeting.MinutesStatus F or C). Since step 71 spr_UpdateMeetingChairman no longer returns it (the chairman is open until the minutes are confirmed, then Reason 43) | 15 (member, chairman); 16 (agenda lock) | "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed." (since SX7; until then "... Members, attendance and chairman can no longer be changed.") |
| 1 | User rules (through fn_UserChangeRefusal) | Own account: delete, deactivate or change the role of yourself | 13 | "You cannot delete, deactivate or change the role of your own account." |
| 2 | spr_DeleteMeetingMemberByMeetingMemberId | The member's attendance is recorded for the meeting | 15 | "This member's attendance is recorded for the meeting, so they cannot be removed." |
| 2 | User rules | The last active Admin (the system account is not counted from step 18) | 13 | "This is the last active Admin. It cannot be deleted, deactivated or given another role." |
| 3 | spr_AgendaFinalizeByMeetingId; spr_MinutesFinalizeByMeetingId; spr_MinutesConfirmByMeetingId | The step was already done: the current status is in ReasonDetail | 15 | "This step has already been done for this meeting (status: [status]). Reload the page to see the current state." When ReasonDetail is Open (Minutes Confirmation): "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) first." |
| 3 | User rules | The last active Controller | 13 | "This is the last active Controller. It cannot be deleted, deactivated or given another role." |
| 3 | Admin-only setting | A value that is not valid (ReasonDetail the value; for the organisation settings the setting code of the first bad value; for the logo the action) | 16 (spr_SetAppSetting), 19 (organisation settings, logo), 39 (spr_SetDepartmentManagerRule), 60 (spr_SetLogRetentionDays: NULL or outside 30 to 730) | System Settings, agenda option: "The value is not valid." Department rule: "Not saved: the value is not valid." Organisation details: "Not saved: [field label] is not valid. Line breaks and characters outside Windows-1252 are not allowed." Logo: "Record Not Saved" Log files: "Not saved: enter a whole number of days from 30 to 730." (the page checks the same range before it calls the procedure) |
| 3 | spr_AddEditMemberType; spr_DeleteMemberTypeByMemberTypeId | A value that is not valid, or the type is not found: ReasonDetail is Code, MemberTypeCode, MemberTypeName, MemberScope, DisplayOrder (until step 72), StatusId, DuplicateCode, DuplicateName, CodesUsedUp (since step 72: no MT code left) or NotFound | 21, 72 | By ReasonDetail: "Member Type Code must be 1 to 50 characters, without line breaks, tabs or characters the database cannot store."; "Member Type Name must be 1 to 50 characters, without line breaks, tabs or characters the database cannot store."; "Choose where the member type is used: Committee or Meeting."; "Display Order must be a number from 0 to 9999." (until step 72); "Choose a status."; "Not saved: no Member Type Code is left (MT001 to MT999 are used). Nothing was changed." (CodesUsedUp); "Another member type already has this code."; "Another member type already has this name."; "This member type no longer exists. Reload the page."; any other detail: "Record Not Saved" |
| 3 | spr_sys_ResetDatabase; spr_sys_SetSmtpDefault | The typed database name is not the current database (ReasonDetail DatabaseName) | 29 (reset), 30 (SMTP default) | Reset Database page: "The name you typed is not the name of this database. Nothing was changed." spr_sys_SetSmtpDefault is not called from a page |
| 4 | spr_AddEditMeeting; spr_DeleteMeetingByMeetingId; spr_AgendaFinalizeByMeetingId; spr_MinutesFinalizeByMeetingId; spr_MinutesConfirmByMeetingId; spr_UpdateMinutes; spr_UpdateAgendaShortText; spr_UpdateMeetingChairman (meeting or member); spr_AddEditMeetingMember; spr_DeleteMeetingMemberByMeetingMemberId; spr_UpdateAgendaByAgendaId; Agenda lock (meeting not found); spr_AddEditCommitteeMember (Code not Save or Update, or the row is not found) | The meeting (or member, or row) does not exist | 15 (finalize, confirm, meeting member save and delete, chairman); 16 (agenda lock, meeting, minutes update, spr_UpdateAgendaByAgendaId); 21 (committee member); D1 (meeting delete) | "The meeting or member no longer exists. Reload the page." On the Dashboard, Approve and Reject show the "item is gone" text instead |
| 4 | User rules | The acting user's role may not do this: since step 40 (RA1a) only an Admin may create an account or change another user's account; every other role, the Controller included, may only edit and reset the password of its own account (until step 40 a Controller could act on Manager, User, Management and Executive accounts, but not on Admin or Controller accounts) | 13, 40 | "You are not allowed to [action, for example delete this user]. Only an Admin can change other users' accounts." (BMMSBAL/UserMgr.cs; the text before step 40 was "A Controller cannot change Admin or Controller accounts, or give anyone the Admin or Controller role.") |
| 4 | Admin-only setting; spr_sys_ResetDatabase | The acting user is not an Admin | 16, 19, 29, 39 (as for Reason 3) | System Settings: "Only an Admin can change system settings." (department rule: "Not saved: only an Admin can change system settings."); Reset Database: "Only an Admin can reset the database. Nothing was changed." |
| 4 | spr_AddEditMemberType; spr_DeleteMemberTypeByMemberTypeId | The acting user is not an Admin (an Admin or a Controller until step 40, RA1a) | 21, 40 | "Only an Admin can change member types." (BMMSBAL/MemberTypeMgr.cs; the text before step 40 was "Only an Admin or a Controller can change member types.") |
| 4 | spr_GetMinutesReportMeetingsAllStatus; spr_GetMinutesReportAllStatus (not Controller or Management); spr_GetFollowupReportForManagement (not Management) | The acting user's role may not use the report procedure; no rows are returned (Reason 8 for a missing, 0 or inactive acting user, the same meaning as above) | 41 | "You are not allowed to see this report." (BMMSBAL/ReportsMgr.cs); Reason 8: "Your session is no longer valid. Please log in again." |
| 4 | spr_GetFollowupReport (not Controller or Management); spr_GetFollowupByDepartmentReport (not Controller) | The acting user's role may not use the report procedure; no rows. spr_GetFollowupReportForManagement has no caller since step 49 | 49 | "You are not allowed to see this report." (BMMSBAL/ReportsMgr.cs) |
| 4 | spr_GetDashboardMeetings; spr_GetDashboardDepartments | spr_GetDashboardMeetings: a role outside the six; a committee id that does not exist or is below 0; a department id that is below 0, is given for a role other than Manager and User, or is not one of the user's departments; spr_GetDashboardDepartments: the role is not Manager or User. No rows are returned | 42 | spr_GetDashboardMeetings: "The meeting list is not shown for this choice." followed by "Choose All committees or All my departments.", "Choose All committees." or "Choose All my departments." (by the filters shown), or "The meeting list is not shown for your role." when no filter is shown (BMMS/UserControl/MeetingSummary.ascx.cs). spr_GetDashboardDepartments: no message, the page does not use the list for the other roles |
| 4 | spr_GetDashboardAlerts; spr_RemoveAlertForUser; spr_GetDashboardActionItems; spr_OpenDashboardActionItem; spr_SaveDashboardActionText | spr_GetDashboardAlerts: a mode other than R, U or A, or a page number below 1. spr_RemoveAlertForUser: the alert row is not the acting user's, or does not exist. spr_GetDashboardActionItems: a role without the Action Items card (Executive, Admin, with the system account). spr_OpenDashboardActionItem: until step 71 such a role, or an item outside the acting user's scope or unknown; since step 71 only an item that does not exist (the role gives 38, the scope 42). spr_SaveDashboardActionText: until step 71 Management, Executive or Admin, or an item outside the scope or unknown; since step 71 only an item that does not exist. A refused call returns the same columns with no rows and changes nothing | 43 | Alerts: no message for mode or page (the page only sends R, U or A); Remove: "This item no longer exists." (since step 69, PS1; until then "This alert is not in your list."); Action Items list: the card is hidden; Submit (save): since SX7 "This action item no longer exists. Nothing was saved."; until then "You cannot change this action item: your role can only read it, or it is not an item of your department. Nothing was saved." (BMMS/DashBoard/DashBoard.aspx.cs) |
| 4 | spr_GetDashboardApprovals; spr_GetAgendaApprovalState | spr_GetDashboardApprovals: a role other than Controller and Manager (Management, Executive, Admin, User); a committee id that does not exist or is below 0; a department id below 0, given for a Controller, or not one of the Manager's departments; a page number below 1. spr_GetAgendaApprovalState: the agenda item does not exist. A refused call returns the same columns (all flags 0) and no rows | 44 | My approvals: with no panel for the role the page hides the panel; where the role has the panel and the filter is refused: "The approvals cannot be shown for this choice. Choose All committees or All my departments."; the item state: the page treats an unreadable state as "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again." and, before a decision, "The item could not be checked, so nothing was changed. Try again." (BMMS/DashBoard/DashBoard.aspx.cs) |
| 4 | spr_GetDashboardSummary; spr_GetDashboardMeetings; spr_GetDashboardApprovals; spr_GetDashboardActionItems | Step 45: a committee id that is not active, unknown or below 0 is refused by all four (fn_DashboardCommitteeFilter; before, spr_GetDashboardMeetings and spr_GetDashboardApprovals accepted any existing committee, and the Action Items card had no filter). spr_GetDashboardSummary also: a role without the cards (Executive, Admin), a department below 0, given for a Controller or Management, or not one of the user's. spr_GetDashboardActionItems also: a department outside the user's scope. A refused call returns the same columns with no rows (the summary: both counts NULL) | 45 | The page words each refusal and adds the hint: " Choose All committees." or, where the Department drop-down is shown (a Manager with two or more departments), " Choose All committees or All my departments.": meeting list "The meeting list is not shown for this choice."; summary "The counts cannot be shown for this choice."; My approvals "The approvals cannot be shown for this choice."; Action Items "The action items cannot be shown for this choice." (BMMS/UserControl/MeetingSummary.ascx.cs, BMMS/DashBoard/DashBoard.aspx.cs) |
| 4 | spr_SaveFollowupActionText; spr_SaveFollowupConfirmed; spr_ReopenFollowup; spr_GetFollowupList | A role other than Controller (Manager, User, Management, Executive, Admin), or an item that does not exist; for the Submit also a list that cannot be read, an id given twice, or (since step 47) an attribute other than id such as the c of step 46; for spr_ReopenFollowup also a NULL or blank reason; for spr_GetFollowupList every role except Controller and Executive. A refused call writes nothing (the Submit: no row at all; the list: no rows) | 46, 47 | Followup, one text for every role: "You cannot change the followups: your role can only read them, or an item on the list no longer exists. Nothing was saved. Click View to read the list again."; the list: "You cannot read the followups: your role has no access to them."; a blank reason is stopped by the page first: "Enter the reason for reopening." (BMMS/Master/Followup.aspx.cs) |
| 5 | Agenda lock; spr_UpdateAgendaByAgendaId | The agenda is finalized (ReasonDetail Finalized; BypassOff for a Controller when the option AgendaControllerBypass is off) | 16 | "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted." With BypassOff, the same text followed by " Controller changes after finalization are switched off in System Settings." |
| 5 | spr_DeleteUserByUserId | Other users have this user as manager, creator or last updater (ReasonDetail the names) | 13 | "This user cannot be deleted: these users have them as reporting person, or were created or last updated by them: [names]." |
| 5 | spr_AddEditMemberType; spr_DeleteMemberTypeByMemberTypeId | The type is in use (ReasonDetail "[n] committee, [m] meeting"); an edit that changes the scope, or a delete | 21 | Delete: "This member type is in use ([counts] member rows), so it cannot be deleted. You can make it inactive instead." Edit: "This member type is in use ([counts] member rows), so it cannot be moved to the other tagging page." |
| 5 | spr_DeleteDepartmentByDeptId | Agenda items or users still use the department | 39 (Reason column; the rule is from step 2) | "You cannot delete this record, because it has references." |
| 6 | spr_AddEditMeeting | Attendance is recorded and the date or committee changes (ReasonDetail MeetingDate, CommitteeId or MeetingDate,CommitteeId) | 16 | "Attendance is recorded for this meeting, so its date and committee cannot be changed. Venue, time and the other details can still be changed." |
| 6 | spr_DeleteUserByUserId | The user has history (ReasonDetail the groups, for example agendas/approvals, meetings, minutes, audit trail, user changes; since step 47 the group minutes also covers rows the user wrote in Action_Item_Status_History) | 13, 47 | "This user cannot be deleted because they have history: [groups]." |
| 7 | spr_UpdateMinutes; spr_UpdateAgendaShortText | The minutes are confirmed (MinutesStatus C) | 16 | "The minutes of this meeting are confirmed and can no longer be changed." |
| 7 | User rules | The protected system account (Users.IsSystem = 1) | 18 | "This is the protected system account. It cannot be edited, deactivated, deleted, or have its role or Login ID changed, and only the account itself can change its password (Change Password)." |
| 7 | spr_AddEditMemberType; spr_DeleteMemberTypeByMemberTypeId | The type is reserved | 21 | "This member type is reserved: the application uses it for the minutes, the notices and their signer, so it cannot be changed or deleted." |
| 8 | Agenda lock; spr_UpdateAgendaByAgendaId; User rules (also a NULL or 0 acting user in spr_AddEditUser, spr_DeleteUserByUserId, spr_SetUserStatusByUserId); Admin-only setting; spr_AddEditMemberType; spr_DeleteMemberTypeByMemberTypeId; spr_sys_ResetDatabase | The acting user is missing or inactive (same meaning in every family) | 13 (missing), 14 (inactive) for users; 16 agenda lock and settings; 19 organisation settings and logo; 20 approval; 21 member type; 29 reset; 39 department rule | "Your session is no longer valid. Please log in again." |
| 8 | spr_GetDashboardMeetings; spr_GetDashboardDepartments | The acting user is missing, 0 or inactive; no rows are returned | 42 | "The meeting list is not available: your account is not active. Sign in again." |
| 8 | spr_GetDashboardAlerts; spr_GetAlertCount; spr_RemoveAlertForUser (until step 69; since then see the row of fn_ActingUserRefusal); spr_GetDashboardActionItems; spr_OpenDashboardActionItem; spr_SaveDashboardActionText | The acting user is missing, 0 or inactive; no rows are returned and nothing changes | 43 | Alerts: "The alerts are not available: your account is not active. Sign in again."; Action Items list: "The action items are not available: your account is not active. Sign in again."; Submit (save): "Your account is not active. Nothing was saved. Sign in again."; the header count shows "Alerts" without a number (BMMS/DashBoard/DashBoard.aspx.cs, BMMS/MasterPage/Main.Master.cs) |
| 8 | spr_GetDashboardApprovals; spr_GetAgendaApprovalState | The acting user is missing, 0 or inactive; no rows are returned and all flags are 0 | 44 | My approvals: "The approvals are not available: your account is not active. Sign in again."; the item state: read as unreadable, see Reason 4 (BMMS/DashBoard/DashBoard.aspx.cs) |
| 8 | spr_GetDashboardSummary | The acting user is missing, 0 or inactive; both counts NULL | 45 | None of its own: the cards are hidden (the meeting list shows "The meeting list is not available: your account is not active. Sign in again.") |
| 8 | spr_SaveFollowupActionText; spr_SaveFollowupConfirmed; spr_ReopenFollowup; spr_GetFollowupList | The acting user is missing, 0, NULL or inactive; nothing is written (the list: no rows) | 46, 47 | Followup, saves: "Your account is not active. Nothing was saved. Sign in again."; the list: "Your account is not active. Sign in again." (BMMS/Master/Followup.aspx.cs) |
| 8 | spr_GetFollowupReport; spr_GetFollowupByDepartmentReport | The acting user is missing, 0, NULL, inactive or the protected system account; no rows | 49 | "Your session is no longer valid. Please log in again." (BMMSBAL/ReportsMgr.cs, ReportRefusedMessage) |
| 9 | spr_UpdateMeetingChairman | The new chairman is not on the committee on the meeting date (ReasonDetail the member name) | 16 | "[member name] is not a member of this committee on the meeting date." |
| 9 | spr_DeleteUserByUserId | A foreign key error (547) that the checks did not foresee; ReasonDetail the SQL Server message | 13 | "Nothing was deleted. Other data still refers to this user. Deactivate the user instead." (the detail is written to the error log and never shown) |
| 10 | spr_AddEditMeeting | Agenda items exist and the committee changes | 16 | "Agenda items are recorded for this meeting, so its committee cannot be changed." |
| 11 | spr_AddEditAgenda | The creator's manager is inactive (ReasonDetail the manager's name) | 17 | "Your manager ([manager name]) is inactive, so this agenda item cannot be sent for approval. Ask your Admin to assign you an active manager." (without a name: "Your manager is inactive, so ...") |
| 12 | spr_GetDashboardApprovals; spr_GetAgendaApprovalState | The acting user is the protected system account (checked as a system account, before the role); no rows, all flags 0 | 44 | My approvals: the page hides the panel; the item state: read as unreadable (the system account is shown no message), see Reason 4 |
| 12 | spr_GetDashboardSummary | The protected system account (checked before the role); both counts NULL | 45 | The cards are hidden |
| 12 | spr_SaveFollowupActionText; spr_SaveFollowupConfirmed; spr_ReopenFollowup; spr_GetFollowupList | The protected system account (checked before the role); nothing is written (the list: no rows) | 46, 47 | Followup: the same text as Reason 4 (BMMS/Master/Followup.aspx.cs) |
| 12 | spr_UpdateAgendaByAgendaId | The protected system account cannot approve or reject | 18 | "The system account takes no part in the agenda workflow and cannot approve or reject agenda items." |
| 13 | spr_AddEditCommitteeMember; spr_AddEditMeetingMember | The member type is inactive, missing or of the other scope (ReasonDetail the type name) | 21 | "The member type [type name] cannot be used here: it is inactive or belongs to the other tagging page. Reload the page and choose another type." |
| 14 | spr_UpdateAgendaByAgendaId | The acting user may not approve or reject the item at its stage (ReasonDetail the status name); since step 44 the test reads fn_AgendaWaitingFor, so a Manager to whom the item is not routed is refused here, and the page no longer shows him the buttons | 20 (rule from 44) | "You cannot approve or reject this agenda item at its current stage ([status name]). Reload the Dashboard to see its current state." |
| 15 | spr_AddEditAgenda | The item would go to the Controllers and no Controller is active | 20 | "Nothing was saved. No Controller is active, so this agenda item cannot be sent for approval. Ask your Admin to activate a Controller." |
| 16 | spr_AddEditMeeting | A meeting date or agenda submission date the rules refuse; ReasonDetail Missing, MeetingBeforeToday, SubmissionBeforeToday or SubmissionAfterMeeting | 24 | By ReasonDetail: "Meeting Date and Agenda Submission Date are required."; "The Meeting Date cannot be before today."; "The Agenda Submission Date cannot be before today."; "The Agenda Submission Date must be on or before the Meeting Date." |
| 17 | spr_UpdateMeetingChairman; spr_UpdateAgendaShortText; spr_UpdateMinutes; spr_MinutesFinalizeByMeetingId | The agenda is not finalized (only for a meeting created after step 23 was installed) | 23 | "The agenda of this meeting is not finalized yet. Finalize the agenda (Agenda, Agenda Finalize) first." |
| 18 | spr_UpdateAgendaShortText; spr_UpdateMinutes; spr_MinutesFinalizeByMeetingId; since step 71 spr_MinutesConfirmByMeetingId | Attendance, with the chairman and one member present, has not been entered (a meeting created after step 23) | 23; 71 (Minutes Confirmation) | "Attendance has not been entered for this meeting. Enter the attendance (at least one member present) and the chairman (Master, Attendance) first." (the words in brackets since SX7); Minutes Confirmation puts "Nothing was confirmed. " in front |
| 19 | spr_MinutesFinalizeByMeetingId | A minute was never updated (ReasonDetail "not updated/total") | 23 | "[n] of the [m] minutes have not been updated yet. Update every item (Minutes, Update Minutes) before finalizing the minutes." With a total of 0: "This meeting has no minutes to finalize (no agenda item was approved)." |
| 20 | spr_DeleteMeetingByMeetingId | The meeting date has passed (by the database server date) | D1 | "The meeting date has passed, so this meeting can no longer be edited or deleted." |
| 21 | spr_DeleteMeetingByMeetingId | The meeting has members, agenda items or attendance (ReasonDetail names them) | D1 | "You cannot delete this record, because it has references." |
| 21 | spr_DeleteMemberByMemberId, spr_DeleteCommitteeByCommitteeId, spr_DeleteCommitteeMemberByCommitteeMemberId, spr_DeleteDesignationByDesignationId, spr_DeleteSubjectTypeBySubjectTypeId, spr_DeleteDecisionTypeByDecisionTypeId | The row is in use (the same counts as before step 66, which returned Result 0 without a Reason) | 66 | "You cannot delete this record, because it has references." (App_Setting delete_reference) |
| 22 | spr_UpdateMinutes | A Followup due date before the meeting date (ReasonDetail the meeting date) | 38 | "The due date cannot be before the meeting date ([date])." (without a date: "The due date cannot be before the meeting date.") Update Minutes adds " Nothing was saved." (since step 58 a refused Submit saves no row; before: which rows were saved) |
| 23 | spr_AddEditUser; spr_SetUserStatusByUserId | The departments are not valid; ReasonDetail ListNotValid, DepartmentNotFound, DepartmentInactive, OneDepartmentOnly, HomeNotTicked, or HomeDepartmentInactive: followed by the department name (Activate) | 39 | HomeDepartmentInactive: "Not activated: [department] is inactive. Reactivate it or change the user's department first."; HomeNotTicked: "Not saved: the home department must be one of the departments managed. Nothing was changed."; OneDepartmentOnly: "Not saved: only a Manager can have more than one department. Nothing was changed."; DepartmentInactive: "Not saved: a department you ticked is no longer active. Reload the page and try again. Nothing was changed."; DepartmentNotFound: "Not saved: a department you ticked no longer exists. Reload the page and try again. Nothing was changed."; any other: "Not saved: the departments sent were not valid. Reload the page and try again. Nothing was changed." |
| 24 | spr_AddEditUser; since step 52 also spr_SetUserStatusByUserId | A role change away from Manager, a department removed, and since step 52 a Deactivate of an active Manager, while items routed to him wait (open or past) or he is the last active Manager of a department with items waiting at AC; ReasonDetail since step 52 `open:<n>\|past:<n>\|<department part>` (in step 39 the text) | 39, 52 | One line per part, built in BMMSBAL/UserMgr.cs: "Not saved: this Manager is still needed."; "[n] item(s) routed to them is/are still open for approval: approve or reject it/them first."; "[n] item(s) routed to them belongs/belong to meetings whose date has passed and whose agenda was never finalized: the Controller should finalize the agenda of those meetings first (finalizing rejects the items not yet approved)."; "Last active Manager of [department] ([n] item(s) of the department waiting): give the department another active Manager first."; "Nothing was changed." A ReasonDetail in the step 39 form gets the step 39 message |
| 25 | spr_DeleteDepartmentByDeptId | The department is mapped to users (ReasonDetail Mapped: and the user names) or is used in the department history (ReasonDetail History) | 39 | Mapped: "This department cannot be deleted: it is mapped to [names]. Remove it from them in User Master first, or make it inactive."; History: "This department cannot be deleted: it is used in the department history of users. Make it inactive instead." |
| 26 | spr_SaveFollowupActionText; since step 48 also spr_SaveDashboardActionText | The item is confirmed; the Action Text is not saved | 47, 48 | Followup: "This followup is confirmed and can no longer be changed. Nothing was saved. Click View to read the list again." (BMMS/Master/Followup.aspx.cs). Dashboard (every role that may save; step 48): "This followup is confirmed and can no longer be changed. Nothing was saved." in the open, read-only panel (BMMS/DashBoard/DashBoard.aspx.cs) |
| 27 | spr_ReopenFollowup | The item is not confirmed (it was reopened in between); nothing is written | 47 | Followup: "This followup is no longer confirmed. Nothing was saved. Click View to read the list again." (BMMS/Master/Followup.aspx.cs) |
| 28 | spr_UpdateAgendaByAgendaId | A Manager's approve or reject after the meeting date (fn_AgendaWaitingFor DateOpen 0); nothing saved, no alert row, no mail. The Controller is not refused | 52 | "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." (BMMSBAL/MeetingMgr.cs; the Dashboard's step M6a check normally stops the request first) |
| 29 | spr_AddEditAgenda | A new item of a User whose department has no active Manager, while the setting DeptNoManagerAction is refuse (route R); ReasonDetail the department name; nothing saved, no mail | 53 | "Not saved: the department [department name] has no active Manager. Ask the Admin to nominate a Manager for the department." (BMMSBAL/MeetingMgr.cs; the page's own route check normally stops the request first) |
| 30 | spr_AddEditAgendaByManager | A Manager's new item in a department of which he is not an active Manager (or that is inactive), or an Update of an item of a department that is not his which he did not enter; nothing saved | 54 | "Not saved: you are not a Manager of that department." (MeetingChangeReason.NotManagerOfDepartmentMessage in BMMSBAL/MeetingMgr.cs; the page's own check stops the request first). Since step SX10 the page reads the Manager's departments again (active or not): for one of his that is inactive it shows "Nothing was saved. The department [name] is inactive, so no new agenda item can be entered for it. Ask your Admin to activate it." |
| 31 | spr_AddEditUser | The Reporting Person is not an active Controller or an active Manager of the user's department, or is the user himself; on Create and on every Update; nothing saved | 54 | "Not saved: the Reporting Person must be a Manager of the user's department or a Controller. Choose another, or - Select -." (UserChangeReason.ReportingPersonNotAllowedMessage in BMMSBAL/UserMgr.cs; the page's own check stops the request first) |
| 4, 8 | spr_GetManagerItemCreationMailId (step 59) | 8: the acting user is missing or inactive; 4: a role other than Manager, or the system account; OUTPUT @Result 0 and @Reason; no rows | 59 | Agenda Entry (Agenda.aspx.cs GenerateMail, BMMSBAL/AgendaMgr.cs): the item is already saved; the error is logged ("spr_GetManagerItemCreationMailId refused, Reason [n]") and the page shows "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin." |
| 4, 8 | spr_GetConfirmedFollowupMinutes (step 58) | 8: the acting user is missing, inactive or the system account; 4: a role other than Controller; OUTPUT @Result 0 and @Reason; no rows | 58 | Update Minutes (BMMSBAL/MinutesMgr.cs, ConfirmedFollowupRefusedMessage): 8 "Your session is no longer valid. Please log in again."; 4 "You are not allowed to update the minutes."; the minutes list is not shown |
| 4, 8 | spr_AddEditDepartment (since step 56); spr_GetGovernanceMatrix; spr_GetGovernanceSettings; spr_GetGovernanceDepartments; spr_GetGovernanceChangeLog; spr_GetGovernanceLogUsers | 8: the acting user is missing, 0, NULL or inactive; 4: a role other than Admin (the department save) or other than Admin and Controller (the reads); nothing is changed, no rows | 56 | Department Master: 8 "Not saved: your account is not active. Sign in again. Nothing was changed."; 4 "Not saved: only an Admin can change departments. Nothing was changed." (BMMSBAL/DepartmentMgr.cs). Governance Matrix: 8 "Your account is not active. Sign in again."; 4 "You are not allowed to see this page." (BMMSBAL/GovernanceMgr.cs, RefusalMessage) |
| 32 | spr_GetGovernanceMatrix; spr_GetGovernanceSettings; spr_GetGovernanceDepartments | The As-on date is before the history start (or no start is known); ReasonDetail the history start as yyyy-mm-dd; no rows | 56 | "History starts on [date]. Choose that date or a later one." (the date as dd-MMM-yyyy; GovernanceMgr.RefusalMessage) |
| 33 | spr_GetGovernanceMatrix; spr_GetGovernanceSettings; spr_GetGovernanceDepartments | The As-on date is missing or after today | 56 | "The As-on date cannot be after today. Choose today or an earlier date." |
| 34 | spr_GetGovernanceChangeLog | From or To is missing, From is after To, or To is after today | 56 | "Choose a From date that is not after the To date, and a To date that is not after today." |
| 35 | spr_UpdateMinutes (Code 'All') | The decision is other than Followup (DecisionTypeId other than 1, also NULL) and the minute's action item is confirmed; ReasonDetail the agenda number (AgendaNo); nothing is written, no error-log line. Checked after Reasons 4, 7, 17 and 18 and before 22 | 58 | One agenda: "Nothing was saved: the followup of agenda [no] is confirmed. Reopen it on the Followup page first, then change the decision."; several in one Submit: "Nothing was saved: the followups of agenda [no], [no] are confirmed. Reopen them on the Followup page first, then change the decision." (BMMSBAL/MeetingMgr.cs, ConfirmedFollowupDecisionMessage; agenda numbers HTML-encoded) |
| 36 | spr_AddEditUser (Save) | The User ID is empty, longer than 12 characters, or holds a space (also at either end), a full stop, a semicolon or a control character; nothing saved | 63 | "Not saved: the User ID must have 1 to 12 characters, with no spaces, full stops or semicolons. Nothing was changed." |
| 37 | spr_AddEditUser (Save) | Another user has the User ID, whatever the capitals or the status (also when the unique index UX_Users_LoginName refuses the insert); nothing saved | 63 | "Not saved: another user already has this User ID. Choose another one. Nothing was changed." |
| 38 | The 16 procedures of step 65, the 14 of step 66 and the 9 of step 69 (fn_ActingUserRefusal); since step 71 also spr_OpenDashboardActionItem and spr_SaveDashboardActionText (their own role check; Dashboard texts "Your role has no action items." on opening and "You can read this action item. Your role cannot change it. Nothing was saved." on Submit) | The acting user's role is not one the page allows (see "Step 65 (SP3b2)", "Step 66 (SP3b3)" and "Step 69 (PS1)" for the role of each procedure; after a saved Update Minutes or a written backup file, the page shows its own text for Reasons 8 and 38 (Database/README.md, section Step PS1); since step 67 the twelve save and delete procedures of the six functional masters allow the Controller only, see "Step 67 (RA2)"); nothing is written | 65, 66, 67, 69 | "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." On a delete: "Nothing was deleted: your role does not allow this change. ..." (MeetingChangeReason.RoleNotAllowedMessage and RoleNotAllowedDeleteMessage, MeetingChangeResult.RefusalMessage(true), BMMSBAL/MeetingMgr.cs) |
| 39 | spr_AddEditAgenda, spr_AddEditAgendaByManager (Update; fn_AgendaItemRefusal) | The item was approved or rejected (the User: by the Manager or the Controller; the Manager: by the Controller); ReasonDetail Manager:Approved, Manager:Rejected, Controller:Approved or Controller:Rejected; nothing saved | 65 | "This Agenda was [Approved or Rejected] by [Manager or Controller]", the text of Agenda Entry's own Edit check (MeetingChangeReason.AgendaDecidedMessage) |
| 40 | spr_AddEditAgenda (Update; fn_AgendaItemRefusal) | A User's Update of an item another user entered; nothing saved | 65 | "You can open only the agenda items you entered." (MeetingChangeReason.NotOwnItemMessage) |
| 41 | spr_AgendaFinalizeByMeetingId | The items of the meeting differ from the lists the page showed (ReasonDetail Pending or Approved), a list passed is not valid (List), or no pending list was passed while items are pending (NoList); nothing is rejected and the agenda is not finalized | 71 | "The items waiting for a decision changed since you chose the meeting. Nothing was rejected and the agenda was not finalized. Check the list, then press Finalize again." (MeetingChangeReason.AgendaItemsChangedMessage) |
| 42 | spr_OpenDashboardActionItem; spr_SaveDashboardActionText (OUTPUT @Reason) | The action item exists but is outside the acting user's scope (fn_DashboardActionItemScope); no row is returned and nothing is written | 71 | Opening: "This action item is not in your list: it is not an item of your departments, or its minutes are not finalized. Nothing was changed."; Submit: "You cannot change this action item: it is not an item of your departments, or its minutes are not finalized. Nothing was saved." (BMMS/DashBoard/DashBoard.aspx.cs) |
| 43 | spr_UpdateAttendance; spr_UpdateMeetingChairman | The minutes are confirmed (Meeting.MinutesStatus C); nothing is written. Until step 71 the chairman save returned Reason 1 from finalized minutes on, and the attendance save Result 0 with no Reason | 71 | "The minutes of this meeting are confirmed. Attendance and chairman can no longer be changed." on opening the meeting on Attendance (read-only); with " Nothing was saved." on Update (MeetingChangeReason.AttendanceAfterConfirmationMessage and AttendanceAfterConfirmationSaveMessage) |
| 44 | spr_MoveDepartment; spr_MoveSubjectType; spr_MoveMemberType | The row is already the first (Up) or the last (Down); nothing is written | 72 | "Nothing was moved: this [department / subject type / member type] is already the first in the list." or "... the last in the list." (GridMove.RefusalMessage, chosen by the number) |
| 45 | spr_MoveDepartment; spr_MoveSubjectType; spr_MoveMemberType | The neighbour in the table is not the row the page showed (another Admin changed the order); nothing is written | 72 | "Nothing was moved: the list was changed by someone else in the meantime. The list was reloaded; check the order and press Up or Down again." |
| 46 | spr_MoveDepartment; spr_MoveSubjectType; spr_MoveMemberType | The row no longer exists; nothing is written | 72 | "Nothing was moved: this [department / subject type / member type] no longer exists. The list was reloaded." |
| 47 | spr_GetAgendaReport | @SortBy is not 1, 2, 3 or 4, or is NULL; no rows. Checked after Reason 8 and Reason 4. The page refuses a value outside its list itself, with the same Reason and no call | 73 | "This sort order is not available. Choose one from the Sort by list and try again." (BMMSBAL/ReportsMgr.cs, ReportRefusedMessage) |
| 48 | spr_AddEditDepartment (Update) | The Update makes an active department inactive while users, active or inactive, have it as home department or have an open Departments managed row for it; ReasonDetail "[n]\|[the first five names]"; nothing saved, no governance row | 74 | "Nothing was saved. Department [name] cannot be made inactive: [n] users have it as their department or manage it: [names]. In User Master, move them to another department, or take it off their departments managed, first." (BMMSBAL/MeetingMgr.cs, MeetingChangeReason.InUseMessage; more than five add "and [n] more") |
| 49 | spr_AddEditDesignation (Update) | The same for a designation users have (Users.DesignationId) | 74 | "Nothing was saved. Designation [name] cannot be made inactive: [n] users have it: [names]. Give them another designation in User Master first." (the same method) |
| 50 | spr_AddEditUser (Save; Update when the designation changes) | The designation is inactive; nothing saved | 74 | "Nothing was saved. The designation chosen is inactive. Choose an active designation." (BMMSBAL/UserMgr.cs) |
| 8 | spr_GetAgendaReport; spr_GetMinutesReportByUser; spr_GetMinutesReportAllStatus | The acting user is missing, 0, NULL, inactive or the protected system account (spr_GetMinutesReportAllStatus: the system account since step 73); no rows | 54, 41, 73 | "Your session is no longer valid. Please log in again." (BMMSBAL/ReportsMgr.cs, ReportRefusedMessage) |
| 8 | The 16 procedures of step 65, the 14 of step 66 and the 9 of step 69 (fn_ActingUserRefusal) | The acting user is missing, 0, NULL or inactive; nothing is written (unchanged by step 67); a read of step 69 gives no rows | 65, 66, 67, 69 | "Your session is no longer valid. Please log in again." |
| 20 | The four agenda procedures of step 65 (fn_AgendaItemRefusal); spr_AddEditMeeting (Update, step 65) | The saved meeting date is before the business date (a meeting with no date is open); nothing saved | 65 | Agenda Entry: the page's existing texts for a new item and for Edit and Delete; Meeting Master: "The meeting date has passed, so this meeting can no longer be edited or deleted." |
| 6 | spr_DeleteUserByUserId (since step 56) | The user is ChangedBy of a Governance_Change_Log row (group "user changes") | 56 | The text of Reason 6 of the user delete (see the earlier rows) |

Notes on the table:

- The agenda-lock function also returns Reason 0 (allowed) for a Controller when the option
  AgendaControllerBypass is '1' (the default when the row is missing), for the Controller procedure and the
  delete and subject-number procedures only (fn_AgendaChangeRefusal, catalog lines 173 to 209).
- fn_UserChangeRefusal returns its own codes 1, 2, 3, 4, 7 and 8 (catalog lines 94 to 170); the Reason
  returned by a procedure is that code for the action it asks about (Create, Edit, RoleChange, Delete,
  Deactivate, Activate, ResetPassword).
- spr_GetAgendaLockByMeetingId and spr_CheckUserChange expose the codes without changing data, so a page
  can ask first and refuse before the user has typed anything.
- The pages that show a message for one Reason by name rather than through `RefusalMessage()` are listed
  under "How the data layer and the pages read the row".
- A Reason that the page does not know gets the fallback of its class (see the previous section). In the
  Grep of BMMS/**/*.cs the pages that test a Reason themselves name Reason 4 and 8 (Dashboard, System
  Settings, Reset Database) and 3 and 5 (Member Type); Reason 25 is read in BMMSBAL/DepartmentMgr.cs. The
  other codes reach the user through `RefusalMessage()` of the BAL class.

## History tables

### User_Role and User_Department (step 39, UD1a)

The columns, keys, checks and indexes are in "Users, roles and history" under "Tables and keys" and are not
repeated here. This section says how the rows are written.

| | User_Role | User_Department |
|---|---|---|
| One row means | One role of a user for a period | One department of a user for a period; IsHome 1 marks the home department |
| Period | EffectiveFrom (date, required) up to, not including, EffectiveTo (date; NULL means the row is open and current) | The same |
| Created | CreatedOn (default the server time) and CreatedBy (the acting user) | The same |
| Closed | ClosedOn, ClosedBy, CloseReason (C, D or R); all four close columns empty on an open row, all set on a closed row (CK_User_Role_Closed) | The same (CK_User_Department_Closed) |
| Open-row rule | At most one open row per user (UX_User_Role_Open, filtered on EffectiveTo IS NULL) | At most one open row per user and department (UX_User_Department_Open) and at most one open home row per user (UX_User_Department_OpenHome, filtered on EffectiveTo IS NULL and IsHome = 1) |

Open-row rule, as the procedures keep it:

- An open row is the current state. Users keeps the current RoleId and DepartmentId and the history tables
  hold the periods (Fix script header: "Users keeps the current RoleId and DepartmentId, so nothing that reads
  Users changes").
- A row is never changed except to close it, and a closed row is never reopened: a change closes the
  old row (EffectiveTo = today) and inserts a new row (EffectiveFrom = today), so the two rows do not overlap
  (the header: a row covers EffectiveFrom up to, not including, EffectiveTo). CK_..._Dates allows
  EffectiveTo equal to EffectiveFrom, which is the shape of a row opened and closed on the same day, and of
  the one closed row of an inactive user written by the migration.
- The checks and the filtered indexes need QUOTED_IDENTIFIER and ANSI_NULLS ON in every session that writes
  the tables; the Fix script sets them and the header tells command-line users to use `sqlcmd -I`.

Close reasons (the values the check allows; the procedures that write them):

| CloseReason | Meaning | Written by |
|---|---|---|
| C | Changed: the role changed (User_Role), a department row went away or its home flag changed (User_Department); also the migration closing an open row that no longer agrees with Users | spr_AddEditUser (User_Role: line 3265 of the export; User_Department: line 3282, when the role did not change away from Manager); the Fix script of step 39 (re-sync) |
| D | Deactivated: every open row is closed when the account is deactivated | spr_SetUserStatusByUserId (lines 8340 and 8343 of the export); the Fix script (an inactive user's open rows, and the one closed row it writes for an inactive user without rows) |
| R | Role changed away from Manager: the Manager's other departments are closed; the home department stays | spr_AddEditUser, User_Department only (line 3282: R when he was a Manager, is not one now, and the department is not in the new list) |

Who writes the tables (INSERT, UPDATE or DELETE in the procedure texts; no other procedure of the catalog
writes them):

| Procedure | What it does to the history |
|---|---|
| spr_AddEditUser, Save | Opens one User_Role row and one User_Department row for the home department (IsHome 1), plus one row per other department in `@DepartmentIds` (a Manager only). Dated today, CreatedBy the acting user |
| spr_AddEditUser, Update | Only for an active user: when the role changes, closes the open role row (C) and opens a new one; closes the department rows that go away or whose home flag changes and opens the wanted rows that are not open. An inactive user's rows are left closed: only Users changes. A user with no open department row (inserted directly, as older test scripts do) counts as mapped to the department in Users and a row is written only when it changes |
| spr_SetUserStatusByUserId | Deactivate closes every open role and department row (D). Activate opens a role row and the home department row when the user has history and no open row, and for a Manager the departments closed by the last deactivation (those with CloseReason D and the latest ClosedOn); a department that is inactive now is skipped and named in ReasonDetail (`NotRestored:`); an inactive home department refuses the activation (Reason 23) |
| spr_DeleteUserByUserId | Deletes the user's own rows in both tables with the user. Rows the user wrote for other users (CreatedBy or ClosedBy) refuse the delete: Reason 6, group "user changes" |
| spr_sys_ResetDatabase | Deletes all rows of both tables before Users, restarts their counters at the seed, and seeds one open row in each for every seed user (home department IsHome 1), created by user 1, the system account |
| BMMS-Fix-UserHistory-Step39.sql (data, not a procedure) | On every run: an active user without rows gets one open role row and one open home row dated the install date, written by the system account; an inactive user without rows gets one closed row in each table (From = To = the install date, D); an open row that no longer agrees with Users is closed (C); an inactive user's open rows are closed (D). Safe to re-run |

Readers: spr_GetUserDepartmentMap (the open departments, home first), fn_ManagerReleaseRefusal (open
rows of Managers) and spr_DeleteDepartmentByDeptId (a department with an open mapping is refused with
Reason 25 `Mapped:` and the user names; a department with only closed mappings, Reason 25 `History`).

Consistency with Documents/Data-Flow/00-Notation.md: that file says spr_AddEditUser writes Users, User_Role and
User_Department, closes the old role row and opens the new one on a role change, and writes the home
department plus the extra departments of a Manager; this section agrees. It does not mention
spr_SetUserStatusByUserId, spr_DeleteUserByUserId or the Reset Database seed, which write the same tables;
the file is an example of the notation and does not claim to be complete.

Behaviour that Database/README.md records for step 39: after BMMS-Rollback-UserHistory-Step39.sql the two
tables, their rows and the setting row stay; while rows exist, a user with rows cannot be deleted and Reset
Database fails because of the keys of the two tables, so step 39 is installed again first (Known items for
later steps).

### The audit tables

None of the four audit tables has a purge procedure: the only DELETE on them in the catalog is the one in
spr_sys_ResetDatabase, which clears all four (lines 8500 to 8503). Rows are kept until a Reset Database.
The audit tables hold no foreign key to each other (see "Audit" under "Tables and keys").

| Table | Written by | What a row records | Read by | Kept |
|---|---|---|---|---|
| Audit_Trail_Master | The agenda save procedures (spr_AddEditAgenda, spr_AddEditAgendaByManager, spr_AddEditAgendaByController: Audit_Type IN for a new item, one row per field on a new item, UP for each changed field), spr_UpdateAgendaByAgendaId, spr_UpdateAgendaShortText, spr_UpdateMinutes (a due date change), spr_RerouteWaitingAgendas, spr_SetAppSetting, spr_SetDepartmentManagerRule, spr_SetOrganisationSettings, spr_RecordOrganisationLogo, spr_sys_ResetDatabase (Audit_Table 'Database', Field_Name 'Reset', "Reset by" and the login name, Update_By 1) | One field change: Audit_Type, Audit_Table, Key_Field and Key_Value (for example AgendaNo, or SettingCode), Field_Name, Old_Value, New_Value, Update_By, Update_On. Old_Value and New_Value became NVARCHAR(MAX) in step 31 | spr_GetAuditTrailMasterByUserId (by user, or all users when the id is 0, in a date range; BMMS/Report/AuditTrail.aspx.cs line 74), spr_GetAppSetting and spr_GetOrganisationSettings (the last change of a setting), spr_DeleteUserByUserId (an Update_By of the user blocks the delete) | Until a Reset Database, which keeps one new row of its own. Nothing else deletes. The Agenda comment fields are not audited on Agenda Entry (Database/README.md, Known items) |
| Audit_Trail_SendMail | spr_SaveSendMail, called from BMMSBAL/Common.cs (SaveSendMail) after a mail is sent | To, subject, body, attachment path, time, sender (Mail_Send_By) | No procedure in the catalog reads it for display; spr_DeleteUserByUserId looks for rows by the user dated on or after the user's creation | Until a Reset Database (cleared since step 29) |
| Audit_Trail_SqlBackup | spr_AddEditAuditTrailSqlBackup (INSERT: file name, user, time from the server, IP address, server URL) | One database backup | spr_GetAuditTrailSqlBackup (BMMS/Master/BackupDatabase.aspx.cs line 56) and spr_DeleteUserByUserId | Until a Reset Database |
| Audit_Trial_Login | spr_RecordLoginByUserId (a successful login: every earlier row of the user is set to status C, then one row is inserted with status O, the login time, IP address, server URL and, from step 34, the login name read from Users); spr_AddEditAuditTrialLogin (sets Logout_DateTime and status C on the user's rows that are open, for every window of the user) | One login; Login_Name is NULL on rows written before step 34 | No procedure in the catalog reads it for display; spr_DeleteUserByUserId looks for rows of the user dated on or after the user's creation | Until a Reset Database |

Facts from the texts that matter for the audit tables:

- A wrong password or an unknown login writes nothing to Audit_Trial_Login: the procedure is called after the
  application has verified the password (part 1, "Login and session"). Since step 63 each failed try is one row of
  Sign_In_Failure (spr_RecordSignInFailure). Rows older than LogRetentionDays are deleted each time spr_RecordSignInFailure writes a row,
  and Reset Database clears the table.
- Since step SP1 the IP address of Audit_Trial_Login and Audit_Trail_SqlBackup is the client's address as the web server saw
  it (it was the server's own address before).
- spr_RecordLoginByUserId sets every earlier row to C without a logout time, so a second login of the
  same user closes the first row without a Logout_DateTime (Database/README.md, Known items for later steps).
- Audit_Trial_Login.User_Id and Audit_Trail_SendMail.Mail_Send_By have no foreign key (see "Tables without a
  primary key, and columns without a foreign key"); spr_DeleteUserByUserId comments "Rows older than the user
  belong to an earlier user with the same id" and ignores rows dated before the user's CreatedOn.
- Audit_Trail_Master.Update_By and Audit_Trail_SqlBackup.User_Id have a foreign key to Users.UserId, so
  a user with such a row cannot be deleted (Reason 6, groups "audit trail" and "backups").

## Settings rows

The App_Setting table (SettingCode, SettingValue, Description) is described in "Settings and mail" under
"Tables and keys". The catalog export has no row contents, so a key is listed here because a Fix script or
a procedure text names it, not because a row was seen. What each setting means for the user, and the System
Settings page, are in chapter 06, "Database settings rows" and "System Settings page".

Keys named by the scripts and procedures (searched for SettingCode and App_Setting in 01-modules.sql.txt, in
Database/BMMS-Fix-*.sql, and for the key names in the .cs files):

| Key | Value | What reads it | What writes it | Step |
|---|---|---|---|---|
| AgendaControllerBypass | '1' or '0' (spr_SetAppSetting accepts only these; when the row is missing the functions read '1') | fn_AgendaChangeRefusal (catalog line 208); spr_GetAppSetting through UtilitiesDB.GetAppSetting for BMMS/Master/SystemSettings.aspx.cs (lines 43 to 46) | BMMS-Fix-MeetingLocks-Step16.sql inserts '1' when missing; spr_SetAppSetting changes it (Admin only) | 16 |
| OrganisationName (150 characters), OrganisationShortName (100), OrganisationTerm (30, letters and spaces), CertificateSignOff (150), RegisteredOfficeLabel (60), RegisteredOfficeLine1 (100), RegisteredOfficeLine2 (100), RegisteredOfficeCity (60), RegisteredOfficePinCode (12, digits, hyphen, space), OrganisationPhone (60), OrganisationFax (60), OrganisationEmail (100) | Text; empty means not set. The lengths and the character rules are those of spr_SetOrganisationSettings | spr_GetOrganisationSettings (fixed order, with the last change from Audit_Trail_Master), read by BMMSBAL/OrganisationDetails.cs (lines 63 and 73) | BMMS-Fix-OrganisationSettings-Step19.sql inserts the 12 rows with an empty value when missing (re-run keeps the values); spr_SetOrganisationSettings saves all 12 or none (Admin only) | 19 |
| WorkflowOrderFrom | A date and time as text (ISO 8601 style, `CONVERT(..., 126)`); the install time of step 23 | fn_WorkflowState (catalog line 321: a meeting created on or after it is "new") | BMMS-Fix-WorkflowOrder-Step23.sql inserts it once when missing; no procedure of the catalog and no page changes it | 23 |
| MailSenderUserId | A user id as text, or empty | No procedure of the catalog and no .cs file reads it; BMMS-Check-InstalledSteps.sql reads it to report whether it names an active Controller-role user (lines 373 and 459) | BMMS-Fix-UpdateMail-Step37.sql inserts it when missing, pre-set to the active Controller-role user with Login ID Controller, else empty; BMMS-Rollback-UpdateMail-Step37.sql deletes it | 37 |
| DeptNoManagerAction | 'refuse' (default) or 'controller' | BMMS/Master/SystemSettings.aspx.cs (lines 62 to 68) shows it; since step 53 fn_AgendaRoute reads it for a new item of a User whose department has no active Manager ('refuse': Reason 29; 'controller': sent to the Controller with Agenda.RouteNote 'N'); before step 53 nothing read it (the header of spr_SetDepartmentManagerRule still says "Stored only: nothing reads it until a later step") | BMMS-Fix-UserHistory-Step39.sql inserts 'refuse' when missing; spr_SetDepartmentManagerRule changes it (Admin only) | 39 |
| GovernanceLogFrom | A date and time as text (`CONVERT(..., 126)`); the install time of step 56 | fn_GovernanceHistoryStart (LogFrom: the later of this value and the last Reset Database) | BMMS-Fix-GovernanceLog-Step56.sql inserts it once when missing; no page changes it; Reset Database does not touch it | 56 |
| BackupFolder | A full folder path, at most 200 characters, or '' (not set); added as '' | BMMSBAL/Sql_Backup_Mgr.GetBackupFolder through spr_GetAppSetting on every backup and when Backup Database and System Settings open ('' or no row: the Web.config key BackupFolder, else SQL Server's default backup folder); BMMS-Check-InstalledSteps.sql checks the row | spr_SetBackupFolder only (the card "Backup folder" of System Settings and BMMS-Set-BackupFolder.sql); BMMS-Fix-MasterOrder-Step72.sql inserts it when missing; the Rollback of step 72 deletes it | 72 |
| LogRetentionDays | A whole number of days from 30 to 730 as text; '90' when added | No procedure or function; BMMSBAL/LogRetention.cs reads it through spr_GetAppSetting at the start of the site (a missing row or another value is read as 90); BMMS/Master/SystemSettings.aspx.cs shows it on the card "Log files"; BMMS-Check-InstalledSteps.sql checks it | BMMS-Fix-LogRetention-Step60.sql inserts '90' when missing; spr_SetLogRetentionDays changes it (Admin only) and adds it when missing; the Rollback of step 60 keeps it | 60 |
| BusinessUtcOffsetMinutes | A whole number of minutes from -840 to 840 as text; '330' (India time) when added; another value or no row is read as 330 | fn_BusinessToday (the business date of the step 65 procedures and, through spr_GetBusinessToday, of the pages) | BMMS-Fix-ActingUser-Step65.sql inserts it once when missing; no page or procedure changes it | 65 |

Rules the procedures share:

- Every change writes one Audit_Trail_Master row (Audit_Type UP, Audit_Table 'App_Setting', Key_Field
  'SettingCode', Key_Value the key, Field_Name 'SettingValue', old and new value) when the value changed;
  spr_SetOrganisationSettings writes one row per changed key.
- Only an active Admin may change a setting (Reason 8 for a missing or inactive user, Reason 4 when the user is
  not an Admin).
- spr_sys_ResetDatabase does not touch App_Setting: the keys survive a reset (part 1, "Reset Database and
  backup").
- OrganisationLogo is not a row of App_Setting. spr_RecordOrganisationLogo writes only an audit row with
  Audit_Table 'App_Setting', Key_Value 'OrganisationLogo' and Field_Name 'LogoFile'; the file is kept by
  the application, which writes or deletes it only after Result 1.
- `Common.GetAppSetting` (BMMSBAL/Common.cs, line 202) is another thing: it reads BMMS/XML/AppSettings.xml
  (keys such as `delete_reference`, `PageTitle`, `PasswordMaxLength`), not this table. Chapter 06,
  "Application settings (AppSettings.xml)", describes that file.

### Known database limitations

Sources: Documentation/Architecture/BMMS-Architecture.md section 9 and "Known items for later steps" in
Database/README.md, only the items that are about the database. The old notes are leads: each item below
is stated as the catalog export shows it. Items that "Tables and keys" or the procedure sections already
cover are referred to, not repeated.

| Limitation | What the catalog shows | Where it is covered |
|---|---|---|
| SMTP_Master has no primary key | 03-keys.txt has no key on it | "Tables without a primary key, and columns without a foreign key" |
| Minutes.CreatedBy and UpdatedBy have no key; two procedures write user id 1 | spr_AddEditAgendaByController (catalog line 1310) and spr_AgendaFinalizeByMeetingId (line 3387) insert Minutes rows with `1` for CreatedBy and UpdatedBy; no foreign key on the two columns | Same section; "Agenda finalisation" |
| Audit rows can show the wrong user | Audit_Trial_Login.User_Id and Audit_Trail_SendMail.Mail_Send_By have no foreign key; spr_DeleteUserByUserId compares the row date with the user's CreatedOn because "Rows older than the user belong to an earlier user with the same id". [[CONFIRM: how an id of a deleted user comes to be given to a new user; the old notes say ids are reused, the catalog shows only the identity counters that spr_sys_ResetDatabase restarts and the date comparison]] | "The audit tables" in this chapter |
| Comment changes on Agenda Entry are not audited | The three agenda save procedures write audit rows for SubjectTypeName, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution and FilePath; none writes MgrComments or ControllerComments (catalog lines 926 to 1029 for spr_AddEditAgenda); spr_UpdateAgendaByAgendaId audits the decision | "The audit tables" |
| The three agenda save procedures do not refuse a new item after the meeting date | No `MeetingDate` test between the headers of spr_AddEditAgenda and spr_AddEditMeeting (catalog lines 725 to 2307); only the page checks | Part 2, "Agenda entry and routing" (no mention of the date rule there) |
| Password values come back from read procedures | spr_GetMgrControllerByDeptId (line 6304) and spr_GetUserListForUserPage (line 7484) select `v.*` of View_Users, and View_Users includes the Password column; spr_GetSMTPMaster is `SELECT * FROM SMTP_Master` (line 7178), which includes the SMTP Password column | Part 1, "Views and functions of the areas in part 1"; the Security chapter |
| spr_UpdateSMTPMaster cuts addresses at 50 characters | 06-parameters.txt: @FromMailId and @Bcc are varchar(50) | Part 1, "SMTP" |
| A second login closes the first access-log row without a logout time | spr_RecordLoginByUserId sets Login_Status C without Logout_DateTime; spr_AddEditAuditTrialLogin closes by User_Id and status O, so a logout in one window closes the rows of every window | "The audit tables" |
| spr_DeleteDepartmentByDeptId had no acting-user check and no transaction (closed by step 66: @ActingUserId, Admin, one transaction; still no log row) | Its text has no `@ActingUserId`, no BEGIN TRANSACTION and no TRY (catalog lines 3856 to 3916); a mapping added at the same moment gives error 547 | Part 1, "Department" |
| The Department, Designation, Subject Type and Decision Type procedures took no acting user and checked no role (step 40 left them so; the Department save since step 56, the rest closed by step 66) | Only BMMS/XML/PageAccess.xml and the page check RequireRole keep the Controller out of their pages; Database/README.md, "Known items for later steps", says to add acting-user checks in a later step (Low) | 08-Security, "Page access" |
| The older Test scripts of steps 13, 14 and 21 expect the Controller rules of step 40 | On a database without step 40 those cases fail (BMMS-Test-UserProtection-Stage1.sql, BMMS-Test-UserStatus-Stage2a.sql, BMMS-Test-MemberTypes-Step21.sql) | 10-Testing-and-Release |
| After a rollback of step 40 the member type procedures have THROW again | BMMS-Rollback-RoleAccess-Step40.sql restores the step 21 texts exactly; part 1 of BMMS-Test-RoleAccess-Step40.sql ("No THROW left") would then fail | 03-Deployment-and-Installation, "Installing step 40 on a test database" |
| After a rollback of step 39 the history rows block user delete and Reset Database | The keys CreatedBy, ClosedBy and UserId of the two tables point to Users; the rollback script keeps the tables and rows | "History tables" in this chapter |
| Status columns without a code table or a check | Meeting.AgendaStatus, MinutesStatus and SubjectStatus and Attendance.MemberOf have no check constraint (constraints.txt of the export of 2026-11-29 holds 16 checks; the earlier export held 8, the ones listed in "Tables and keys") | "Meetings and attendance" |
| THROW in the procedure texts (open) | 24 THROW statements stand in 23 procedures on BMMS_Test (catalog export of 2026-11-28, step 57; spr_sys_ResetDatabase held two, replaced by RAISERROR in step 61, RD1) although the house rule for compatibility level 100 says no THROW; it runs because the server is SQL Server 17 (catalog.txt). Not fixed. Step 40 (RA1a) replaced THROW by RAISERROR in spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId (Fix script header and Database/README.md); both carry RAISERROR and no THROW in that export (the count of 24 in the earlier export of 2026-11-09 was before step 40). The step Fix scripts (Database/BMMS-Fix-*.sql) also use CREATE OR ALTER, which needs SQL Server 2016 SP1 or later, so the minimum-version decision covers both. [[CONFIRM: owner decision on the minimum SQL Server version; with a lower version these procedures and the Fix scripts would not run]] | "Result, Reason and ReasonDetail" |
| Seven procedures named by the data layer are missing from the catalog (closed in step SX5) | spr_GetAgenda, spr_GetNextCommitteeMemberCode, spr_GetNextMeetingMemberCode, spr_GetNextRoleCode, spr_GetRoleByRoleId, spr_AddEditRole and spr_DeleteRoleByRoleId have no header in the catalog; no page called the methods that named them. Closed in step SX5 (C4): the methods were removed | "Called by the code, not in the database" |
| Agenda had only its primary key, so the Dashboard counts scanned it (closed by step 50, UN6e) | Step 50 created IX_Agenda_MeetingId on Agenda (MeetingId) with DepartmentId and AgendaStatusCode included (indexes.txt of the export of 2026-11-28); see "Indexes added by step 50 (UN6e)" for the reads before and after. Before the index, spr_GetDashboardMeetings read Agenda through fn_AgendaStatusGroup once per listed meeting for the counts and once for the completed meetings of a Manager or a User (timing of 2026-11-12 on BMMS_Test, 17 meetings, 66 items: 373 to 613 logical reads) | Part 2, "Meeting" (spr_GetDashboardMeetings) |
| The status of step 39 after its rollback is stated two ways (open) | The Rollback script's header says the Check script then reads step 39 Missing; the Check script's header and Database/README.md say Partly, 3 of 11. Not settled; no run of the Check script after a rollback is recorded | 03-Deployment-and-Installation, "Installing step 39 on a test database" |

Not database items, so left to the chapters that cover them: mail without TLS, the mail Bcc rule, the DPAPI
protection of the SMTP password, upload and download of files, the editor and page-layout items, and the
item of the old Architecture notes about a user whose manager is a Controller (since step 20 such an item goes
straight to the Controllers, see "Agenda entry and routing").

## Change record (SX11)

- New section "Step 74 (SX11): a department or designation in use stays active".
- Part 2: the rows of spr_AddEditUser, spr_AddEditDepartment and spr_AddEditDesignation; "Which script added a key or
  table": the two indexes on Users.
- Reason codes: new 48, 49 and 50 (50 is the highest).

## Change record (SX9)

- New section "Step 73 (SX9): report order and Controller-approved items only".
- Step 54 table: the rows of spr_GetAgendaReport (@SortBy) and spr_GetMinutesReportByUser; part 2: the row of
  spr_GetMinutesReportAllStatus; the reports paragraph and "Report queries built in the code".
- Reason codes: new 47 (the highest); a Reason 8 row for the three report procedures.

## Change record (SX8)

- New section "Step 72 (SX8): the print order of three masters, the Member Type Code, the backup folder setting".
- Tables: the notes of Department, Subject_Type and Member_Type.
- Part 2: the rows of spr_AddEditDepartment, spr_DeleteDepartmentByDeptId, spr_GetMemberType, spr_GetNextMemberTypeCode,
  spr_AddEditSubjectType and spr_DeleteSubjectTypeBySubjectTypeId; new rows for the three move procedures.
- Reason codes: new 44, 45 and 46; 46 is the highest.
- Settings rows: the new key BackupFolder.

## Change record (SX7)

- New section "Step 71 (SX7): the procedure fixes held back from SX2 to SX6" (the 11 procedures, guards, order, re-run
  rule, Rollback).
- Part 2: the rows of spr_AgendaFinalizeByMeetingId, spr_UpdateAttendance, spr_GetTotAmtByMemberId,
  spr_UpdateMeetingChairman, spr_UpdateMinutes, spr_MinutesConfirmByMeetingId, spr_OpenDashboardActionItem and
  spr_SaveDashboardActionText.
- Reason codes: 1 (no longer the chairman; the new text), 4 (the Dashboard action item: only an item that does not exist),
  18 (also Minutes Confirmation; the new text), 38 (also the two Dashboard procedures), new 41, 42 and 43; 43 is the
  highest.

## Change record (AR1)

- New section "Step 70 (AR1): the application user reaches data only through procedures".
- The grants line of step 56: the rights before and since step 70.
- "Reset Database and backup": the first DBCC CHECKIDENT that fails as the application login since step 70.

## Change record (PS1)

- New section "Step 69 (PS1): the acting user and the role in the procedures the pages still called without them".
- Parts 1 and 2: the rows of the 10 procedures (spr_GenerateSubjectNoByMeetingId: covered by the approval, D7).
- The AMN note: spr_UpdateAlertByMeetingId is held by step 69.
- Reason codes: the Remove text in the step 43 row of Reason 4; spr_RemoveAlertForUser in the step 43 row of Reason 8;
  the 9 procedures of step 69 in the rows of fn_ActingUserRefusal (Reasons 8 and 38).

## Change record (MD1)

- New section "Step 68 (MD1): the in-use flag in the master lists".
- Part 2: the Step column of the 7 replaced list procedures; the rows of spr_GetCommitteeMemberForUnTag and
  spr_GetMeetingListForMaster.

## Change record (RA2)

- New section "Step 67 (RA2): the six functional masters Controller only".
- Part 1: the row of spr_GetMeetingCommitteeMailId (Controller only, Reason 4 for the Admin and the system account).
- Part 2: the Step column of the twelve save and delete procedures of Member, Committee, Committee Member, Meeting, Meeting
  Member, Attendance and the chairman.
- Reason codes: the step 67 rows of 8 and 38.

## Change record (SP3b3)

- New section "Step 66 (SP3b3): the acting user and the role in 14 master and SMTP procedures".
- Part 2 ("Masters", "SMTP"): the Returns and Step columns of the 14 replaced procedures; the lead of "Masters".
- Reason codes: the step 66 rows of 8, 21 and 38.
- Limitations: the two rows on the Department and type procedures closed (the Department delete still writes no log row).

## Change record (SP3b2)

- New section "Step 65 (SP3b2): the acting user and the role in 16 procedures; the business date".
- Part 2 ("Agenda entry and routing", "Agenda finalisation", "Meeting", "Meeting members", "Attendance", "Chairman", "Minutes"):
  the Step column of the 16 replaced procedures; the result row of spr_UpdateAttendance.
- Reason codes: 38, 39 and 40 (step 65), and the step 65 rows of 8 and 20; 40 is the highest.
- "Settings rows": BusinessUtcOffsetMinutes.

## Change record (SP2)

- New section "Step 64 (SP2): mail over a secure connection (STARTTLS)".
- "Tables and keys": SMTP_Master.EnableSsl. "SMTP": spr_UpdateSMTPMaster with @EnableSsl (steps 30 and 64).
- "Reset Database and backup": the backup statement, its folder and the engine edition read.

## Change record (SP1)

- New section "Step 63 (SP1): sign-in, passwords and session".
- "Users, roles and history": the four new Users columns and the unique index UX_Users_LoginName. "Audit": the table Sign_In_Failure.
- "Login and session" and "Users, roles and the user history": spr_GetUserByLoginName, spr_RecordLoginByUserId, spr_GetUserAccessState, spr_ResetPasswordByUserId and spr_AddEditUser replaced; spr_RecordSignInFailure and spr_SetMustChangePassword new. "What spr_sys_ResetDatabase does": Sign_In_Failure cleared, the seed users marked and given new stamps.
- Reason codes: 36 and 37 (spr_AddEditUser, step 63); 37 is the highest.
- "The audit tables": failed sign-ins in Sign_In_Failure; the client's address in the login and backup audit.

## Change record (RD1)

- New section "Step 61 (RD1): Reset Database for a first install".
- "Reset Database and backup": step 61 in the row of spr_sys_ResetDatabase; "What spr_sys_ResetDatabase does" names the step 61 text, the new seed (one department, six default users, one committee) and the RAISERROR of the error path; the first install runs the reset as dbo.
- "A refusal is not a database error" and the THROW remarks: the two THROW statements of spr_sys_ResetDatabase are gone since step 61.

## Change record (LR1)

- New section "Step 60 (LR1): the log retention setting"; new rows for spr_SetLogRetentionDays ("Settings") and LogRetentionDays ("Settings rows"); spr_SetLogRetentionDays added to the Admin-only setting group and to the Reason 3 row. The counts stay those of step 59 (the new section says what step 60 adds).

## Change record (WF2g)

- The paragraph on the AMN rows of step 59 said Agenda Finalisation removes them from the list; it does not (each pending item is rejected, ACR, and the row shows that type). A committed Save minutes on Update Minutes hides the agenda alert rows of the meeting through spr_UpdateAlertByMeetingId.
- The row of spr_UpdateAlertByMeetingId in the procedure list says that no Database/ script creates it (Known item of Database/README.md).

## Change record (WF2f)

- "Source of this chapter", "Stored procedures and functions", the Reason-code and constraint remarks: the counts are those of the catalog export of 2026-11-29 at step 59 (203 stored procedures, 63 foreign keys, 16 check constraints, 341 columns, 804 parameters, 245 module files); what was counted is stated in the file table. The two remarks that the counts do not show step 58 or step 59 are removed.
- The Step 55 paragraph and the row of spr_MinutesFinalizeByMeetingId: the finalisation gives each user of fn_FunctionalUsers a row on every action item of the meeting that he has no row for (it said: the new items).
- "What spr_sys_ResetDatabase does": 29 tables, with Governance_Change_Log (cleared before the users); its counter starts again at its seed since step 56.
- Reason codes: 35 (spr_UpdateMinutes, step 58) is the highest.
- THROW: the 22 modules outside Reset Database are recounted in the 2026-11-29 export; the figure of 24 statements in 23 modules stays that of 2026-11-28.
