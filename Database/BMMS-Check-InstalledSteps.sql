/* ============================================================================
   BMMS - Which numbered steps (README run order 1 to 24, 29, 30, 31, 33, 34, 35 and 36; step 23 is installed after step 28, steps 29, 30 and 31 last, step 33 after step D1, step 34 after step 33, step 35 after step 34, step 36 after step 35, step 37 after step 36, step 38 after step 31, step 39 after step 38, step 40 after step 39, step 41 after step 40) and step D1 are installed
   ----------------------------------------------------------------------------
   READ ONLY. It reads object definitions and constraint names; it creates,
   changes and deletes nothing, and it can run on BMMS as well as on a copy.

   One row per step:
     Installed       every marker of the step is present
     Partly          some are present: usually a later re-run of an older
                     script replaced one of its procedures (see Detail and
                     the re-run notes in Database/README.md)
     Missing         none is present
     Not detectable  the step leaves nothing that can be checked (none of
                     the steps checked today; kept for future steps)

   A step that is replaced by a later one is checked by what survives: for
   example step 10 by the "FK#5-UserDelete-AllColumns" text that step 13 kept
   in spr_DeleteUserByUserId, step 8 by the duplicate check that step 15 kept
   in spr_MinutesFinalizeByMeetingId. Step 16 keeps the texts of steps 6, 12
   and 15 in the procedures it replaces, so those steps still read Installed;
   if step 6, 12 or 15 is re-run afterwards, step 16 reads Partly. Step 17
   keeps the texts of steps 6, 8, 15 and 16 in the procedures it replaces; if
   step 6, 8, 15 or 16 is re-run afterwards, step 17 reads Partly. Step 18
   keeps the texts of steps 3, 6, 8, 13 to 17 in the objects it replaces; if
   step 3, 6, 8, 13, 14, 15, 16 or 17 is re-run afterwards, step 18 reads
   Partly. Step 18 also checks that exactly one user is the system account.
   Step 19 replaces nothing and no earlier script contains its procedures, so
   no re-run of an earlier step changes it; it also checks that its 12
   setting rows exist. Step 20 keeps the texts of steps 16, 17 and 18 in the
   two agenda procedures it replaces; if step 16, 17 or 18 is re-run
   afterwards, step 20 reads Partly. Step 21
   keeps the texts of steps 3, 15 and 18 in the procedures it replaces; if
   step 2, 3, 15 or 18 is re-run afterwards, step 21 reads Partly. Step 21
   also checks that every existing type 2, 3 and 6 is reserved, a meeting
   type and active. Step 22 replaces nothing and no earlier script contains
   its two procedures, so no re-run of an earlier step changes it. Step 23
   (installed after step 28) keeps the texts of steps 6, 8, 12, 15, 16, 17
   and 18 in the five procedures it replaces; if one of those steps is re-run
   afterwards, step 23 reads Partly: run step 23 again. It also checks that
   the setting WorkflowOrderFrom exists. Step 24 keeps the texts of steps 16, 17 and
   18 in spr_AddEditMeeting; if step 16, 17 or 18 is re-run afterwards, its
   marker is gone and step 24 reads Missing: run step 24 again. Step 29
   replaces spr_sys_ResetDatabase of step 21 and keeps the texts of steps 3,
   18 and 21 in it, so those still read Installed; if step 3, 18 or 21 is
   re-run afterwards, all three step 29 markers are gone and step 29 reads
   Missing: run step 29 again, as the last step. A database that has the
   first text of step 29 (before the new default password) reads Partly,
   2 of 3 (DefaultPassword-Step29 missing): run step 29 again (or step 30,
   which contains it). Step 30 replaces spr_sys_ResetDatabase of step 29 and
   keeps the texts of steps 3, 18, 21 and 29 in it, so those still read
   Installed; it also adds spr_sys_SetSmtpDefault and replaces the legacy
   spr_UpdateSMTPMaster (3 markers). If step 3, 18, 21 or 29 is re-run
   afterwards, step 30 reads Partly, 2 of 3 (and after step 3, 18 or 21 step
   29 reads Missing): run step 30 again, as the last step; it restores the
   step 29 text too. Step 31 changes 13 text columns to NVARCHAR(MAX) and
   replaces seven procedures (keeping the texts of steps 6, 16, 17, 18, 20
   and 23 in them); if step 6, 15, 16, 17, 18, 20 or 23 is re-run afterwards,
   or the original database's spr_UpdateActionItem comes back, step 31 reads
   Partly (the columns stay): run step 31 again, as the last step.
   Step 33 replaces spr_GetAgendaByMeetingIdDeptId and spr_GetAgendaByMeetingId,
   which no earlier script contains, so no re-run of an earlier step changes
   it; after BMMS-Rollback-ManagerDepartment-Step33.sql it reads Missing.
   Step 34 adds Audit_Trial_Login.Login_Name and replaces spr_RecordLoginByUserId
   of step 1; if step 1 is re-run afterwards, step 34 reads Partly (the column
   stays): run step 34 again. After BMMS-Rollback-LoginName-Step34.sql, which
   keeps the column, it reads Partly too.
   Step 35 replaces spr_UpdateAgendaByAgendaId, spr_AddEditAgendaByManager and
   spr_AddEditAgendaByController of step 31 and keeps the texts of steps 16,
   17, 18, 20 and 31 in them, so those still read Installed; if step 16, 17,
   18, 20 or 31 is re-run afterwards, step 35 reads Partly or Missing: run
   step 35 again, then step 36. After BMMS-Rollback-CommentAuthor-Step35.sql
   it reads Missing (roll back step 36 first).
   Step 36 replaces spr_AddEditAgenda (text of step 31) and
   spr_AddEditAgendaByManager and spr_AddEditAgendaByController (text of
   step 35) and keeps the texts of steps 16, 17, 18, 20, 31 and 35 in them,
   so those still read Installed. The steps are installed in order: step 35
   before step 36 (the step 36 script stops otherwise). Re-running step 31
   or step 35 after step 36 removes step 36 (step 31 replaces all three
   procedures: Missing; step 35 replaces two of them: Partly), and so does a
   re-run of step 16, 17, 18 or 20: run step 36 again, then step 37. After
   BMMS-Rollback-AlertRefresh-Step36.sql it reads Missing (roll back step 37
   first).
   Step 37 replaces the same three procedures (text of step 36, plus the
   parameter @ChangedFields), adds spr_GetAgendaUpdateMailId and the
   App_Setting row MailSenderUserId, and keeps the texts of steps 16, 17, 18,
   20, 31, 35 and 36. The steps are installed in order: step 36 before
   step 37 (the step 37 script stops otherwise). Re-running step 16, 17, 18,
   20, 31, 35 or 36 after step 37 removes step 37 from one or more of the
   three procedures (Partly): run step 37 again. After
   BMMS-Rollback-UpdateMail-Step37.sql it reads Missing. The last grid shows
   whether MailSenderUserId names an active Controller-role user and whether
   the From Mail Id of SMTP Configuration is that user's address (step ML1;
   the addresses are not shown).
   Step 38 replaces spr_UpdateMinutes (text of step 31, plus the parameter
   @DueDate) and keeps the texts of steps 6 (FK #5), 16, 17, 18, 23 and 31,
   so those still read Installed. The steps are installed in order: step 31
   before step 38 (the step 38 script stops otherwise). Re-running step 6,
   16, 17, 18, 23 or 31 after step 38 brings back an older spr_UpdateMinutes:
   step 38 reads Missing; run step 38 again. After
   BMMS-Rollback-MinutesDueDate-Step38.sql it reads Missing. Since step
   UN6a1 step 38 has two markers: the first step 38 text (a missing
   @DueDate cleared the date) reads Partly, 1 of 2: run step 38 again.
   Step 39 (step UD1a) adds the tables User_Role and User_Department, the
   App_Setting row DeptNoManagerAction, three new objects
   (fn_ManagerReleaseRefusal, spr_GetUserDepartmentMap,
   spr_SetDepartmentManagerRule) and replaces spr_AddEditUser,
   spr_SetUserStatusByUserId and spr_DeleteUserByUserId (text of step 13),
   spr_DeleteDepartmentByDeptId (step 2) and spr_sys_ResetDatabase (step 30),
   keeping the texts of steps 3, 10, 13, 18, 21, 29 and 30, so those still
   read Installed: 11 markers. Re-running step 2, 3, 6, 10, 13, 18, 21, 29 or
   30 after step 39 brings back an older procedure: step 39 reads Partly; run
   step 39 again, as the last step. After
   BMMS-Rollback-UserHistory-Step39.sql, which keeps the tables and the
   setting row, it reads Partly, 3 of 11. The last grid shows whether the
   history rows agree with Users (read only).
   Step 40 (step RA1a) replaces fn_UserChangeRefusal (text of step 18) and
   spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId (step 21),
   keeping the markers of steps 13, 14, 18 and 21, so those still read
   Installed: 3 markers. Re-running step 13, 14, 18 or 21 after step 40
   brings back an older text: step 40 reads Partly or Missing; run step 40
   again. After BMMS-Rollback-RoleAccess-Step40.sql it reads Missing.
   Step 41 (step RA1b) adds three new read-only procedures
   (spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus,
   spr_GetFollowupReportForManagement) and replaces nothing: 3 markers. After
   BMMS-Rollback-ReportAccess-Step41.sql it reads Missing.
   Step 42 (step UN6b) adds three read-only functions
   (fn_MeetingDashboardState, fn_UserDepartmentScope, fn_AgendaStatusGroup)
   and two read-only procedures (spr_GetDashboardMeetings,
   spr_GetDashboardDepartments) and replaces nothing: 5 markers. After
   BMMS-Rollback-DashboardMeetings-Step42.sql it reads Missing.
   Step 43 (step UN6c1) adds two read-only functions (fn_DashboardAlerts,
   fn_DashboardActionItems) and six procedures (spr_GetDashboardAlerts,
   spr_GetAlertCount, spr_RemoveAlertForUser, spr_GetDashboardActionItems,
   spr_OpenDashboardActionItem, spr_SaveDashboardActionText) and replaces
   spr_GetAlertMailId (steps 17, 18) and spr_GetAgendaUpdateMailId (step
   37): 10 markers. Re-running step 17, 18 or 37 afterwards brings back an
   older text: step 43 reads Partly; run step 43 again. After
   BMMS-Rollback-DashboardAlerts-Step43.sql it reads Missing.
   Step 44 (step UN6c2a) adds one read-only function (fn_AgendaWaitingFor)
   and two procedures (spr_GetAgendaApprovalState,
   spr_GetDashboardApprovals) and replaces spr_UpdateAgendaByAgendaId
   (steps 16 to 35) and spr_GetDashboardMeetings (step 42), which keep the
   markers of their earlier steps: 5 markers. Re-running step 16, 17, 18,
   20, 31, 35 or 42 afterwards brings back an older text: step 44 reads
   Partly; run step 44 again. After
   BMMS-Rollback-AgendaWaitingFor-Step44.sql it reads Missing.
   Step 45 (step UN6c2b) adds one read-only function
   (fn_DashboardCommitteeFilter) and one procedure (spr_GetDashboardSummary)
   and replaces spr_GetDashboardMeetings (steps 42 and 44),
   spr_GetDashboardApprovals (step 44) and spr_GetDashboardActionItems (step
   43), which keep the markers of their earlier steps: 5 markers. Re-running
   step 42, 43 or 44 afterwards brings back an older text: step 45 reads
   Partly; run step 45 again. After
   BMMS-Rollback-DashboardSummary-Step45.sql it reads Missing (roll back
   step 45 before step 44: the step 44 Rollback refuses otherwise).
   Step 46 (step UN6d) adds two procedures (spr_SaveFollowupActionText,
   spr_SaveFollowupConfirmed) and replaces nothing: 2 markers. No earlier
   step touches them, so a re-run of an earlier step leaves step 46
   Installed. After BMMS-Rollback-FollowupSave-Step46.sql it reads Missing.
   Step 47 (step FU1) adds the table Action_Item_Status_History and two
   procedures (spr_ReopenFollowup, spr_GetFollowupList) and replaces
   spr_SaveFollowupActionText and spr_SaveFollowupConfirmed (step 46) and
   spr_DeleteUserByUserId (step 39), which keep the markers of their earlier
   steps (so step 46 still reads Installed): 5 markers and the table, 6 rows.
   Re-running step 46 afterwards brings back the step 46 texts (4 of 6);
   re-running step 2, 6, 10, 13 or 39 brings back an older
   spr_DeleteUserByUserId (5 of 6): step 47 reads Partly; run step 47
   again. After BMMS-Rollback-FollowupFinal-Step47.sql it reads Partly, 1 of
   6 (the table is kept with its rows); a later run of step 47 finds it.
   Step 48 (step FU2a) adds one read-only function
   (fn_DashboardActionItemScope) and replaces fn_DashboardActionItems,
   spr_OpenDashboardActionItem, spr_SaveDashboardActionText (step 43) and
   spr_GetDashboardActionItems (steps 43 and 45), which keep the markers of
   their earlier steps (so steps 43 and 45 still read Installed): 5
   markers. Re-running step 43 or 45 afterwards brings back their texts:
   step 48 reads Partly; run step 48 again. After
   BMMS-Rollback-DashboardFollowupFinal-Step48.sql it reads Missing (roll
   back step 48 before step 45 and step 43: their Rollbacks refuse
   otherwise).
   Step 49 (step FU2b) adds one read-only function (fn_FollowupStatusLatest)
   and two read-only procedures (spr_GetFollowupReport,
   spr_GetFollowupByDepartmentReport) and replaces spr_GetFollowupList and
   spr_ReopenFollowup (step 47), which keep the marker of step 47 (so step
   47 still reads Installed): 5 markers. Re-running step 47 afterwards
   brings back the step 47 texts of the two: step 49 reads Partly (3 of 5);
   run step 49 again. After BMMS-Rollback-FollowupReports-Step49.sql it
   reads Missing (roll back step 49 before step 47: the step 47 Rollback
   refuses otherwise).
   Step 50 (step UN6e) adds three nonclustered indexes and no procedure
   text: one marker per index (name, table, key and included columns in
   order), present only when the index has exactly that definition. A
   re-run of an earlier step does not touch it. After
   BMMS-Rollback-Indexes-Step50.sql it reads Missing.
   Step 51 (step RA1d) adds one read-only procedure (spr_GetUserAccessState),
   read on every signed-in page request, and replaces nothing: 1 marker. No
   earlier step touches it, so a re-run of an earlier step leaves step 51
   Installed. After BMMS-Rollback-SessionCheck-Step51.sql it reads Missing.
   Step 52 (step MR1) replaces fn_ManagerReleaseRefusal, spr_AddEditUser and
   spr_SetUserStatusByUserId (step 39) and spr_UpdateAgendaByAgendaId (step
   44), which keep the markers of their earlier steps (so steps 13, 35, 39
   and 44 still read Installed): 4 markers. A re-run of step 39 or 44 stops
   while step 52 is installed; a re-run of another step that holds one of
   the four (2, 3, 6, 10, 13, 14, 16, 17, 18, 20, 21, 29, 30, 31, 35, 42)
   brings back an older text: step 52 reads Partly; run step 52 again.
   After BMMS-Rollback-ManagerRelease-Step52.sql it reads Missing.
   Step 53 (step UD1b) adds fn_DepartmentManagers and spr_SetManagerAlertRows,
   replaces 18 objects of steps 18, 20, 24, 37, 43, 44 and 52 (they keep the
   markers of their earlier steps, so those steps still read Installed) and
   adds the handled columns: 21 markers (20 objects and one for the columns
   HandledReason and RouteNote). The Fix scripts of steps 20, 24, 36, 37, 43
   and 52 stop while step 53 is installed; a re-run of another step that
   holds one of the 18 (13, 16, 17, 18, 31, 35) brings back an older text:
   step 53 reads Partly; run step 53 again. After
   BMMS-Rollback-DepartmentApprovers-Step53.sql it reads 1 of 21 (the columns
   stay).
   Step 54 (step UD1c) adds seven objects (fn_ManagerDepartments,
   fn_ReportingPersonAllowed and five read procedures) and replaces
   spr_GetAgendaByMeetingIdDeptId (step 33), spr_AddEditAgendaByManager and
   spr_AddEditUser (step 53), which keep the markers of their earlier steps:
   10 markers. The Fix and Rollback scripts of steps 33 and 53 stop while
   step 54 is installed; a re-run of step 13, 16, 17, 18, 31 or 35 brings
   back an older text: steps 53 and 54 read Partly (see the README of step
   54). After BMMS-Rollback-ManagerScope-Step54.sql it reads Missing.
   Step 55 (step IU1) adds fn_FunctionalUsers, spr_GetMeetingCommitteeMailId
   and spr_GetResetPasswordMail and replaces spr_AddEditMeeting and
   spr_AddEditCommittee (step 53) and spr_MinutesFinalizeByMeetingId (step
   23), which keep the markers of their earlier steps: 6 markers. The Fix
   scripts of steps 23 and 53 and the Rollback script of step 53 stop while
   step 55 is installed; a re-run of step 8, 15, 16, 17, 18 or 21 brings
   back an older text: step 55 reads Partly (see the README of step 55).
   After BMMS-Rollback-InactiveUsers-Step55.sql it reads Missing.
   Step 56 (step GM1a) adds the table Governance_Change_Log (with its key
   to Users and the setting row GovernanceLogFrom: one marker), 12
   functions and 7 procedures, and replaces spr_AddEditUser (step 54),
   spr_SetUserStatusByUserId (step 53), spr_DeleteUserByUserId (step 47),
   spr_AddEditDepartment (baseline), spr_SetDepartmentManagerRule (step
   39), spr_SetAppSetting (step 16) and spr_sys_ResetDatabase (step 39),
   which keep the markers of their earlier steps: 27 markers. The Fix and
   Rollback scripts of steps 47 and 54 stop while step 56 is installed; a
   re-run of step 2, 3, 6, 10, 13, 16, 18, 21, 29 or 30 brings back an
   older text: step 56 reads Partly (see the README of step 56). After
   BMMS-Rollback-GovernanceLog-Step56.sql it reads Partly, 1 of 27 (the
   table, its rows and the setting stay).
   Step 57 (step AZ2) replaces spr_SetOrganisationSettings (step 19) and
   spr_AddEditMemberType (step 40), which keep the markers of steps 19, 21
   and 40, so those still read Installed; a third marker is that no object
   names another database or server (sys.sql_expression_dependencies; the
   x.n.value row of spr_SaveFollowupConfirmed, an XML method call, is left
   out): 3 markers. Re-running step 19, 21 or 40, or
   BMMS-Rollback-RoleAccess-Step40.sql, after step 57 brings back the
   reference to master.dbo.spt_values: step 57 reads Partly; run step 57
   again (after step 56). After BMMS-Rollback-DatabaseLocal-Step57.sql it
   reads Missing.
   Step 58 (step FU3) replaces spr_UpdateMinutes (step 38), which keeps the
   markers of steps 6 (FK #5), 16, 17, 18, 23, 31 and 38, so those still read
   Installed, and adds spr_GetConfirmedFollowupMinutes: 2 markers. Re-running
   step 6, 16, 17, 18, 23, 31 or 38 after step 58 brings back an older
   spr_UpdateMinutes: step 58 reads Partly (1 of 2); run step 58 again
   (after steps 38 and 47). After BMMS-Rollback-ConfirmedDecision-Step58.sql
   it reads Missing.
   Step 59 (step UD1d) replaces spr_AddEditAgendaByManager (step 54),
   spr_AddEditAgendaByController and fn_DashboardAlerts (step 53) and
   spr_sys_ResetDatabase (step 56), which keep the markers of their earlier
   steps, so those still read Installed, and adds
   spr_GetManagerItemCreationMailId; a sixth marker is the column
   Alert_User_Map.RowAlertTypeCode with its check and key and the alert type
   AMN: 6 markers. Re-running an earlier step that holds one of the four
   replaced objects brings back an older text: step 59 reads Partly; run
   step 59 again (after step 58). After
   BMMS-Rollback-ManagerNewItem-Step59.sql it reads Partly, 1 of 6 (the
   column and the alert type stay).
   Step 60 (step LR1) adds spr_SetLogRetentionDays and the App_Setting row
   LogRetentionDays (a whole number from 30 to 730): 2 markers. It replaces
   nothing, so re-running an earlier step does not touch it. After
   BMMS-Rollback-LogRetention-Step60.sql it reads Partly, 1 of 2 (the row
   stays).
   Step 61 (step RD1) replaces spr_sys_ResetDatabase (the step 59 text with
   one default login per role, the department Admin and one committee); the
   text keeps the markers of steps 18 to 59: 1 marker. Re-running an earlier
   step that replaces spr_sys_ResetDatabase (3, 18, 21, 29, 30, 39, 56, 59)
   brings back an older text: step 61 reads Missing; run step 61 again (after
   step 60). After BMMS-Rollback-DefaultLogins-Step61.sql it reads Missing.
   Step 62 (step RN1) names the role of RoleId 6 Executive (code
   executive, was md_sect): it replaces seven objects (spr_GetDashboardMeetings,
   spr_GetFollowupList, spr_sys_ResetDatabase, spr_GetDashboardSummary,
   spr_GetDashboardActionItems, spr_OpenDashboardActionItem,
   fn_DashboardActionItemScope), each keeping its earlier markers, and
   changes the Roles row: 7 markers and 1 data row. Re-running an earlier
   step that replaces one of the seven objects brings back the old role code
   there: step 62 reads Partly; run step 62 again (after step 61). After
   BMMS-Rollback-RoleExecutive-Step62.sql it reads Missing.
   Step 63 (step SP1) adds four Users columns, the unique index
   UX_Users_LoginName, the table Sign_In_Failure and three procedures, and
   replaces six procedures (spr_GetUserByLoginName, spr_RecordLoginByUserId,
   spr_GetUserAccessState, spr_ResetPasswordByUserId, spr_AddEditUser,
   spr_sys_ResetDatabase), each keeping its earlier markers: 15 markers.
   Re-running an earlier step that replaces one of the six brings back its
   old text: step 63 reads Partly; run step 63 again (after step 62). After
   BMMS-Rollback-SignIn-Step63.sql it reads Missing.
   Step 64 (step SP2) adds the column SMTP_Master.EnableSsl and replaces
   spr_UpdateSMTPMaster, keeping its step 30 marker: 2 markers. Re-running
   step 30 (also after a re-run of step 3, 18, 21 or 29) brings back the old
   procedure text: step 64 reads Partly; run step 64 again (after step 63).
   After BMMS-Rollback-SmtpTls-Step64.sql it reads Missing.
   Step 65 (step SP3b2) adds the setting row BusinessUtcOffsetMinutes, the
   functions fn_BusinessToday, fn_ActingUserRefusal and fn_AgendaItemRefusal
   and the procedure spr_GetBusinessToday, and replaces 16 procedures, each
   keeping its earlier markers: 21 markers. Re-running an earlier step that
   replaces one of the 16 (step D1 included) brings back its old text: step 65
   reads Partly; run step 65 again (after step 64). After
   BMMS-Rollback-ActingUser-Step65.sql it reads Missing.
   Step 66 (step SP3b3) replaces 14 master and SMTP procedures, each keeping
   its earlier markers: 14 markers. Re-running an earlier step that replaces
   one of the 14 (step 2, 6, 17, 18, 21, 30, 39, 53, 55 or 64) brings back its
   old text: step 66 reads Partly; run step 66 again (after step 65). After
   BMMS-Rollback-MastersActingUser-Step66.sql it reads Missing.
   Step 67 (step RA2) replaces 13 procedures (the six functional masters:
   Controller only), each keeping its earlier markers: 13 markers.
   Re-running an earlier step that replaces one of the 13 (step 2, 6, 12,
   15, 16, 17, 18, 21, 23, 24, 53, 55, 65, 66 or D1) brings back its old
   text, with the Admin allowed again: step 67 reads Partly (Missing when
   all 13 lost the marker); run step 67 again (after step 66). After
   BMMS-Rollback-ControllerMasters-Step67.sql it reads Missing.
   Step 70 (step AR1) changes no procedure: it is checked by the rights of
   the application's database user bmms_app themselves (4 markers: the
   database extended property BMMS-Step70; bmms_app not in db_datareader;
   not in db_datawriter; EXECUTE on schema dbo and DENY EXECUTE on the 26
   no-caller procedures). A role given back or a DENY removed by hand reads
   Partly; a missing bmms_app user reads Missing. After
   BMMS-Rollback-AppRights-Step70.sql it reads Missing.
   Step 71 (step SX7) replaces 11 procedures (agenda finalize all or
   nothing, Update Minutes, the Dashboard action item, the Controller role
   by its code, the sitting fee of Attendance, the fee total, attendance
   and chairman until the minutes are confirmed, the attendance rule at
   Minutes Confirmation), each keeping its earlier markers: 11 markers. Re-running step 48, 53, 62, 65,
   67 or 69 (or an older script that holds one of the eleven) brings back a
   text without the fixes: step 71 reads Partly; run step 71 again (after
   step 70). After BMMS-Rollback-ProcedureFixes-Step71.sql it reads Missing.
   Step 72 (step SX8) keeps the Display Order of Department, Subject Type
   and Member Type at 1..n (Up / Down, a new row at the end, the gap closed
   on delete), generates the Member Type Code and adds the backup folder
   setting: 16 markers (the marker MasterOrder-Step72 in 8 replaced
   procedures, the 3 move procedures, spr_SetBackupFolder,
   spr_GetBackupFolderSeen and fn_NextMemberTypeCode; the table
   Step72_Order_Keep; the App_Setting row BackupFolder). Re-running step 21, 39, 40, 56, 57 or 66 (or an older
   script that holds one of the eight) brings back a text that writes a
   typed Display Order: step 72 reads Partly; run step 72 again (after
   step 71). After BMMS-Rollback-MasterOrder-Step72.sql it reads Missing.
   Step 73 (step SX9) lists only the Controller-approved items that have a
   Subject No in Agenda Summary, Agenda Details, Minutes and Minutes
   Extract, in the new report order: 3 markers (the marker ReportSort-Step73
   in spr_GetAgendaReport, spr_GetMinutesReportByUser and
   spr_GetMinutesReportAllStatus; the markers of steps 54 and 41 stay in
   them). The Fix and Rollback scripts of steps 41 and 54 stop while step 73
   is installed; an older script that holds one of the three texts brings
   back a text without the step: step 73 reads Partly; run step 73 again
   (after step 72). After BMMS-Rollback-ReportSort-Step73.sql it reads
   Missing.
   Step 74 (step SX11) refuses to make a department or designation inactive
   while users have it, and refuses a new or changed inactive designation
   for a user: 5 markers (the marker InactiveInUse-Step74 in
   spr_AddEditDepartment, spr_AddEditDesignation and spr_AddEditUser; the
   indexes IX_Users_DepartmentId and IX_Users_DesignationId). Re-running
   step 56, 63, 66 or 72 (or an older script that holds one of the three)
   brings back a text without the step: step 74 reads Partly; run step 74
   again (after step 73). After BMMS-Rollback-InactiveInUse-Step74.sql it
   reads Missing.
   Step 32 is reserved and not built; it has no row.
   Step D1 (shown as step 100) replaces spr_DeleteMeetingByMeetingId, which
   no numbered script contains: it reads Missing only on a database restored
   from before step D1, or before D1 was run.

   It has no USE line: select the database in SSMS first. It stops if the
   current database name does not start with "BMMS".
   ============================================================================ */

SET NOCOUNT ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was read.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

-- One row per marker: Step, what is checked, present (1) or not (0)
DECLARE @M TABLE (Step INT, Marker VARCHAR(200), Present INT);

-- 1. BMMS-Fix-Login-Procedures.sql
INSERT INTO @M VALUES
(1, 'spr_RecordLoginByUserId exists', CASE WHEN OBJECT_ID('dbo.spr_RecordLoginByUserId', 'P') IS NOT NULL THEN 1 ELSE 0 END),
(1, 'spr_GetUserByLoginName ignores @Password', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetUserByLoginName')), '') LIKE '%retained for compatibility%' THEN 1 ELSE 0 END);

-- 2. BMMS-Fix-Delete-Procedures.sql
INSERT INTO @M VALUES
(2, 'spr_DeleteCommitteeMemberByCommitteeMemberId checks Attendance', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_DeleteCommitteeMemberByCommitteeMemberId')), '') LIKE '%Committee+Member combination%' THEN 1 ELSE 0 END);

-- 3. BMMS-Fix-ResetDatabase-Seeds.sql
INSERT INTO @M VALUES
(3, 'spr_sys_ResetDatabase seeds ManagerId NULL', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%FK#5-ManagerId-NULL%' THEN 1 ELSE 0 END);

-- 4. BMMS-Add-PrimaryKeys.sql
INSERT INTO @M VALUES
(4, 'PK_Source_Type', CASE WHEN OBJECT_ID('dbo.PK_Source_Type', 'PK') IS NOT NULL THEN 1 ELSE 0 END),
(4, 'PK_Audit_Trail_SendMail', CASE WHEN OBJECT_ID('dbo.PK_Audit_Trail_SendMail', 'PK') IS NOT NULL THEN 1 ELSE 0 END);

-- 5. BMMS-Add-ForeignKeys-Safe.sql
INSERT INTO @M VALUES
(5, 'FK_Agenda_Committee', CASE WHEN OBJECT_ID('dbo.FK_Agenda_Committee', 'F') IS NOT NULL THEN 1 ELSE 0 END),
(5, 'FK_Attendance_Committee', CASE WHEN OBJECT_ID('dbo.FK_Attendance_Committee', 'F') IS NOT NULL THEN 1 ELSE 0 END);

-- 6. BMMS-Fix-FK-Procedures.sql (its chairman, agenda finalize and user delete procedures were replaced by steps 10, 13 and 15;
--    step 16 replaced spr_UpdateMinutes and spr_DeleteAgendaByAgendaId and kept the "FK #5" text)
INSERT INTO @M VALUES
(6, 'spr_AddEditMember stores no state as NULL', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditMember')), '') LIKE '%FK #5%' THEN 1 ELSE 0 END),
(6, 'spr_UpdateMinutes maps only an existing user', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') LIKE '%FK #5%' THEN 1 ELSE 0 END),
(6, 'spr_DeleteAgendaByAgendaId removes action items first', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_DeleteAgendaByAgendaId')), '') LIKE '%FK #5%' THEN 1 ELSE 0 END);

-- 7. BMMS-Add-ForeignKeys-Step3.sql
INSERT INTO @M VALUES
(7, 'FK_Action_Item_Minutes', CASE WHEN OBJECT_ID('dbo.FK_Action_Item_Minutes', 'F') IS NOT NULL THEN 1 ELSE 0 END),
(7, 'FK_ActionItem_User_Map_Users', CASE WHEN OBJECT_ID('dbo.FK_ActionItem_User_Map_Users', 'F') IS NOT NULL THEN 1 ELSE 0 END),
(7, 'FK_Meeting_Chairman', CASE WHEN OBJECT_ID('dbo.FK_Meeting_Chairman', 'F') IS NOT NULL THEN 1 ELSE 0 END),
(7, 'FK_Member_State_Master', CASE WHEN OBJECT_ID('dbo.FK_Member_State_Master', 'F') IS NOT NULL THEN 1 ELSE 0 END);

-- 8. BMMS-Fix-MinutesFinalize-Procedure.sql (kept by step 15)
INSERT INTO @M VALUES
(8, 'spr_MinutesFinalizeByMeetingId does not duplicate map rows', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_MinutesFinalizeByMeetingId')), '') LIKE '%NOT EXISTS (SELECT 1 FROM ActionItem_User_Map x%' THEN 1 ELSE 0 END);

-- 9. BMMS-Add-ForeignKeys-Step4.sql
INSERT INTO @M VALUES
(9, 'FK_Users_ManagerId', CASE WHEN OBJECT_ID('dbo.FK_Users_ManagerId', 'F') IS NOT NULL THEN 1 ELSE 0 END);

-- 10. BMMS-Fix-UserDelete-Procedure.sql (kept by step 13)
INSERT INTO @M VALUES
(10, 'spr_DeleteUserByUserId checks every user-id column', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_DeleteUserByUserId')), '') LIKE '%FK#5-UserDelete-AllColumns%' THEN 1 ELSE 0 END);

-- 11. BMMS-Add-ForeignKeys-Step5.sql (21 keys)
INSERT INTO @M
SELECT 11, k.Name, CASE WHEN OBJECT_ID('dbo.' + k.Name, 'F') IS NOT NULL THEN 1 ELSE 0 END
FROM (VALUES ('FK_Action_Item_UpdatedBy'), ('FK_Agenda_ControllerApprovedBy'), ('FK_Agenda_CreatedBy'), ('FK_Agenda_MgrApprovedBy'),
             ('FK_Agenda_UpdatedBy'), ('FK_Alert_Master_CreatedBy'), ('FK_Alert_User_Map_Users'), ('FK_Attendance_UpdatedBy'),
             ('FK_Audit_Trail_Master_Update_By'), ('FK_Audit_Trail_SqlBackup_User_Id'), ('FK_Committee_CreatedBy'),
             ('FK_Committee_Member_CreatedBy'), ('FK_Committee_Member_UpdatedBy'), ('FK_Committee_UpdatedBy'), ('FK_Meeting_CreatedBy'),
             ('FK_Meeting_Member_CreatedBy'), ('FK_Meeting_Member_UpdatedBy'), ('FK_Meeting_UpdatedBy'), ('FK_Member_CreatedBy'),
             ('FK_Member_UpdatedBy'), ('FK_Users_UpdatedBy')) k(Name);

-- 12. BMMS-Fix-Attendance-FutureMeeting.sql (spr_UpdateAttendance kept the text in step 15)
INSERT INTO @M VALUES
(12, 'spr_CheckMeetingHeldByMeetingId exists', CASE WHEN OBJECT_ID('dbo.spr_CheckMeetingHeldByMeetingId', 'P') IS NOT NULL THEN 1 ELSE 0 END),
(12, 'spr_UpdateAttendance refuses a future meeting', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateAttendance')), '') LIKE '%Attendance-FutureMeeting%' THEN 1 ELSE 0 END);

-- 13. BMMS-Fix-UserProtection-Stage1.sql
INSERT INTO @M
SELECT 13, o.Name + ' (UserProtection-Stage1)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%UserProtection-Stage1%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_UserChangeRefusal'), ('spr_CheckUserChange'), ('spr_DeleteUserByUserId'), ('spr_AddEditUser'),
             ('spr_ResetPasswordByUserId'), ('spr_SetUserStatusByUserId'), ('spr_GetUserListForUserPage')) o(Name);
INSERT INTO @M VALUES
(13, 'spr_DeleteUserByUserId has 5 parameters', CASE WHEN (SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteUserByUserId')) = 5 THEN 1 ELSE 0 END);

-- 14. BMMS-Fix-UserStatus-Stage2a.sql
INSERT INTO @M
SELECT 14, o.Name + ' (UserStatus-Stage2a)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%UserStatus-Stage2a%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_UserChangeRefusal'), ('spr_GetUserStatusByUserId'), ('spr_GetActiveUserList'), ('spr_GetMgrControllerByDeptId'),
             ('spr_GetUserListForUserPage'), ('spr_LockUserByUserId')) o(Name);
INSERT INTO @M VALUES
(14, 'Users.AccountStatus NOT NULL', CASE WHEN EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Users') AND name = 'AccountStatus' AND is_nullable = 0) THEN 1 ELSE 0 END),
(14, 'CK_Users_AccountStatus', CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.Users') AND name = 'CK_Users_AccountStatus') THEN 1 ELSE 0 END);

-- 15. BMMS-Fix-MeetingLocks.sql
INSERT INTO @M
SELECT 15, o.Name + ' (MeetingLocks-Step15)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MeetingLocks-Step15%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetMeetingStatusByMeetingId'), ('spr_AddEditMeetingMember'), ('spr_DeleteMeetingMemberByMeetingMemberId'),
             ('spr_UpdateAttendance'), ('spr_UpdateMeetingChairman'), ('spr_AgendaFinalizeByMeetingId'),
             ('spr_MinutesFinalizeByMeetingId'), ('spr_MinutesConfirmByMeetingId')) o(Name);

-- 16. BMMS-Fix-MeetingLocks-Step16.sql (re-running step 6, 12 or 15 replaces some of these)
INSERT INTO @M
SELECT 16, o.Name + ' (MeetingLocks-Step16)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MeetingLocks-Step16%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_AgendaChangeRefusal'), ('fn_CommitteeMemberDateCheck'), ('spr_GetAppSetting'), ('spr_SetAppSetting'),
             ('spr_AddEditMeeting'), ('spr_GetMeetingEditLockByMeetingId'), ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'),
             ('spr_AddEditAgendaByController'), ('spr_DeleteAgendaByAgendaId'), ('spr_UpdateSubjectNoByAgendaId'),
             ('spr_UpdateAgendaByAgendaId'), ('spr_GetAgendaLockByMeetingId'), ('spr_UpdateMinutes'), ('spr_UpdateAgendaShortText'),
             ('spr_GetCommitteeMemberByCommitteeId'), ('spr_GetCommitteeMemberByMeetingId'), ('spr_UpdateAttendance'),
             ('spr_UpdateMeetingChairman')) o(Name);
INSERT INTO @M VALUES
(16, 'App_Setting table', CASE WHEN OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL THEN 1 ELSE 0 END);

-- 17. BMMS-Fix-UserStatus-Stage2b.sql (re-running step 6, 8, 15 or 16 replaces some of these)
INSERT INTO @M
SELECT 17, o.Name + ' (UserStatus2b-Step17)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%UserStatus2b-Step17%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditCommittee'), ('spr_AddEditMeeting'), ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'),
             ('spr_AddEditAgendaByController'), ('spr_UpdateAgendaByAgendaId'), ('spr_MinutesFinalizeByMeetingId'),
             ('spr_UpdateMinutes'), ('spr_GetAlertMailId')) o(Name);

-- 18. BMMS-Fix-SystemAccount-Stage3.sql (re-running step 3, 6, 8, 13, 14, 15, 16 or 17 replaces some of these)
INSERT INTO @M
SELECT 18, o.Name + ' (SystemAccount3-Step18)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%SystemAccount3-Step18%' THEN 1 ELSE 0 END
FROM (VALUES ('View_Users'), ('fn_UserChangeRefusal'), ('spr_GetUserListForUserPage'), ('spr_GetUser'), ('spr_GetActiveUserList'),
             ('spr_AddEditCommittee'), ('spr_AddEditMeeting'), ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'),
             ('spr_AddEditAgendaByController'), ('spr_UpdateAgendaByAgendaId'), ('spr_MinutesFinalizeByMeetingId'),
             ('spr_UpdateMinutes'), ('spr_GetAlertMailId'), ('spr_sys_ResetDatabase')) o(Name);
DECLARE @SystemAccounts INT = 0;
IF (COL_LENGTH('dbo.Users', 'IsSystem') IS NOT NULL)
    EXEC sp_executesql N'SELECT @n = COUNT(*) FROM dbo.Users WHERE IsSystem = 1', N'@n INT OUTPUT', @n = @SystemAccounts OUTPUT;
INSERT INTO @M VALUES
(18, 'Users.IsSystem NOT NULL', CASE WHEN EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Users') AND name = 'IsSystem' AND is_nullable = 0) THEN 1 ELSE 0 END),
(18, 'CK_Users_IsSystem', CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.Users') AND name = 'CK_Users_IsSystem') THEN 1 ELSE 0 END),
(18, 'Exactly one system account (found ' + CAST(@SystemAccounts AS VARCHAR(12)) + ')', CASE WHEN @SystemAccounts = 1 THEN 1 ELSE 0 END);

-- 19. BMMS-Fix-OrganisationSettings-Step19.sql (replaces nothing; no earlier script contains these)
DECLARE @OrgRows INT = 0;
IF (OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL)
    EXEC sp_executesql N'SELECT @n = COUNT(*) FROM dbo.App_Setting WHERE SettingCode IN (''OrganisationName'', ''OrganisationShortName'', ''OrganisationTerm'',
        ''CertificateSignOff'', ''RegisteredOfficeLabel'', ''RegisteredOfficeLine1'', ''RegisteredOfficeLine2'', ''RegisteredOfficeCity'',
        ''RegisteredOfficePinCode'', ''OrganisationPhone'', ''OrganisationFax'', ''OrganisationEmail'')', N'@n INT OUTPUT', @n = @OrgRows OUTPUT;
INSERT INTO @M VALUES
(19, 'spr_GetOrganisationSettings', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetOrganisationSettings')), '') LIKE '%OrganisationSettings-Step19%' THEN 1 ELSE 0 END),
(19, 'spr_SetOrganisationSettings', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetOrganisationSettings')), '') LIKE '%OrganisationSettings-Step19%' THEN 1 ELSE 0 END),
(19, 'spr_RecordOrganisationLogo', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_RecordOrganisationLogo')), '') LIKE '%OrganisationSettings-Step19%' THEN 1 ELSE 0 END),
(19, 'The 12 organisation setting rows (found ' + CAST(@OrgRows AS VARCHAR(12)) + ')', CASE WHEN @OrgRows = 12 THEN 1 ELSE 0 END);

-- 20. BMMS-Fix-AgendaRouting-Step20.sql (re-running step 16, 17 or 18 replaces the two agenda procedures)
INSERT INTO @M
SELECT 20, o.Name + ' (AgendaRouting-Step20)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%AgendaRouting-Step20%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_AgendaRoute'), ('spr_GetAgendaCreationMailId'), ('spr_AddEditAgenda'), ('spr_UpdateAgendaByAgendaId'),
             ('spr_RerouteWaitingAgendas'), ('spr_GetCompanySecretary'), ('spr_GetMeetingMemberByMeetingIdMemberTypeId')) o(Name);

-- 21. BMMS-Fix-MemberTypes-Step21.sql (re-running step 2, 3, 15 or 18 replaces some of these)
INSERT INTO @M
SELECT 21, o.Name + ' (MemberTypes-Step21)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MemberTypes-Step21%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetMemberType'), ('spr_GetMemberTypeByMemberTypeId'), ('spr_GetMemberTypeForTagging'), ('spr_AddEditMemberType'),
             ('spr_DeleteMemberTypeByMemberTypeId'), ('spr_AddEditCommitteeMember'), ('spr_AddEditMeetingMember'),
             ('spr_sys_ResetDatabase')) o(Name);
DECLARE @ReservedWrong INT = -1;
IF (COL_LENGTH('dbo.Member_Type', 'IsReserved') IS NOT NULL AND COL_LENGTH('dbo.Member_Type', 'MemberScope') IS NOT NULL)
    EXEC sp_executesql N'SELECT @n = COUNT(*) FROM dbo.Member_Type WHERE MemberTypeId IN (2, 3, 6) AND (IsReserved <> 1 OR MemberScope <> ''M'' OR StatusId <> 1)',
         N'@n INT OUTPUT', @n = @ReservedWrong OUTPUT;
INSERT INTO @M VALUES
(21, 'Member_Type.IsReserved NOT NULL', CASE WHEN EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Member_Type') AND name = 'IsReserved' AND is_nullable = 0) THEN 1 ELSE 0 END),
(21, 'Member_Type.MemberScope NOT NULL', CASE WHEN EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Member_Type') AND name = 'MemberScope' AND is_nullable = 0) THEN 1 ELSE 0 END),
(21, 'CK_Member_Type_MemberScope', CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.Member_Type') AND name = 'CK_Member_Type_MemberScope') THEN 1 ELSE 0 END),
(21, 'CK_Member_Type_Reserved', CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.Member_Type') AND name = 'CK_Member_Type_Reserved') THEN 1 ELSE 0 END),
(21, 'UX_Member_Type_Code', CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Member_Type') AND name = 'UX_Member_Type_Code' AND is_unique = 1) THEN 1 ELSE 0 END),
(21, 'UX_Member_Type_Name', CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Member_Type') AND name = 'UX_Member_Type_Name' AND is_unique = 1) THEN 1 ELSE 0 END),
(21, 'Types 2, 3, 6 (where present) reserved, meeting, active'
     + CASE WHEN @ReservedWrong > 0 THEN ' (' + CAST(@ReservedWrong AS VARCHAR(12)) + ' not)' ELSE '' END, CASE WHEN @ReservedWrong = 0 THEN 1 ELSE 0 END);

-- 22. BMMS-Fix-MinutesGating-Step22.sql (replaces nothing)
INSERT INTO @M
SELECT 22, o.Name + ' (MinutesGating-Step22)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MinutesGating-Step22%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetMinutesReportMeetings'), ('spr_GetMinutesReport')) o(Name);

-- 23. BMMS-Fix-WorkflowOrder-Step23.sql, installed after step 28 (re-running step 6, 8, 12, 15, 16, 17 or 18 replaces
--     one of its procedures)
INSERT INTO @M
SELECT 23, o.Name + ' (WorkflowOrder-Step23)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%WorkflowOrder-Step23%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_WorkflowState'), ('spr_GetMeetingWorkflowState'), ('spr_UpdateAttendance'), ('spr_UpdateMeetingChairman'),
             ('spr_UpdateAgendaShortText'), ('spr_UpdateMinutes'), ('spr_MinutesFinalizeByMeetingId')) o(Name);
DECLARE @WorkflowFromRows INT = 0;
IF (OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL)
    EXEC sp_executesql N'SELECT @n = COUNT(*) FROM dbo.App_Setting WHERE SettingCode = ''WorkflowOrderFrom''',
         N'@n INT OUTPUT', @n = @WorkflowFromRows OUTPUT;
INSERT INTO @M VALUES
(23, 'Setting WorkflowOrderFrom', CASE WHEN @WorkflowFromRows = 1 THEN 1 ELSE 0 END);

-- 24. BMMS-Fix-MeetingDates-Step24.sql (re-running step 16, 17 or 18 replaces spr_AddEditMeeting)
INSERT INTO @M VALUES
(24, 'spr_AddEditMeeting (MeetingDates-Step24)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditMeeting')), '') LIKE '%MeetingDates-Step24%' THEN 1 ELSE 0 END);

-- 29. BMMS-Fix-ResetDatabase-Step29.sql, installed last (re-running step 3, 18 or 21 replaces spr_sys_ResetDatabase)
INSERT INTO @M VALUES
(29, 'spr_sys_ResetDatabase (ResetSafe-Step29)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%ResetSafe-Step29%' THEN 1 ELSE 0 END),
(29, 'spr_sys_ResetDatabase (DefaultPassword-Step29)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%DefaultPassword-Step29%' THEN 1 ELSE 0 END),
(29, 'spr_sys_ResetDatabase has @ConfirmDatabaseName', CASE WHEN EXISTS (SELECT 1 FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_sys_ResetDatabase') AND name = '@ConfirmDatabaseName') THEN 1 ELSE 0 END);

-- 30. BMMS-Fix-SmtpDefault-Step30.sql, installed last (re-running step 3, 18, 21 or 29 replaces spr_sys_ResetDatabase)
INSERT INTO @M VALUES
(30, 'spr_sys_ResetDatabase (SmtpDefault-Step30)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%SmtpDefault-Step30%' THEN 1 ELSE 0 END),
(30, 'spr_sys_SetSmtpDefault (SmtpDefault-Step30)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_SetSmtpDefault')), '') LIKE '%SmtpDefault-Step30%' THEN 1 ELSE 0 END),
(30, 'spr_UpdateSMTPMaster (SmtpDefault-Step30)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') LIKE '%SmtpDefault-Step30%' THEN 1 ELSE 0 END);

-- 31. BMMS-Fix-UnicodeText-Step31.sql, installed last (re-running step 6, 15, 16, 17, 18, 20 or 23 replaces one of its procedures)
INSERT INTO @M
SELECT 31, o.Name + ' (UnicodeText-Step31)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%UnicodeText-Step31%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditAgenda'), ('spr_UpdateAgendaByAgendaId'), ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController'),
             ('spr_UpdateAgendaShortText'), ('spr_UpdateMinutes'), ('spr_UpdateActionItem')) o(Name);
DECLARE @UnicodeColumns INT = (SELECT COUNT(*) FROM sys.columns sc JOIN sys.types t ON t.user_type_id = sc.user_type_id
    WHERE t.name = 'nvarchar' AND sc.max_length = -1
    AND ((sc.object_id = OBJECT_ID('dbo.Agenda') AND sc.name IN ('ShortText', 'AgendaText', 'AgendaTextPath', 'ProposedResolution', 'FilePath', 'MgrComments', 'ControllerComments'))
      OR (sc.object_id = OBJECT_ID('dbo.Minutes') AND sc.name IN ('Directions', 'ActualResolution'))
      OR (sc.object_id = OBJECT_ID('dbo.Action_Item') AND sc.name IN ('Directions', 'ActionText'))
      OR (sc.object_id = OBJECT_ID('dbo.Audit_Trail_Master') AND sc.name IN ('Old_Value', 'New_Value'))));
INSERT INTO @M VALUES
(31, '13 text columns NVARCHAR(MAX)' + CASE WHEN @UnicodeColumns <> 13 THEN ' (' + CAST(@UnicodeColumns AS VARCHAR(12)) + ' are)' ELSE '' END, CASE WHEN @UnicodeColumns = 13 THEN 1 ELSE 0 END);

-- 33. BMMS-Fix-ManagerDepartment-Step33.sql, installed after step D1; no earlier script contains either procedure
INSERT INTO @M VALUES
(33, 'spr_GetAgendaByMeetingIdDeptId (ManagerDepartment-Step33)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetAgendaByMeetingIdDeptId')), '') LIKE '%ManagerDepartment-Step33%' THEN 1 ELSE 0 END),
(33, 'spr_GetAgendaByMeetingId (ManagerDepartment-Step33)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetAgendaByMeetingId')), '') LIKE '%ManagerDepartment-Step33%' THEN 1 ELSE 0 END);

-- 34. BMMS-Fix-LoginName-Step34.sql, installed after step 33 (re-running step 1 replaces spr_RecordLoginByUserId)
INSERT INTO @M VALUES
(34, 'Audit_Trial_Login.Login_Name', CASE WHEN COL_LENGTH('dbo.Audit_Trial_Login', 'Login_Name') IS NOT NULL THEN 1 ELSE 0 END),
(34, 'spr_RecordLoginByUserId (LoginName-Step34)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_RecordLoginByUserId')), '') LIKE '%LoginName-Step34%' THEN 1 ELSE 0 END);

-- 35. BMMS-Fix-CommentAuthor-Step35.sql, installed after step 34 (re-running step 16, 17, 18, 20 or 31 replaces one of its procedures)
INSERT INTO @M
SELECT 35, o.Name + ' (CommentAuthor-Step35)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%CommentAuthor-Step35%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_UpdateAgendaByAgendaId'), ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController')) o(Name);

-- 36. BMMS-Fix-AlertRefresh-Step36.sql, installed after step 35 (re-running step 16, 17, 18, 20, 31 or 35 replaces one of its procedures)
INSERT INTO @M
SELECT 36, o.Name + ' (AlertRefresh-Step36)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%AlertRefresh-Step36%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController')) o(Name);

-- 37. BMMS-Fix-UpdateMail-Step37.sql, installed after step 36 (re-running step 16, 17, 18, 20, 31, 35 or 36 replaces one of its procedures)
INSERT INTO @M
SELECT 37, o.Name + ' (UpdateMail-Step37)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%UpdateMail-Step37%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController'), ('spr_GetAgendaUpdateMailId')) o(Name);
DECLARE @SenderRow INT = 0;
IF (OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL)
    EXEC sp_executesql N'SELECT @n = COUNT(*) FROM dbo.App_Setting WHERE SettingCode = ''MailSenderUserId''', N'@n INT OUTPUT', @n = @SenderRow OUTPUT;
INSERT INTO @M VALUES (37, 'App_Setting MailSenderUserId', CASE WHEN @SenderRow > 0 THEN 1 ELSE 0 END);

-- 38. BMMS-Fix-MinutesDueDate-Step38.sql, installed after step 31 (re-running step 6, 16, 17, 18, 23 or 31 replaces spr_UpdateMinutes)
INSERT INTO @M VALUES
(38, 'spr_UpdateMinutes (MinutesDueDate-Step38)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') LIKE '%MinutesDueDate-Step38%' THEN 1 ELSE 0 END),
(38, 'spr_UpdateMinutes (DueDateKeep-Step38, step UN6a1)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') LIKE '%DueDateKeep-Step38%' THEN 1 ELSE 0 END);

-- 39. BMMS-Fix-UserHistory-Step39.sql, installed after step 38 (re-running step 2, 3, 6, 10, 13, 18, 21, 29 or 30 replaces one of its procedures)
INSERT INTO @M
SELECT 39, o.Name + ' (UserHistory-Step39)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%UserHistory-Step39%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_ManagerReleaseRefusal'), ('spr_AddEditUser'), ('spr_SetUserStatusByUserId'), ('spr_DeleteUserByUserId'),
             ('spr_DeleteDepartmentByDeptId'), ('spr_sys_ResetDatabase'), ('spr_GetUserDepartmentMap'), ('spr_SetDepartmentManagerRule')) o(Name);
DECLARE @DeptRuleRow INT = 0;
IF (OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL)
    EXEC sp_executesql N'SELECT @n = COUNT(*) FROM dbo.App_Setting WHERE SettingCode = ''DeptNoManagerAction''', N'@n INT OUTPUT', @n = @DeptRuleRow OUTPUT;
INSERT INTO @M VALUES
(39, 'User_Role table', CASE WHEN OBJECT_ID('dbo.User_Role', 'U') IS NOT NULL THEN 1 ELSE 0 END),
(39, 'User_Department table', CASE WHEN OBJECT_ID('dbo.User_Department', 'U') IS NOT NULL THEN 1 ELSE 0 END),
(39, 'App_Setting DeptNoManagerAction', CASE WHEN @DeptRuleRow > 0 THEN 1 ELSE 0 END);

-- 40. BMMS-Fix-RoleAccess-Step40.sql, installed after step 39 (re-running step 13, 14, 18 or 21 replaces one of its objects)
INSERT INTO @M
SELECT 40, o.Name + ' (RoleAccess-Step40)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%RoleAccess-Step40%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_UserChangeRefusal'), ('spr_AddEditMemberType'), ('spr_DeleteMemberTypeByMemberTypeId')) o(Name);

-- 41. BMMS-Fix-ReportAccess-Step41.sql, installed after step 40 (three new procedures; nothing is replaced)
INSERT INTO @M
SELECT 41, o.Name + ' (ReportAccess-Step41)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ReportAccess-Step41%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetMinutesReportMeetingsAllStatus'), ('spr_GetMinutesReportAllStatus'), ('spr_GetFollowupReportForManagement')) o(Name);

-- 42. BMMS-Fix-DashboardMeetings-Step42.sql, installed after step 41 (five new objects; nothing is replaced)
INSERT INTO @M
SELECT 42, o.Name + ' (DashboardMeetings-Step42)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%DashboardMeetings-Step42%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_MeetingDashboardState'), ('fn_UserDepartmentScope'), ('fn_AgendaStatusGroup'), ('spr_GetDashboardMeetings'), ('spr_GetDashboardDepartments')) o(Name);

-- 43. BMMS-Fix-DashboardAlerts-Step43.sql, installed after step 42 (eight new objects; spr_GetAlertMailId and spr_GetAgendaUpdateMailId replaced)
INSERT INTO @M
SELECT 43, o.Name + ' (DashboardAlerts-Step43)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%DashboardAlerts-Step43%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_DashboardAlerts'), ('spr_GetDashboardAlerts'), ('spr_GetAlertCount'), ('spr_RemoveAlertForUser'), ('spr_GetDashboardActionItems'),
             ('fn_DashboardActionItems'), ('spr_OpenDashboardActionItem'), ('spr_SaveDashboardActionText'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaUpdateMailId')) o(Name);

-- 44. BMMS-Fix-AgendaWaitingFor-Step44.sql, installed after step 43 (three new objects; spr_UpdateAgendaByAgendaId and spr_GetDashboardMeetings replaced)
INSERT INTO @M
SELECT 44, o.Name + ' (AgendaWaitingFor-Step44)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%AgendaWaitingFor-Step44%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_AgendaWaitingFor'), ('spr_GetAgendaApprovalState'), ('spr_GetDashboardApprovals'),
             ('spr_UpdateAgendaByAgendaId'), ('spr_GetDashboardMeetings')) o(Name);

-- 45. BMMS-Fix-DashboardSummary-Step45.sql, installed after step 44 (two new objects; spr_GetDashboardMeetings,
-- spr_GetDashboardApprovals and spr_GetDashboardActionItems replaced)
INSERT INTO @M
SELECT 45, o.Name + ' (DashboardSummary-Step45)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%DashboardSummary-Step45%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_DashboardCommitteeFilter'), ('spr_GetDashboardSummary'), ('spr_GetDashboardMeetings'),
             ('spr_GetDashboardApprovals'), ('spr_GetDashboardActionItems')) o(Name);

-- 46. BMMS-Fix-FollowupSave-Step46.sql, installed after step 45 (two new procedures; nothing is replaced)
INSERT INTO @M
SELECT 46, o.Name + ' (FollowupSave-Step46)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%FollowupSave-Step46%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_SaveFollowupActionText'), ('spr_SaveFollowupConfirmed')) o(Name);

-- 47. BMMS-Fix-FollowupFinal-Step47.sql, installed after step 46 (one table and two procedures new; spr_SaveFollowupActionText,
-- spr_SaveFollowupConfirmed (step 46) and spr_DeleteUserByUserId (step 39) replaced)
INSERT INTO @M
SELECT 47, o.Name + ' (FollowupFinal-Step47)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%FollowupFinal-Step47%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_SaveFollowupActionText'), ('spr_SaveFollowupConfirmed'), ('spr_ReopenFollowup'), ('spr_GetFollowupList'),
             ('spr_DeleteUserByUserId')) o(Name);
INSERT INTO @M VALUES
(47, 'Action_Item_Status_History (table, FollowupFinal-Step47)', CASE WHEN OBJECT_ID('dbo.Action_Item_Status_History', 'U') IS NOT NULL THEN 1 ELSE 0 END);

-- 48. BMMS-Fix-DashboardFollowupFinal-Step48.sql, installed after step 47 (one new function; fn_DashboardActionItems,
-- spr_GetDashboardActionItems, spr_OpenDashboardActionItem and spr_SaveDashboardActionText replaced)
INSERT INTO @M
SELECT 48, o.Name + ' (DashboardFollowupFinal-Step48)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%DashboardFollowupFinal-Step48%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_DashboardActionItemScope'), ('fn_DashboardActionItems'), ('spr_GetDashboardActionItems'),
             ('spr_OpenDashboardActionItem'), ('spr_SaveDashboardActionText')) o(Name);

-- 49. BMMS-Fix-FollowupReports-Step49.sql, installed after step 48 (three new objects; spr_GetFollowupList and
-- spr_ReopenFollowup of step 47 replaced)
INSERT INTO @M
SELECT 49, o.Name + ' (FollowupReports-Step49)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%FollowupReports-Step49%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_FollowupStatusLatest'), ('spr_GetFollowupReport'), ('spr_GetFollowupByDepartmentReport'),
             ('spr_GetFollowupList'), ('spr_ReopenFollowup')) o(Name);

-- 50. BMMS-Fix-Indexes-Step50.sql, installed after step 49 (three nonclustered indexes; no procedure text). One marker per
-- index: present when the index of that name on that table has exactly these key columns (in order) and included columns
INSERT INTO @M
SELECT 50, w.IndexName + ' on ' + w.TableName + ' (' + w.Keys + ')' + CASE WHEN w.Incl = '' THEN '' ELSE ' INCLUDE (' + w.Incl + ')' END
           + ' (Indexes-Step50)',
       CASE WHEN EXISTS (
           SELECT 1 FROM sys.indexes i
           WHERE i.object_id = OBJECT_ID('dbo.' + w.TableName) AND i.name COLLATE DATABASE_DEFAULT = w.IndexName
             AND i.type_desc = 'NONCLUSTERED' AND i.is_unique = 0 AND i.has_filter = 0 AND i.is_disabled = 0
             AND ISNULL(STUFF((SELECT ', ' + c.name + CASE WHEN ic.is_descending_key = 1 THEN ' DESC' ELSE '' END
                               FROM sys.index_columns ic JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                               WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.key_ordinal > 0
                               ORDER BY ic.key_ordinal FOR XML PATH('')), 1, 2, ''), '') COLLATE DATABASE_DEFAULT = w.Keys
             AND ISNULL(STUFF((SELECT ', ' + c.name
                               FROM sys.index_columns ic JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                               WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.is_included_column = 1
                               ORDER BY ic.index_column_id FOR XML PATH('')), 1, 2, ''), '') COLLATE DATABASE_DEFAULT = w.Incl)
       THEN 1 ELSE 0 END
FROM (VALUES ('IX_Alert_User_Map_UserId_StatusId', 'Alert_User_Map', 'UserId, StatusId', 'ReadStatus, AlertId'),
             ('IX_Alert_Master_SourceType_SourceTypeId', 'Alert_Master', 'SourceType, SourceTypeId', ''),
             ('IX_Agenda_MeetingId', 'Agenda', 'MeetingId', 'DepartmentId, AgendaStatusCode')) w(IndexName, TableName, Keys, Incl);

-- 51. BMMS-Fix-SessionCheck-Step51.sql, installed after step 50 (one new read-only procedure; nothing is replaced)
INSERT INTO @M VALUES
(51, 'spr_GetUserAccessState (SessionCheck-Step51)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetUserAccessState')), '') LIKE '%SessionCheck-Step51%' THEN 1 ELSE 0 END);

-- 52. BMMS-Fix-ManagerRelease-Step52.sql, installed after step 51 (four objects of steps 39 and 44 replaced; nothing new)
INSERT INTO @M
SELECT 52, o.Name + ' (ManagerRelease-Step52)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ManagerRelease-Step52%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_ManagerReleaseRefusal'), ('spr_UpdateAgendaByAgendaId'), ('spr_AddEditUser'), ('spr_SetUserStatusByUserId')) o(Name);

-- 53. BMMS-Fix-DepartmentApprovers-Step53.sql, installed after step 52 (two new objects, 18 replaced, the handled columns)
INSERT INTO @M
SELECT 53, o.Name + ' (DepartmentApprovers-Step53)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%DepartmentApprovers-Step53%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_DepartmentManagers'), ('spr_SetManagerAlertRows'), ('fn_AgendaRoute'), ('fn_AgendaWaitingFor'),
             ('fn_ManagerReleaseRefusal'), ('fn_DashboardAlerts'), ('spr_GetDashboardAlerts'), ('spr_GetAlertCount'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaUpdateMailId'), ('spr_GetAgendaCreationMailId'), ('spr_RerouteWaitingAgendas'),
             ('spr_AddEditCommittee'), ('spr_AddEditMeeting'), ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'),
             ('spr_AddEditAgendaByController'), ('spr_UpdateAgendaByAgendaId'), ('spr_AddEditUser'), ('spr_SetUserStatusByUserId')) o(Name);
INSERT INTO @M VALUES
(53, 'Alert_User_Map.HandledReason and Agenda.RouteNote (DepartmentApprovers-Step53)',
 CASE WHEN COL_LENGTH('dbo.Alert_User_Map', 'HandledReason') IS NOT NULL AND COL_LENGTH('dbo.Agenda', 'RouteNote') IS NOT NULL THEN 1 ELSE 0 END);

-- 54. BMMS-Fix-ManagerScope-Step54.sql, installed after step 53 (seven new objects, three replaced)
INSERT INTO @M
SELECT 54, o.Name + ' (ManagerScope-Step54)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ManagerScope-Step54%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_ManagerDepartments'), ('fn_ReportingPersonAllowed'), ('spr_GetManagerDepartments'), ('spr_GetReportingPersonList'),
             ('spr_GetAgendaReport'), ('spr_GetMinutesReportByUser'), ('spr_GetReportSubjectNos'),
             ('spr_GetAgendaByMeetingIdDeptId'), ('spr_AddEditAgendaByManager'), ('spr_AddEditUser')) o(Name);

-- 55. BMMS-Fix-InactiveUsers-Step55.sql, installed after step 54 (three new objects, three replaced)
INSERT INTO @M
SELECT 55, o.Name + ' (InactiveUsers-Step55)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%InactiveUsers-Step55%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_FunctionalUsers'), ('spr_GetMeetingCommitteeMailId'), ('spr_GetResetPasswordMail'),
             ('spr_AddEditMeeting'), ('spr_AddEditCommittee'), ('spr_MinutesFinalizeByMeetingId')) o(Name);

-- 56. BMMS-Fix-GovernanceLog-Step56.sql, installed after step 55 (the log table, 19 new objects, seven replaced)
INSERT INTO @M
SELECT 56, o.Name + ' (GovernanceLog-Step56)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%GovernanceLog-Step56%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_GovernanceHistoryStart'), ('fn_UserRoleOn'), ('fn_UserDepartmentsOn'), ('fn_DepartmentManagersOn'),
             ('fn_ReportingPersonOn'), ('fn_SettingOn'), ('fn_DepartmentActiveOn'), ('fn_GovernanceRoleHolders'),
             ('fn_GovernanceMatrixPeople'), ('fn_GovernanceRefusal'), ('fn_GovernanceDeptList'), ('fn_GovernanceUserSummary'),
             ('spr_WriteGovernanceChange'), ('spr_WriteGovernanceUserChanges'), ('spr_GetGovernanceMatrix'),
             ('spr_GetGovernanceSettings'), ('spr_GetGovernanceDepartments'), ('spr_GetGovernanceChangeLog'),
             ('spr_GetGovernanceLogUsers'), ('spr_AddEditUser'), ('spr_SetUserStatusByUserId'), ('spr_DeleteUserByUserId'),
             ('spr_AddEditDepartment'), ('spr_SetDepartmentManagerRule'), ('spr_SetAppSetting'), ('spr_sys_ResetDatabase')) o(Name);
INSERT INTO @M VALUES
(56, 'Governance_Change_Log, its key to Users and the setting GovernanceLogFrom (GovernanceLog-Step56)',
 CASE WHEN OBJECT_ID('dbo.Governance_Change_Log', 'U') IS NOT NULL AND OBJECT_ID('dbo.FK_Governance_Change_Log_ChangedBy', 'F') IS NOT NULL
           AND EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'GovernanceLogFrom') THEN 1 ELSE 0 END);

-- 57. BMMS-Fix-DatabaseLocal-Step57.sql, installed after step 56 (two replaced; no reference to another database)
INSERT INTO @M
SELECT 57, o.Name + ' (DatabaseLocal-Step57)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%DatabaseLocal-Step57%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_SetOrganisationSettings'), ('spr_AddEditMemberType')) o(Name);
INSERT INTO @M VALUES
(57, 'No procedure, function, view or trigger names another database or server (the x.n.value row of spr_SaveFollowupConfirmed left out)',
 CASE WHEN EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d
                   WHERE (d.referenced_database_name IS NOT NULL OR d.referenced_server_name IS NOT NULL)
                     AND NOT (d.referencing_id = OBJECT_ID('dbo.spr_SaveFollowupConfirmed')
                              AND d.referenced_server_name IS NULL
                              AND d.referenced_database_name = 'x'
                              AND d.referenced_schema_name = 'n'
                              AND d.referenced_entity_name = 'value')) THEN 0 ELSE 1 END);

-- 58. BMMS-Fix-ConfirmedDecision-Step58.sql, installed after steps 38 and 47 (one replaced, one new)
INSERT INTO @M
SELECT 58, o.Name + ' (ConfirmedDecision-Step58)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ConfirmedDecision-Step58%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_UpdateMinutes'), ('spr_GetConfirmedFollowupMinutes')) o(Name);

-- 59. BMMS-Fix-ManagerNewItem-Step59.sql, installed after step 58 (four replaced, one new; the column and the alert type)
INSERT INTO @M
SELECT 59, o.Name + ' (ManagerNewItem-Step59)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ManagerNewItem-Step59%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController'), ('fn_DashboardAlerts'), ('spr_sys_ResetDatabase'),
             ('spr_GetManagerItemCreationMailId')) o(Name);
INSERT INTO @M VALUES
(59, 'Alert_User_Map.RowAlertTypeCode, its check and key, and the alert type AMN (ManagerNewItem-Step59)',
 CASE WHEN COL_LENGTH('dbo.Alert_User_Map', 'RowAlertTypeCode') IS NOT NULL
           AND OBJECT_ID('dbo.CK_Alert_User_Map_RowAlertTypeCode', 'C') IS NOT NULL
           AND OBJECT_ID('dbo.FK_Alert_User_Map_RowAlertType', 'F') IS NOT NULL
           AND EXISTS (SELECT 1 FROM dbo.Alert_Type WHERE AlertTypeCode = 'AMN') THEN 1 ELSE 0 END);

-- 60. BMMS-Fix-LogRetention-Step60.sql, installed after step 59 (one new procedure; the setting row)
DECLARE @LR60Row INT = 0;
IF (OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL)
    EXEC sp_executesql N'
        SELECT @r = COUNT(*) FROM dbo.App_Setting
        WHERE SettingCode = ''LogRetentionDays''
          AND CASE WHEN LEN(SettingValue) BETWEEN 2 AND 3 AND SettingValue NOT LIKE ''%[^0-9]%''
                   THEN CAST(SettingValue AS INT) ELSE 0 END BETWEEN 30 AND 730;',
        N'@r INT OUTPUT', @r = @LR60Row OUTPUT;
INSERT INTO @M VALUES
(60, 'spr_SetLogRetentionDays (LogRetention-Step60)',
 CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetLogRetentionDays')), '') LIKE '%LogRetention-Step60%' THEN 1 ELSE 0 END),
(60, 'App_Setting row LogRetentionDays, a whole number from 30 to 730 (LogRetention-Step60)', CASE WHEN @LR60Row = 1 THEN 1 ELSE 0 END);

-- 61. BMMS-Fix-DefaultLogins-Step61.sql, installed after step 60 (spr_sys_ResetDatabase replaced)
INSERT INTO @M VALUES
(61, 'spr_sys_ResetDatabase (DefaultLogins-Step61)',
 CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%DefaultLogins-Step61%' THEN 1 ELSE 0 END);

-- 62. BMMS-Fix-RoleExecutive-Step62.sql, installed after step 61 (seven objects replaced; the Roles row of RoleId 6)
INSERT INTO @M
SELECT 62, o.Name + ' (RoleExecutive-Step62)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%RoleExecutive-Step62%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetDashboardMeetings'), ('spr_GetFollowupList'), ('spr_sys_ResetDatabase'), ('spr_GetDashboardSummary'),
             ('spr_GetDashboardActionItems'), ('spr_OpenDashboardActionItem'), ('fn_DashboardActionItemScope')) o(Name);
INSERT INTO @M VALUES
(62, 'Roles row RoleId 6: code executive, name Executive (RoleExecutive-Step62)',
 CASE WHEN EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleId = 6 AND RoleCode = 'executive' AND RoleName = 'Executive') THEN 1 ELSE 0 END);

-- 63. BMMS-Fix-SignIn-Step63.sql, installed after step 62 (six procedures replaced, three new; four Users columns, an index, a table)
INSERT INTO @M
SELECT 63, o.Name + ' (SignIn-Step63)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%SignIn-Step63%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetUserByLoginName'), ('spr_RecordLoginByUserId'), ('spr_GetUserAccessState'), ('spr_ResetPasswordByUserId'),
             ('spr_AddEditUser'), ('spr_sys_ResetDatabase'), ('spr_RecordSignInFailure'), ('spr_SetMustChangePassword'),
             ('spr_sys_UnlockUser')) o(Name);
INSERT INTO @M
SELECT 63, 'Users.' + c.Name + ' (SignIn-Step63)', CASE WHEN COL_LENGTH('dbo.Users', c.Name) IS NOT NULL THEN 1 ELSE 0 END
FROM (VALUES ('MustChangePassword'), ('FailedSignInCount'), ('LockedUntil'), ('SignInStamp')) c(Name);
INSERT INTO @M VALUES
(63, 'Unique index UX_Users_LoginName (SignIn-Step63)',
 CASE WHEN INDEXPROPERTY(OBJECT_ID('dbo.Users'), 'UX_Users_LoginName', 'IsUnique') = 1 THEN 1 ELSE 0 END),
(63, 'Table Sign_In_Failure (SignIn-Step63)', CASE WHEN OBJECT_ID('dbo.Sign_In_Failure', 'U') IS NOT NULL THEN 1 ELSE 0 END);

-- 64. BMMS-Fix-SmtpTls-Step64.sql, installed after step 63 (one column, spr_UpdateSMTPMaster replaced; step 30 re-run replaces it)
INSERT INTO @M VALUES
(64, 'spr_UpdateSMTPMaster (SmtpTls-Step64)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') LIKE '%SmtpTls-Step64%' THEN 1 ELSE 0 END),
(64, 'SMTP_Master.EnableSsl (SmtpTls-Step64)', CASE WHEN COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NOT NULL THEN 1 ELSE 0 END);

-- 65. BMMS-Fix-ActingUser-Step65.sql, installed after step 64 (16 procedures replaced, 4 new objects, one setting row)
INSERT INTO @M
SELECT 65, o.Name + ' (ActingUser-Step65)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ActingUser-Step65%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AgendaFinalizeByMeetingId'), ('spr_UpdateMinutes'), ('spr_MinutesFinalizeByMeetingId'), ('spr_MinutesConfirmByMeetingId'),
             ('spr_UpdateAgendaShortText'), ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'),
             ('spr_DeleteMeetingMemberByMeetingMemberId'), ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'),
             ('spr_GetAgendaByMeetingIdDeptId'), ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController'),
             ('spr_DeleteAgendaByAgendaId'), ('fn_BusinessToday'), ('spr_GetBusinessToday'), ('fn_ActingUserRefusal'),
             ('fn_AgendaItemRefusal')) o(Name);
DECLARE @BT65Row INT = 0;
IF (OBJECT_ID('dbo.App_Setting', 'U') IS NOT NULL)
    EXEC sp_executesql N'SELECT @r = COUNT(*) FROM dbo.App_Setting WHERE SettingCode = ''BusinessUtcOffsetMinutes'';',
        N'@r INT OUTPUT', @r = @BT65Row OUTPUT;
INSERT INTO @M VALUES
(65, 'App_Setting row BusinessUtcOffsetMinutes (ActingUser-Step65)', CASE WHEN @BT65Row = 1 THEN 1 ELSE 0 END);

-- 66. BMMS-Fix-MastersActingUser-Step66.sql, installed after step 65 (14 procedures replaced)
INSERT INTO @M
SELECT 66, o.Name + ' (MastersActingUser-Step66)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersActingUser-Step66%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'), ('spr_AddEditDesignation'),
             ('spr_DeleteDesignationByDesignationId'), ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'),
             ('spr_AddEditDecisionType'), ('spr_DeleteDecisionTypeByDecisionTypeId'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_UpdateSMTPMaster')) o(Name);

-- 67. BMMS-Fix-ControllerMasters-Step67.sql, installed after step 66 (13 procedures replaced: Controller only)
INSERT INTO @M
SELECT 67, o.Name + ' (ControllerMasters-Step67)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ControllerMasters-Step67%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'),
             ('spr_DeleteMeetingMemberByMeetingMemberId'), ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'),
             ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'),
             ('spr_GetMeetingCommitteeMailId')) o(Name);

-- 68. BMMS-Fix-MastersInUse-Step68.sql, installed after step 67 (7 list procedures replaced, 2 new; no earlier script holds them)
INSERT INTO @M
SELECT 68, o.Name + ' (MastersInUse-Step68)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersInUse-Step68%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetDepartment'), ('spr_GetDesignation'), ('spr_GetSubjectType'), ('spr_GetDecisionType'), ('spr_GetMember'),
             ('spr_GetCommittee'), ('spr_GetMeetingMemberByMeetingId'), ('spr_GetCommitteeMemberForUnTag'),
             ('spr_GetMeetingListForMaster')) o(Name);

-- 69. BMMS-Fix-ProcedureSweep-Step69.sql, installed after step 68 (10 procedures replaced: the acting user checked)
INSERT INTO @M
SELECT 69, o.Name + ' (ProcedureSweep-Step69)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ProcedureSweep-Step69%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId'), ('spr_UpdateAlertByMeetingId'), ('spr_AddEditAuditTrailSqlBackup'),
             ('spr_UpdateAlertByUserId'), ('spr_RemoveAlertForUser'), ('spr_SaveSendMail'), ('spr_GetAuditTrailMasterByUserId'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaCreationMailId'), ('spr_GetAgendaUpdateMailId')) o(Name);

-- 70. BMMS-Fix-AppRights-Step70.sql, installed after step 69 (no procedure changed: the rights of bmms_app are checked)
DECLARE @App70 INT = DATABASE_PRINCIPAL_ID(N'bmms_app');
-- The 7 SSMS diagram procedures count where they exist: a copy made by BACPAC (SSMS "Deploy Database to Microsoft Azure
-- SQL Database") has none of them; the other 19 must all be there and denied.
DECLARE @L70 TABLE (Name SYSNAME PRIMARY KEY);
INSERT INTO @L70 VALUES ('GetCommitteeMemberByMeetingId'), ('sp_alterdiagram'), ('sp_creatediagram'), ('sp_dropdiagram'),
    ('sp_helpdiagramdefinition'), ('sp_helpdiagrams'), ('sp_renamediagram'), ('sp_upgraddiagrams'),
    ('spr_GetActionItemByActionItemIdUserId'), ('spr_GetActionItemByMeetingIdDeptId'), ('spr_GetActionItemByUserId'),
    ('spr_GetAlertByUserId'), ('spr_GetFollowupReportForManagement'), ('spr_GetMgrControllerByDeptId'), ('spr_GetMinutesReport'),
    ('spr_GetScheduleMeet'), ('spr_GetUserStatusByUserId'), ('spr_LockUserByUserId'), ('spr_RerouteWaitingAgendas'),
    ('spr_UpdateActionItem'), ('spr_UpdateActionItemByUserId'), ('spr_UpdateAlertByAlertUserId'), ('spr_UpdateSubjectNoByAgendaId'),
    ('spr_GetAgendaApprovedByMeetingId'), ('spr_GetAgendaBySubjectNo'), ('spr_GetMinutesByMeetingNoFromTo');
DELETE FROM @L70 WHERE Name LIKE 'sp[_]%diagram%' AND OBJECT_ID('dbo.' + QUOTENAME(Name), 'P') IS NULL;
DECLARE @Want70 INT = (SELECT COUNT(*) FROM @L70);
DECLARE @Deny70 INT = (SELECT COUNT(*)
                       FROM @L70 l
                       JOIN sys.database_permissions p ON p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') AND p.minor_id = 0
                       WHERE p.grantee_principal_id = @App70 AND p.permission_name = 'EXECUTE' AND p.state = 'D');
-- Nothing else that reaches tables: no role but db_backupoperator, no grant but CONNECT, EXECUTE on schema dbo and EXECUTE on
-- spr_GetDashboardApprovals (step 44), and no data right of public on the database, the schema dbo or an object in it
DECLARE @Wider70 INT = CASE WHEN EXISTS (SELECT 1 FROM sys.database_role_members m JOIN sys.database_principals r ON r.principal_id = m.role_principal_id
                                         WHERE m.member_principal_id = @App70 AND r.name <> N'db_backupoperator')
                              OR EXISTS (SELECT 1 FROM sys.database_permissions p
                                         WHERE p.grantee_principal_id = @App70 AND p.state IN ('G', 'W')
                                           AND NOT (p.class = 0 AND p.permission_name = 'CONNECT')
                                           AND NOT (p.class = 3 AND p.major_id = SCHEMA_ID('dbo') AND p.permission_name = 'EXECUTE')
                                           AND NOT (p.class = 1 AND p.minor_id = 0 AND p.major_id = ISNULL(OBJECT_ID('dbo.spr_GetDashboardApprovals', 'P'), -1) AND p.permission_name = 'EXECUTE'))
                              OR EXISTS (SELECT 1 FROM sys.database_permissions p WHERE p.grantee_principal_id = 0 AND p.state IN ('G', 'W')
                                           AND p.permission_name IN ('SELECT', 'INSERT', 'UPDATE', 'DELETE', 'ALTER', 'CONTROL', 'TAKE OWNERSHIP', 'REFERENCES')
                                           AND (p.class = 0 OR (p.class = 3 AND p.major_id = SCHEMA_ID('dbo'))
                                                OR (p.class = 1 AND OBJECT_SCHEMA_NAME(p.major_id) = 'dbo' AND OBJECTPROPERTY(p.major_id, 'IsMSShipped') = 0)))
                            THEN 1 ELSE 0 END;
INSERT INTO @M VALUES
(70, 'marker: database extended property BMMS-Step70 = AppRights-Step70',
     CASE WHEN EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70' AND CAST(value AS NVARCHAR(100)) = N'AppRights-Step70') THEN 1 ELSE 0 END),
(70, 'bmms_app exists and is not in db_datareader', CASE WHEN @App70 IS NOT NULL AND IS_ROLEMEMBER(N'db_datareader', N'bmms_app') = 0 THEN 1 ELSE 0 END),
(70, 'bmms_app exists and is not in db_datawriter', CASE WHEN @App70 IS NOT NULL AND IS_ROLEMEMBER(N'db_datawriter', N'bmms_app') = 0 THEN 1 ELSE 0 END),
(70, 'bmms_app: EXECUTE on schema dbo, DENY on the no-caller procedures (' + CAST(@Deny70 AS VARCHAR(4)) + ' of ' + CAST(@Want70 AS VARCHAR(4)) + ' DENY), nothing else that reaches tables',
     CASE WHEN @Deny70 = @Want70 AND @Want70 >= 19 AND @Wider70 = 0 AND EXISTS (SELECT 1 FROM sys.database_permissions WHERE grantee_principal_id = @App70 AND class = 3
                                        AND major_id = SCHEMA_ID('dbo') AND permission_name = 'EXECUTE' AND state IN ('G', 'W')) THEN 1 ELSE 0 END);

-- 71. BMMS-Fix-ProcedureFixes-Step71.sql, installed after step 70 (11 procedures replaced: the fixes held back from SX2 to SX6)
INSERT INTO @M
SELECT 71, o.Name + ' (ProcedureFixes-Step71)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ProcedureFixes-Step71%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AgendaFinalizeByMeetingId'), ('spr_UpdateMinutes'), ('spr_OpenDashboardActionItem'),
             ('spr_SaveDashboardActionText'), ('spr_UpdateAgendaByAgendaId'), ('spr_GetAlertMailId'),
             ('spr_AddEditAgendaByManager'), ('spr_UpdateAttendance'), ('spr_GetTotAmtByMemberId'),
             ('spr_UpdateMeetingChairman'), ('spr_MinutesConfirmByMeetingId')) o(Name);

-- 72. BMMS-Fix-MasterOrder-Step72.sql, installed after step 71 (Display Order 1..n with Up / Down on three masters, the
--     Member Type Code generated, the backup folder setting): 14 objects, the keep table and the setting row
INSERT INTO @M
SELECT 72, o.Name + ' (MasterOrder-Step72)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MasterOrder-Step72%' THEN 1 ELSE 0 END
FROM (VALUES ('fn_NextMemberTypeCode'), ('spr_GetNextMemberTypeCode'), ('spr_GetMemberType'), ('spr_AddEditMemberType'),
             ('spr_DeleteMemberTypeByMemberTypeId'), ('spr_AddEditDepartment'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'), ('spr_MoveDepartment'),
             ('spr_MoveSubjectType'), ('spr_MoveMemberType'), ('spr_SetBackupFolder'),
             ('spr_GetBackupFolderSeen')) o(Name);
INSERT INTO @M VALUES
(72, 'table Step72_Order_Keep (the order before step 72, for the Rollback)', CASE WHEN OBJECT_ID('dbo.Step72_Order_Keep', 'U') IS NOT NULL THEN 1 ELSE 0 END),
(72, 'App_Setting row BackupFolder', CASE WHEN EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'BackupFolder') THEN 1 ELSE 0 END);

-- 73. BMMS-Fix-ReportSort-Step73.sql, installed after step 72 (report order and Controller-approved items only):
--     3 procedures replaced
INSERT INTO @M
SELECT 73, o.Name + ' (ReportSort-Step73)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ReportSort-Step73%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_GetAgendaReport'), ('spr_GetMinutesReportByUser'), ('spr_GetMinutesReportAllStatus')) o(Name);

-- 74. BMMS-Fix-InactiveInUse-Step74.sql, installed after step 73 (an inactive department or designation that users have):
--     3 procedures replaced, 2 indexes
INSERT INTO @M
SELECT 74, o.Name + ' (InactiveInUse-Step74)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%InactiveInUse-Step74%' THEN 1 ELSE 0 END
FROM (VALUES ('spr_AddEditDepartment'), ('spr_AddEditDesignation'), ('spr_AddEditUser')) o(Name);
INSERT INTO @M
SELECT 74, 'index ' + x.Name + ' on Users', CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Users') AND name = x.Name) THEN 1 ELSE 0 END
FROM (VALUES ('IX_Users_DepartmentId'), ('IX_Users_DesignationId')) x(Name);

-- D1 (shown as step 100). BMMS-Fix-MeetingDelete-D1.sql; no numbered script contains spr_DeleteMeetingByMeetingId
INSERT INTO @M VALUES
(100, 'spr_DeleteMeetingByMeetingId (MeetingDelete-D1)', CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_DeleteMeetingByMeetingId')), '') LIKE '%MeetingDelete-D1%' THEN 1 ELSE 0 END);

DECLARE @Steps TABLE (Step INT, Script VARCHAR(60), IfPartly VARCHAR(200));
INSERT INTO @Steps VALUES
(1, 'BMMS-Fix-Login-Procedures.sql', ''),
(2, 'BMMS-Fix-Delete-Procedures.sql', ''),
(3, 'BMMS-Fix-ResetDatabase-Seeds.sql', ''),
(4, 'BMMS-Add-PrimaryKeys.sql', ''),
(5, 'BMMS-Add-ForeignKeys-Safe.sql', ''),
(6, 'BMMS-Fix-FK-Procedures.sql', 'a later step replaced one of its procedures: see the README re-run notes (then step 23)'),
(7, 'BMMS-Add-ForeignKeys-Step3.sql', ''),
(8, 'BMMS-Fix-MinutesFinalize-Procedure.sql', 'a later step replaced spr_MinutesFinalizeByMeetingId: see the README re-run notes (then step 23)'),
(9, 'BMMS-Add-ForeignKeys-Step4.sql', ''),
(10, 'BMMS-Fix-UserDelete-Procedure.sql', 'step 10 or 13 replaced: run step 13 again, then 14'),
(11, 'BMMS-Add-ForeignKeys-Step5.sql', 'some keys refused: run BMMS-Check-Orphans.sql, then step 11 again'),
(12, 'BMMS-Fix-Attendance-FutureMeeting.sql', 'run step 12 again, then steps 15, 16, 17, 18, 20, 21, 24, 23 and 30'),
(13, 'BMMS-Fix-UserProtection-Stage1.sql', 'step 2, 6 or 10 was re-run: run step 13 again, then 14, 18, 20, 21, 24, 30 and 39'),
(14, 'BMMS-Fix-UserStatus-Stage2a.sql', 'step 13 was re-run: run step 14 again, then 18, 24 and 30'),
(15, 'BMMS-Fix-MeetingLocks.sql', 'step 6, 8 or 12 was re-run: run step 15 again, then steps 16, 17, 18, 20, 21, 24, 23 and 30'),
(16, 'BMMS-Fix-MeetingLocks-Step16.sql', 'step 6, 12 or 15 was re-run: run step 16 again, then steps 17, 18, 20, 24, 23 and 30'),
(17, 'BMMS-Fix-UserStatus-Stage2b.sql', 'step 6, 8, 15 or 16 was re-run: run step 17 again, then steps 18, 20, 24, 23 and 30'),
(18, 'BMMS-Fix-SystemAccount-Stage3.sql', 'step 3, 6, 8, 13, 14, 15, 16 or 17 was re-run, or the system account count is not 1: see README step 18 (then steps 20, 21, 24, 23 and 30)'),
(19, 'BMMS-Fix-OrganisationSettings-Step19.sql', 'a procedure or setting row is missing: run step 19 again (the values already set are kept)'),
(20, 'BMMS-Fix-AgendaRouting-Step20.sql', 'step 16, 17 or 18 was re-run: run step 20 again (the re-route moves nothing a second time)'),
(21, 'BMMS-Fix-MemberTypes-Step21.sql', 'step 2, 3, 15 or 18 was re-run, or a reserved type was changed by hand: run step 21 again, then 30'),
(22, 'BMMS-Fix-MinutesGating-Step22.sql', 'a procedure is missing: run step 22 again'),
(23, 'BMMS-Fix-WorkflowOrder-Step23.sql', 'installed after step 28; step 6, 8, 12, 15, 16, 17 or 18 was re-run: run step 23 again (then 31 and 38)'),
(24, 'BMMS-Fix-MeetingDates-Step24.sql', 'Missing after a re-run of step 16, 17 or 18: run step 24 again'),
(29, 'BMMS-Fix-ResetDatabase-Step29.sql', 'the first text of step 29 (old default password seeds): run step 30 (it contains step 29), as the last step'),
(30, 'BMMS-Fix-SmtpDefault-Step30.sql', 'step 3, 18, 21 or 29 was re-run: run step 30 again (it restores the step 29 text too), then step 39'),
(31, 'BMMS-Fix-UnicodeText-Step31.sql', 'step 6, 15, 16, 17, 18, 20 or 23 was re-run, or the original spr_UpdateActionItem came back: run step 31 again, as the last step, then steps 35, 36, 37 and 38'),
(33, 'BMMS-Fix-ManagerDepartment-Step33.sql', 'one of its two procedures was replaced: run step 33 again'),
(34, 'BMMS-Fix-LoginName-Step34.sql', 'step 1 was re-run, or step 34 was rolled back (the column stays): run step 34 again'),
(35, 'BMMS-Fix-CommentAuthor-Step35.sql', 'step 16, 17, 18, 20 or 31 was re-run: run step 35 again, then steps 36 and 37'),
(36, 'BMMS-Fix-AlertRefresh-Step36.sql', 'step 16, 17, 18, 20, 31 or 35 was re-run after step 36: run step 36 again, then step 37 (steps in order: 35 before 36)'),
(37, 'BMMS-Fix-UpdateMail-Step37.sql', 'step 16, 17, 18, 20, 31, 35 or 36 was re-run after step 37: run step 37 again (steps in order: 36 before 37)'),
(38, 'BMMS-Fix-MinutesDueDate-Step38.sql', 'the first step 38 text (1 of 2), or step 6, 16, 17, 18, 23 or 31 was re-run after step 38: run step 38 again (then step 58)'),
(39, 'BMMS-Fix-UserHistory-Step39.sql', 'step 2, 3, 6, 10, 13, 18, 21, 29 or 30 was re-run after step 39, or step 39 was rolled back (3 of 11: the tables and the setting stay): run step 39 again, as the last step'),
(40, 'BMMS-Fix-RoleAccess-Step40.sql', 'step 13, 14, 18 or 21 was re-run after step 40: run step 40 again (after step 39)'),
(41, 'BMMS-Fix-ReportAccess-Step41.sql', 'a procedure is missing: run step 41 again (after step 40)'),
(42, 'BMMS-Fix-DashboardMeetings-Step42.sql', 'an object is missing: run step 42 again (after step 41)'),
(43, 'BMMS-Fix-DashboardAlerts-Step43.sql', 'step 17, 18 or 37 was re-run after step 43 (8 of 10), or an object is missing: run step 43 again (after step 42)'),
(44, 'BMMS-Fix-AgendaWaitingFor-Step44.sql', 'step 16, 17, 18, 20, 31, 35 or 42 was re-run after step 44 (3 or 4 of 5), or an object is missing: run step 44 again (after step 43)'),
(45, 'BMMS-Fix-DashboardSummary-Step45.sql', 'step 42, 43 or 44 was re-run after step 45 (2 to 4 of 5), or an object is missing: run step 45 again (after step 44)'),
(46, 'BMMS-Fix-FollowupSave-Step46.sql', 'an object is missing: run step 46 again (after step 45)'),
(47, 'BMMS-Fix-FollowupFinal-Step47.sql', 'step 46 was re-run (4 of 6), step 2, 6, 10, 13 or 39 was re-run (5 of 6), or step 47 was rolled back (1 of 6: the table stays): run step 47 again (after step 46)'),
(48, 'BMMS-Fix-DashboardFollowupFinal-Step48.sql', 'step 43 or 45 was re-run after step 48 (1 to 4 of 5), or an object is missing: run step 48 again (after step 47)'),
(49, 'BMMS-Fix-FollowupReports-Step49.sql', 'step 47 was re-run after step 49 (3 of 5), or an object is missing: run step 49 again (after step 48)'),
(50, 'BMMS-Fix-Indexes-Step50.sql', 'an index is missing or was changed by hand: run step 50 again (it stops and names an index of the same name with another definition)'),
(51, 'BMMS-Fix-SessionCheck-Step51.sql', 'the procedure is missing: run step 51 again (after step 50), BEFORE the build of step RA1d'),
(52, 'BMMS-Fix-ManagerRelease-Step52.sql', 'an earlier step that holds one of its four objects was re-run (1 to 3 of 4): run step 52 again (after step 51)'),
(53, 'BMMS-Fix-DepartmentApprovers-Step53.sql', 'an earlier step that holds one of its 18 objects was re-run, or step 53 was rolled back (1 of 21: the columns stay): run step 53 again (after step 52)'),
(54, 'BMMS-Fix-ManagerScope-Step54.sql', 'step 13, 16, 17, 18, 31 or 35 was re-run after step 54 (7 to 9 of 10): see the README of step 54 (Rollback 54, the step 53 notes, then step 54 again)'),
(55, 'BMMS-Fix-InactiveUsers-Step55.sql', 'step 8, 15, 16, 17, 18 or 21 was re-run after step 55 (3 to 5 of 6): see the README of step 55'),
(56, 'BMMS-Fix-GovernanceLog-Step56.sql', 'step 2, 3, 6, 10, 13, 16, 18, 21, 29 or 30 was re-run after step 56, or step 56 was rolled back (1 of 27: the table stays): see the README of step 56'),
(57, 'BMMS-Fix-DatabaseLocal-Step57.sql', 'step 19, 21 or 40 was re-run, or step 40 was rolled back, after step 57: run step 57 again (after step 56)'),
(58, 'BMMS-Fix-ConfirmedDecision-Step58.sql', 'step 6, 16, 17, 18, 23, 31 or 38 was re-run after step 58 (1 of 2): run step 58 again (after steps 38 and 47)'),
(59, 'BMMS-Fix-ManagerNewItem-Step59.sql', 'an earlier step that holds one of its four replaced objects was re-run, or step 59 was rolled back (1 of 6: the column and the alert type stay): run step 59 again (after step 58)'),
(60, 'BMMS-Fix-LogRetention-Step60.sql', 'step 60 was rolled back (1 of 2: the setting row stays), or the row holds a value outside 30 to 730 (1 of 2): run step 60 again (after step 59), or save the value on System Settings'),
(61, 'BMMS-Fix-DefaultLogins-Step61.sql', ''),
(62, 'BMMS-Fix-RoleExecutive-Step62.sql', 'an earlier step that holds one of its seven objects was re-run after step 62 (it brings back the old role code there), or the Roles row was changed by hand: run step 62 again (after step 61)'),
(63, 'BMMS-Fix-SignIn-Step63.sql', 'an earlier step that holds one of its six replaced procedures was re-run after step 63: run step 63 again (after step 62)'),
(64, 'BMMS-Fix-SmtpTls-Step64.sql', 'step 30 was re-run after step 64 (1 of 2: the column stays), or the rollback stopped half way: run step 64 again (after step 63)'),
(65, 'BMMS-Fix-ActingUser-Step65.sql', 'an earlier step that holds one of its 16 replaced procedures (step D1 included) was re-run after step 65: run step 65 again (after step 64)'),
(66, 'BMMS-Fix-MastersActingUser-Step66.sql', 'an earlier step that holds one of its 14 replaced procedures was re-run after step 66: run step 66 again (after step 65)'),
(67, 'BMMS-Fix-ControllerMasters-Step67.sql', 'an earlier step that holds one of its 13 replaced procedures (step D1 included) was re-run after step 67: run step 67 again (after step 66)'),
(68, 'BMMS-Fix-MastersInUse-Step68.sql', 'no earlier script holds its 9 procedures: one was changed by hand, or the rollback stopped half way: run step 68 again (after step 67)'),
(69, 'BMMS-Fix-ProcedureSweep-Step69.sql', 'step 43 or 53 (or an older script of the three mail procedures) was re-run after step 69 and put back an old text: run step 69 again (after step 68)'),
(70, 'BMMS-Fix-AppRights-Step70.sql', 'a role or grant was given to bmms_app, a DENY was removed by hand, or the marker is missing: run step 70 again (after step 69); it names what to take away first'),
(71, 'BMMS-Fix-ProcedureFixes-Step71.sql', 'step 48, 53, 62, 65, 67 or 69 (or an older script that holds one of its 11 procedures) was re-run after step 71 and put back an old text: run step 71 again (after step 70)'),
(72, 'BMMS-Fix-MasterOrder-Step72.sql', 'step 21, 39, 40, 56, 57 or 66 (or an older script that holds one of its 8 replaced procedures) was re-run after step 72 and put back an old text: run step 72 again (after step 71)'),
(73, 'BMMS-Fix-ReportSort-Step73.sql', 'an older script that holds spr_GetAgendaReport, spr_GetMinutesReportByUser or spr_GetMinutesReportAllStatus put back an old text: run step 73 again (after step 72)'),
(74, 'BMMS-Fix-InactiveInUse-Step74.sql', 'step 56, 63, 66 or 72 (or an older script that holds spr_AddEditDepartment, spr_AddEditDesignation or spr_AddEditUser) put back an old text: run step 74 again (after step 73)'),
(100, 'BMMS-Fix-MeetingDelete-D1.sql (step D1)', '');

SELECT s.Step, s.Script,
       CASE WHEN COUNT(m.Step) = 0 THEN 'Not detectable'
            WHEN SUM(m.Present) = COUNT(*) THEN 'Installed'
            WHEN SUM(m.Present) = 0 THEN 'Missing'
            ELSE 'Partly' END AS Status,
       CAST(ISNULL(SUM(m.Present), 0) AS VARCHAR(4)) + ' of ' + CAST(COUNT(m.Step) AS VARCHAR(4)) + ' markers'
       + CASE WHEN COUNT(m.Step) > 0 AND SUM(m.Present) > 0 AND SUM(m.Present) < COUNT(*) AND s.IfPartly <> '' THEN '; ' + s.IfPartly ELSE '' END AS Detail
FROM @Steps s
LEFT JOIN @M m ON m.Step = s.Step
GROUP BY s.Step, s.Script, s.IfPartly
ORDER BY s.Step;

-- Every marker that is missing, for a step that is not fully installed
SELECT m.Step, m.Marker AS MissingMarker
FROM @M m
WHERE m.Present = 0
ORDER BY m.Step, m.Marker;

-- Step ML1: the mail sender (read only; the addresses are not shown)
DECLARE @SenderText VARCHAR(200) = 'step 37 not installed (no MailSenderUserId row)';
IF (@SenderRow > 0 AND OBJECT_ID('dbo.SMTP_Master', 'U') IS NOT NULL AND OBJECT_ID('dbo.Roles', 'U') IS NOT NULL
    AND COL_LENGTH('dbo.Users', 'IsSystem') IS NOT NULL AND COL_LENGTH('dbo.Users', 'AccountStatus') IS NOT NULL)
    EXEC sp_executesql N'
        DECLARE @v VARCHAR(250) = (SELECT SettingValue FROM dbo.App_Setting WHERE SettingCode = ''MailSenderUserId'');
        DECLARE @mail VARCHAR(250);
        IF (@v NOT LIKE ''%[^0-9]%'' AND LEN(@v) BETWEEN 1 AND 9)
            SET @mail = (SELECT u.EmailId FROM dbo.Users u JOIN dbo.Roles r ON r.RoleId = u.RoleId
                         WHERE u.UserId = CAST(@v AS INT) AND r.RoleCode = ''controller'' AND u.AccountStatus = 1 AND u.IsSystem = 0);
        SET @t = CASE WHEN @mail IS NULL THEN ''MailSenderUserId "'' + ISNULL(@v, '''') + ''" is not an active Controller-role user: set it (README step ML1)''
                      WHEN EXISTS (SELECT 1 FROM dbo.SMTP_Master WHERE LTRIM(RTRIM(ISNULL(FromMailId, ''''))) = LTRIM(RTRIM(@mail)))
                           THEN ''user '' + @v + '': the From Mail Id of SMTP Configuration is this user''''s address''
                      ELSE ''user '' + @v + '': the From Mail Id of SMTP Configuration is NOT this user''''s address (README step ML1)'' END;',
        N'@t VARCHAR(200) OUTPUT', @t = @SenderText OUTPUT;
SELECT @SenderText AS MailSender;

-- Step UD1a (step 39): do the history rows agree with Users? Read only; counts only, no names
DECLARE @HistoryText VARCHAR(300) = 'step 39 not installed (no User_Role / User_Department table)';
IF (OBJECT_ID('dbo.User_Role', 'U') IS NOT NULL AND OBJECT_ID('dbo.User_Department', 'U') IS NOT NULL
    AND COL_LENGTH('dbo.User_Department', 'IsHome') IS NOT NULL AND COL_LENGTH('dbo.Users', 'AccountStatus') IS NOT NULL)
    EXEC sp_executesql N'
        DECLARE @mr INT = (SELECT COUNT(*) FROM dbo.Users u WHERE u.AccountStatus = 1
                           AND (SELECT COUNT(*) FROM dbo.User_Role r WHERE r.UserId = u.UserId AND r.EffectiveTo IS NULL AND r.RoleId = u.RoleId) <> 1);
        DECLARE @mh INT = (SELECT COUNT(*) FROM dbo.Users u WHERE u.AccountStatus = 1
                           AND (SELECT COUNT(*) FROM dbo.User_Department d WHERE d.UserId = u.UserId AND d.EffectiveTo IS NULL AND d.IsHome = 1
                                AND d.DepartmentId = u.DepartmentId) <> 1);
        DECLARE @mi INT = (SELECT COUNT(*) FROM dbo.Users u WHERE u.AccountStatus <> 1
                           AND (EXISTS (SELECT 1 FROM dbo.User_Role r WHERE r.UserId = u.UserId AND r.EffectiveTo IS NULL)
                             OR EXISTS (SELECT 1 FROM dbo.User_Department d WHERE d.UserId = u.UserId AND d.EffectiveTo IS NULL)));
        DECLARE @mm INT = (SELECT COUNT(*) FROM dbo.Users u
                           WHERE u.RoleId NOT IN (SELECT RoleId FROM dbo.Roles WHERE RoleCode = ''manager'')
                             AND (SELECT COUNT(*) FROM dbo.User_Department d WHERE d.UserId = u.UserId AND d.EffectiveTo IS NULL) > 1);
        SET @t = CASE WHEN @mr + @mh + @mi + @mm = 0 THEN ''history rows agree with Users''
                      ELSE ''history rows do NOT agree with Users: '' + CAST(@mr AS VARCHAR(12)) + '' role, '' + CAST(@mh AS VARCHAR(12))
                           + '' home department, '' + CAST(@mi AS VARCHAR(12)) + '' inactive with an open row, '' + CAST(@mm AS VARCHAR(12))
                           + '' non-Managers with several departments; run step 39 again (it re-syncs)'' END;',
        N'@t VARCHAR(300) OUTPUT', @t = @HistoryText OUTPUT;
SELECT @HistoryText AS UserHistory;

SELECT DB_NAME() AS CurrentDatabase;
GO

SET NOEXEC OFF;
GO
